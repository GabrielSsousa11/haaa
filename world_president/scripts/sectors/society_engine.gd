class_name SocietyEngine
extends RefCounted
## Aggregated social groups, demographic indicators and fully configurable
## social programs (section 15).
##
## custo_anual = beneficiarios * valor_mensal * meses_de_pagamento + custo_administrativo
## Beneficiaries can never exceed the eligible population.

const AGE_BANDS := [[0, 15], [15, 25], [25, 65], [65, 100]]  # children, youth, adults, elderly
const INCOME_LEVELS := ["poor", "lower", "middle", "all"]


static func update_segments(c: CountryState, st: Dictionary) -> void:
	var seg: Dictionary = st["segments"]
	var pop := c.population
	var children := pop * c.share_young
	var elderly := pop * c.share_old
	var youth := minf(float(st.get("youth", pop * 0.15)), pop - children - elderly)
	var adults := maxf(pop - children - elderly - youth, 0.0)
	var lf := youth * 0.45 + adults * 0.75 + elderly * 0.08
	st["labour_force"] = lf
	var poor := clampf(c.poverty, 0.0, 0.95)
	var rest := 1.0 - poor
	var lower := rest * clampf(0.25 + 0.3 * (c.gini - 0.3), 0.15, 0.45)
	var rich := rest * clampf(0.03 + 0.1 * (c.gini - 0.25), 0.01, 0.08)
	var upper := rest * 0.17
	var middle := maxf(rest - lower - rich - upper, 0.0)
	var sizes := {
		"children": children, "youth": youth, "adults": adults, "elderly": elderly,
		"workers": lf * (1.0 - c.unemployment), "unemployed": lf * c.unemployment,
		"students": children * 0.8 + youth * (0.35 + 0.4 * float(c.sectors.get("education", {}).get("tertiary", 0.3)) if c.sectors.has("education") else 0.45),
		"retirees": elderly * clampf(0.25 + 0.7 * (c.hdi - 0.4) / 0.5, 0.1, 0.95),
		"poor": pop * poor, "lower": pop * lower, "middle": pop * middle, "upper": pop * upper, "rich": pop * rich,
		"urban": pop * c.urbanization, "rural": pop * (1.0 - c.urbanization),
	}
	for k in sizes:
		if seg.has(k):
			seg[k]["size"] = float(sizes[k])
	st["youth"] = youth


## Share of the population between two ages (uniform inside each band).
static func age_share(c: CountryState, st: Dictionary, age_min: int, age_max: int) -> float:
	var seg: Dictionary = st["segments"]
	var sizes := [float(seg["children"]["size"]), float(seg["youth"]["size"]), float(seg["adults"]["size"]), float(seg["elderly"]["size"])]
	var total := 0.0
	for i in AGE_BANDS.size():
		var a: int = AGE_BANDS[i][0]
		var b: int = AGE_BANDS[i][1]
		var lo := maxi(a, age_min)
		var hi := mini(b, age_max + 1)
		if hi > lo:
			total += sizes[i] * float(hi - lo) / float(b - a)
	return total / maxf(c.population, 1.0)


static func income_share(c: CountryState, st: Dictionary, level: String) -> float:
	var seg: Dictionary = st["segments"]
	var pop := maxf(c.population, 1.0)
	match level:
		"poor":
			return float(seg["poor"]["size"]) / pop
		"lower":
			return (float(seg["poor"]["size"]) + float(seg["lower"]["size"])) / pop
		"middle":
			return (float(seg["poor"]["size"]) + float(seg["lower"]["size"]) + float(seg["middle"]["size"])) / pop
	return 1.0


