class_name SectorSetup
extends RefCounted
## Builds the starting state of every sector module from the country database.
## Everything is calibrated so that the first months reproduce the starting
## data: new systems only move the macro model when something changes
## (prices, shortages, projects, policies).


static func _v(ind: Dictionary, key: String, fallback: float) -> float:
	var r: Variant = ind.get(key)
	if r is Dictionary and (r as Dictionary).has("v"):
		return float(r["v"])
	return fallback


## Technology level 0..1 used for industry structure and research capacity.
static func tech_level(ind: Dictionary) -> float:
	var hdi := _v(ind, "hdi", 0.7)
	var rnd := _v(ind, "rnd_pct_gdp", 0.5)
	return clampf(0.1 + 0.75 * (hdi - 0.4) / 0.55 + 0.04 * rnd, 0.05, 1.0)


static func init_country(c: CountryState, record: Dictionary, rng: SimRng) -> void:
	var ind: Dictionary = record.get("indicators", {})
	c.lcu_per_usd = maxf(_v(ind, "lcu_per_usd", 1.0), 1e-6)
	var gdp := c.nominal_gdp()
	var tl := tech_level(ind)
	var s := {}
	s["meta"] = {"tech_level": tl, "base_gdp": gdp, "admin_efficiency": admin_efficiency_from(ind)}
	s["society"] = _society(c, ind)
	s["health"] = _health(c, ind)
	s["education"] = _education(c, ind)
	s["resources"] = _resources(c, record)
	s["industry"] = _industry(c, ind, s["resources"], tl)
	s["energy"] = _energy(c, record)
	s["infra"] = {"components": {}, "projects": [], "next_id": 1, "maintenance": 0.0, "completed": 0}
	for comp in SectorCatalog.INFRA_COMPONENTS:
		s["infra"]["components"][comp] = 1.0
	s["military"] = _military(c, ind, tl)
	s["security"] = _security(c, ind)
	s["tech"] = {"level": tl, "points": 0.0, "current": "", "progress": 0.0, "months_on": 0, "done": [],
		"queue": [], "mods": {}, "institutions": {"universities": 0, "research_centers": 0, "tech_parks": 0, "space_agency": 0},
		"rnd_share": _v(ind, "rnd_pct_gdp", 0.3) / 100.0}
	s["environment"] = _environment(c, ind)
	s["ministers"] = MinistryEngine.initial_cabinet(c, rng)
	s["ai"] = {"memory": [], "cooldowns": {}, "plan": {}, "last_eval_month": -99, "decisions": 0}
	s["campaign"] = {"promises": [], "spent": 0.0, "debate": 0.0, "coalition": [], "polls": [], "terms_served": 0,
		"term_limit": term_limit_for(c)}
	c.sectors = s
	c.personality = pick_personality(c, rng)


static func admin_efficiency_from(ind: Dictionary) -> float:
	var ge := _v(ind, "government_effectiveness", 0.0)
	var cc := _v(ind, "control_of_corruption", 0.0)
	return clampf(0.55 + 0.12 * ge + 0.06 * cc, 0.2, 0.95)


static func term_limit_for(c: CountryState) -> int:
	if c.is_autocratic() or c.gov_system in ["parliamentary", "constitutional_monarchy"]:
		return 0  # no consecutive limit for heads of government in these systems
	return 2


static func pick_personality(c: CountryState, rng: SimRng) -> String:
	var weights := {}
	for p in SectorCatalog.PERSONALITIES:
		weights[p] = 1.0
	if c.income_group == "HIC":
		weights["liberal"] += 0.8
		weights["social_democrat"] += 0.8
		weights["technocrat"] += 0.5
		weights["environmentalist"] += 0.4
	else:
		weights["developmentalist"] += 1.2
		weights["nationalist"] += 0.5
	if c.is_autocratic():
		weights["nationalist"] += 0.8
		weights["expansionist"] += 0.2
		weights["environmentalist"] = 0.2
	else:
		weights["expansionist"] = 0.15
	weights["isolationist"] *= 0.6
	return str(rng.pick_key(weights))


