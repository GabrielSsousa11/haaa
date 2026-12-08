class_name CountryState
extends RefCounted
## Dynamic state of one country during a match. Pure data: no rules here.
## Monetary values are in billions of local currency at the 2026 exchange rate
## ("LCU0 bn"); USD values = LCU0 / fx. Rates are decimals (0.05 = 5%).

# --- Identity / institutions -------------------------------------------------
var id: String = ""
var gov_system: String = "presidential"
var legislature: String = "unicameral"
var term_years: int = 4
var monetary_regime: String = "own_currency"
var currency: String = ""
var income_group: String = "UMC"
var region: String = ""
var cb_independence: float = 0.5
var organizations: Array = []
var ai_controlled: bool = true

# --- Population ----------------------------------------------------------------
var population: float = 1.0e6
var pop_growth: float = 0.01
var share_young: float = 0.25
var share_old: float = 0.10
var urbanization: float = 0.5

# --- Output --------------------------------------------------------------------
var real_gdp: float = 100.0
var potential_gdp: float = 100.0
var potential_growth: float = 0.02
var base_potential_growth: float = 0.02
var output_gap: float = 0.0
var growth_yoy: float = 0.02
var investment_rate: float = 0.22
var base_investment_rate: float = 0.22
var consumption_share: float = 0.6
var confidence_business: float = 0.5
var confidence_consumer: float = 0.5

# --- Prices and money ----------------------------------------------------------------
var price_level: float = 1.0
var inflation: float = 0.03
var inflation_expected: float = 0.03
var inflation_target: float = 0.03
var policy_rate: float = 0.05
var player_rate_request: float = -1.0  # used only when the player controls the rate
var neutral_real_rate: float = 0.015
var monetary_stance: float = 0.0
var credibility: float = 0.5
var reserve_requirement: float = 0.1
var supply_shock: float = 0.0
var demand_shock: float = 0.0
var money_financing: float = 0.0

# --- Labour --------------------------------------------------------------------------
var unemployment: float = 0.06
var natural_unemployment: float = 0.06
var okun: float = 0.4
var informality: float = 0.3

# --- External ------------------------------------------------------------------------
var exports: float = 20.0
var imports: float = 20.0
var base_export_share: float = 0.2
var base_import_share: float = 0.2
var export_volume: float = 1.0
var fx: float = 1.0
var reserves_usd: float = 10.0
var current_account: float = 0.0
var base_current_account_ratio: float = 0.0  # structural CA/GDP financed by capital flows
var risk_premium: float = 0.02
var base_risk_premium: float = 0.02
var risk_premium_prev: float = 0.02
var fx_crisis: bool = false

# --- Fiscal ----------------------------------------------------------------------------
var tax_rates: Dictionary = {}       # income, corporate, consumption, payroll, tariff
var base_tax_rates: Dictionary = {}
var tax_bases: Dictionary = {}       # calibrated effective base (share of nominal GDP)
var nontax_revenue_share: float = 0.02
var spending: Dictionary = {}        # category -> share of trend nominal GDP
var base_spending: Dictionary = {}   # spending at the start (reference for effects)
var programs: Array = []             # active policy programs (Dictionaries)
var debt: float = 50.0
var debt_fx_share: float = 0.2
var avg_debt_rate: float = 0.04
var avg_maturity_years: float = 6.0
var revenue: float = 30.0            # annualized, LCU0 bn
var expenditure: float = 32.0        # primary, annualized
var interest_paid: float = 2.0       # annualized
var primary_balance: float = -2.0
var nominal_balance: float = -4.0
var base_primary_balance_ratio: float = 0.0
var fiscal_stance: float = 0.0
var spending_cap_ratio: float = 0.0  # 0 = no cap; otherwise max primary spending / GDP
var in_default: bool = false
var debt_tolerance: float = 0.9      # debt/GDP level markets already priced in
var deficit_tolerance: float = 0.03  # nominal deficit/GDP markets accept without extra premium
var compliance: float = 1.0

