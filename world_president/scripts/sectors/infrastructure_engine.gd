class_name InfrastructureEngine
extends RefCounted
## Construction projects (section 20 and facilities of sections 16, 18, 19, 25).
## Every project has initial cost, duration, capacity, maintenance, jobs,
## economic, regional and environmental impact. Progress depends on
## administrative efficiency, corruption and the responsible minister: delays,
## bottlenecks and cost overruns happen. Nothing completes instantly in the
## normal modes.

const PRICE_LEVEL := {"HIC": 1.2, "UMC": 0.9, "LMC": 0.75, "LIC": 0.6}
const STOCK_SHARE := {"transport": 0.35, "trade": 0.1, "energy": 0.2, "digital": 0.08, "water": 0.12, "housing": 0.15}
const INFRA_STOCK_GDP := 0.6
const MAX_ACTIVE := 40
const FUNDING := ["public", "ppp", "foreign"]


static func unit_cost(c: CountryState, type: String, params: Dictionary, g: Dictionary) -> float:
	var spec: Dictionary = SectorCatalog.INFRASTRUCTURE[type]
	var base := float(spec["cost"])
	if type == "power_plant":
		var src := str(params.get("source", "solar"))
		var mods: Dictionary = c.sectors["tech"]["mods"]
		base = float(SectorCatalog.ENERGY_SOURCES[src]["capex"]) * (1.0 + float(mods.get(src + "_cost", 0.0)))
	elif type == "factory":
		base = 1.1  # USD bn of investment per USD bn of yearly output capacity
	elif type == "energy_storage":
		base *= 1.0 + float(c.sectors["tech"]["mods"].get("storage_cost", 0.0))
	return base * float(PRICE_LEVEL.get(c.income_group, 1.0))


static func duration(c: CountryState, type: String, params: Dictionary) -> int:
	var spec: Dictionary = SectorCatalog.INFRASTRUCTURE[type]
	var months := int(spec["months"])
	if type == "power_plant":
		var src := str(params.get("source", "solar"))
		months = int(SectorCatalog.ENERGY_SOURCES[src]["months"])
		if src == "nuclear":
			months = int(months * (1.0 + float(c.sectors["tech"]["mods"].get("nuclear_months", 0.0))))
	var units := float(params.get("units", 1.0))
	# Larger projects take longer (sub-linear).
	return maxi(3, int(round(months * pow(maxf(units, 0.2), 0.25))))


## Quote shown to the player before approving (cost, months, jobs, maintenance, impacts).
static func quote(c: CountryState, type: String, params: Dictionary, g: Dictionary) -> Dictionary:
	if not SectorCatalog.INFRASTRUCTURE.has(type):
		return {"ok": false, "error": "infra.err_type"}
	if type == "power_plant" and not SectorCatalog.ENERGY_SOURCES.has(str(params.get("source", "solar"))):
		return {"ok": false, "error": "infra.err_source"}
	if type == "factory" and not SectorCatalog.INDUSTRIES.has(str(params.get("industry", ""))):
		return {"ok": false, "error": "infra.err_industry"}
	var spec: Dictionary = SectorCatalog.INFRASTRUCTURE[type]
	var units := clampf(float(params.get("units", 1.0)), 0.01, 1000.0)
	var cost := unit_cost(c, type, params, g) * units
	var funding := str(params.get("funding", "public"))
	var public_share := 1.0 if funding == "public" else (0.4 if funding == "ppp" else 0.0)
	var admin := float(c.sectors["meta"].get("admin_efficiency", 0.6))
	var corruption := float(c.sectors["security"].get("corruption", 0.4))
	var expected_overrun := 0.25 * (1.0 - admin) + 0.2 * corruption
	var months := duration(c, type, params)
	var expected_months := int(round(months / maxf(admin * MinistryEngine.efficiency(c, "infrastructure"), 0.3)))
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	return {
		"ok": true, "cost": cost, "public_cost": cost * public_share, "months": months,
		"expected_months": expected_months, "expected_overrun": expected_overrun,
		"maintenance": cost * float(spec["maint"]), "jobs": cost * float(spec["jobs"]),
		"impact": cost / (INFRA_STOCK_GDP * gdp), "env": float(spec["env"]) * cost / gdp,
		"annual_cost_ratio": cost * public_share / maxf(months / 12.0, 0.25) / gdp,
	}


static func start_project(c: CountryState, type: String, params: Dictionary, g: Dictionary) -> Dictionary:
	var q := quote(c, type, params, g)
	if not q["ok"]:
		return q
	var st: Dictionary = c.sectors["infra"]
	if st["projects"].size() >= MAX_ACTIVE:
		return {"ok": false, "error": "infra.err_too_many"}
	var funding := str(params.get("funding", "public"))
	if not funding in FUNDING:
		funding = "public"
	if funding == "foreign" and type != "factory" and type != "power_plant":
		return {"ok": false, "error": "infra.err_foreign"}
	var p := {
		"id": "I%d" % int(st["next_id"]), "type": type, "units": clampf(float(params.get("units", 1.0)), 0.01, 1000.0),
		"source": str(params.get("source", "")), "industry": str(params.get("industry", "")),
		"region": str(params.get("region", "national")), "funding": funding,
		"cost": float(q["cost"]), "spent": 0.0, "months_total": int(q["months"]), "progress": 0.0,
		"delays": 0, "overrun": 0.0, "status": "active", "name": str(params.get("name", "")).substr(0, 80),
	}
	if type == "power_plant":
		if not SectorCatalog.ENERGY_SOURCES.has(p["source"]):
			return {"ok": false, "error": "infra.err_source"}
		var e: Dictionary = c.sectors["energy"]["sources"][p["source"]]
		e["building"] = float(e["building"]) + float(p["units"])
	if type == "factory" and not SectorCatalog.INDUSTRIES.has(p["industry"]):
		return {"ok": false, "error": "infra.err_industry"}
	st["next_id"] = int(st["next_id"]) + 1
	st["projects"].append(p)
	return {"ok": true, "id": p["id"], "quote": q}


