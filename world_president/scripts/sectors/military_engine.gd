class_name MilitaryEngine
extends RefCounted
## Abstract, strategic armed forces (section 23). No maps, units or tactics:
## capability comes from budget, people, training, morale, readiness,
## logistics, maintenance, technology and industrial base, not from counting
## equipment alone. Not an operational manual of any kind.

const PAY_PER_PERSON := 0.000012   # USD bn per person-year at HIC prices (scaled by income)
const INCOME_PAY := {"HIC": 1.0, "UMC": 0.35, "LMC": 0.18, "LIC": 0.1}


static func budget(c: CountryState) -> float:
	return c.nominal_gdp() * float(c.spending.get("defense", 0.0)) / maxf(c.fx, 1e-9) / maxf(c.price_level, 1e-9)


static func step_month(c: CountryState, g: Dictionary) -> Dictionary:
	var m: Dictionary = c.sectors["military"]
	var tl := float(c.sectors["meta"].get("tech_level", 0.5))
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var b := budget(c)
	var base_b := maxf(float(c.sectors["meta"].get("base_gdp", 1.0)) * float(c.base_spending.get("defense", 0.01)), 1e-6)
	var rel := clampf(b / base_b, 0.2, 4.0)
	m["budget"] = b
	var conflict := float(m.get("conflict_intensity", 0.0))
	var minister := MinistryEngine.efficiency(c, "defense")
	var defense_industry := IndustryEngine.availability(c, "defense_equipment")
	for br in m["branches"]:
		var s: Dictionary = m["branches"][br]
		s["training"] = clampf(float(s["training"]) + (clampf(0.45 + 0.25 * rel, 0.2, 0.95) - float(s["training"])) * 0.02 * minister + 0.01 * float(m.get("exercise_boost", 0.0)), 0.05, 1.0)
		s["maintenance"] = clampf(float(s["maintenance"]) + (clampf(0.5 + 0.35 * rel, 0.2, 1.0) - float(s["maintenance"])) * 0.05, 0.05, 1.0)
		s["logistics"] = clampf(float(s["logistics"]) + (clampf(0.4 + 0.3 * rel * c.infrastructure, 0.2, 1.0) - float(s["logistics"])) * 0.02 - 0.02 * conflict, 0.05, 1.0)
		var morale_target := clampf(0.35 + 0.3 * c.stability + 0.2 * clampf(rel, 0.5, 1.5) - 0.25 * conflict * (1.0 - c.approval), 0.05, 1.0)
		s["morale"] = float(s["morale"]) + (morale_target - float(s["morale"])) * 0.05
		s["readiness"] = clampf(float(s["training"]) * 0.4 + float(s["maintenance"]) * 0.35 + float(s["logistics"]) * 0.25 + (0.1 if m["mobilized"] else 0.0), 0.05, 1.0)
		var tech_target := clampf(tl + float(mods.get("military_tech", 0.0)) + 0.1 * float(m.get("modernization", 0.0)), 0.05, 1.2)
		s["tech"] = float(s["tech"]) + (tech_target - float(s["tech"])) * 0.01
	if br_has_cyber(m):
		m["branches"]["cyber_defense"]["tech"] = float(m["branches"]["cyber_defense"]["tech"]) + float(mods.get("cyber", 0.0)) * 0.01
	# Equipment wears without maintenance; national production needs the defense industry.
	for k in m["equipment"]:
		var br2: String = SectorCatalog.EQUIPMENT[k]["branch"]
		var maint := float(m["branches"][br2]["maintenance"])
		m["equipment"][k] = maxf(0.0, float(m["equipment"][k]) * (1.0 - 0.004 * (1.0 - maint) - 0.01 * conflict))
	m["exercise_boost"] = float(m.get("exercise_boost", 0.0)) * 0.8
	m["modernization"] = float(m.get("modernization", 0.0)) * 0.995
	m["industrial_base"] = defense_industry * float(c.sectors["industry"]["defense_equipment"]["cap"]) / maxf(b, 1e-6)
	m["power"] = power_index(c)
	var extra := float(m.get("extra_spending", 0.0)) + float(m.get("conflict_cost", 0.0))
	return {"spending": extra / maxf(c.gdp_usd_bn(), 1e-6)}


static func br_has_cyber(m: Dictionary) -> bool:
	return m["branches"].has("cyber_defense")


