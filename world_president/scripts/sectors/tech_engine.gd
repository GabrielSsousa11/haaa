class_name TechEngine
extends RefCounted
## Science, technology and research (section 25). Research points come from
## the science budget, human capital, institutions and cooperation. Each
## technology has cost, minimum duration, prerequisites, required scientific
## capacity, benefits, risks (setbacks) and industrial applications.

const POINTS_PER_USD_BN := 10.0
const SETBACK_CHANCE := 0.02


static func capacity(c: CountryState) -> float:
	var t: Dictionary = c.sectors["tech"]
	var inst: Dictionary = t["institutions"]
	var bonus := 0.03 * float(inst["research_centers"]) + 0.05 * float(inst["tech_parks"]) + 0.08 * float(inst["space_agency"])
	return clampf(float(t["level"]) * (0.7 + 0.3 * c.human_capital) + bonus, 0.0, 1.2)


static func research_points(c: CountryState) -> float:
	var t: Dictionary = c.sectors["tech"]
	var science := c.gdp_usd_bn() * (float(c.spending.get("science", 0.0)) + float(t["rnd_share"]) * 0.3)
	var mult := c.human_capital * MinistryEngine.efficiency(c, "science") * (1.0 + float(t["mods"].get("research_speed", 0.0)))
	mult *= 1.0 + 0.15 * float(t.get("cooperation", 0.0))
	return science * POINTS_PER_USD_BN * mult / 12.0


static func can_research(c: CountryState, id: String) -> Dictionary:
	if not SectorCatalog.TECHS.has(id):
		return {"ok": false, "error": "tech.err_unknown"}
	var t: Dictionary = c.sectors["tech"]
	if id in t["done"]:
		return {"ok": false, "error": "tech.err_done"}
	var spec: Dictionary = SectorCatalog.TECHS[id]
	for req in spec["req"]:
		if not req in t["done"]:
			return {"ok": false, "error": "tech.err_prereq", "missing": req}
	if capacity(c) < float(spec["capacity"]):
		return {"ok": false, "error": "tech.err_capacity"}
	return {"ok": true}


static func start(c: CountryState, id: String) -> Dictionary:
	var r := can_research(c, id)
	if not r["ok"]:
		return r
	var t: Dictionary = c.sectors["tech"]
	if t["current"] != "" and t["current"] != id:
		if not id in t["queue"]:
			t["queue"].append(id)
		return {"ok": true, "queued": true}
	t["current"] = id
	t["progress"] = 0.0
	t["months_on"] = 0
	return {"ok": true}


static func step_month(c: CountryState, rng: SimRng) -> Array:
	var t: Dictionary = c.sectors["tech"]
	var done: Array = []
	var pts := research_points(c)
	t["points"] = pts
	if t["current"] == "" and not t["queue"].is_empty():
		var nxt: String = t["queue"].pop_front()
		if can_research(c, nxt)["ok"]:
			t["current"] = nxt
			t["progress"] = 0.0
			t["months_on"] = 0
	var cur: String = t["current"]
	if cur != "":
		var spec: Dictionary = SectorCatalog.TECHS[cur]
		t["progress"] = float(t["progress"]) + pts
		t["months_on"] = int(t["months_on"]) + 1
		var margin := capacity(c) - float(spec["capacity"])
		if rng != null and rng.chance(SETBACK_CHANCE * (1.5 if margin < 0.1 else 0.5)):
			t["progress"] = float(t["progress"]) * 0.9
			t["setback"] = cur
		if float(t["progress"]) >= float(spec["cost"]) and int(t["months_on"]) >= int(spec["months"]):
			_complete(c, cur)
			done.append(cur)
			t["current"] = ""
			t["progress"] = 0.0
	t["cooperation"] = maxf(0.0, float(t.get("cooperation", 0.0)) - 1.0 / 120.0)
	return done


static func _complete(c: CountryState, id: String) -> void:
	var t: Dictionary = c.sectors["tech"]
	t["done"].append(id)
	var mods: Dictionary = t["mods"]
	var eff: Dictionary = SectorCatalog.TECHS[id]["effects"]
	for k in eff:
		mods[k] = float(mods.get(k, 0.0)) + float(eff[k])
	if eff.has("life_expectancy"):
		c.life_expectancy = minf(90.0, c.life_expectancy + float(eff["life_expectancy"]))
	if eff.has("digital"):
		var comp: Dictionary = c.sectors["infra"]["components"]
		comp["digital"] = float(comp["digital"]) + float(eff["digital"])
	t["level"] = clampf(float(t["level"]) + 0.012, 0.0, 1.2)
	c.sectors["meta"]["tech_level"] = t["level"]
	# Each technology adds a little to trend productivity.
	c.base_potential_growth += 0.0004


static func add_institution(c: CountryState, kind: String, units: float) -> void:
	var inst: Dictionary = c.sectors["tech"]["institutions"]
	match kind:
		"research_center":
			inst["research_centers"] = float(inst["research_centers"]) + units
		"tech_park":
			inst["tech_parks"] = float(inst["tech_parks"]) + units
		"space_agency":
			inst["space_agency"] = minf(1.0, float(inst["space_agency"]) + units)


## International scientific cooperation (from diplomacy).
static func add_cooperation(c: CountryState, amount: float) -> void:
	var t: Dictionary = c.sectors["tech"]
	t["cooperation"] = clampf(float(t.get("cooperation", 0.0)) + amount, 0.0, 2.0)
