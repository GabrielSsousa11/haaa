class_name EventManager
extends RefCounted
## Procedural events defined in data/events/events.json.
## Only whitelisted fields can be touched by data, so a malformed or
## modified data file cannot break invariants of the simulation.

const DATA_PATH := "res://data/events/events.json"
const COUNTRY_FIELDS := {
	"demand_shock": Vector2(-0.1, 0.1), "supply_shock": Vector2(-0.05, 0.1),
	"approval_modifier": Vector2(-0.3, 0.3), "stability": Vector2(0.0, 1.0),
	"legislative_support": Vector2(0.05, 0.98), "confidence_business": Vector2(0.0, 1.0),
	"confidence_consumer": Vector2(0.0, 1.0), "risk_premium": Vector2(0.0, 0.4),
	"infrastructure": Vector2(0.5, 2.0), "base_potential_growth": Vector2(-0.03, 0.08),
	"protest_level": Vector2(0.0, 1.0), "base_investment_rate": Vector2(0.03, 0.5),
}
const WORLD_FIELDS := ["oil_price_index", "risk_aversion", "trade_tension"]
const EXPORTER_RENTS := 0.08

var world_defs: Array = []
var country_defs: Array = []


func load_data(path: String = DATA_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return false
	world_defs = parsed.get("world", [])
	country_defs = parsed.get("country", [])
	return true


static func apply_country_effects(c: CountryState, effects: Dictionary, scale: float = 1.0) -> void:
	for f in effects:
		if not COUNTRY_FIELDS.has(f):
			continue
		var lim: Vector2 = COUNTRY_FIELDS[f]
		c.set(f, clampf(float(c.get(f)) + float(effects[f]) * scale, lim.x, lim.y))


static func conditions_met(c: CountryState, cond: Dictionary) -> bool:
	var mins: Dictionary = cond.get("min", {})
	for f in mins:
		if float(c.get(f)) < float(mins[f]):
			return false
	var maxs: Dictionary = cond.get("max", {})
	for f in maxs:
		if float(c.get(f)) > float(maxs[f]):
			return false
	if cond.has("systems") and not c.gov_system in cond["systems"]:
		return false
	if cond.has("systems_not") and c.gov_system in cond["systems_not"]:
		return false
	return true


## Monthly world events. Returns ids of events that started.
func step_world(w: WorldState) -> Array:
	var started: Array = []
	# Expire running events.
	for e in w.active_world_events:
		e["months_left"] = int(e["months_left"]) - 1
	w.active_world_events = w.active_world_events.filter(func(e: Dictionary) -> bool: return int(e["months_left"]) > 0)
	for d in world_defs:
		var id := str(d.get("id"))
		var running := w.active_world_events.any(func(e: Dictionary) -> bool: return e["id"] == id)
		if running or not w.rng.chance(float(d.get("p", 0.0))):
			continue
		w.active_world_events.append({"id": id, "months_left": int(d.get("months", 6)), "world": d.get("world", {}).duplicate()})
		for cid in w.country_order:
			var c := w.country(cid)
			var openness := clampf((c.base_export_share + c.base_import_share) / 0.6, 0.3, 1.5)
			apply_country_effects(c, d.get("all", {}), openness)
			if c.resource_rents_share > EXPORTER_RENTS:
				apply_country_effects(c, d.get("exporters", {}), 1.0)
		started.append(id)
	return started


## Sum of active world-event deltas for one world variable.
static func world_delta(w: WorldState, field: String) -> float:
	var total := 0.0
	for e in w.active_world_events:
		total += float(e.get("world", {}).get(field, 0.0))
	return total


## Country events. probability_scale lets the runner check the player daily
## (p/30) while AI countries are checked monthly.
func step_country(w: WorldState, c: CountryState, probability_scale: float) -> Array:
	var started: Array = []
	for d in country_defs:
		if not conditions_met(c, d.get("cond", {})):
			continue
		if w.rng.chance(float(d.get("p", 0.0)) * probability_scale):
			apply_country_effects(c, d.get("effects", {}))
			started.append(str(d.get("id")))
	return started