static func cancel_project(c: CountryState, id: String) -> void:
	var st: Dictionary = c.sectors["infra"]
	for p in st["projects"]:
		if str(p["id"]) == id and p["type"] == "power_plant":
			var e: Dictionary = c.sectors["energy"]["sources"][p["source"]]
			e["building"] = maxf(0.0, float(e["building"]) - float(p["units"]))
	st["projects"] = st["projects"].filter(func(p: Dictionary) -> bool: return str(p["id"]) != id)


## Monthly progress. Returns contributions and the list of completed projects.
static func step_month(c: CountryState, g: Dictionary, rng: SimRng, instant: bool) -> Dictionary:
	var st: Dictionary = c.sectors["infra"]
	var admin := float(c.sectors["meta"].get("admin_efficiency", 0.6)) * (1.0 + float(c.sectors["tech"]["mods"].get("admin_efficiency", 0.0)))
	var corruption := float(c.sectors["security"].get("corruption", 0.4))
	var minister := MinistryEngine.efficiency(c, "infrastructure")
	var spend := 0.0
	var done: Array = []
	var keep: Array = []
	var active_value := 0.0
	for p in st["projects"]:
		var months := float(p["months_total"])
		var speed := clampf(admin * minister * (1.0 - 0.3 * corruption), 0.2, 1.1)
		if instant:
			speed = months
		if rng != null and not instant:
			if rng.chance(0.04 * (1.0 - admin) + 0.02):
				p["delays"] = int(p["delays"]) + 1
				speed *= 0.3
			if rng.chance(0.03 * corruption + 0.005):
				var extra := rng.range_f(0.03, 0.15)
				p["overrun"] = float(p["overrun"]) + extra
		var step := minf(speed / months, 1.0 - float(p["progress"]))
		p["progress"] = float(p["progress"]) + step
		var total_cost := float(p["cost"]) * (1.0 + float(p["overrun"]))
		var public_share := 1.0 if p["funding"] == "public" else (0.4 if p["funding"] == "ppp" else 0.0)
		var monthly := total_cost * step * public_share
		p["spent"] = float(p["spent"]) + monthly
		spend += monthly * 12.0  # annualised
		active_value += float(p["cost"]) / maxf(months / 12.0, 0.25)
		if float(p["progress"]) >= 0.9999:
			p["status"] = "done"
			_complete(c, p)
			done.append(p)
		else:
			keep.append(p)
	st["projects"] = keep
	st["completed"] = int(st["completed"]) + done.size()
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	st["active_value_ratio"] = active_value / gdp
	return {"spending": spend / gdp + float(st["maintenance"]) / gdp, "done": done}


static func _complete(c: CountryState, p: Dictionary) -> void:
	var st: Dictionary = c.sectors["infra"]
	var spec: Dictionary = SectorCatalog.INFRASTRUCTURE[p["type"]]
	var cost := float(p["cost"]) * (1.0 + float(p["overrun"]))
	st["maintenance"] = float(st["maintenance"]) + cost * float(spec["maint"]) * (1.0 if p["funding"] == "public" else 0.4)
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	var comp := str(spec["component"])
	var units := float(p["units"])
	if STOCK_SHARE.has(comp):
		var delta := cost / (INFRA_STOCK_GDP * gdp * float(STOCK_SHARE[comp]))
		st["components"][comp] = float(st["components"][comp]) + delta * 0.5
		c.infrastructure += cost / (INFRA_STOCK_GDP * gdp) * 0.5
	match str(p["type"]):
		"power_plant":
			EnergyEngine.add_capacity(c, str(p["source"]), units)
		"energy_storage":
			c.sectors["energy"]["storage_gwh"] = float(c.sectors["energy"]["storage_gwh"]) + units
		"power_grid", "gas_pipeline", "oil_pipeline":
			c.sectors["energy"]["interconnect"] = float(c.sectors["energy"]["interconnect"]) * (1.0 + 0.05 * units)
		"port", "airport", "logistics_hub":
			c.export_volume *= 1.0 + 0.2 * cost / gdp
			c.exports *= 1.0 + 0.2 * cost / gdp
		"housing":
			var soc: Dictionary = c.sectors["society"]
			soc["housing_quality"] = minf(1.0, float(soc["housing_quality"]) + units * 1000.0 / maxf(c.population / 3.2, 1.0) * 0.5)
		"sanitation":
			var soc2: Dictionary = c.sectors["society"]
			soc2["housing_quality"] = minf(1.0, float(soc2["housing_quality"]) + units * 1e6 / maxf(c.population, 1.0) * 0.2)
			c.sectors["health"]["coverage"] = minf(0.99, float(c.sectors["health"]["coverage"]) + units * 1e6 / maxf(c.population, 1.0) * 0.03)
		"reservoir":
			var env: Dictionary = c.sectors["environment"]
			env["water_stress"] = maxf(0.0, float(env["water_stress"]) - 0.02 * units)
		"hospital", "clinic", "school", "daycare", "university", "technical_institute":
			HealthEducationEngine.add_facility(c, str(p["type"]), units)
		"research_center", "tech_park", "space_agency":
			TechEngine.add_institution(c, str(p["type"]), units)
		"factory":
			IndustryEngine.add_capacity(c, str(p["industry"]), units, p["funding"] == "foreign")
	var env2: Dictionary = c.sectors["environment"]
	env2["quality"] = clampf(float(env2["quality"]) - float(spec["env"]) * cost / gdp * 0.5, 0.0, 1.0)
