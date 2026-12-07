class_name CountryRepository
extends RefCounted
## Read-only access to the static country database (data/countries/countries.json)
## and calibration of the initial CountryState from real data.
## Static data is never modified; each match works on its own copies.

const DATA_PATH := "res://data/countries/countries.json"

const TAX_KEYS: Array[String] = ["income", "corporate", "consumption", "payroll", "tariff"]
const SPENDING_KEYS: Array[String] = [
	"health", "education", "security", "defense", "pensions", "social",
	"infrastructure", "science", "administration", "subsidies", "environment",
]

# Typical composition of tax revenue and statutory rates by income group
# (simulation parameters; see docs/ECONOMIC_MODEL.md).
const TAX_MIX := {
	"HIC": {"income": 0.30, "corporate": 0.10, "consumption": 0.30, "payroll": 0.28, "tariff": 0.02},
	"UMC": {"income": 0.18, "corporate": 0.16, "consumption": 0.40, "payroll": 0.20, "tariff": 0.06},
	"LMC": {"income": 0.12, "corporate": 0.18, "consumption": 0.45, "payroll": 0.12, "tariff": 0.13},
	"LIC": {"income": 0.10, "corporate": 0.15, "consumption": 0.45, "payroll": 0.05, "tariff": 0.25},
}
const TAX_RATES := {
	"HIC": {"income": 0.30, "corporate": 0.23, "consumption": 0.20, "payroll": 0.20, "tariff": 0.03},
	"UMC": {"income": 0.22, "corporate": 0.27, "consumption": 0.17, "payroll": 0.15, "tariff": 0.07},
	"LMC": {"income": 0.20, "corporate": 0.27, "consumption": 0.15, "payroll": 0.10, "tariff": 0.10},
	"LIC": {"income": 0.15, "corporate": 0.28, "consumption": 0.15, "payroll": 0.05, "tariff": 0.15},
}
const SPENDING_MIX_ADVANCED := {
	"health": 0.17, "education": 0.12, "security": 0.04, "pensions": 0.28, "social": 0.14,
	"infrastructure": 0.07, "science": 0.02, "administration": 0.10, "subsidies": 0.03, "environment": 0.02,
}
const SPENDING_MIX_DEVELOPING := {
	"health": 0.10, "education": 0.16, "security": 0.07, "pensions": 0.12, "social": 0.10,
	"infrastructure": 0.14, "science": 0.01, "administration": 0.18, "subsidies": 0.09, "environment": 0.02,
}
const BASE_RISK := {"HIC": 0.005, "UMC": 0.025, "LMC": 0.04, "LIC": 0.06}

var _doc: Dictionary = {}


func load_data(path: String = DATA_PATH) -> bool:
	if not FileAccess.file_exists(path):
		push_error("Country database not found: " + path)
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary or not parsed.has("countries"):
		push_error("Country database is invalid: " + path)
		return false
	_doc = parsed
	return true


func is_loaded() -> bool:
	return not _doc.is_empty()


func ids() -> Array[String]:
	var out: Array[String] = []
	for k in _doc.get("countries", {}):
		out.append(str(k))
	out.sort()
	return out


func record(id: String) -> Dictionary:
	return _doc.get("countries", {}).get(id, {})


func sources() -> Dictionary:
	return _doc.get("sources", {})


func display_name(id: String, locale: String) -> String:
	var names: Dictionary = record(id).get("names", {})
	return str(names.get(locale, names.get("en", id)))


## Raw indicator record {v, u, src, ref, cls, q} (for data transparency in the UI).
func indicator(id: String, key: String) -> Dictionary:
	return record(id).get("indicators", {}).get(key, {})


func _v(ind: Dictionary, key: String, fallback: float) -> float:
	var r: Variant = ind.get(key)
	if r is Dictionary and r.has("v"):
		return float(r["v"])
	return fallback


## Builds the starting world: one CountryState per country, calibrated from data.
func build_world(seed_value: int) -> WorldState:
	var w := WorldState.new(seed_value)
	for id in ids():
		w.add_country(build_country(id, w.rng))
	for id in w.country_order:
		SectorSetup.init_country(w.country(id), record(id), w.rng)
	SectorSetup.init_world(w)
	return w


## Saves from schema v1 have no sector state: build it from the database,
## using the loaded macro state (population, GDP...) as the starting point.
func ensure_sectors(w: WorldState) -> bool:
	var needed := bool(w.globals.get("needs_sector_init", false))
	for id in w.country_order:
		if w.country(id).sectors.is_empty():
			needed = true
	if not needed:
		return false
	var keep := {}
	for k in ["mode", "options", "challenge"]:
		if w.globals.has(k):
			keep[k] = w.globals[k]
	w.globals = keep
	for id in w.country_order:
		var c := w.country(id)
		if ids().has(id):
			SectorSetup.init_country(c, record(id), w.rng)
	SectorSetup.init_world(w)
	return true


