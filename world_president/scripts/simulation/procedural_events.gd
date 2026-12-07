class_name ProceduralEvents
extends RefCounted
## Procedural events v2 (section 30), defined in data/events/events_v2.json.
##
## Every event is tied to the simulation: its monthly probability is a base
## value scaled by the state that makes it plausible (water stress → drought,
## low vaccination → epidemics, thin reserve margin → plant outages, high
## corruption → scandals...). Hard preconditions (cond.min/max) must hold.
## An event has intensity, duration, region (country, regional spillover or
## world), consequences (once / monthly / special), responses with cost and
## mitigation, and an aftermath when it ends.
##
## Data can only touch whitelisted fields, with clamps, so a modified data
## file cannot break simulation invariants.

const DATA_PATH := "res://data/events/events_v2.json"
const CATEGORIES := ["economic", "political", "social", "health", "climate", "energy", "security", "technology", "international"]
## Sector values data may change (path → clamp range).
const SECTOR_FIELDS := {
	"health.epidemic": Vector2(0.0, 1.0), "health.medicines": Vector2(0.2, 1.5), "health.vaccination": Vector2(0.0, 1.0),
	"environment.disaster_damage": Vector2(0.0, 0.6), "environment.drought": Vector2(0.0, 1.0),
	"security.crime": Vector2(0.0, 1.0), "security.corruption": Vector2(0.0, 1.0), "security.organized_crime": Vector2(0.0, 1.0),
	"security.trust": Vector2(0.0, 1.0), "security.institutional_security": Vector2(0.0, 1.0),
	"society.food_security": Vector2(0.2, 1.0), "society.housing_quality": Vector2(0.05, 1.0),
}
const MAX_ACTIVE_PER_COUNTRY := 3
const HISTORY := 300

var defs: Array = []
var by_id: Dictionary = {}


func load_data(path: String = DATA_PATH) -> bool:
	if not FileAccess.file_exists(path):
		return false
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not parsed is Dictionary:
		return false
	defs = []
	for d in parsed.get("events", []):
		if d is Dictionary and str(d.get("category", "")) in CATEGORIES:
			d["_p_max"] = clampf(float(d.get("p", 0.0)) * pow(5.0, d.get("p_scale", []).size()), 0.0, 0.5)
			defs.append(d)
			by_id[str(d["id"])] = d
	return true


static func state(w: WorldState) -> Dictionary:
	if not w.globals.has("events"):
		w.globals["events"] = {"active": [], "cooldowns": {}, "history": [], "next_uid": 1}
	return w.globals["events"]


# --- Reading the simulation ------------------------------------------------------------------
## Resolves a data path to a number: c.<field>, <sector>.<key>..., climate.<key>, ai.threat.
static func value_at(w: WorldState, c: CountryState, path: String) -> float:
	var parts := path.split(".")
	if parts.size() < 2:
		return 0.0
	match parts[0]:
		"c":
			match parts[1]:
				"debt_ratio":
					return c.debt_ratio()
				"reserves_ratio":
					return c.reserves_usd / maxf(c.gdp_usd_bn(), 1e-6)
				"conflict":
					return 1.0 if not ConflictEngine.involved(w, c.id).is_empty() else 0.0
			var v: Variant = c.get(parts[1])
			return float(v) if (v is float or v is int) else 0.0
		"climate":
			return float(w.globals.get("climate", {}).get(parts[1], 0.0))
		"ai":
			return WorldAI.threat_level(w, c) if parts[1] == "threat" else 0.0
	var node: Variant = c.sectors.get(parts[0], null)
	for i in range(1, parts.size()):
		if not node is Dictionary:
			return 0.0
		node = node.get(parts[i], null)
	return float(node) if (node is float or node is int) else 0.0


static func probability(w: WorldState, c: CountryState, d: Dictionary) -> float:
	var p := float(d.get("p", 0.0))
	for t in d.get("p_scale", []):
		var v := value_at(w, c, str(t["path"]))
		p *= clampf(1.0 + float(t["k"]) * (v - float(t.get("ref", 0.0))), 0.0, 5.0)
	return clampf(p, 0.0, 0.5)