# --- Society ----------------------------------------------------------------------------
var hdi: float = 0.7
var life_expectancy: float = 72.0
var gini: float = 0.38
var poverty: float = 0.1
var schooling_years: float = 8.0
var human_capital: float = 1.0
var infrastructure: float = 1.0
var health_index: float = 1.0
var co2_per_capita: float = 4.0
var resource_rents_share: float = 0.03
var industry_share: float = 0.25
var electricity_access: float = 0.9
var military_strength: float = 1.0

# --- Politics ----------------------------------------------------------------------------
var approval: float = 0.5
var approval_base: float = 0.45
var stability: float = 0.6
var base_stability: float = 0.6
var legislative_support: float = 0.55
var base_legislative_support: float = 0.55
var months_to_election: int = 48
var honeymoon: float = 0.0
var protest_level: float = 0.0
var reference_unemployment: float = 0.06
var reference_tax_burden: float = 0.25
var reference_inflation: float = 0.03       # inflation people are used to (adapts slowly)
var reference_risk_premium: float = 0.02    # premium at the start of the match
var approval_modifier: float = 0.0  # decaying effect of events

# --- Sector systems (Marco 2) --------------------------------------------------------------
# Plain dictionaries per module (society, health, education, resources, industry,
# energy, infra, military, security, tech, environment, ministers, ai, campaign).
var sectors: Dictionary = {}
var lcu_per_usd: float = 1.0           # local currency per USD at the start (display / programs)
var sector_spending_ratio: float = 0.0 # extra primary spending from sector actions (share of GDP)
var sector_revenue_ratio: float = 0.0  # royalties, environmental taxes, SOE dividends (share of GDP)
var business_revenue_ratio: float = 0.0  # BP3: FDI incentives (-), SOE payout policy (share of GDP)
var market_confidence_adj: float = 0.0   # BP3: lagged stock-market effect on confidence (-0.05..0.05)
var sector_potential_adj: float = 0.0  # change of potential growth from sectors (annual)
var energy_shortage: float = 0.0       # unmet electricity demand (share)
var commodity_balance_adj: float = 0.0 # USD bn/yr: change of net resource trade value vs the start
var lat: float = 0.0                   # capital (for distances in trade and diplomacy)
var lon: float = 0.0
var personality: String = "pragmatic"  # WORLD AI profile (also shown for the player's opposition)

# --- History (monthly) ---------------------------------------------------------------------
var hist_real_gdp: Array = []        # last 13 months, used for year-on-year growth
var hist_fx: Array = []              # last 13 months of the exchange rate
var history: Dictionary = {}         # indicator -> Array of monthly values (bounded)

const MAX_HISTORY := 240