func build_country(id: String, rng: SimRng) -> CountryState:
	var r := record(id)
	var ind: Dictionary = r.get("indicators", {})
	var gov: Dictionary = r.get("government", {})
	var c := CountryState.new()
	var group: String = str(r.get("income_group", "UMC"))
	if not group in TAX_MIX:
		group = "UMC"
	var advanced := group == "HIC"

	c.id = id
	c.gov_system = str(gov.get("system", "presidential"))
	c.legislature = str(gov.get("legislature", "unicameral"))
	c.term_years = int(gov.get("term_years", 4))
	c.cb_independence = float(gov.get("cb_independence", 0.5))
	c.monetary_regime = str(r.get("monetary_regime", "own_currency"))
	c.currency = str(r.get("currency", ""))
	c.income_group = group
	c.region = str(r.get("region", ""))
	c.organizations = r.get("organizations", []).duplicate()
	var cap: Dictionary = r.get("capital", {})
	c.lat = float(cap["lat"]) if cap.get("lat") != null else 0.0
	c.lon = float(cap["lon"]) if cap.get("lon") != null else 0.0

	# Population
	c.population = _v(ind, "population", 1e6)
	c.pop_growth = _v(ind, "pop_growth_pct", 1.0) / 100.0
	c.share_young = _v(ind, "pop_0_14_pct", 25.0) / 100.0
	c.share_old = _v(ind, "pop_65_up_pct", 8.0) / 100.0
	c.urbanization = _v(ind, "urbanization_pct", 50.0) / 100.0

	# Output (LCU0 bn == USD bn at the start, fx = 1)
	var gdp := _v(ind, "gdp_nominal_usd", 1e10) / 1e9
	c.real_gdp = gdp
	c.potential_gdp = gdp
	c.growth_yoy = clampf(_v(ind, "gdp_growth_pct", 2.0) / 100.0, -0.15, 0.15)
	c.potential_growth = _v(ind, "potential_growth_pct", 2.0) / 100.0
	c.base_potential_growth = c.potential_growth
	c.investment_rate = clampf(_v(ind, "investment_pct_gdp", 22.0) / 100.0, 0.05, 0.6)
	c.base_investment_rate = c.investment_rate
	c.consumption_share = clampf(_v(ind, "consumption_pct_gdp", 60.0) / 100.0, 0.2, 1.1)
	c.hist_real_gdp = []
	for k in range(12, -1, -1):
		c.hist_real_gdp.append(gdp / pow(1.0 + c.growth_yoy, k / 12.0))

	# Prices and money
	c.inflation_target = _v(ind, "inflation_target_pct", 3.0) / 100.0
	c.inflation = clampf(_v(ind, "inflation_pct", 3.0) / 100.0, -0.02, 5.0)
	c.inflation_expected = 0.7 * c.inflation + 0.3 * c.inflation_target
	c.policy_rate = _v(ind, "policy_rate_pct", 5.0) / 100.0
	# Chronic inflation raises the neutral real rate (inflation-risk premium).
	c.neutral_real_rate = (0.005 if advanced else 0.02) + 0.15 * maxf(0.0, minf(c.inflation, 1.0) - 0.1)
	c.credibility = 0.8 if c.monetary_regime == "currency_union" else 0.3 + 0.6 * c.cb_independence
	# Starting rate consistent with the bank's own rule (no policy shock in month 1).
	if c.controls_own_rate():
		c.policy_rate = roundf(MonetaryEngine.taylor_target(c) * 400.0) / 400.0

	# Labour
	c.unemployment = clampf(_v(ind, "unemployment_pct", 6.0) / 100.0, 0.005, 0.6)
	c.natural_unemployment = c.unemployment
	c.reference_unemployment = c.unemployment
	c.okun = 0.4 if advanced else 0.25
	c.reference_inflation = c.inflation
	c.informality = {"HIC": 0.1, "UMC": 0.35, "LMC": 0.55, "LIC": 0.75}[group]

	# External
	c.exports = _v(ind, "exports_usd", gdp * 2e8) / 1e9
	c.imports = _v(ind, "imports_usd", gdp * 2e8) / 1e9
	c.base_export_share = c.exports / gdp
	c.base_import_share = c.imports / gdp
	c.reserves_usd = _v(ind, "reserves_usd", gdp * 1e8) / 1e9
	c.base_risk_premium = BASE_RISK[group]
	c.risk_premium = c.base_risk_premium
	c.risk_premium_prev = c.risk_premium

	_calibrate_fiscal(c, ind, group)
	c.base_risk_premium = BASE_RISK[group]
	var foreign_interest := c.debt * c.debt_fx_share * c.avg_debt_rate
	c.current_account = c.exports - c.imports - foreign_interest
	c.base_current_account_ratio = c.current_account / gdp

	# Society
	c.hdi = _v(ind, "hdi", 0.7)
	c.life_expectancy = _v(ind, "life_expectancy", 72.0)
	c.gini = _v(ind, "gini", 38.0) / 100.0
	c.poverty = _v(ind, "poverty_pct", 10.0) / 100.0
	c.schooling_years = _v(ind, "mean_schooling_years", 8.0)
	c.co2_per_capita = _v(ind, "co2_per_capita", 4.0)
	c.resource_rents_share = _v(ind, "natural_resource_rents_pct_gdp", 3.0) / 100.0
	c.industry_share = _v(ind, "industry_pct_gdp", 25.0) / 100.0
	c.electricity_access = _v(ind, "electricity_access_pct", 90.0) / 100.0
	c.military_strength = gdp * _v(ind, "military_pct_gdp", 1.5) / 100.0

	# Politics (starting popularity and coalition are simulation parameters)
	if c.is_autocratic():
		c.approval = rng.range_f(0.45, 0.6)
		c.legislative_support = 0.9
		c.stability = 0.55
		c.months_to_election = 0
	else:
		c.approval = rng.range_f(0.40, 0.55)
		c.legislative_support = rng.range_f(0.48, 0.62)
		c.stability = 0.65
		c.months_to_election = rng.int_range(6, maxi(c.term_years, 1) * 12)
	c.approval_base = c.approval
	c.base_stability = c.stability
	c.base_legislative_support = c.legislative_support
	c.base_spending = c.spending.duplicate()
	c.hist_fx = []
	for k in 13:
		c.hist_fx.append(1.0)
	return c