# --- Society ------------------------------------------------------------------------
static func _society(c: CountryState, ind: Dictionary) -> Dictionary:
	var pop := c.population
	var children := pop * c.share_young
	var elderly := pop * c.share_old
	var youth := pop * clampf(0.17 - 0.08 * c.share_old / 0.2, 0.08, 0.22)
	var adults := maxf(pop - children - elderly - youth, 0.0)
	var labour_force := (youth * 0.45 + adults * 0.75 + elderly * 0.08)
	var students := children * 0.8 + youth * (0.35 + 0.4 * _v(ind, "tertiary_enrollment_pct", 30.0) / 100.0)
	var retirees := elderly * clampf(0.25 + 0.7 * (c.hdi - 0.4) / 0.5, 0.1, 0.95)
	var base_satisfaction := c.approval
	var seg := {}
	for k in ["children", "youth", "adults", "elderly", "workers", "unemployed", "students", "retirees",
			"poor", "lower", "middle", "upper", "rich", "urban", "rural"]:
		seg[k] = {"size": 0.0, "satisfaction": base_satisfaction, "base": base_satisfaction}
	var st := {
		"segments": seg,
		"labour_force": labour_force,
		"birth_rate": _v(ind, "birth_rate", 18.0) / 1000.0,
		"death_rate": _v(ind, "death_rate", 8.0) / 1000.0,
		"migration_rate": _v(ind, "net_migration", 0.0) / maxf(pop, 1.0),
		"food_security": clampf(1.0 - _v(ind, "undernourishment_pct", 5.0) / 100.0, 0.3, 1.0),
		"housing_quality": clampf(0.35 + 0.6 * (_v(ind, "basic_sanitation_pct", 70.0) / 100.0) * (0.5 + 0.5 * c.urbanization), 0.1, 1.0),
		"literacy": _v(ind, "literacy_pct", 85.0) / 100.0,
		"base_poverty": c.poverty,
		"base_gini": c.gini,
		"programs": [],
		"next_program": 1,
		"consumption_boost": 0.0,
		"students": students,
		"retirees": retirees,
		"youth": youth,
		"adults": adults,
	}
	SocietyEngine.update_segments(c, st)
	for k in seg:
		seg[k]["base_size"] = seg[k]["size"]
	return st


# --- Health and education ------------------------------------------------------------
static func _health(c: CountryState, ind: Dictionary) -> Dictionary:
	var pop_k := c.population / 1000.0
	var doctors := _v(ind, "physicians_per_1000", 1.5) * pop_k
	var beds := _v(ind, "hospital_beds_per_1000", 2.5) * pop_k
	var st := {
		"doctors": doctors,
		"nurses": doctors * clampf(1.5 + 1.5 * c.hdi, 1.5, 4.0),
		"beds": beds,
		"hospitals": maxf(1.0, beds / 180.0),
		"clinics": maxf(1.0, c.population / clampf(25000.0 - 15000.0 * c.hdi, 3000.0, 20000.0)),
		"medicines": 1.0,
		"vaccination": _v(ind, "measles_immunization_pct", 85.0) / 100.0,
		"emergency": 1.0,
		"spending_share": _v(ind, "health_exp_pct_gdp", 6.0) / 100.0,
		"epidemic": 0.0,
		"queue": 1.0,
		"coverage": 0.0,
		"quality": 1.0,
	}
	st["coverage"] = HealthEducationEngine.health_coverage(c, st)
	st["base_coverage"] = st["coverage"]
	st["base_capacity"] = HealthEducationEngine.health_capacity(c, st)
	return st


static func _education(c: CountryState, ind: Dictionary) -> Dictionary:
	var children := c.population * c.share_young
	var st := {
		"daycare": children * 0.25 / 80.0 * clampf(c.hdi, 0.2, 1.0),
		"schools": maxf(1.0, children / 450.0),
		"universities": maxf(1.0, c.population * _v(ind, "tertiary_enrollment_pct", 30.0) / 100.0 * 0.08 / 12000.0),
		"technical": maxf(1.0, c.population / 400000.0 * clampf(c.hdi, 0.3, 1.0)),
		"teachers": children / clampf(40.0 - 25.0 * c.hdi, 10.0, 45.0),
		"scholarships": 0.0,
		"research": _v(ind, "rnd_pct_gdp", 0.3) / 100.0,
		"literacy": _v(ind, "literacy_pct", 85.0) / 100.0,
		"dropout": clampf(1.0 - _v(ind, "primary_completion_pct", 90.0) / 100.0 + 0.05, 0.01, 0.6),
		"tertiary": _v(ind, "tertiary_enrollment_pct", 30.0) / 100.0,
		"spending_share": _v(ind, "education_exp_pct_gdp", 4.5) / 100.0,
		"quality": 1.0,
	}
	st["base_capacity"] = HealthEducationEngine.education_capacity(c, st)
	return st