const SCALAR_FIELDS: Array[String] = [
	"lcu_per_usd", "sector_spending_ratio", "sector_revenue_ratio", "business_revenue_ratio", "market_confidence_adj", "sector_potential_adj", "energy_shortage", "personality", "commodity_balance_adj", "lat", "lon",
	"id", "gov_system", "legislature", "term_years", "monetary_regime", "currency", "income_group",
	"region", "cb_independence", "ai_controlled", "population", "pop_growth", "share_young",
	"share_old", "urbanization", "real_gdp", "potential_gdp", "potential_growth",
	"base_potential_growth", "output_gap", "growth_yoy", "investment_rate", "base_investment_rate",
	"consumption_share", "confidence_business", "confidence_consumer", "price_level", "inflation",
	"inflation_expected", "inflation_target", "policy_rate", "player_rate_request",
	"neutral_real_rate", "monetary_stance", "credibility", "reserve_requirement", "supply_shock",
	"demand_shock", "money_financing", "unemployment", "natural_unemployment", "okun",
	"informality", "exports", "imports", "base_export_share", "base_import_share", "export_volume",
	"fx", "reserves_usd", "current_account", "risk_premium", "base_risk_premium",
	"risk_premium_prev", "fx_crisis", "base_current_account_ratio",
	"nontax_revenue_share", "debt", "debt_fx_share", "avg_debt_rate", "avg_maturity_years",
	"revenue", "expenditure", "interest_paid", "primary_balance", "nominal_balance",
	"base_primary_balance_ratio", "fiscal_stance", "spending_cap_ratio", "in_default", "compliance",
	"debt_tolerance", "deficit_tolerance", "base_stability", "base_legislative_support",
	"hdi", "life_expectancy", "gini", "poverty", "schooling_years", "human_capital",
	"infrastructure", "health_index", "co2_per_capita", "resource_rents_share", "industry_share",
	"electricity_access", "military_strength", "approval", "approval_base", "stability",
	"legislative_support", "months_to_election", "honeymoon", "protest_level",
	"reference_unemployment", "reference_tax_burden", "approval_modifier",
	"reference_inflation", "reference_risk_premium",
]
const COLLECTION_FIELDS: Array[String] = [
	"organizations", "tax_rates", "base_tax_rates", "tax_bases", "spending", "programs",
	"hist_real_gdp", "hist_fx", "history", "base_spending", "sectors",
]


# --- Derived values (read-only helpers, no side effects) ---------------------------------
func nominal_gdp() -> float:
	return real_gdp * price_level


func trend_nominal_gdp() -> float:
	return potential_gdp * price_level


func gdp_usd_bn() -> float:
	return nominal_gdp() / fx


func gdp_per_capita_usd() -> float:
	return gdp_usd_bn() * 1.0e9 / maxf(population, 1.0)


func debt_ratio() -> float:
	return debt / maxf(nominal_gdp(), 1e-6)


func revenue_ratio() -> float:
	return revenue / maxf(nominal_gdp(), 1e-6)


func expenditure_ratio() -> float:
	return (expenditure + interest_paid) / maxf(nominal_gdp(), 1e-6)


func primary_balance_ratio() -> float:
	return primary_balance / maxf(nominal_gdp(), 1e-6)


func nominal_balance_ratio() -> float:
	return nominal_balance / maxf(nominal_gdp(), 1e-6)


func real_interest_rate() -> float:
	return (1.0 + policy_rate) / (1.0 + inflation_expected) - 1.0


func has_elections() -> bool:
	return gov_system in ["presidential", "parliamentary", "semi_presidential", "constitutional_monarchy"]


func is_autocratic() -> bool:
	return gov_system in ["absolute_monarchy", "one_party", "theocracy", "transitional"]


func controls_own_rate() -> bool:
	return monetary_regime == "own_currency"


func total_spending_share() -> float:
	var total := 0.0
	for k in spending:
		total += float(spending[k])
	return total


func tax_burden() -> float:
	return revenue_ratio()


func push_history(key: String, value: float) -> void:
	if not history.has(key):
		history[key] = []
	var arr: Array = history[key]
	arr.append(value)
	if arr.size() > MAX_HISTORY:
		arr.pop_front()


# --- Serialization -------------------------------------------------------------------------
func to_dict() -> Dictionary:
	var d := {}
	for f in SCALAR_FIELDS:
		d[f] = get(f)
	for f in COLLECTION_FIELDS:
		d[f] = get(f).duplicate(true)
	return d


func from_dict(d: Dictionary) -> void:
	for f in SCALAR_FIELDS:
		if d.has(f):
			var current: Variant = get(f)
			var v: Variant = d[f]
			# JSON stores every number as float: restore the declared type.
			if current is int:
				set(f, int(v))
			elif current is bool:
				set(f, bool(v))
			elif current is String:
				set(f, str(v))
			else:
				set(f, float(v))
	for f in COLLECTION_FIELDS:
		if d.has(f):
			set(f, d[f].duplicate(true))


func clone() -> CountryState:
	var c := CountryState.new()
	c.from_dict(to_dict())
	return c
