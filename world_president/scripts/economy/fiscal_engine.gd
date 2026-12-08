class_name FiscalEngine
extends RefCounted
## Public budget: revenues, primary spending, interest, debt dynamics,
## sovereign risk premium and insolvency.
##
## resultado_primario = receitas_primarias - despesas_primarias
## resultado_nominal  = resultado_primario - juros_liquidos
## divida_final       = divida_inicial - resultado_nominal + ajustes_patrimoniais
##
## Privatization proceeds are patrimonial operations: they reduce debt through
## apply_patrimonial_adjustment() and are never counted as recurring revenue.

# Behavioural elasticity of each tax base: revenue = rate * base * ((1-rate)/(1-rate0))^e
# gives diminishing (and eventually negative) returns to higher rates.
const TAX_ELASTICITY := {"income": 0.45, "corporate": 0.65, "consumption": 0.3, "payroll": 0.35, "tariff": 1.0}
const TAX_LIMITS := {
	"income": Vector2(0.0, 0.6), "corporate": Vector2(0.0, 0.5), "consumption": Vector2(0.0, 0.35),
	"payroll": Vector2(0.0, 0.4), "tariff": Vector2(0.0, 0.6),
}
const SPENDING_LIMIT := Vector2(0.0, 0.25)  # per category, share of GDP
# Categories that cannot be cut quickly (entitlements) when a spending cap binds.
const RIGID := ["pensions", "health", "education"]


## Revenue of one tax as a share of nominal GDP.
static func tax_revenue_ratio(c: CountryState, key: String) -> float:
	var rate := float(c.tax_rates.get(key, 0.0))
	var rate0 := float(c.base_tax_rates.get(key, rate))
	var base := float(c.tax_bases.get(key, 0.0))
	var e := float(TAX_ELASTICITY.get(key, 0.5))
	var behaviour := pow(maxf(1.0 - rate, 0.01) / maxf(1.0 - rate0, 0.01), e)
	var cycle := 1.0
	match key:
		"income", "payroll":
			cycle = 1.0 - 1.5 * (c.unemployment - c.reference_unemployment)
		"corporate":
			cycle = 1.0 + 2.5 * c.output_gap
		"consumption":
			cycle = 1.0 + 0.8 * c.output_gap
		"tariff":
			cycle = (c.imports / maxf(c.nominal_gdp() / c.fx, 1e-6)) / maxf(c.base_import_share, 1e-6) if c.fx > 0.0 else 1.0
	return maxf(0.0, rate * base * behaviour * maxf(cycle, 0.2) * c.compliance)


static func revenue_ratio(c: CountryState) -> float:
	var total := c.nontax_revenue_share * clampf(1.0 + 0.5 * (c.export_volume - 1.0), 0.5, 1.5) + c.sector_revenue_ratio + c.business_revenue_ratio
	for key in c.tax_rates:
		total += tax_revenue_ratio(c, key)
	return total


static func program_cost_ratio(c: CountryState) -> float:
	var total := 0.0
	for p in c.programs:
		total += float(p.get("cost_ratio", 0.0))
	return total


## Primary spending as a share of trend nominal GDP, after automatic stabilizers
## (unemployment benefits) and the spending cap, if any.
static func primary_spending_ratio(c: CountryState) -> float:
	var total := c.total_spending_share() + program_cost_ratio(c) + c.sector_spending_ratio
	total += 0.25 * maxf(0.0, c.unemployment - c.reference_unemployment)
	if c.spending_cap_ratio > 0.0 and total > c.spending_cap_ratio:
		total = c.spending_cap_ratio
	if c.in_default:
		total *= 0.92  # forced austerity while the country has no market access
	return total


static func market_rate(c: CountryState, world: Dictionary) -> float:
	# Local-currency debt pays roughly the policy rate plus a term premium; the
	# sovereign spread (measured on foreign-currency debt) passes through partially.
	var domestic := c.policy_rate + ModelParams.get_p("term_premium") + 0.3 * c.risk_premium
	var foreign := float(world.get("interest_rate", 0.04)) + ModelParams.get_p("term_premium") + c.risk_premium
	return (1.0 - c.debt_fx_share) * domestic + c.debt_fx_share * foreign