static func conditions_met(w: WorldState, c: CountryState, cond: Dictionary) -> bool:
	for path in cond.get("min", {}):
		if value_at(w, c, str(path)) < float(cond["min"][path]):
			return false
	for path in cond.get("max", {}):
		if value_at(w, c, str(path)) > float(cond["max"][path]):
			return false
	if cond.has("systems") and not c.gov_system in cond["systems"]:
		return false
	if cond.has("systems_not") and c.gov_system in cond["systems_not"]:
		return false
	return true


# --- Applying consequences --------------------------------------------------------------------
static func apply_effects(c: CountryState, effects: Dictionary, scale: float) -> void:
	var macro := {}
	for f in effects:
		var key := str(f)
		if SECTOR_FIELDS.has(key):
			var parts := key.split(".")
			var sec: Dictionary = c.sectors.get(parts[0], {})
			if sec.is_empty():
				continue
			var lim: Vector2 = SECTOR_FIELDS[key]
			sec[parts[1]] = clampf(float(sec.get(parts[1], 0.0)) + float(effects[f]) * scale, lim.x, lim.y)
		elif key == "population_share":
			c.population *= 1.0 + clampf(float(effects[f]) * scale, -0.05, 0.05)
		else:
			macro[key] = effects[f]
	EventManager.apply_country_effects(c, macro, scale)


static func apply_special(w: WorldState, c: CountryState, special: Dictionary, scale: float) -> void:
	var g := w.globals
	for k in special:
		var spec: Variant = special[k]
		match str(k):
			"market_shock":
				for rid in spec:
					if g.get("market", {}).has(rid):
						var m: Dictionary = g["market"][rid]
						m["shock"] = clampf(maxf(float(m.get("shock", 0.0)), float(spec[rid]) * scale), 0.0, 0.5)
			"industry_world":
				if not g.has("industry_shocks"):
					g["industry_shocks"] = {}
				for iid in spec:
					g["industry_shocks"][iid] = clampf(maxf(float(g["industry_shocks"].get(iid, 0.0)), float(spec[iid]) * scale), 0.0, 0.6)
			"resource_prod":
				if c == null:
					continue
				for rid in spec:
					var r: Dictionary = c.sectors["resources"].get(rid, {})
					if not r.is_empty():
						r["cap"] = maxf(0.0, float(r["cap"]) * (1.0 + clampf(float(spec[rid]) * scale, -0.5, 0.2)))
			"industry_cap":
				if c == null:
					continue
				for iid in spec:
					var s: Dictionary = c.sectors["industry"].get(iid, {})
					if not s.is_empty():
						s["cap"] = maxf(0.0, float(s["cap"]) * (1.0 + clampf(float(spec[iid]) * scale, -0.5, 0.2)))
			"energy_capacity":
				if c == null:
					continue
				for src in spec:
					var e: Dictionary = c.sectors["energy"]["sources"].get(src, {})
					if not e.is_empty():
						e["gw"] = maxf(0.0, float(e["gw"]) * (1.0 + clampf(float(spec[src]) * scale, -0.5, 0.2)))
			"energy_demand":
				if c != null:
					var en: Dictionary = c.sectors["energy"]
					en["base_demand"] = float(en["base_demand"]) * (1.0 + clampf(float(spec) * scale, -0.1, 0.1) / 12.0)
			"relation_neighbour":
				if c == null:
					continue
				var worst := ""
				var worst_rel := 1000.0
				for nid in WorldAI.neighbours(w, c):
					var rel := w.relation(c.id, str(nid))
					if rel < worst_rel:
						worst_rel = rel
						worst = str(nid)
				if worst != "":
					w.change_relation(c.id, worst, float(spec) * scale)