# --- Resources --------------------------------------------------------------------------
static func _resources(c: CountryState, record: Dictionary) -> Dictionary:
	var src: Dictionary = record.get("resources", {})
	var out := {}
	for rid in SectorCatalog.resource_ids():
		var r: Dictionary = src.get(rid, {})
		var prod := float(r.get("prod", 0.0))
		var spec: Dictionary = SectorCatalog.RESOURCES[rid]
		out[rid] = {
			"prod": prod, "base_prod": prod, "cap": prod * 1.08,
			"reserves": float(r.get("reserves", 0.0)) if not spec["renewable"] else 0.0,
			"stock": 0.0, "strategic_days": 0.0,
			"demand_ind": 0.0, "demand_final": 0.0, "base_final": 0.0,
			"cost": float(spec["cost"]), "quota": -1.0, "cls": str(r.get("cls", "estimated")),
			"net_trade": 0.0, "base_net_value": 0.0,
		}
	return out


# --- Industry ------------------------------------------------------------------------------
static func _industry(c: CountryState, ind: Dictionary, res: Dictionary, tl: float) -> Dictionary:
	var gdp := c.nominal_gdp()
	var mfg_go := gdp * _v(ind, "manufacturing_pct_gdp", 12.0) / 100.0 * 2.6
	var services := {"construction": 0.06 * 2.0, "transport_logistics": 0.05 * 1.8, "telecommunications": 0.025 * 1.6,
		"software_services": (0.03 if c.income_group == "HIC" else 0.01) * 1.5, "data_centers": (0.004 if c.income_group == "HIC" else 0.001) * 2.0}
	var suit := {}
	var total := 0.0
	for iid in SectorCatalog.industry_ids():
		if services.has(iid):
			continue
		var spec: Dictionary = SectorCatalog.INDUSTRIES[iid]
		var s := float(spec["weight"]) * clampf(exp(3.5 * (tl - float(spec["tech"]))), 0.03, 3.0)
		# Resource-processing industries locate near their main raw material.
		var bonus := 0.0
		for k in spec["inputs"]:
			if res.has(k):
				var r: Dictionary = res[k]
				bonus = maxf(bonus, clampf(float(r["prod"]) * float(SectorCatalog.RESOURCES[k]["price"]) / 1e9 / maxf(gdp, 1e-6) * 40.0, 0.0, 3.0))
		s *= 1.0 + bonus
		suit[iid] = s
		total += s
	var out := {}
	for iid in SectorCatalog.industry_ids():
		var cap := 0.0
		if services.has(iid):
			cap = gdp * float(services[iid])
		elif total > 0.0:
			cap = mfg_go * float(suit[iid]) / total
		out[iid] = {"cap": cap, "util": 0.8, "eff": 1.0, "output": cap * 0.8, "base_output": cap * 0.8,
			"state_share": 0.15 if c.is_autocratic() else 0.05, "incentive": 0.0, "low_months": 0,
			"input_avail": 1.0, "energy_avail": 1.0, "labour_avail": 1.0}
	return out


# --- Energy -------------------------------------------------------------------------------
static func _energy(c: CountryState, record: Dictionary) -> Dictionary:
	var e: Dictionary = record.get("electricity", {})
	var mix: Dictionary = e.get("mix_twh", {})
	var sources := {}
	var gen_total := 0.0
	for src in SectorCatalog.ENERGY_SOURCES:
		var spec: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
		var gen := float(mix.get(src, 0.0))
		gen_total += gen
		sources[src] = {"gw": gen / (8.76 * float(spec["cf"])) * (1.12 if spec["dispatchable"] else 1.0), "gen": gen, "building": 0.0}
	var demand := maxf(float(e.get("demand_twh", gen_total)), 1e-4)
	var imports := maxf(0.0, demand - gen_total)
	return {
		"sources": sources, "demand": demand, "base_demand": demand, "imports": imports, "exports": maxf(0.0, gen_total - demand),
		"interconnect": maxf(imports * 1.2, demand * 0.05), "storage_gwh": 0.0, "shortage": 0.0, "rationing": 0.0,
		"tariff_index": 1.0, "cost": 0.0, "base_cost": 0.0, "subsidy": 0.0, "emissions": 0.0, "blackout_months": 0,
		"security": 1.0, "renewable_share": 0.0, "cls": str(e.get("cls", "estimated")),
	}