## Abstract capability index. Quantity matters with diminishing returns;
## quality multiplies it.
static func power_index(c: CountryState) -> float:
	var m: Dictionary = c.sectors["military"]
	var total := 0.0
	for br in m["branches"]:
		var s: Dictionary = m["branches"][br]
		var quality := float(s["training"]) * float(s["morale"]) * float(s["readiness"]) * float(s["logistics"]) * clampf(float(s["tech"]), 0.05, 1.2)
		var equip := 0.0
		for k in m["equipment"]:
			if SectorCatalog.EQUIPMENT[k]["branch"] == br:
				equip += float(m["equipment"][k]) * float(SectorCatalog.EQUIPMENT[k]["cost"])
		var people := float(s["personnel"]) / 1000.0
		total += (pow(maxf(people, 0.0), 0.35) * 2.0 + pow(maxf(equip, 0.0), 0.5) * 3.0) * pow(quality, 0.6)
	var cyber: Dictionary = m["branches"].get("cyber_defense", {})
	total *= 1.0 + 0.2 * float(cyber.get("tech", 0.0)) * float(cyber.get("training", 0.0))
	return total * (1.25 if m["mobilized"] else 1.0)


# --- Actions (costs in USD bn; the caller books them in the budget) -------------------------
static func recruit(c: CountryState, branch: String, persons: float) -> float:
	var m: Dictionary = c.sectors["military"]
	if not m["branches"].has(branch):
		return 0.0
	var s: Dictionary = m["branches"][branch]
	s["personnel"] = maxf(0.0, float(s["personnel"]) + persons)
	s["training"] = float(s["training"]) * float(s["personnel"] - maxf(persons, 0.0)) / maxf(float(s["personnel"]), 1.0) + 0.2 * maxf(persons, 0.0) / maxf(float(s["personnel"]), 1.0)
	var yearly := maxf(persons, 0.0) * PAY_PER_PERSON * float(INCOME_PAY.get(c.income_group, 0.3))
	m["extra_spending"] = float(m.get("extra_spending", 0.0)) + yearly
	return yearly


static func exercise(c: CountryState) -> float:
	var m: Dictionary = c.sectors["military"]
	m["exercise_boost"] = 1.0
	m["exercises"] = int(m["exercises"]) + 1
	return float(m["budget"]) * 0.01


static func modernize(c: CountryState, level: float) -> float:
	var m: Dictionary = c.sectors["military"]
	m["modernization"] = clampf(float(m.get("modernization", 0.0)) + level, 0.0, 1.0)
	return float(m["budget"]) * level * 0.5


## Buys equipment abroad (needs a willing seller with a defense industry) or
## produces it at home (needs national capacity). Returns {ok, cost}.
static func acquire(c: CountryState, category: String, units: float, seller: CountryState, relation: float) -> Dictionary:
	var m: Dictionary = c.sectors["military"]
	if not SectorCatalog.EQUIPMENT.has(category):
		return {"ok": false, "error": "mil.err_category"}
	var unit_cost := float(SectorCatalog.EQUIPMENT[category]["cost"])
	var cost := unit_cost * units
	if seller == null:
		var cap := float(c.sectors["industry"]["defense_equipment"]["cap"])
		if cap * 3.0 < cost:
			return {"ok": false, "error": "mil.err_no_industry"}
		cost *= 0.9
		c.sectors["industry"]["defense_equipment"]["util"] = minf(0.97, float(c.sectors["industry"]["defense_equipment"]["util"]) + 0.05)
	else:
		if relation < 20.0:
			return {"ok": false, "error": "mil.err_relation"}
		if float(seller.sectors["industry"]["defense_equipment"]["cap"]) < cost * 0.2:
			return {"ok": false, "error": "mil.err_seller"}
		cost *= 1.1
	m["equipment"][category] = float(m["equipment"][category]) + units
	return {"ok": true, "cost": cost}


static func set_mobilized(c: CountryState, on: bool) -> void:
	var m: Dictionary = c.sectors["military"]
	m["mobilized"] = on
	# Mobilization takes reservists out of the labour force.
	if on:
		c.natural_unemployment = maxf(0.015, c.natural_unemployment - 0.002)
		m["extra_spending"] = float(m.get("extra_spending", 0.0)) + float(m["reservists"]) * PAY_PER_PERSON * float(INCOME_PAY.get(c.income_group, 0.3))
	else:
		m["extra_spending"] = maxf(0.0, float(m.get("extra_spending", 0.0)) - float(m["reservists"]) * PAY_PER_PERSON * float(INCOME_PAY.get(c.income_group, 0.3)))


static func peace_mission(c: CountryState, months: int) -> float:
	var m: Dictionary = c.sectors["military"]
	m["missions"].append({"type": "peacekeeping", "months_left": months})
	for br in m["branches"]:
		m["branches"][br]["training"] = minf(1.0, float(m["branches"][br]["training"]) + 0.02)
	return float(m["budget"]) * 0.02 * months / 12.0
