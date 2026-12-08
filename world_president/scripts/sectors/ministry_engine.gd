class_name MinistryEngine
extends RefCounted
## Ministries and fictional procedural ministers (section 14). Names are
## generated from syllables: no real people. Competence changes the efficiency
## of the area; low loyalty and scandal risk create ministerial crises.

const MINISTRIES := ["economy", "health", "education", "defense", "foreign", "justice", "infrastructure",
	"energy", "industry", "environment", "social", "science"]
const SYLLABLES := {
	"latin": [["Ma", "Lu", "Ca", "Re", "Te", "Pa", "Ro", "Al", "Fer", "Se"], ["ri", "ce", "na", "lo", "ra", "vi", "tor", "nan", "si", "de"], ["a", "o", "es", "ana", "inho", "ira", "ez", "elo"]],
	"anglo": [["Ha", "Ell", "Mor", "Will", "Ash", "Bren", "Cal", "Dun", "Ever", "Gra"], ["ri", "ton", "ley", "son", "wick", "ford", "man", "ham", "by", "well"], ["", "s", "er", "ton", "ley"]],
	"slavic": [["Vla", "Mi", "Bo", "Ka", "Ze", "Ra", "Lu", "Sta", "Dra", "Ye"], ["di", "ro", "sla", "ze", "go", "lin", "rek", "sko", "vi", "no"], ["v", "ova", "enko", "ski", "ich", "a"]],
	"arabic": [["Ka", "Ha", "Sa", "Fa", "Na", "Ra", "Za", "Ja", "Ma", "Ta"], ["li", "mi", "di", "si", "hi", "ri", "bi", "fi", "ni", "qi"], ["d", "m", "r", "n", "l", "ya", "a"]],
	"east_asian": [["Li", "Wan", "Zhao", "Kim", "Park", "Tan", "Lin", "Sato", "Yu", "Chen"], ["mei", "jun", "hao", "min", "rin", "ken", "yi", "sun", "hua", "ta"], ["", "", "ko", "ro", "ing"]],
	"african": [["Ama", "Ko", "Nia", "Olu", "Ba", "Ze", "Ki", "Tu", "Ade", "Mwa"], ["du", "fi", "la", "mba", "si", "we", "nde", "ko", "bi", "ra"], ["", "a", "o", "e", "mi"]],
	"south_asian": [["Ra", "Pri", "Ar", "Su", "Vi", "An", "De", "Ka", "Ma", "Shi"], ["jan", "ya", "vin", "nil", "kram", "ita", "pak", "ran", "dhu", "va"], ["", "a", "esh", "an", "i"]],
}


static func culture(c: CountryState) -> String:
	var r := c.region
	if "Latin" in r:
		return "latin"
	if "North America" in r:
		return "anglo"
	if "Europe" in r:
		return "slavic" if c.income_group != "HIC" else "anglo"
	if "Middle East" in r:
		return "arabic"
	if "East Asia" in r:
		return "east_asian"
	if "South Asia" in r:
		return "south_asian"
	if "Africa" in r:
		return "african"
	return "latin"


static func _part(rng: SimRng, pool: Array) -> String:
	return str(pool[rng.int_range(0, pool.size() - 1)])


static func generate_name(c: CountryState, rng: SimRng) -> String:
	var s: Array = SYLLABLES[culture(c)]
	var first := _part(rng, s[0]) + _part(rng, s[1]) + _part(rng, s[2])
	var last := _part(rng, s[0]) + _part(rng, s[1]) + _part(rng, s[2])
	return first.capitalize() + " " + last.capitalize()


static func candidate(c: CountryState, rng: SimRng) -> Dictionary:
	return {
		"name": generate_name(c, rng),
		"competence": clampf(rng.range_f(0.3, 0.9), 0.0, 1.0),
		"loyalty": rng.range_f(0.3, 0.95),
		"ideology": str(rng.pick_key(SectorCatalog.PERSONALITIES)),
		"scandal_risk": rng.range_f(0.02, 0.35),
		"popularity": rng.range_f(0.3, 0.7),
		"months": 0,
	}


static func initial_cabinet(c: CountryState, rng: SimRng) -> Dictionary:
	var out := {}
	if rng == null:
		return out
	for m in MINISTRIES:
		out[m] = candidate(c, rng)
	return out


## 0.7 (incompetent) .. 1.3 (excellent); 1.0 when there is no cabinet data.
## BP3 WORLD CABINET (9.8): the multiplier now comes from the normalised
## efficiency competence × experience × resources × stability × coordination
## (CabinetEngine.efficiency_parts). The range is unchanged and the product is
## capped, and with neutral factors it equals the former 0.7 + 0.6 × competence.
static func efficiency(c: CountryState, area: String) -> float:
	var cab: Dictionary = c.sectors.get("ministers", {})
	if not cab.has(area):
		return 1.0
	return CabinetEngine.efficiency_value(c, area)


## The former formula, kept for the regression test and documentation.
static func competence_only(c: CountryState, area: String) -> float:
	var cab: Dictionary = c.sectors.get("ministers", {})
	if not cab.has(area):
		return 1.0
	return 0.7 + 0.6 * float(cab[area]["competence"])


static func candidates(c: CountryState, seed_v: int) -> Array:
	var r := SimRng.new(seed_v)
	var out: Array = []
	for i in 3:
		out.append(candidate(c, r))
	return out


static func appoint(c: CountryState, area: String, person: Dictionary) -> void:
	var cab: Dictionary = c.sectors["ministers"]
	var old: Dictionary = cab.get(area, {})
	if not old.is_empty() and float(old.get("popularity", 0.5)) > 0.6:
		c.approval_modifier -= 0.005
		c.stability = maxf(0.0, c.stability - 0.01)
	var p := person.duplicate(true)
	p["months"] = 0
	cab[area] = p


## Monthly: scandals and crises. Returns list of {area, kind}.
static func step_month(c: CountryState, rng: SimRng) -> Array:
	var out: Array = []
	var cab: Dictionary = c.sectors.get("ministers", {})
	if cab.is_empty() or rng == null:
		return out
	var corruption := float(c.sectors["security"].get("corruption", 0.4))
	for area in MINISTRIES:
		if not cab.has(area):
			continue
		var m: Dictionary = cab[area]
		m["months"] = int(m["months"]) + 1
		if rng.chance(float(m["scandal_risk"]) * corruption * 0.02):
			m["popularity"] = maxf(0.0, float(m["popularity"]) - 0.3)
			c.approval_modifier -= 0.02
			c.stability = maxf(0.0, c.stability - 0.02)
			out.append({"area": area, "kind": "scandal", "name": m["name"]})
		elif float(m["loyalty"]) < 0.4 and c.approval < 0.35 and rng.chance(0.03):
			c.stability = maxf(0.0, c.stability - 0.015)
			out.append({"area": area, "kind": "crisis", "name": m["name"]})
	return out
