class_name ConflictEngine
extends RefCounted
## Abstract armed conflicts between states (section 23). There are no maps,
## units or tactics: a conflict has an intensity, consumes budget, fuel, steel
## and logistics, harms the economy and population, changes relations and
## politics, and ends by ceasefire (exhaustion, mediation) or capitulation.
## The WORLD AI never starts wars just to raise difficulty: it only escalates
## after long hostility, under strict conditions (see WorldAI).

const MAX_ACTIVE := 6


static func can_start(w: WorldState, a: String, b: String) -> Dictionary:
	var ca := w.country(a)
	var cb := w.country(b)
	if ca == null or cb == null or a == b:
		return {"ok": false, "error": "war.err_target"}
	if w.relation(a, b) > -50.0:
		return {"ok": false, "error": "war.err_relation"}
	if not ca.sectors["military"]["mobilized"]:
		return {"ok": false, "error": "war.err_mobilize"}
	for cf in w.globals["conflicts"]:
		if a in [cf["a"], cf["b"]] and b in [cf["a"], cf["b"]]:
			return {"ok": false, "error": "war.err_exists"}
	if w.globals["conflicts"].size() >= MAX_ACTIVE:
		return {"ok": false, "error": "war.err_too_many"}
	return {"ok": true}


static func start(w: WorldState, a: String, b: String) -> Dictionary:
	var r := can_start(w, a, b)
	if not r["ok"]:
		return r
	var cf := {"a": a, "b": b, "intensity": 0.5, "months": 0, "score": 0.0, "humanitarian": 0.0, "mediation": 0.0,
		"since": int(w.day_index / 30)}
	w.globals["conflicts"].append(cf)
	w.change_relation(a, b, -40.0)
	# Third countries react: allies of the defender cool towards the attacker.
	for cid in w.country_order:
		if cid == a or cid == b:
			continue
		var ally := w.relation(cid, b) > 40.0
		if ally:
			w.change_relation(cid, a, -15.0)
		else:
			w.change_relation(cid, a, -4.0)
	w.world["risk_aversion"] = clampf(float(w.world.get("risk_aversion", 0.0)) + 0.05, 0.0, 1.0)
	return {"ok": true}


## Monthly: costs, damage, war score, exhaustion and ceasefire chances.
## Returns list of ended conflicts.
static func step_world(w: WorldState) -> Array:
	var ended: Array = []
	var keep: Array = []
	for cf in w.globals["conflicts"]:
		var ca := w.country(cf["a"])
		var cb := w.country(cf["b"])
		cf["months"] = int(cf["months"]) + 1
		var pa := maxf(float(ca.sectors["military"]["power"]), 0.01)
		var pb := maxf(float(cb.sectors["military"]["power"]), 0.01) * 1.3  # defender advantage
		var intensity := float(cf["intensity"])
		for pair in [[ca, pa / (pa + pb)], [cb, pb / (pa + pb)]]:
			var c: CountryState = pair[0]
			var m: Dictionary = c.sectors["military"]
			m["conflict_intensity"] = intensity
			# Costs: budget, logistics, materials; economic damage; humanitarian toll.
			var cost := c.gdp_usd_bn() * 0.01 * intensity
			m["conflict_cost"] = cost * 12.0
			c.demand_shock -= 0.004 * intensity
			c.potential_gdp *= 1.0 - 0.001 * intensity * (1.5 - float(pair[1]))
			c.supply_shock += 0.002 * intensity
			c.stability = maxf(0.0, c.stability - 0.004 * intensity)
			var fuel: Dictionary = c.sectors["resources"]["oil"]
			fuel["demand_final"] = float(fuel["demand_final"]) * (1.0 + 0.01 * intensity)
			c.sectors["society"]["migration_rate"] = float(c.sectors["society"]["migration_rate"]) - 0.0005 * intensity
		# Rally-round-the-flag early, war weariness later.
		var months := int(cf["months"])
		for c2 in [ca, cb]:
			c2.approval_modifier += 0.004 if months < 4 else -0.003 * intensity
		cf["score"] = clampf(float(cf["score"]) + (pa / (pa + pb) - 0.5) * 0.1 * intensity, -1.0, 1.0)
		cf["humanitarian"] = float(cf["humanitarian"]) + intensity * 0.05
		# Exhaustion and mediation raise the chance of a ceasefire.
		var exhaustion := months / 24.0 + (1.0 - ca.stability) * 0.5 + (1.0 - cb.stability) * 0.5
		var p_end := clampf(0.01 + 0.03 * exhaustion + 0.1 * float(cf["mediation"]) + 0.2 * maxf(absf(float(cf["score"])) - 0.7, 0.0), 0.0, 0.5)
		cf["mediation"] = float(cf["mediation"]) * 0.9
		cf["intensity"] = clampf(intensity * (0.98 if months > 6 else 1.0), 0.1, 1.0)
		if w.rng.chance(p_end):
			end_conflict(w, cf)
			ended.append(cf)
		else:
			keep.append(cf)
	w.globals["conflicts"] = keep
	return ended


static func end_conflict(w: WorldState, cf: Dictionary) -> void:
	for cid in [cf["a"], cf["b"]]:
		var c := w.country(cid)
		var m: Dictionary = c.sectors["military"]
		m["conflict_intensity"] = 0.0
		m["conflict_cost"] = 0.0
		var won: bool = (float(cf["score"]) > 0.2 and cid == cf["a"]) or (float(cf["score"]) < -0.2 and cid == cf["b"])
		c.approval_modifier += 0.02 if won else -0.01
	w.change_relation(cf["a"], cf["b"], 15.0)
	w.world["risk_aversion"] = maxf(0.0, float(w.world.get("risk_aversion", 0.0)) - 0.05)


static func involved(w: WorldState, cid: String) -> Array:
	var out: Array = []
	for cf in w.globals.get("conflicts", []):
		if cid in [cf["a"], cf["b"]]:
			out.append(cf)
	return out
