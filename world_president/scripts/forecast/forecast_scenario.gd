class_name ForecastScenario
extends RefCounted
## One set of external conditions for WORLD FORECAST (8.5). The same scenario,
## and the same random seed, is applied to the run without the decision
## (reference) and to the run with it, so the difference isolates the policy:
##   impact = result_with_policy - result_without_policy
## Shocks are moderate and calibrated on typical yearly swings: world demand
## (output gap), oil prices, country risk and business confidence. The
## unfavourable case is larger than the favourable one (downside skew).

const IDS := ["central", "favorable", "unfavorable"]
## Per-scenario shocks: demand gap (steady, share of GDP), oil price (relative
## change reached after 12 months), risk premium (change after 12 months) and
## business confidence (change after 12 months).
const SHOCKS := {
	"central": {"demand": 0.0, "oil": 0.0, "risk": 0.0, "confidence": 0.0},
	"favorable": {"demand": 0.006, "oil": -0.10, "risk": -0.004, "confidence": 0.04},
	"unfavorable": {"demand": -0.010, "oil": 0.25, "risk": 0.008, "confidence": -0.06},
}

var id := "central"
var shocks: Dictionary = {}
var seed_value := 0          # 0 = deterministic path (no random shocks)
var oil0 := 1.0


static func make(scenario_id: String, seed_v: int = 0) -> ForecastScenario:
	var s := ForecastScenario.new()
	s.id = scenario_id
	s.shocks = SHOCKS.get(scenario_id, SHOCKS["central"])
	s.seed_value = seed_v
	return s


func rng() -> SimRng:
	return SimRng.new(seed_value) if seed_value != 0 else null


## Applied before each simulated month, identically to both runs of a pair.
func apply(c: CountryState, world: Dictionary, month: int) -> void:
	if month == 0:
		oil0 = float(world.get("oil_price_index", 1.0))
	var ramp := minf(float(month + 1) / 12.0, 1.0)
	world["oil_price_index"] = oil0 * (1.0 + float(shocks["oil"]) * ramp)
	if month < 12:
		c.risk_premium = maxf(0.0, c.risk_premium + float(shocks["risk"]) / 12.0)
		c.confidence_business = clampf(c.confidence_business + float(shocks["confidence"]) / 12.0, 0.0, 1.0)
	# The engine fades demand_shock by 0.8 a month: adding 0.2*x keeps it near x.
	c.demand_shock += float(shocks["demand"]) * 0.2