func _calibrate_fiscal(c: CountryState, ind: Dictionary, group: String) -> void:
	var gdp := c.real_gdp
	var rev_ratio := clampf(_v(ind, "revenue_pct_gdp", 25.0) / 100.0, 0.03, 0.8)
	var exp_ratio := clampf(_v(ind, "expenditure_pct_gdp", 28.0) / 100.0, 0.04, 0.9)
	var debt_ratio := clampf(_v(ind, "debt_pct_gdp", 50.0) / 100.0, 0.0, 3.0)
	c.debt = debt_ratio * gdp
	c.debt_fx_share = {"HIC": 0.05, "UMC": 0.25, "LMC": 0.45, "LIC": 0.65}[group]
	c.avg_maturity_years = {"HIC": 7.0, "UMC": 5.5, "LMC": 5.0, "LIC": 6.0}[group]
	# Interest bill from data: World Bank reports interest as % of *central
	# government* revenue, so it is scaled by central revenue (not general).
	var central_rev := _v(ind, "central_revenue_pct_gdp", rev_ratio * 100.0 * 0.65) / 100.0
	central_rev = minf(central_rev, rev_ratio)
	var interest_ratio := minf(central_rev * _v(ind, "interest_pct_revenue", 8.0) / 100.0, exp_ratio * 0.5)
	c.avg_debt_rate = clampf(interest_ratio / debt_ratio, 0.002, 0.3) if debt_ratio > 0.01 else 0.03
	interest_ratio = c.avg_debt_rate * debt_ratio
	var primary_exp_ratio := exp_ratio - interest_ratio

	# Revenue: non-tax (royalties, state dividends) + five taxes
	var rents := _v(ind, "natural_resource_rents_pct_gdp", 3.0) / 100.0
	c.nontax_revenue_share = minf(rev_ratio * 0.6, 0.005 + 0.3 * rents)
	var tax_ratio := rev_ratio - c.nontax_revenue_share
	var mix: Dictionary = TAX_MIX[group]
	var rates: Dictionary = TAX_RATES[group]
	c.tax_rates = {}
	c.base_tax_rates = {}
	c.tax_bases = {}
	for k in TAX_KEYS:
		c.tax_rates[k] = rates[k]
		c.base_tax_rates[k] = rates[k]
		c.tax_bases[k] = tax_ratio * float(mix[k]) / float(rates[k])

	# Primary spending by function; defense from observed military spending
	var defense := minf(_v(ind, "military_pct_gdp", 1.5) / 100.0, primary_exp_ratio * 0.5)
	var rest := primary_exp_ratio - defense
	var smix: Dictionary = SPENDING_MIX_ADVANCED if group == "HIC" else SPENDING_MIX_DEVELOPING
	var total_mix := 0.0
	for k in smix:
		total_mix += float(smix[k])
	c.spending = {"defense": defense}
	for k in smix:
		c.spending[k] = rest * float(smix[k]) / total_mix

	c.revenue = rev_ratio * gdp
	c.expenditure = primary_exp_ratio * gdp
	c.interest_paid = interest_ratio * gdp
	c.primary_balance = c.revenue - c.expenditure
	c.nominal_balance = c.primary_balance - c.interest_paid
	c.base_primary_balance_ratio = c.primary_balance / gdp
	c.reference_tax_burden = rev_ratio
	c.compliance = 1.0
	# Markets have already priced current debt and deficits: premia react to changes.
	var threshold := 0.9 if group == "HIC" else 0.55
	c.debt_tolerance = maxf(threshold, debt_ratio + 0.05)
	c.deficit_tolerance = maxf(0.03, -c.nominal_balance / gdp + 0.005)
	# Start at the premium implied by the current situation: no artificial jump.
	c.risk_premium = FiscalEngine.risk_premium_target(c, {})
	c.risk_premium_prev = c.risk_premium
	c.reference_risk_premium = c.risk_premium