# Issuers of reserve currencies face much weaker market discipline on debt.
const RESERVE_CURRENCIES := ["USD", "EUR", "JPY", "GBP", "CHF"]
## Countries that issue a reserve currency other than the euro (the euro area
## is backstopped by its central bank). Countries that only USE a reserve
## currency (dollarised economies) have no printing press and no exemption
## from the insolvency rule.
const RESERVE_ISSUERS := ["USA", "JPN", "GBR", "CHE"]


## Debt so large that the treasury defaults whatever the markets say (F10).
## Issuers of a reserve currency are exempt; euro-area members (backstopped by
## the ECB but without a printing press of their own) get twice the limit.
static func is_insolvent(c: CountryState) -> bool:
	return c.debt_ratio() > insolvency_limit(c)


## Debt/GDP above which the country defaults (INF for reserve issuers).
static func insolvency_limit(c: CountryState) -> float:
	if c.id in RESERVE_ISSUERS:
		return INF
	var limit := ModelParams.get_p("insolvency_debt_ratio")
	return limit * 2.0 if c.currency == "EUR" else limit


static func risk_premium_target(c: CountryState, world: Dictionary) -> float:
	var rp := c.base_risk_premium
	var reserve := 0.3 if c.currency in RESERVE_CURRENCIES else 1.0
	rp += reserve * ModelParams.get_p("debt_premium_slope") * maxf(0.0, c.debt_ratio() - c.debt_tolerance)
	# The deficit is judged without the interest that the premium itself adds:
	# the premium raised the deficit, which raised the premium (loop gain
	# 0.4 x debt/GDP, about 1 for a debt of 2.4x GDP: the F10 audit found
	# defaulting-and-deflating countries such as China stuck for decades).
	var premium_interest := c.debt_ratio() * maxf(0.0, c.risk_premium - c.reference_risk_premium)
	rp += reserve * ModelParams.get_p("deficit_premium_slope") * maxf(0.0, -c.nominal_balance_ratio() - premium_interest - c.deficit_tolerance)
	rp += minf(0.08, ModelParams.get_p("inflation_premium_slope") * maxf(0.0, c.inflation - maxf(0.08, c.inflation_target * 2.0)))
	rp += 0.03 * maxf(0.0, c.base_stability - c.stability)
	var import_months := c.reserves_usd / maxf(c.imports / 12.0, 1e-6)
	if import_months < 3.0 and c.controls_own_rate() and not c.currency in RESERVE_CURRENCIES:
		rp += 0.01 * (3.0 - import_months)
	var exposure := 0.1 if c.income_group == "HIC" else 0.6
	rp += exposure * 0.03 * float(world.get("risk_aversion", 0.0))
	if c.in_default:
		rp += 0.10
	return clampf(rp, 0.0, 0.40)


