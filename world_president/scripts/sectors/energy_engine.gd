class_name EnergyEngine
extends RefCounted
## Electricity matrix per country (section 19): installed capacity, generation,
## demand, reserve margin, imports/exports, average cost, emissions, security.
## Thermal plants burn real fuel from the resource balance; shortages of fuel or
## capacity become rationing or blackouts, which hit industry, prices, growth
## and approval.

const MUST_RUN := ["solar", "wind", "hydro", "nuclear", "geothermal"]
const LOAD_FACTOR := 0.62           # average / peak demand
const CAPITAL_COST := 0.08          # annuity factor for capex


static func base_fuel_need(c: CountryState, rid: String) -> float:
	return fuel_need(c, rid)


static func fuel_need(c: CountryState, rid: String) -> float:
	var e: Dictionary = c.sectors.get("energy", {})
	if e.is_empty():
		return 0.0
	var total := 0.0
	for src in e["sources"]:
		var spec: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
		if str(spec["fuel"]) == rid:
			total += float(e["sources"][src]["gen"]) * float(spec["fuel_per_twh"])
	return total


## Production cost of one source in USD per MWh (opex + fuel + capital).
static func source_cost(src: String, g: Dictionary, mods: Dictionary) -> float:
	var spec: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
	var capex := float(spec["capex"]) * (1.0 + float(mods.get(src + "_cost", 0.0)))
	var cost := float(spec["opex"]) + capex * 1e9 * CAPITAL_COST / (8760.0 * 1000.0 * float(spec["cf"]))
	var fuel := str(spec["fuel"])
	if fuel != "":
		var m: Dictionary = g.get("market", {}).get(fuel, {})
		var price := float(m.get("price", SectorCatalog.RESOURCES[fuel]["price"]))
		cost += float(spec["fuel_per_twh"]) * price / 1e6
	return cost