## Eligible population for a program definition (persons, or households for housing).
static func eligible(c: CountryState, p: Dictionary) -> float:
	var st: Dictionary = c.sectors["society"]
	var seg: Dictionary = st["segments"]
	var spec: Dictionary = SectorCatalog.SOCIAL_POLICIES.get(str(p.get("type", "cash_transfer")), SectorCatalog.SOCIAL_POLICIES["cash_transfer"])
	var pop := c.population
	var inc := income_share(c, st, str(p.get("income_max", "all")))
	var base := 0.0
	match str(spec["segment"]):
		"poor":
			base = pop * inc * age_share(c, st, int(p.get("age_min", 0)), int(p.get("age_max", 100)))
		"students":
			base = float(seg["students"]["size"]) * minf(1.0, inc * 1.1)
		"unemployed_formal":
			base = float(seg["unemployed"]["size"]) * (1.0 - c.informality)
		"low_income_households":
			base = pop / 3.2 * minf(1.0, income_share(c, st, "lower") if str(p.get("income_max", "all")) == "all" else inc)
		"school_children":
			base = float(seg["children"]["size"]) * 0.75 * minf(1.0, inc * 1.3)
		"everyone":
			base = pop * inc * age_share(c, st, int(p.get("age_min", 0)), int(p.get("age_max", 100)))
		"children":
			base = float(seg["children"]["size"]) * minf(1.0, inc * 1.3)
		"elderly":
			base = float(seg["elderly"]["size"]) * minf(1.0, inc * 0.9 + 0.1)
		"unemployed":
			base = float(seg["unemployed"]["size"]) * minf(1.0, inc * 1.2)
	match str(p.get("region", "all")):
		"urban":
			base *= c.urbanization
		"rural":
			base *= clampf((1.0 - c.urbanization) * (1.0 + 0.4 * c.poverty), 0.0, 1.0)
	return maxf(base, 0.0)


static func admin_share(c: CountryState, p: Dictionary) -> float:
	var spec: Dictionary = SectorCatalog.SOCIAL_POLICIES.get(str(p.get("type", "cash_transfer")), {"admin": 0.05})
	var eff := float(c.sectors.get("meta", {}).get("admin_efficiency", 0.6))
	var cond := 0.01 if str(p.get("conditionality", "none")) != "none" else 0.0
	return float(spec["admin"]) * (1.3 - 0.6 * eff) + cond


## Annual cost in local currency (nominal), using the program's current value.
static func annual_cost_lcu(c: CountryState, p: Dictionary) -> Dictionary:
	var spec: Dictionary = SectorCatalog.SOCIAL_POLICIES.get(str(p.get("type", "cash_transfer")), SectorCatalog.SOCIAL_POLICIES["cash_transfer"])
	var ben := minf(float(p.get("beneficiaries", 0.0)), eligible(c, p))
	var months := int(p.get("months_per_year", spec["months"]))
	var direct := ben * float(p.get("monthly_value", 0.0)) * float(p.get("value_index", 1.0)) * months
	var admin := direct * admin_share(c, p)
	return {"beneficiaries": ben, "direct": direct, "admin": admin, "total": direct + admin, "months": months}


## Annual cost as a share of nominal GDP (model units).
static func cost_ratio(c: CountryState, p: Dictionary) -> float:
	var lcu := float(annual_cost_lcu(c, p)["total"])
	return lcu / c.lcu_per_usd / 1e9 / maxf(c.nominal_gdp(), 1e-9)


## Validates and normalises a program request. Returns {ok, program | error}.
static func make_program(c: CountryState, params: Dictionary) -> Dictionary:
	var t := str(params.get("type", ""))
	if not SectorCatalog.SOCIAL_POLICIES.has(t):
		return {"ok": false, "error": "social.err_type"}
	var spec: Dictionary = SectorCatalog.SOCIAL_POLICIES[t]
	var p := {
		"type": t,
		"name": str(params.get("name", "")).substr(0, 80),
		"beneficiaries": maxf(0.0, float(params.get("beneficiaries", 0.0))),
		"monthly_value": maxf(0.0, float(params.get("monthly_value", 0.0))),
		"months_per_year": clampi(int(params.get("months_per_year", spec["months"])), 1, 13),
		"income_max": str(params.get("income_max", "poor")) if str(params.get("income_max", "poor")) in INCOME_LEVELS else "poor",
		"age_min": clampi(int(params.get("age_min", 0)), 0, 100),
		"age_max": clampi(int(params.get("age_max", 100)), 0, 100),
		"region": str(params.get("region", "all")) if str(params.get("region", "all")) in SectorCatalog.REGIONS else "all",
		"duration_months": clampi(int(params.get("duration_months", 0)), 0, 600),  # 0 = permanent
		"conditionality": str(params.get("conditionality", "none")) if str(params.get("conditionality", "none")) in SectorCatalog.CONDITIONALITIES else "none",
		"indexation": str(params.get("indexation", "inflation")) if str(params.get("indexation", "inflation")) in SectorCatalog.INDEXATION else "none",
		"funding": str(params.get("funding", "debt")) if str(params.get("funding", "debt")) in ["debt", "taxes", "cuts", "money"] else "debt",
		"value_index": 1.0,
		"months_active": 0,
	}
	if p["age_min"] > p["age_max"]:
		return {"ok": false, "error": "social.err_age"}
	if p["monthly_value"] <= 0.0 or p["beneficiaries"] <= 0.0:
		return {"ok": false, "error": "social.err_empty"}
	var elig := eligible(c, p)
	if p["beneficiaries"] > elig + 0.5:
		return {"ok": false, "error": "social.err_beneficiaries", "eligible": elig}
	p["months_left"] = p["duration_months"] if p["duration_months"] > 0 else -1
	return {"ok": true, "program": p, "eligible": elig, "cost": annual_cost_lcu(c, p), "cost_ratio": cost_ratio(c, p)}