## Monthly fiscal update. Returns an event id ("default", "") for the caller.
static func step_month(c: CountryState, world: Dictionary, fx_change: float) -> String:
	var event := ""
	var ngdp := c.nominal_gdp()
	# Compliance follows institutional stability.
	var target_compliance := clampf(1.0 + 0.4 * (c.stability - c.base_stability), 0.7, 1.1)
	c.compliance += (target_compliance - c.compliance) * 0.1

	c.revenue = revenue_ratio(c) * ngdp
	c.expenditure = primary_spending_ratio(c) * c.trend_nominal_gdp()

	# Foreign-currency debt is revalued with the exchange rate.
	c.debt += c.debt * c.debt_fx_share * fx_change
	# Average cost converges to the market rate as debt rolls over.
	var mr := market_rate(c, world)
	c.avg_debt_rate += (mr - c.avg_debt_rate) / maxf(c.avg_maturity_years * 12.0, 1.0)
	c.interest_paid = c.debt * c.avg_debt_rate
	if c.in_default:
		c.interest_paid *= 0.3  # arrears: most interest is not being paid

	c.primary_balance = c.revenue - c.expenditure
	c.nominal_balance = c.primary_balance - c.interest_paid
	c.debt = maxf(0.0, c.debt - c.nominal_balance / 12.0)

	# Sovereign risk. The extra base premium left by restructurings fades
	# (markets forget, half-life ~3.5 years). Before, each restructuring added
	# a permanent +3 p.p.: repeated ones pushed the base above the default
	# threshold, so 30+ countries stayed in default forever in long runs.
	if c.base_risk_premium > c.reference_risk_premium:
		c.base_risk_premium -= (c.base_risk_premium - c.reference_risk_premium) / 60.0
	var rp_target := risk_premium_target(c, world)
	c.risk_premium += (rp_target - c.risk_premium) * ModelParams.get_p("premium_adjust")

	# Loss of market access: monetization (if the central bank can be forced) or default.
	c.money_financing = 0.0
	if c.risk_premium > ModelParams.get_p("default_premium") and c.nominal_balance < 0.0:
		if c.controls_own_rate() and c.cb_independence < 0.5:
			# Monetized share of the OPERATIONAL deficit: the part of interest
			# that only compensates inflation on local-currency debt is not a
			# real cost (it erodes the stock). Using the nominal deficit fed a
			# runaway loop (inflation -> rate -> interest -> deficit -> money ->
			# inflation) that reached 500%+ of GDP in long runs. Seigniorage is
			# also capped: the inflation tax cannot extract unbounded output.
			var inflation_comp := c.inflation * c.debt * (1.0 - c.debt_fx_share)
			var operational := (c.nominal_balance + inflation_comp) / maxf(ngdp, 1e-6)
			var cap := ModelParams.get_p("money_financing_cap")
			c.money_financing = clampf(-operational, 0.0, cap)
			# Printed money pays that part of the deficit: it is not new debt.
			c.debt = maxf(0.0, c.debt - c.money_financing * ngdp / 12.0)
			# Beyond what the inflation tax can raise, or once the debt is
			# clearly unpayable, the treasury defaults like any other
			# (otherwise debt grew without bound in long runs: 500x GDP).
			var insolvent := is_insolvent(c)
			if (-operational > cap or insolvent) and not c.in_default:
				c.in_default = true
				event = "default"
		elif not c.in_default:
			c.in_default = true
			event = "default"
	# Clearly unpayable debt ends in default for any issuer of a non-reserve
	# currency, even before markets price it (F10 long runs: 3-4.5x GDP).
	if not c.in_default and is_insolvent(c):
		c.in_default = true
		event = "default"
	# Cure: judged on the premium WITHOUT the +0.10 default penalty (with it
	# the premium could never fall below 0.08, so low-debt defaulters stayed in
	# default forever: 46 countries after 50 years).
	if c.in_default and event == "" and c.risk_premium - 0.10 < 0.08 and c.primary_balance > 0.0 \
			and not is_insolvent(c):
		c.in_default = false
		event = "default_cured"
	# Creditors impose a restructuring when a defaulted debt keeps compounding
	# far beyond payable (a passive player reached 89x GDP in a 100-year run).
	if c.in_default and event == "" and c.debt_ratio() > 2.0 * minf(insolvency_limit(c), 10.0):
		restructure_debt(c, 0.5)
		event = "restructuring"
	return event


## Privatizations, asset sales or bank recapitalizations: debt changes without
## touching recurring revenue or the primary result.
static func apply_patrimonial_adjustment(c: CountryState, amount_lcu_bn: float) -> void:
	c.debt = maxf(0.0, c.debt - amount_lcu_bn)


## Debt restructuring: haircut on the stock, longer maturity, lasting credibility cost.
static func restructure_debt(c: CountryState, haircut: float) -> void:
	haircut = clampf(haircut, 0.0, 0.6)
	c.debt *= 1.0 - haircut
	c.avg_maturity_years += 4.0
	c.in_default = false
	c.risk_premium = maxf(c.risk_premium * 0.6, c.base_risk_premium + 0.04)
	c.debt_tolerance = maxf(0.4, c.debt_ratio() + 0.05)
	c.base_risk_premium = minf(c.base_risk_premium + 0.01 * haircut * 10.0, c.reference_risk_premium + 0.12)
	c.stability = maxf(0.0, c.stability - 0.1)


static func clamp_tax(key: String, value: float) -> float:
	var lim: Vector2 = TAX_LIMITS.get(key, Vector2(0.0, 0.5))
	return clampf(value, lim.x, lim.y)


static func clamp_spending(value: float) -> float:
	return clampf(value, SPENDING_LIMIT.x, SPENDING_LIMIT.y)
