class_name ForecastResult
extends RefCounted
## Output of a forecast (8.6 / 8.11): impacts by scenario for every metric,
## monthly paths with and without the decision for the charts, percentiles
## when there are enough stochastic samples (otherwise "illustrative"), fiscal
## cost, institutional route, risks and the advisor explanation. Plain data
## (to_dict) so it can be saved as a study or compared with others.

var decision: Dictionary = {}
var horizon := 24
var level := "quick"
var day_index := 0
var impacts: Dictionary = {}        # scenario -> metric -> delta
var paths: Dictionary = {}          # "reference"/"policy" -> metric -> Array (monthly)
var percentiles: Dictionary = {}    # metric -> [p10, p50, p90] (only with enough samples)
var samples := 0
var illustrative := true
var fiscal: Dictionary = {}
var institutional: Dictionary = {}
var risks: Array = []
var advice: Array = []
var cancelled := false


func to_dict() -> Dictionary:
	return {"decision": decision, "horizon": horizon, "level": level, "day_index": day_index, "impacts": impacts, "paths": paths,
		"percentiles": percentiles, "samples": samples, "illustrative": illustrative, "fiscal": fiscal,
		"institutional": institutional, "risks": risks, "advice": advice}


static func from_dict(d: Dictionary) -> ForecastResult:
	var r := ForecastResult.new()
	r.decision = d.get("decision", {})
	r.horizon = int(d.get("horizon", 24))
	r.level = str(d.get("level", "quick"))
	r.day_index = int(d.get("day_index", 0))
	r.impacts = d.get("impacts", {})
	r.paths = d.get("paths", {})
	r.percentiles = d.get("percentiles", {})
	r.samples = int(d.get("samples", 0))
	r.illustrative = bool(d.get("illustrative", true))
	r.fiscal = d.get("fiscal", {})
	r.institutional = d.get("institutional", {})
	r.risks = d.get("risks", [])
	r.advice = d.get("advice", [])
	return r


func central(metric: String) -> float:
	return float(impacts.get("central", {}).get(metric, 0.0))
