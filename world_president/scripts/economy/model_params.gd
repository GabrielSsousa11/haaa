class_name ModelParams
extends RefCounted
## Tunable coefficients of the simulation, in one place.
## Defaults live here; data/scenarios/model_params.json may override any key
## (used by the balancing tools without touching code).
## These are simplified, game-oriented coefficients inspired by standard
## macroeconomics. They are not a forecasting model.

const OVERRIDE_PATH := "res://data/scenarios/model_params.json"

const DEFAULTS := {
	# Monetary policy (adapted Taylor rule)
	"taylor_inflation": 0.5,        # a: weight on inflation gap
	"taylor_output": 0.5,           # b: weight on output gap
	"rate_smoothing": 0.25,         # share of the gap to target closed per month
	"rate_floor": 0.0,
	"monetary_lag": 0.10,           # monthly adjustment of the monetary stance (~10 months lag)
	"monetary_effect": 0.6,         # output gap response to real-rate gap
	# Demand
	"gap_adjust": 0.20,             # monthly convergence of the output gap to its target
	"capacity_soft_cap": 0.03,      # above this gap, demand pressure meets bottlenecks
	"capacity_pass": 0.35,          # share of excess demand that still becomes output
	"gap_floor": -0.25,
	"fiscal_multiplier": 0.8,
	"fiscal_lag": 0.15,
	"confidence_effect_business": 0.10,
	"confidence_effect_consumer": 0.08,
	"net_export_effect": 0.35,
	# Prices
	"phillips_slope": 0.35,
	"inflation_adjust": 0.15,
	"fx_passthrough": 0.15,
	"expectation_adjust": 0.10,
	"inflation_soft_floor": -0.03,
	"inflation_cap": 50.0,
	"money_financing_inflation": 6.0,
	"money_financing_cap": 0.15,  # max seigniorage, share of GDP (BP3 F10)
	"insolvency_debt_ratio": 2.5,  # debt/GDP that forces default with a captive central bank (BP3 F10)
	# Labour
	"unemployment_adjust": 0.15,
	"hysteresis": 0.02,
	# Potential output
	"investment_to_potential": 0.08,
	"human_capital_to_potential": 0.05,
	"infrastructure_to_potential": 0.05,
	"instability_drag": 0.02,
	# Fiscal and debt
	"term_premium": 0.01,
	"debt_threshold_hic": 0.90,
	"debt_threshold_other": 0.55,
	"debt_premium_slope": 0.05,
	"deficit_premium_slope": 0.4,
	"inflation_premium_slope": 0.15,
	"premium_adjust": 0.08,
	"default_premium": 0.22,
	# External
	"export_world_elasticity": 1.3,
	"export_price_elasticity": 0.6,
	"import_demand_elasticity": 1.6,
	"import_price_elasticity": 0.5,
	"tariff_import_elasticity": 1.5,
	"fx_noise": 0.006,
	# Politics
	"approval_adjust_weekly": 0.04,
	"approval_unemployment": 2.2,
	"approval_inflation": 1.4,
	"approval_growth": 0.8,
	"approval_tax": 0.9,
	"approval_social": 1.5,
	"election_slope": 12.0,
	"election_threshold": 0.42,
}

static var _cache: Dictionary = {}


static func get_p(key: String) -> float:
	if _cache.is_empty():
		_load()
	return float(_cache.get(key, 0.0))


static func _load() -> void:
	_cache = DEFAULTS.duplicate()
	if FileAccess.file_exists(OVERRIDE_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(OVERRIDE_PATH))
		if parsed is Dictionary:
			for k in parsed:
				if _cache.has(k):
					_cache[k] = float(parsed[k])


## For balancing tools and tests.
static func set_override(key: String, value: float) -> void:
	if _cache.is_empty():
		_load()
	_cache[key] = value


static func reset() -> void:
	_cache.clear()