# --- Military, security, environment ------------------------------------------------------------
static func _military(c: CountryState, ind: Dictionary, tl: float) -> Dictionary:
	var personnel := _v(ind, "armed_forces_personnel", c.population * 0.003)
	if personnel <= 0.0:
		personnel = c.population * 0.002
	var budget := c.nominal_gdp() * _v(ind, "military_pct_gdp", 1.5) / 100.0
	var shares := {"army": 0.45, "navy": 0.2, "air_force": 0.25, "territorial_defense": 0.07, "cyber_defense": 0.03}
	var branches := {}
	for b in SectorCatalog.BRANCHES:
		branches[b] = {"share": shares[b], "personnel": personnel * shares[b] * (1.2 if b == "army" else 1.0),
			"training": 0.5 + 0.3 * tl, "morale": 0.6, "readiness": 0.55 + 0.25 * tl, "logistics": 0.5 + 0.3 * tl,
			"tech": tl, "maintenance": 0.8}
	var eq := {}
	for k in SectorCatalog.EQUIPMENT:
		var spec: Dictionary = SectorCatalog.EQUIPMENT[k]
		eq[k] = maxf(0.0, budget * float(shares[spec["branch"]]) * 1.5 / float(spec["cost"]))
	return {"branches": branches, "equipment": eq, "reservists": personnel * 1.2, "budget": budget,
		"stocks": 1.0, "mobilized": false, "exercises": 0, "missions": [], "power": 0.0, "base_power": 0.0}


static func _security(c: CountryState, ind: Dictionary) -> Dictionary:
	var homicides := _v(ind, "homicides_per_100k", 6.0)
	var cc := _v(ind, "control_of_corruption", 0.0)
	var rl := _v(ind, "rule_of_law", 0.0)
	return {
		"crime": clampf(homicides / 40.0, 0.02, 1.0),
		"corruption": clampf(0.5 - 0.2 * cc, 0.02, 1.0),
		"organized_crime": clampf(homicides / 50.0 + 0.1 - 0.05 * rl, 0.02, 1.0),
		"institutional_security": clampf(0.5 + 0.15 * rl, 0.05, 1.0),
		"police": clampf(0.45 + 0.15 * rl, 0.1, 1.0),
		"judicial": clampf(0.5 + 0.18 * rl, 0.1, 1.0),
		"trust": clampf(0.45 + 0.12 * (rl + cc), 0.05, 0.95),
		"intel_capacity": clampf(0.3 + 0.2 * (rl + 1.0) / 2.0 + 0.3 * (c.gdp_usd_bn() / 20000.0), 0.1, 0.95),
		"actions": {}, "base_crime": clampf(homicides / 40.0, 0.02, 1.0),
	}


static func _environment(c: CountryState, ind: Dictionary) -> Dictionary:
	return {
		"emissions_mt": c.co2_per_capita * c.population / 1e6,
		"pm25": _v(ind, "pm25", 20.0),
		"forest": _v(ind, "forest_area_pct", 30.0) / 100.0,
		"deforestation": 0.002 if _v(ind, "forest_rents_pct_gdp", 0.5) > 1.0 else 0.0005,
		"water_stress": clampf(_v(ind, "water_withdrawal_pct", 20.0) / 100.0, 0.0, 3.0),
		"quality": 0.5,
		"carbon_tax": 0.0, "protection": 0.0, "green_incentives": 0.0, "reforestation": 0.0, "prevention": 0.0,
		"disaster_damage": 0.0,
	}


# --- World ---------------------------------------------------------------------------------------
static func init_world(w: WorldState) -> void:
	var market := {}
	for rid in SectorCatalog.resource_ids():
		var spec: Dictionary = SectorCatalog.RESOURCES[rid]
		market[rid] = {"price": float(spec["price"]), "ref": float(spec["price"]), "supply": 0.0, "demand": 0.0,
			"shock": 0.0, "history": []}
	var avail := {}
	for iid in SectorCatalog.industry_ids():
		avail[iid] = 1.0
	w.globals = {
		"market": market,
		"industry_availability": avail,
		"diplomacy": DiplomacyEngine.initial_state(w),
		"conflicts": [],
		"climate": {"temp_anomaly": 1.35, "cum_emissions_gt": 0.0, "co2_world_gt": 0.0},
		"mode": str(w.globals.get("mode", "realistic")),
		"options": w.globals.get("options", {}).duplicate(true),
		"challenge": w.globals.get("challenge", {}).duplicate(true),
		"next_contract": 1,
	}
	ResourceMarket.calibrate(w)
	for cid in w.country_order:
		var c := w.country(cid)
		IndustryEngine.calibrate_base(c)
		EnergyEngine.step_month(c, w.globals, null)
		var e: Dictionary = c.sectors["energy"]
		e["base_cost"] = e["cost"]
		e["shortage"] = 0.0
		c.energy_shortage = 0.0
		EnvironmentEngine.calibrate(c)
		var m: Dictionary = c.sectors["military"]
		m["power"] = MilitaryEngine.power_index(c)
		m["base_power"] = m["power"]
	ResourceMarket.record_base_trade(w)