# --- Monthly step ------------------------------------------------------------------------------
## Returns news notes for events that started or ended.
func step(w: WorldState) -> Array:
	var st := state(w)
	var notes: Array = []
	var month := int(w.day_index / 30)
	# Ongoing events: monthly effects, countdown, aftermath.
	var keep: Array = []
	for a in st["active"]:
		var d: Dictionary = by_id.get(str(a["id"]), {})
		var scale := float(a["intensity"]) * (1.0 - float(a.get("mitigation", 0.0)))
		var cids: Array = w.country_order if str(a["country"]) == "" else [str(a["country"])]
		if not d.get("monthly", {}).is_empty():
			for cid in cids:
				apply_effects(w.country(cid), d["monthly"], scale)
		a["months_left"] = int(a["months_left"]) - 1
		if int(a["months_left"]) > 0:
			keep.append(a)
			continue
		if not d.get("aftermath", {}).is_empty():
			for cid in cids:
				apply_effects(w.country(cid), d["aftermath"], float(a["intensity"]))
		_log(st, a, "ended", month)
		if str(a["country"]) == w.player_id:
			notes.append(SimulationRunner.note("event_end", "event_end." + str(a["id"]), w.player_id, "info"))
	st["active"] = keep
	# New events.
	for d in defs:
		if str(d.get("scope", "country")) == "world":
			var a := _try_world(w, st, d, month)
			if not a.is_empty():
				notes.append(SimulationRunner.note("world_event", "event." + str(d["id"]), "", "warn", {"intensity": a["intensity"], "uid": a["uid"]}))
			continue
		for cid in w.country_order:
			var c := w.country(cid)
			var a := _try_country(w, st, d, c, month)
			if a.is_empty():
				continue
			if cid == w.player_id or c.gdp_usd_bn() > 1000.0:
				notes.append(SimulationRunner.note("event", "event." + str(d["id"]), cid, "warn" if cid == w.player_id else "info",
					{"intensity": a["intensity"], "uid": a["uid"], "months": a["months_left"]}))
			if str(d.get("scope", "")) == "regional":
				for nid in WorldAI.neighbours(w, c):
					if w.rng.chance(0.4):
						_start(w, st, d, w.country(str(nid)), month, float(a["intensity"]) * 0.6)
	return notes


func _try_world(w: WorldState, st: Dictionary, d: Dictionary, month: int) -> Dictionary:
	var id := str(d["id"])
	for a in st["active"]:
		if str(a["id"]) == id:
			return {}
	if int(st["cooldowns"].get(":" + id, -1)) > month or not w.rng.chance(float(d.get("p", 0.0))):
		return {}
	var rng_i: Array = d.get("intensity", [0.5, 1.0])
	var inten := w.rng.range_f(float(rng_i[0]), float(rng_i[1]))
	var a := {"uid": int(st["next_uid"]), "id": id, "country": "", "intensity": inten, "months_left": int(d.get("months", 6)),
		"response": "none", "mitigation": 0.0, "start": month}
	st["next_uid"] = int(st["next_uid"]) + 1
	st["active"].append(a)
	st["cooldowns"][":" + id] = month + int(d.get("cooldown", 24))
	# Legacy world variables (risk aversion, trade tension, oil index) last 'months'.
	if not d.get("world", {}).is_empty():
		w.active_world_events.append({"id": id, "months_left": int(d.get("months", 6)), "world": d["world"].duplicate()})
	apply_special(w, null, d.get("special", {}), inten)
	for cid in w.country_order:
		var c := w.country(cid)
		var openness := clampf((c.base_export_share + c.base_import_share) / 0.6, 0.3, 1.5)
		apply_effects(c, d.get("all", {}), openness * inten)
		if c.resource_rents_share > EventManager.EXPORTER_RENTS:
			apply_effects(c, d.get("exporters", {}), inten)
	_log(st, a, "started", month)
	return a


func _try_country(w: WorldState, st: Dictionary, d: Dictionary, c: CountryState, month: int) -> Dictionary:
	if c.sectors.is_empty():
		return {}
	# One draw per country and event; the bound p_max lets most checks stop
	# before reading the state (same result as testing u < probability).
	var u := w.rng.randf()
	if u >= float(d.get("_p_max", 0.5)):
		return {}
	var key := c.id + ":" + str(d["id"])
	if int(st["cooldowns"].get(key, -1)) > month:
		return {}
	if not conditions_met(w, c, d.get("cond", {})):
		return {}
	if u >= probability(w, c, d):
		return {}
	var rng_i: Array = d.get("intensity", [0.5, 1.0])
	return _start(w, st, d, c, month, w.rng.range_f(float(rng_i[0]), float(rng_i[1])))


