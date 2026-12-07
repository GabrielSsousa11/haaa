class_name EnvironmentEngine
extends RefCounted
## Environment (section 26): emissions, air pollution, deforestation, water,
## environmental quality, disasters (through events) and aggregate climate.

const INDUSTRY_INTENSITY := {"heavy": 0.9, "chemical": 0.5, "energy": 0.6, "mechanical": 0.08, "high_tech": 0.05,
	"energy_equipment": 0.1, "agrifood": 0.15, "consumer": 0.1, "services": 0.03, "defense": 0.08}
const TCRE := 0.00045   # degrees C per Gt CO2 (transient climate response to cumulative emissions)


static func _raw_emissions(c: CountryState) -> Dictionary:
	var e: Dictionary = c.sectors["energy"]
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var power := float(e.get("emissions", 0.0))  # Mt from electricity
	var industry := 0.0
	for iid in c.sectors["industry"]:
		var cat: String = SectorCatalog.INDUSTRIES[iid]["cat"]
		industry += float(c.sectors["industry"][iid]["output"]) * float(INDUSTRY_INTENSITY.get(cat, 0.1))
	industry *= 1.0 + float(mods.get("industry_emissions", 0.0))
	var oil: Dictionary = c.sectors["resources"]["oil"]
	var transport := float(oil["demand_final"]) * 0.43
	var env: Dictionary = c.sectors["environment"]
	var land := float(env["deforestation"]) * float(env["forest"]) * 2000.0
	return {"power": power, "industry": industry, "transport": transport, "land": land}


static func calibrate(c: CountryState) -> void:
	var env: Dictionary = c.sectors["environment"]
	var raw := _raw_emissions(c)
	var total := float(raw["power"]) + float(raw["industry"]) + float(raw["transport"]) + float(raw["land"])
	env["scale"] = float(env["emissions_mt"]) / maxf(total, 1e-6)
	env["base_emissions"] = env["emissions_mt"]
	env["base_pm25"] = env["pm25"]
	env["base_coal_oil"] = float(c.sectors["energy"]["sources"]["coal"]["gen"]) + float(c.sectors["energy"]["sources"]["oil"]["gen"])


static func step_month(c: CountryState) -> Dictionary:
	var env: Dictionary = c.sectors["environment"]
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var minister := MinistryEngine.efficiency(c, "environment")
	var raw := _raw_emissions(c)
	var tax := float(env["carbon_tax"])  # USD per t
	var tax_cut := clampf(0.3 * tax / 100.0, 0.0, 0.5)
	var total := (float(raw["power"]) + float(raw["industry"]) + float(raw["transport"]) + float(raw["land"])) * float(env.get("scale", 1.0))
	total *= 1.0 - tax_cut * 0.5
	env["emissions_mt"] = total
	c.co2_per_capita = total * 1e6 / maxf(c.population, 1.0)
	# Air pollution follows coal/oil burning and industry, reduced by protection.
	var coal_oil := float(c.sectors["energy"]["sources"]["coal"]["gen"]) + float(c.sectors["energy"]["sources"]["oil"]["gen"])
	var rel := coal_oil / maxf(float(env.get("base_coal_oil", coal_oil)), 1e-6) if float(env.get("base_coal_oil", 0.0)) > 0.0 else 1.0
	var pm_target := float(env.get("base_pm25", 20.0)) * (0.5 + 0.3 * rel + 0.2 * float(c.sectors["meta"].get("industry_index", 1.0))) \
		* (1.0 - 0.3 * float(env["protection"])) * (1.0 + float(mods.get("pollution", 0.0)))
	env["pm25"] = float(env["pm25"]) + (pm_target - float(env["pm25"])) * 0.05
	# Forests: extraction and farming pressure vs protection and reforestation.
	var timber: Dictionary = c.sectors["resources"]["timber"]
	var pressure := float(env["deforestation"]) * (float(timber["prod"]) / maxf(float(timber["base_prod"]), 1e-6) if float(timber["base_prod"]) > 0.0 else 1.0)
	var refor := float(env["reforestation"]) * 0.001 * (1.0 + float(mods.get("reforestation", 0.0))) * minister
	env["forest"] = clampf(float(env["forest"]) - (pressure * (1.0 - 0.7 * float(env["protection"])) - refor) / 12.0 * float(env["forest"]), 0.0, 0.98)
	# Water stress grows with demand, eased by efficiency and reservoirs.
	var water: Dictionary = c.sectors["resources"]["water"]
	var wd := (float(water["demand_ind"]) + float(water["demand_final"])) / maxf(float(water["base_prod"]), 1e-6) if float(water["base_prod"]) > 0.0 else 1.0
	env["water_stress"] = clampf(float(env["water_stress"]) * (1.0 + (wd - 1.0) * 0.01) * (1.0 - float(mods.get("water_efficiency", 0.0)) * 0.01), 0.0, 3.0)
	var q := 1.0 - 0.012 * float(env["pm25"]) - 0.2 * clampf(float(env["water_stress"]), 0.0, 1.0) + 0.3 * float(env["forest"]) + 0.15 * float(env["protection"])
	env["quality"] = clampf(float(env["quality"]) + (clampf(q, 0.0, 1.0) - float(env["quality"])) * 0.05, 0.0, 1.0)
	env["disaster_damage"] = float(env["disaster_damage"]) * 0.85
	env["drought"] = float(env.get("drought", 0.0)) * 0.9
	# Revenue from the carbon tax; costs of green programmes.
	var revenue := tax * total * 1e6 / 1e9 * (1.0 - tax_cut)  # USD bn / year
	var spend := float(env["green_incentives"]) + float(env["reforestation"]) * 0.0004 * c.gdp_usd_bn() + float(env["prevention"]) * 0.0005 * c.gdp_usd_bn() + float(env["protection"]) * 0.0003 * c.gdp_usd_bn()
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	return {"revenue": revenue / gdp, "spending": spend / gdp, "supply_shock": clampf(tax / 100.0 * 0.002, 0.0, 0.004) / 12.0}


static func step_world(w: WorldState) -> void:
	var cl: Dictionary = w.globals["climate"]
	var total := 0.0
	for cid in w.country_order:
		total += float(w.country(cid).sectors["environment"]["emissions_mt"])
	cl["co2_world_gt"] = total / 1000.0
	cl["cum_emissions_gt"] = float(cl["cum_emissions_gt"]) + total / 1000.0 / 12.0
	cl["temp_anomaly"] = 1.35 + TCRE * float(cl["cum_emissions_gt"])


static func set_policy(c: CountryState, key: String, value: float) -> void:
	var env: Dictionary = c.sectors["environment"]
	match key:
		"carbon_tax":
			env["carbon_tax"] = clampf(value, 0.0, 200.0)
		"protection", "reforestation", "prevention":
			env[key] = clampf(value, 0.0, 1.0)
		"green_incentives":
			env["green_incentives"] = clampf(value, 0.0, c.gdp_usd_bn() * 0.02)