static func step_month(c: CountryState, g: Dictionary, rng: SimRng) -> Dictionary:
	var e: Dictionary = c.sectors["energy"]
	var meta: Dictionary = c.sectors["meta"]
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var res: Dictionary = c.sectors["resources"]
	var gdp_factor := c.real_gdp / maxf(float(meta.get("base_gdp", c.real_gdp)), 1e-9)
	var ind_factor := float(meta.get("industry_energy", 1.0)) / maxf(float(meta.get("industry_base_energy", 1.0)), 1e-9)
	var electrification := -float(mods.get("oil_demand", 0.0)) * 0.5
	var tariff_eff := pow(maxf(float(e["tariff_index"]), 0.2), -0.15)
	var demand := float(e["base_demand"]) * (0.6 * pow(maxf(gdp_factor, 0.1), 0.7) + 0.4 * ind_factor) * tariff_eff * (1.0 + electrification)
	demand *= 1.0 - float(e["rationing"])
	# Efficiency programmes of WORLD PROJECTS (0 unless one is operating).
	demand *= 1.0 - float(e.get("efficiency_gain", 0.0))
	e["demand"] = demand
	var hydro_factor := clampf(1.0 - 0.5 * float(c.sectors["environment"].get("drought", 0.0)), 0.3, 1.0)
	# Available generation by source.
	var avail := {}
	var must := 0.0
	var thermal := 0.0
	for src in e["sources"]:
		var spec: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
		var a := float(e["sources"][src]["gw"]) * 8.76 * float(spec["cf"])
		var fuel := str(spec["fuel"])
		if fuel != "" and res.has(fuel):
			a *= clampf(float(res[fuel].get("avail", 1.0)), 0.0, 1.0)
		if src == "hydro":
			a *= hydro_factor
		avail[src] = a
		if src in MUST_RUN:
			must += a
		else:
			thermal += a
	var storage_twh := float(e["storage_gwh"]) * 0.3  # daily cycling of storage, TWh/year
	var interconnect := float(e["interconnect"]) * (1.0 + float(c.sectors["infra"]["components"].get("energy", 1.0)) - 1.0)
	# Dispatch: must-run first, then thermal ordered by cost.
	var remaining := demand
	for src in e["sources"]:
		if src in MUST_RUN:
			var gen := minf(float(avail[src]), maxf(remaining, 0.0) + interconnect * 0.5)
			e["sources"][src]["gen"] = gen
			remaining -= gen
	var thermals := []
	for src in e["sources"]:
		if not src in MUST_RUN:
			thermals.append([source_cost(src, g, mods), src])
	thermals.sort()
	for pair in thermals:
		var src: String = pair[1]
		var gen := clampf(remaining, 0.0, float(avail[src]))
		e["sources"][src]["gen"] = gen
		remaining -= gen
	remaining -= minf(maxf(remaining, 0.0), storage_twh * 0.3)
	var imports := clampf(remaining, 0.0, interconnect)
	remaining -= imports
	e["imports"] = imports
	e["exports"] = maxf(0.0, -remaining) if remaining < 0.0 else 0.0
	var shortage := clampf(remaining / maxf(demand, 1e-9), 0.0, 0.6)
	# Reserve margin and blackouts.
	var firm := 0.0
	for src in e["sources"]:
		var spec2: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
		if spec2["dispatchable"]:
			firm += float(e["sources"][src]["gw"])
		else:
			firm += float(e["sources"][src]["gw"]) * 0.15
	firm += float(e["storage_gwh"]) / 4.0
	var peak := demand / 8.76 / LOAD_FACTOR
	var margin := (firm + interconnect / 8.76) / maxf(peak, 1e-9) - 1.0
	e["reserve_margin"] = margin
	if rng != null and margin < 0.05 and rng.chance(clampf(0.08 - margin, 0.02, 0.4)):
		e["blackout_months"] = int(e["blackout_months"]) + 1
		shortage = minf(0.6, shortage + 0.04)
		e["blackout"] = true
	else:
		e["blackout"] = false
	e["shortage"] = shortage
	c.energy_shortage = shortage
	# Costs, subsidies, emissions.
	var gen_total := 0.0
	var cost_acc := 0.0
	var emis := 0.0
	var ren := 0.0
	var building_ren := 0.0
	for src in e["sources"]:
		var gen2 := float(e["sources"][src]["gen"])
		var spec3: Dictionary = SectorCatalog.ENERGY_SOURCES[src]
		gen_total += gen2
		cost_acc += gen2 * source_cost(src, g, mods)
		emis += gen2 * float(spec3["co2"])
		if spec3["renewable"]:
			ren += gen2
			building_ren += float(e["sources"][src]["building"])
	var cost := cost_acc / maxf(gen_total, 1e-9)
	e["cost"] = cost
	e["emissions"] = emis
	e["renewable_share"] = ren / maxf(gen_total, 1e-9)
	e["building_renewables"] = building_ren / maxf(firm, 1e-6)
	var base_cost := float(e.get("base_cost", 0.0))
	var subsidy := 0.0
	var price_change := 0.0
	if base_cost > 0.0:
		var cost_index := cost / base_cost
		var tariff := float(e["tariff_index"])
		subsidy = maxf(0.0, cost_index - tariff) * base_cost * gen_total * 1e6 / 1e9  # USD bn / year
		var effective := maxf(tariff, minf(cost_index, tariff))
		price_change = effective - float(e.get("last_price_index", 1.0))
		e["last_price_index"] = effective
	e["subsidy"] = subsidy
	var dep := imports / maxf(demand, 1e-9)
	e["security"] = clampf(1.0 - 0.5 * dep - 2.0 * shortage + 0.3 * clampf(margin, -0.5, 0.5), 0.0, 1.0)
	var gdp_usd := maxf(c.gdp_usd_bn(), 1e-9)
	return {
		"spending": subsidy / gdp_usd,
		"supply_shock": clampf(0.03 * price_change + 0.04 * shortage / 12.0, -0.01, 0.02),
		"demand": -clampf(shortage * 0.5, 0.0, 0.2),
	}


## A finished power plant adds capacity.
static func add_capacity(c: CountryState, src: String, gw: float) -> void:
	var e: Dictionary = c.sectors["energy"]
	if e["sources"].has(src):
		e["sources"][src]["gw"] = float(e["sources"][src]["gw"]) + gw
		e["sources"][src]["building"] = maxf(0.0, float(e["sources"][src]["building"]) - gw)


static func retire_capacity(c: CountryState, src: String, gw: float) -> void:
	var e: Dictionary = c.sectors["energy"]
	if e["sources"].has(src):
		e["sources"][src]["gw"] = maxf(0.0, float(e["sources"][src]["gw"]) - gw)


static func set_tariff(c: CountryState, index: float) -> void:
	c.sectors["energy"]["tariff_index"] = clampf(index, 0.3, 3.0)


static func set_rationing(c: CountryState, share: float) -> void:
	c.sectors["energy"]["rationing"] = clampf(share, 0.0, 0.3)