func _start(w: WorldState, st: Dictionary, d: Dictionary, c: CountryState, month: int, inten: float) -> Dictionary:
	var n := 0
	for a in st["active"]:
		if str(a["country"]) == c.id:
			n += 1
			if str(a["id"]) == str(d["id"]):
				return {}
	if n >= MAX_ACTIVE_PER_COUNTRY:
		return {}
	var a := {"uid": int(st["next_uid"]), "id": str(d["id"]), "country": c.id, "intensity": inten,
		"months_left": int(d.get("months", 1)), "response": "pending" if c.id == w.player_id and not c.ai_controlled else "none",
		"mitigation": 0.0, "start": month}
	st["next_uid"] = int(st["next_uid"]) + 1
	st["cooldowns"][c.id + ":" + str(d["id"])] = month + int(d.get("cooldown", 24))
	apply_effects(c, d.get("once", {}), inten)
	apply_special(w, c, d.get("special", {}), inten)
	if a["response"] != "pending":
		var choice := ai_response(c, d)
		if choice != "none":
			respond(w, a, d, choice)
	if int(a["months_left"]) > 0 and (not d.get("monthly", {}).is_empty() or not d.get("aftermath", {}).is_empty() or a["response"] == "pending"):
		st["active"].append(a)
	_log(st, a, "started", month)
	return a


## Responses available for an event.
static func responses(d: Dictionary) -> Array:
	return d.get("responses", [{"id": "none", "cost_gdp": 0.0, "mitigation": 0.0, "approval": 0.0}])


## AI choice: the most mitigating response it can afford given fiscal stress.
static func ai_response(c: CountryState, d: Dictionary) -> String:
	var stress := maxf(0.0, c.risk_premium - c.reference_risk_premium) * 20.0 + maxf(0.0, c.debt_ratio() - c.debt_tolerance) * 2.0
	var best := "none"
	var best_v := 0.0
	for r in responses(d):
		var v := float(r.get("mitigation", 0.0)) + float(r.get("approval", 0.0)) * 5.0 - float(r.get("cost_gdp", 0.0)) * (40.0 + 200.0 * stress)
		if v > best_v:
			best_v = v
			best = str(r["id"])
	return best


## Applies a response (player choice or AI): one-off cost, mitigation, approval.
static func respond(w: WorldState, a: Dictionary, d: Dictionary, response_id: String) -> Dictionary:
	var c := w.country(str(a["country"]))
	if c == null:
		return {"ok": false, "error": "event.err_country"}
	for r in responses(d):
		if str(r["id"]) != response_id:
			continue
		var cost := float(r.get("cost_gdp", 0.0)) * c.gdp_usd_bn()
		if cost > 0.0:
			ActionService.charge(c, cost)
		a["response"] = response_id
		a["mitigation"] = clampf(float(r.get("mitigation", 0.0)), 0.0, 0.95)
		c.approval_modifier = clampf(c.approval_modifier + float(r.get("approval", 0.0)), -0.3, 0.3)
		# Part of the initial damage is undone by a quick, effective response.
		var once: Dictionary = d.get("once", {})
		if not once.is_empty():
			apply_effects(c, once, -float(a["intensity"]) * float(a["mitigation"]) * 0.5)
		if r.has("effects"):
			apply_effects(c, r["effects"], 1.0)
		return {"ok": true, "cost": cost}
	return {"ok": false, "error": "event.err_response"}


## Player events still waiting for a decision.
static func pending_for(w: WorldState, cid: String) -> Array:
	var out: Array = []
	for a in state(w)["active"]:
		if str(a["country"]) == cid and str(a["response"]) == "pending":
			out.append(a)
	return out


static func _log(st: Dictionary, a: Dictionary, what: String, month: int) -> void:
	st["history"].append({"id": a["id"], "country": a["country"], "intensity": snappedf(float(a["intensity"]), 0.01),
		"response": a["response"], "what": what, "month": month})
	while st["history"].size() > HISTORY:
		st["history"].pop_front()
