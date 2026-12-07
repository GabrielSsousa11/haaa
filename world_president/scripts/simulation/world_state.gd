class_name WorldState
extends RefCounted
## Complete dynamic state of a match. Everything needed to save and resume.

const SCHEMA_VERSION := 2

var day_index: int = 0
var player_id: String = ""
var seed_value: int = 1
var rng: SimRng
var countries: Dictionary = {}          # id -> CountryState
var country_order: Array[String] = []   # sorted ids: deterministic iteration
var world: Dictionary = {
	"growth": 0.03,          # world real GDP growth (annual)
	"inflation": 0.03,
	"interest_rate": 0.04,   # reference global rate (anchor currency)
	"oil_price_index": 1.0,
	"risk_aversion": 0.0,    # global financial stress, 0 = calm
	"trade_tension": 0.0,
}
var union_rates: Dictionary = {}        # currency union -> policy rate
var relation_deltas: Dictionary = {}    # "AAA|BBB" -> change from baseline relations
var active_world_events: Array = []     # {id, months_left, effects}
var bills: Array = []                   # pending and resolved bills
var news: Array = []                    # newest last, bounded
var next_bill_id: int = 1
var game_over_reason: String = ""
var stats: Dictionary = {}
## World-level sector state (Marco 2): resource market, diplomacy, organizations,
## conflicts, climate, game mode and challenge. Plain data, saved as is.
var globals: Dictionary = {}

const MAX_NEWS := 1000


func _init(seed_v: int = 1) -> void:
	seed_value = seed_v
	rng = SimRng.new(seed_v)


func add_country(c: CountryState) -> void:
	countries[c.id] = c
	country_order.append(c.id)
	country_order.sort()


func country(id: String) -> CountryState:
	return countries.get(id) as CountryState


func player() -> CountryState:
	return country(player_id)


func add_news(item: Dictionary) -> void:
	item["day"] = day_index
	news.append(item)
	if news.size() > MAX_NEWS:
		news.pop_front()


## Player/AI action log kept in globals (saved with the match), capped.
func add_action_log(item: Dictionary) -> void:
	item["day"] = day_index
	if not globals.has("action_log"):
		globals["action_log"] = []
	globals["action_log"].append(item)
	while globals["action_log"].size() > 300:
		globals["action_log"].pop_front()


## Baseline relation between two countries (-100..100) plus accumulated change.
func relation(a: String, b: String) -> float:
	if a == b:
		return 100.0
	var ca := country(a)
	var cb := country(b)
	if ca == null or cb == null:
		return 0.0
	var base := 10.0
	for org in ca.organizations:
		if org in cb.organizations:
			base += 12.0
	if ca.region == cb.region:
		base += 8.0
	if ca.is_autocratic() != cb.is_autocratic():
		base -= 10.0
	var key := a + "|" + b if a < b else b + "|" + a
	var dyn := 0.0
	if globals.has("diplomacy"):
		dyn = float(globals["diplomacy"]["pair_mods"].get(key, 0.0))
	return clampf(base + float(relation_deltas.get(key, 0.0)) + dyn, -100.0, 100.0)


func change_relation(a: String, b: String, delta: float) -> void:
	var key := a + "|" + b if a < b else b + "|" + a
	relation_deltas[key] = clampf(float(relation_deltas.get(key, 0.0)) + delta, -150.0, 150.0)


func to_dict() -> Dictionary:
	var cs := {}
	for id in country_order:
		cs[id] = countries[id].to_dict()
	return {
		"schema_version": SCHEMA_VERSION,
		"day_index": day_index,
		"player_id": player_id,
		"seed_value": seed_value,
		"rng": rng.get_state(),
		"world": world.duplicate(true),
		"union_rates": union_rates.duplicate(true),
		"relation_deltas": relation_deltas.duplicate(true),
		"active_world_events": active_world_events.duplicate(true),
		"bills": bills.duplicate(true),
		"news": news.duplicate(true),
		"next_bill_id": next_bill_id,
		"game_over_reason": game_over_reason,
		"stats": stats.duplicate(true),
		"globals": globals.duplicate(true),
		"countries": cs,
	}


static func from_dict(d: Dictionary) -> WorldState:
	var w := WorldState.new(int(d.get("seed_value", 1)))
	w.day_index = int(d.get("day_index", 0))
	w.player_id = str(d.get("player_id", ""))
	w.rng.set_state(d.get("rng", {}))
	w.world = d.get("world", w.world).duplicate(true)
	w.union_rates = d.get("union_rates", {}).duplicate(true)
	w.relation_deltas = d.get("relation_deltas", {}).duplicate(true)
	w.active_world_events = d.get("active_world_events", []).duplicate(true)
	w.bills = d.get("bills", []).duplicate(true)
	w.news = d.get("news", []).duplicate(true)
	w.next_bill_id = int(d.get("next_bill_id", 1))
	w.game_over_reason = str(d.get("game_over_reason", ""))
	w.stats = d.get("stats", {}).duplicate(true)
	w.globals = d.get("globals", {}).duplicate(true)
	var cs: Dictionary = d.get("countries", {})
	for id in cs:
		var c := CountryState.new()
		c.from_dict(cs[id])
		w.add_country(c)
	return w