static func add_program(c: CountryState, p: Dictionary) -> String:
	var st: Dictionary = c.sectors["society"]
	var prog := p.duplicate(true)
	prog["id"] = "S%d" % int(st["next_program"])
	st["next_program"] = int(st["next_program"]) + 1
	st["programs"].append(prog)
	_apply_funding(c, prog)
	return str(prog["id"])


static func _apply_funding(c: CountryState, p: Dictionary) -> void:
	var cost := cost_ratio(c, p)
	match str(p["funding"]):
		"taxes":
			var base := maxf(float(c.tax_bases.get("income", 0.0)), 0.01)
			c.tax_rates["income"] = FiscalEngine.clamp_tax("income", float(c.tax_rates.get("income", 0.0)) + cost / base)
		"cuts":
			var avail := float(c.spending.get("administration", 0.0)) + float(c.spending.get("subsidies", 0.0))
			if avail > 0.0:
				var factor := maxf(0.0, 1.0 - cost / avail)
				c.spending["administration"] = float(c.spending["administration"]) * factor
				c.spending["subsidies"] = float(c.spending["subsidies"]) * factor


static func update_program(c: CountryState, id: String, fields: Dictionary) -> Dictionary:
	for p in c.sectors["society"]["programs"]:
		if str(p["id"]) == id:
			var merged: Dictionary = p.duplicate(true)
			for k in fields:
				merged[k] = fields[k]
			var r := make_program(c, merged)
			if not r["ok"]:
				return r
			var np: Dictionary = r["program"]
			for k in ["beneficiaries", "monthly_value", "months_per_year", "income_max", "age_min", "age_max",
					"region", "duration_months", "conditionality", "indexation", "months_left"]:
				p[k] = np[k]
			return {"ok": true}
	return {"ok": false, "error": "social.err_missing"}


static func cancel_program(c: CountryState, id: String) -> void:
	var st: Dictionary = c.sectors["society"]
	st["programs"] = st["programs"].filter(func(p: Dictionary) -> bool: return str(p["id"]) != id)


## Monthly: segment sizes, programs (cost, indexation, effects), satisfaction.
## Returns contributions {spending (share of GDP), approval}.
static func step_month(c: CountryState, prev_price: float) -> Dictionary:
	var st: Dictionary = c.sectors["society"]
	update_segments(c, st)
	var spend := 0.0
	var eff := {"poverty": 0.0, "consumption": 0.0, "education": 0.0, "health": 0.0, "housing": 0.0, "food": 0.0, "employment": 0.0}
	var inflation_m := c.price_level / maxf(prev_price, 1e-9) - 1.0
	var keep: Array = []
	var demand := 0.0
	for p in st["programs"]:
		match str(p["indexation"]):
			"inflation":
				p["value_index"] = float(p["value_index"]) * (1.0 + inflation_m)
			"wages":
				p["value_index"] = float(p["value_index"]) * (1.0 + inflation_m + maxf(0.0, c.growth_yoy - c.pop_growth) / 12.0)
		# Eligible population can shrink (e.g. less poverty): beneficiaries follow.
		p["beneficiaries"] = minf(float(p["beneficiaries"]), eligible(c, p))
		var ratio := cost_ratio(c, p)
		spend += ratio
		var spec: Dictionary = SectorCatalog.SOCIAL_POLICIES[str(p["type"])]
		# Transfers to households with a high propensity to consume add demand
		# beyond the generic fiscal multiplier.
		demand += 0.3 * (float(spec["consumption"]) - 0.5) * ratio
		var elig := maxf(eligible(c, p), 1.0)
		var coverage := clampf(float(p["beneficiaries"]) / elig, 0.0, 1.0)
		var targeting := 1.0 if str(p["income_max"]) == "poor" else (0.8 if str(p["income_max"]) == "lower" else 0.55)
		var k := pow(ratio / 0.01, 0.7) * (0.6 + 0.4 * coverage) * targeting
		var cond := str(p["conditionality"]) != "none"
		for key in eff:
			var coef := float(spec.get(key, 0.0))
			if cond and key in ["education", "health"]:
				coef *= 1.5
			eff[key] += coef * k
		p["months_active"] = int(p["months_active"]) + 1
		if int(p["months_left"]) > 0:
			p["months_left"] = int(p["months_left"]) - 1
			if int(p["months_left"]) == 0:
				continue
		keep.append(p)
	st["programs"] = keep
	st["effects"] = eff
	st["consumption_boost"] = eff["consumption"]
	st["housing_quality"] = clampf(float(st["housing_quality"]) + 0.002 * eff["housing"] + 0.0003 * (c.infrastructure - 1.0), 0.05, 1.0)
	var food_target := clampf(1.0 - 0.6 * c.poverty * (1.0 - eff["food"]) - 0.3 * maxf(0.0, food_price_pressure(c)), 0.3, 1.0)
	st["food_security"] = clampf(float(st["food_security"]) + (food_target - float(st["food_security"])) * 0.05, 0.2, 1.0)
	if eff["employment"] > 0.0:
		c.natural_unemployment = maxf(0.015, c.natural_unemployment - 0.0001 * eff["employment"])
	_update_satisfaction(c, st)
	return {"spending": spend, "demand": demand}


