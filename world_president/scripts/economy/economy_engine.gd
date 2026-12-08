class_name EconomyEngine
extends RefCounted
## Real economy: output gap, growth, inflation, unemployment, confidence,
## investment and potential output.
##
## Structure (monthly):
##   GDP = C + I + G + X - M is respected through the output gap: actual output is
##   potential output times (1 + gap), and the gap is driven by the demand
##   components (monetary stance, fiscal impulse, confidence, net exports, shocks).
##   The gap converges gradually toward that demand target (time lags) and meets
##   capacity bottlenecks above a soft cap (diminishing returns), so multipliers
##   can never explode and growth cannot be bought indefinitely.
##   Potential output grows with investment, human capital and infrastructure.
##
##   inflation* = inertia + expectations + Phillips(gap) + fx pass-through
##                + supply shocks + monetization
##   Okun (gap form): u* = u_natural - okun * gap   (equivalent to
##   delta_u = -okun * (g - g_potential) over time).


static func fiscal_multiplier(c: CountryState) -> float:
	var m := ModelParams.get_p("fiscal_multiplier")
	# Smaller multipliers when the economy is overheated or the debt is high.
	m *= 1.0 - 0.5 * clampf(c.output_gap * 10.0, -0.5, 1.0)
	m *= 1.0 - clampf((c.debt_ratio() - c.debt_tolerance) / 1.5, 0.0, 0.6)
	if not c.controls_own_rate():
		m *= 1.1  # no offsetting monetary reaction inside a currency union
	return maxf(0.1, m)


static func step_confidence(c: CountryState) -> void:
	var corp_change := float(c.tax_rates.get("corporate", 0.0)) - float(c.base_tax_rates.get("corporate", 0.0))
	var pers_change := (float(c.tax_rates.get("income", 0.0)) - float(c.base_tax_rates.get("income", 0.0))) \
		+ (float(c.tax_rates.get("consumption", 0.0)) - float(c.base_tax_rates.get("consumption", 0.0)))
	# Judged against the inflation agents are used to, not against the target.
	var excess_inflation := maxf(0.0, c.inflation - maxf(c.inflation_target + 0.02, c.reference_inflation))
	var growth_surprise := clampf(c.growth_yoy - c.potential_growth, -0.1, 0.1)
	var tb := 0.5 + 2.0 * growth_surprise - 1.5 * excess_inflation - 3.0 * (c.risk_premium - c.reference_risk_premium) \
		+ 0.6 * (c.stability - c.base_stability) - 1.0 * corp_change
	var tc := 0.5 - 3.0 * (c.unemployment - c.reference_unemployment) - 1.5 * excess_inflation \
		+ 1.0 * growth_surprise - 0.8 * pers_change
	if c.in_default:
		tb -= 0.2
		tc -= 0.1
	# BP3: lagged, bounded stock-market channel (0 when the market is flat).
	tb += c.market_confidence_adj
	tc += 0.3 * c.market_confidence_adj
	c.confidence_business += (clampf(tb, 0.0, 1.0) - c.confidence_business) * 0.1
	c.confidence_consumer += (clampf(tc, 0.0, 1.0) - c.confidence_consumer) * 0.1


static func step_investment(c: CountryState) -> void:
	var corp_change := float(c.tax_rates.get("corporate", 0.0)) - float(c.base_tax_rates.get("corporate", 0.0))
	var f_conf := 1.0 + 0.8 * (c.confidence_business - 0.5)
	var f_credit := 1.0 - 2.0 * c.monetary_stance - 1.0 * (c.risk_premium - c.reference_risk_premium)
	var f_demand := 1.0 + 1.0 * c.output_gap
	var f_infra := 0.9 + 0.1 * c.infrastructure
	var f_stab := 1.0 - 0.5 * maxf(0.0, c.base_stability - c.stability)
	var f_tax := 1.0 - 0.8 * corp_change
	var factor := clampf(f_conf * f_credit * f_demand * f_infra * f_stab * f_tax, 0.5, 1.6)
	c.investment_rate += (c.base_investment_rate * factor - c.investment_rate) * 0.1


static func step_potential(c: CountryState) -> void:
	var g := c.base_potential_growth
	g += ModelParams.get_p("investment_to_potential") * (c.investment_rate - c.base_investment_rate)
	g += ModelParams.get_p("human_capital_to_potential") * (c.human_capital - 1.0)
	g += ModelParams.get_p("infrastructure_to_potential") * (c.infrastructure - 1.0)
	g -= ModelParams.get_p("instability_drag") * maxf(0.0, c.base_stability - c.stability) * 5.0
	g -= 0.3 * maxf(0.0, c.unemployment - c.natural_unemployment - 0.03)  # hysteresis / scarring
	g += c.sector_potential_adj
	c.potential_growth = clampf(g, -0.03, 0.08)
	c.potential_gdp *= pow(1.0 + c.potential_growth, 1.0 / 12.0)