## Domestic food price pressure from the world market (0 = normal).
static func food_price_pressure(c: CountryState) -> float:
	return float(c.sectors.get("meta", {}).get("food_price_pressure", 0.0))


static func _update_satisfaction(c: CountryState, st: Dictionary) -> void:
	var seg: Dictionary = st["segments"]
	var h: Dictionary = c.sectors.get("health", {})
	var sec: Dictionary = c.sectors.get("security", {})
	var d_infl := c.inflation - c.reference_inflation
	var d_unemp := c.unemployment - c.reference_unemployment
	var d_tax := c.tax_burden() - c.reference_tax_burden
	var d_health := float(h.get("coverage", 0.7)) - float(h.get("base_coverage", 0.7))
	var d_crime := float(sec.get("crime", 0.2)) - float(sec.get("base_crime", 0.2))
	var d_corr := float(sec.get("corruption", 0.4)) - 0.4
	var eff: Dictionary = st.get("effects", {})
	var social := float(eff.get("poverty", 0.0))
	var energy := c.energy_shortage
	var growth := c.growth_yoy - c.base_potential_growth
	# Segment sensitivities (weights of each factor) - simple, transparent table.
	var sens := {
		"poor":       {"infl": 2.2, "unemp": 2.5, "tax": 0.3, "health": 1.2, "crime": 0.8, "social": -1.5, "energy": 1.0, "growth": 0.5},
		"lower":      {"infl": 1.8, "unemp": 2.2, "tax": 0.6, "health": 1.0, "crime": 0.8, "social": -0.8, "energy": 1.0, "growth": 0.6},
		"middle":     {"infl": 1.4, "unemp": 1.6, "tax": 1.2, "health": 0.8, "crime": 1.0, "social": -0.2, "energy": 1.0, "growth": 0.8},
		"upper":      {"infl": 1.0, "unemp": 1.0, "tax": 1.6, "health": 0.5, "crime": 1.0, "social": 0.2, "energy": 0.8, "growth": 1.0},
		"rich":       {"infl": 0.8, "unemp": 0.6, "tax": 2.0, "health": 0.3, "crime": 0.8, "social": 0.4, "energy": 0.6, "growth": 1.2},
		"workers":    {"infl": 1.6, "unemp": 2.0, "tax": 1.0, "health": 0.8, "crime": 0.8, "social": -0.3, "energy": 1.0, "growth": 0.8},
		"unemployed": {"infl": 1.5, "unemp": 3.0, "tax": 0.2, "health": 1.0, "crime": 0.6, "social": -1.2, "energy": 0.8, "growth": 0.8},
		"elderly":    {"infl": 2.0, "unemp": 0.5, "tax": 0.6, "health": 2.0, "crime": 1.2, "social": -0.8, "energy": 0.8, "growth": 0.3},
		"retirees":   {"infl": 2.0, "unemp": 0.4, "tax": 0.6, "health": 2.0, "crime": 1.2, "social": -0.8, "energy": 0.8, "growth": 0.3},
		"youth":      {"infl": 1.0, "unemp": 2.5, "tax": 0.6, "health": 0.4, "crime": 0.8, "social": -0.6, "energy": 0.8, "growth": 1.0},
		"students":   {"infl": 1.0, "unemp": 1.8, "tax": 0.4, "health": 0.4, "crime": 0.8, "social": -0.8, "energy": 0.8, "growth": 0.8},
		"adults":     {"infl": 1.5, "unemp": 1.8, "tax": 1.0, "health": 0.8, "crime": 1.0, "social": -0.3, "energy": 1.0, "growth": 0.8},
		"children":   {"infl": 1.2, "unemp": 1.5, "tax": 0.2, "health": 1.5, "crime": 1.0, "social": -1.0, "energy": 0.8, "growth": 0.4},
		"urban":      {"infl": 1.5, "unemp": 1.8, "tax": 1.0, "health": 0.8, "crime": 1.4, "social": -0.4, "energy": 1.2, "growth": 0.8},
		"rural":      {"infl": 1.6, "unemp": 1.4, "tax": 0.6, "health": 1.2, "crime": 0.6, "social": -0.8, "energy": 0.8, "growth": 0.6},
	}
	for k in seg:
		var s: Dictionary = sens.get(k, sens["adults"])
		var target := float(seg[k]["base"])
		target -= float(s["infl"]) * d_infl * 1.5
		target -= float(s["unemp"]) * d_unemp * 2.0
		target -= float(s["tax"]) * d_tax * 1.2
		target += float(s["health"]) * d_health * 0.6
		target -= float(s["crime"]) * d_crime * 0.6
		target -= 0.3 * d_corr
		target -= float(s["social"]) * social * 0.04
		target -= float(s["energy"]) * energy * 0.8
		target += float(s["growth"]) * growth * 0.8
		target += c.approval_modifier
		seg[k]["satisfaction"] = clampf(float(seg[k]["satisfaction"]) + (clampf(target, 0.02, 0.98) - float(seg[k]["satisfaction"])) * 0.15, 0.0, 1.0)