static func step_output(c: CountryState, net_export_gap: float, noise: float) -> void:
	var deficit_dev := -(c.primary_balance_ratio() - c.base_primary_balance_ratio)
	c.fiscal_stance += (deficit_dev - c.fiscal_stance) * ModelParams.get_p("fiscal_lag")

	var target := -ModelParams.get_p("monetary_effect") * c.monetary_stance
	target += fiscal_multiplier(c) * c.fiscal_stance
	target += ModelParams.get_p("confidence_effect_business") * (c.confidence_business - 0.5)
	target += ModelParams.get_p("confidence_effect_consumer") * (c.confidence_consumer - 0.5)
	target += ModelParams.get_p("net_export_effect") * net_export_gap
	target += c.demand_shock
	# Capacity bottlenecks: excess demand turns mostly into prices, not output.
	var cap := ModelParams.get_p("capacity_soft_cap")
	if target > cap:
		target = cap + (target - cap) * ModelParams.get_p("capacity_pass")
	c.output_gap += (target - c.output_gap) * ModelParams.get_p("gap_adjust") + noise
	c.output_gap = clampf(c.output_gap, ModelParams.get_p("gap_floor"), 0.08)
	c.real_gdp = c.potential_gdp * (1.0 + c.output_gap)
	c.hist_real_gdp.append(c.real_gdp)
	while c.hist_real_gdp.size() > 13:
		c.hist_real_gdp.pop_front()
	c.growth_yoy = c.real_gdp / maxf(float(c.hist_real_gdp[0]), 1e-9) - 1.0
	# Shocks fade over time.
	c.demand_shock *= 0.8


static func step_inflation(c: CountryState, world: Dictionary) -> void:
	var fx_yoy := 0.0
	if c.hist_fx.size() > 0:
		fx_yoy = c.fx / maxf(float(c.hist_fx[0]), 1e-9) - 1.0
	var oil := float(world.get("oil_price_index", 1.0)) - 1.0
	var oil_weight := 0.03 * (1.0 - clampf(c.resource_rents_share * 5.0, 0.0, 0.8))
	var inertia := clampf(0.2 + 0.5 * (1.0 - c.credibility), 0.2, 0.7)
	var pi_star := inertia * c.inflation + (1.0 - inertia) * c.inflation_expected
	pi_star += ModelParams.get_p("phillips_slope") * c.output_gap
	pi_star += ModelParams.get_p("fx_passthrough") * clampf(fx_yoy, -0.5, 3.0)
	pi_star += c.supply_shock + oil_weight * oil
	pi_star += ModelParams.get_p("money_financing_inflation") * c.money_financing
	# High-inflation regimes: sustained positive real rates also act directly on
	# money demand and expectations (stabilization channel).
	if c.inflation > 0.3:
		pi_star -= 0.5 * maxf(0.0, c.monetary_stance) * clampf(c.inflation / 0.3, 1.0, 5.0)
	var speed := ModelParams.get_p("inflation_adjust")
	if c.inflation > 0.5:
		speed = minf(0.4, speed * 2.0)  # indexation shortens contracts in high inflation
	c.inflation += (pi_star - c.inflation) * speed
	var floor_v := ModelParams.get_p("inflation_soft_floor")
	if c.inflation < floor_v:
		c.inflation = floor_v + (c.inflation - floor_v) * 0.3
	c.inflation = minf(c.inflation, ModelParams.get_p("inflation_cap"))
	c.price_level *= pow(1.0 + c.inflation, 1.0 / 12.0)
	c.supply_shock *= 0.85
	# Expectations: anchored to the target in proportion to credibility.
	var anchor := c.credibility * c.inflation_target + (1.0 - c.credibility) * c.inflation
	c.inflation_expected += (anchor - c.inflation_expected) * ModelParams.get_p("expectation_adjust")


static func step_labour(c: CountryState) -> void:
	var u_star := c.natural_unemployment - c.okun * c.output_gap
	c.unemployment += (u_star - c.unemployment) * ModelParams.get_p("unemployment_adjust")
	c.unemployment = clampf(c.unemployment, 0.01, 0.5)
	c.natural_unemployment += ModelParams.get_p("hysteresis") * (c.unemployment - c.natural_unemployment) / 12.0
	c.natural_unemployment = clampf(c.natural_unemployment, 0.015, 0.4)