## Population-weighted satisfaction (used by approval, section 32).
static func weighted_satisfaction(c: CountryState) -> float:
	if not c.sectors.has("society"):
		return c.approval
	var seg: Dictionary = c.sectors["society"]["segments"]
	var tot := 0.0
	var acc := 0.0
	for k in ["poor", "lower", "middle", "upper", "rich"]:
		var w := float(seg[k]["size"]) * (1.15 if k in ["middle", "upper"] else 1.0)  # turnout differences
		tot += w
		acc += w * float(seg[k]["satisfaction"])
	var age_acc := 0.0
	var age_tot := 0.0
	for k in ["youth", "adults", "elderly"]:
		var w2 := float(seg[k]["size"]) * (1.2 if k == "elderly" else 1.0)
		age_tot += w2
		age_acc += w2 * float(seg[k]["satisfaction"])
	return 0.6 * acc / maxf(tot, 1.0) + 0.4 * age_acc / maxf(age_tot, 1.0)


## Yearly demography (births, deaths, migration) and program effects on poverty.
static func step_year(c: CountryState) -> void:
	var st: Dictionary = c.sectors["society"]
	var h: Dictionary = c.sectors.get("health", {})
	var e: Dictionary = st.get("effects", {})
	# Birth rate falls with development; death rate follows life expectancy and age structure.
	st["birth_rate"] = clampf(float(st["birth_rate"]) * (1.0 - 0.015 * c.hdi) , 0.005, 0.06)
	var le_gap := clampf((85.0 - c.life_expectancy) / 40.0, 0.0, 1.0)
	st["death_rate"] = clampf(0.004 + 0.06 * c.share_old * 0.5 + 0.01 * le_gap + 0.004 * float(h.get("epidemic", 0.0)), 0.002, 0.03)
	# Net migration responds to relative prosperity and stability.
	var pull := 0.002 * (c.gdp_per_capita_usd() / 15000.0 - 1.0) + 0.003 * (c.stability - 0.6) - 0.002 * maxf(0.0, c.unemployment - 0.1) * 10.0
	st["migration_rate"] = clampf(float(st["migration_rate"]) * 0.8 + 0.2 * clampf(pull, -0.01, 0.01), -0.02, 0.02)
	var social_eff := float(e.get("poverty", 0.0))
	c.poverty = clampf(c.poverty * clampf(1.0 + 0.5 * social_eff, 0.7, 1.0), 0.001, 0.9)
	c.gini = clampf(c.gini + 0.02 * social_eff, 0.2, 0.7)
	st["literacy"] = clampf(float(st["literacy"]) + 0.004 * (1.0 - float(st["literacy"])) * float(c.sectors.get("education", {}).get("quality", 1.0)), 0.1, 1.0)
