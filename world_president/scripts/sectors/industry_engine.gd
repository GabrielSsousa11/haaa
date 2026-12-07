class_name IndustryEngine
extends RefCounted
## Interdependent production chains (section 18).
##
## producao_efetiva = capacidade_instalada * utilizacao * eficiencia
##                    * disponibilidade_de_insumos * disponibilidade_energetica
##                    * disponibilidade_de_mao_de_obra
##
## Industries consume real inputs from the simulation: natural resources from
## the country's balance (domestic production + imports from the world market)
## and the output of other industries (domestic first, imports limited by world
## availability). Nothing is produced without its inputs.

static var _order: Array = []
const VALUE_ADDED_SHARE := 0.35   # value added per unit of gross output (for macro effects)
const STATE_DIVIDEND := 0.04      # dividends of state-owned capacity, share of output


static var _specs: Array = []   # cached, flattened catalogue in dependency order


static func order() -> Array:
	if _order.is_empty():
		_order = SectorCatalog.industry_order()
	return _order


## Flattened specs: [id, input_keys, input_coefs, input_is_resource, energy, tech, cat, energy_factor]
static func specs() -> Array:
	if _specs.is_empty():
		for iid in order():
			var spec: Dictionary = SectorCatalog.INDUSTRIES[iid]
			var keys: Array = spec["inputs"].keys()
			keys.sort()
			var coefs: Array = []
			var is_res: Array = []
			for k in keys:
				coefs.append(float(spec["inputs"][k]))
				is_res.append(SectorCatalog.RESOURCES.has(k))
			_specs.append([iid, keys, coefs, is_res, float(spec["energy"]), float(spec["tech"]), str(spec["cat"]),
				clampf(0.5 + float(spec["energy"]), 0.5, 1.5)])
	return _specs


static func base_input_need(c: CountryState, rid: String) -> float:
	var total := 0.0
	for iid in c.sectors["industry"]:
		var coef := float(SectorCatalog.INDUSTRIES[iid]["inputs"].get(rid, 0.0))
		if coef > 0.0:
			total += float(c.sectors["industry"][iid]["cap"]) * 0.8 * coef
	return total


## Availability (0..1) of an industry's output for domestic users this month.
static func availability(c: CountryState, iid: String) -> float:
	var s: Dictionary = c.sectors.get("industry", {}).get(iid, {})
	return float(s.get("supply_avail", 1.0))


static func calibrate_base(c: CountryState) -> void:
	var total := 0.0
	var energy := 0.0
	for iid in c.sectors["industry"]:
		var s: Dictionary = c.sectors["industry"][iid]
		s["output"] = float(s["cap"]) * float(s["util"])
		s["base_output"] = s["output"]
		s["base_cap"] = s["cap"]
		total += float(s["output"])
		energy += float(s["output"]) * float(SectorCatalog.INDUSTRIES[iid]["energy"])
	var meta: Dictionary = c.sectors["meta"]
	meta["industry_base_total"] = total
	meta["industry_base_energy"] = energy
	meta["industry_energy"] = energy
	meta["industry_index"] = 1.0


static func _demand_multiplier(c: CountryState, iid: String) -> float:
	match iid:
		"construction", "cement", "steel", "glass_ceramics":
			var proj := float(c.sectors["infra"].get("active_value_ratio", 0.0))
			return clampf(c.investment_rate / maxf(c.base_investment_rate, 0.01) + proj * 3.0, 0.5, 1.6)
		"defense_equipment":
			return clampf(float(c.spending.get("defense", 0.01)) / maxf(float(c.base_spending.get("defense", 0.01)), 1e-4), 0.4, 2.0)
		"medical_equipment", "pharmaceuticals":
			return clampf(0.7 + 0.3 * PopulationEngine._ratio(c, "health"), 0.5, 1.5)
		"solar_panels", "wind_turbines", "batteries":
			return clampf(1.0 + float(c.sectors["energy"].get("building_renewables", 0.0)) * 2.0, 0.6, 2.0)
	return 1.0


## Monthly production. Returns contributions to the macro model.
## producao_efetiva = capacidade * utilizacao * eficiencia * insumos * energia * mao_de_obra
## (availability factors are 0..1, so output never exceeds what the inputs allow).
static func effective_output(capacity: float, utilization: float, efficiency: float,
		inputs: float, energy: float, labour: float) -> float:
	return maxf(0.0, capacity) * clampf(utilization, 0.0, 1.0) * maxf(0.0, efficiency) \
		* clampf(inputs, 0.0, 1.0) * clampf(energy, 0.0, 1.0) * clampf(labour, 0.0, 1.0)


static func step_month(c: CountryState, g: Dictionary) -> Dictionary:
	var st: Dictionary = c.sectors["industry"]
	var meta: Dictionary = c.sectors["meta"]
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var res: Dictionary = c.sectors["resources"]
	var scale: Dictionary = g.get("coef_scale", {})
	var world_avail: Dictionary = g.get("industry_availability", {})
	var access := DiplomacyEngine.market_access(c, g)
	var tl := float(meta.get("tech_level", 0.5))
	var minister := MinistryEngine.efficiency(c, "industry")
	var shortage := c.energy_shortage
	var u_tight := maxf(0.0, c.natural_unemployment * 0.6 - c.unemployment)
	var labour := clampf(1.0 - u_tight * 6.0, 0.7, 1.0)
	# Reset resource industrial demand: rebuilt from this month's production.
	var res_need := {}
	for rid in res:
		res_need[rid] = 0.0
	var total := 0.0
	var energy := 0.0
	var lost := 0.0
	var spending := 0.0
	var revenue := 0.0
	var cap_total := 0.0
	var cap_base := 0.0
	var gap_term := 0.8 * (1.0 + 1.5 * c.output_gap)
	var base_mod := float(mods.get("industry_efficiency", 0.0))
	var serv_mod := float(mods.get("services_efficiency", 0.0))
	var in_eff := 1.0 - float(mods.get("input_efficiency", 0.0))
	var labour_avail := clampf(labour * (1.0 - 0.5 * float(mods.get("labour_need", 0.0))), 0.5, 1.0)
	var minister_f := 0.9 + 0.1 * minister
	var g_base := c.potential_growth / 12.0 + (c.investment_rate - c.base_investment_rate) * 0.02
	for sp in specs():
		var iid: String = sp[0]
		var s: Dictionary = st[iid]
		var keys: Array = sp[1]
		var coefs: Array = sp[2]
		var is_res: Array = sp[3]
		var util_target := clampf(gap_term * _demand_multiplier(c, iid), 0.3, 0.97)
		var util: float = s["util"]
		util += (util_target - util) * 0.2
		s["util"] = util
		var cap: float = s["cap"]
		var cat_mod := base_mod + float(mods.get(iid + "_efficiency", 0.0))
		if sp[6] == "services":
			cat_mod += serv_mod
		var tech_fit := pow(clampf(tl / maxf(sp[5], 0.05), 0.2, 1.0), 0.3)
		var eff: float = float(s["eff"]) * (1.0 + cat_mod) * tech_fit * minister_f
		# Inputs: the scarcest one limits production.
		var input_avail := 1.0
		for i in keys.size():
			var k: String = keys[i]
			var a := 1.0
			if is_res[i]:
				a = float(res[k].get("avail", 1.0))
			else:
				var need := cap * util * float(coefs[i])
				var dom_share := clampf(float(st[k]["output"]) / maxf(need, 1e-9), 0.0, 1.0)
				a = dom_share + (1.0 - dom_share) * float(world_avail.get(k, 1.0)) * access
			if a < input_avail:
				input_avail = a
		var energy_avail := clampf(1.0 - shortage * float(sp[7]), 0.0, 1.0)
		var potential := cap * util * eff
		var out := effective_output(cap, util, eff, input_avail, energy_avail, labour_avail)
		lost += maxf(0.0, potential - out)
		s["output"] = out
		s["input_avail"] = input_avail
		s["energy_avail"] = energy_avail
		s["supply_avail"] = clampf(input_avail * energy_avail, 0.0, 1.0)
		for i in keys.size():
			if is_res[i]:
				var k2: String = keys[i]
				res_need[k2] = float(res_need[k2]) + out * float(coefs[i]) * float(scale.get(k2, 1.0)) * in_eff
		energy += out * float(sp[4])
		total += out
		# Capacity: follows investment and incentives; closes slowly when idle.
		var incentive: float = s["incentive"]
		var g_cap := g_base + incentive * 0.004
		if util * input_avail < 0.45:
			s["low_months"] = int(s["low_months"]) + 1
			if int(s["low_months"]) > 12:
				g_cap -= 0.015 * (1.0 - float(s["state_share"]))  # bankruptcies of private plants
		elif int(s["low_months"]) != 0:
			s["low_months"] = 0
		cap = maxf(0.0, cap * (1.0 + g_cap))
		s["cap"] = cap
		if incentive > 0.0:
			spending += incentive * out
		if s.has("base_state_share"):
			revenue += (float(s["state_share"]) - float(s["base_state_share"])) * out * STATE_DIVIDEND
		cap_total += cap
		cap_base += float(s.get("base_cap", cap))
	for rid in res_need:
		res[rid]["demand_ind"] = float(res_need[rid]) + EnergyEngine.fuel_need(c, rid)
	meta["industry_energy"] = energy
	meta["industry_index"] = total / maxf(float(meta.get("industry_base_total", total)), 1e-9)
	var gdp := maxf(c.nominal_gdp(), 1e-9)
	var loss_ratio := lost * VALUE_ADDED_SHARE / gdp
	# Manufacturing capacity growing faster than the economy raises exports.
	var cap_rel := cap_total / maxf(cap_base, 1e-9) / maxf(c.real_gdp / maxf(float(meta.get("base_gdp", c.real_gdp)), 1e-9), 1e-9)
	var prev_rel := float(meta.get("industry_cap_rel", 1.0))
	if absf(cap_rel - prev_rel) > 0.0:
		c.export_volume *= 1.0 + 0.4 * (cap_rel - prev_rel)
		c.exports *= 1.0 + 0.4 * (cap_rel - prev_rel)
	meta["industry_cap_rel"] = cap_rel
	return {
		"spending": spending / gdp,
		"revenue": revenue / gdp,
		"demand": -clampf(loss_ratio * 0.8, 0.0, 0.1),
		"supply_shock": clampf(loss_ratio * 0.15, 0.0, 0.02) / 12.0,
	}


## World availability of each industry's goods (global capacity vs. demand),
## lowered by events such as a semiconductor shortage.
static func step_world(w: WorldState) -> void:
	var avail: Dictionary = w.globals["industry_availability"]
	var shocks: Dictionary = w.globals.get("industry_shocks", {})
	for iid in avail:
		var out := 0.0
		var cap := 0.0
		for cid in w.country_order:
			var s: Dictionary = w.country(cid).sectors["industry"][iid]
			out += float(s["output"])
			cap += float(s["cap"]) * float(s["util"])
		var a := clampf(out / maxf(cap, 1e-9), 0.0, 1.0)
		var shock := float(shocks.get(iid, 0.0))
		avail[iid] = clampf(a * (1.0 - shock), 0.0, 1.0)
		if shock > 0.0:
			shocks[iid] = shock * 0.93 if shock > 0.01 else 0.0


# --- Actions ----------------------------------------------------------------------------------
## Modernization: raises efficiency; cost in model units (USD bn at 2026 prices).
static func modernize(c: CountryState, iid: String, level: float) -> float:
	var s: Dictionary = c.sectors["industry"].get(iid, {})
	if s.is_empty():
		return 0.0
	var gain := clampf(level, 0.01, 0.2)
	var cost := float(s["cap"]) * gain * 1.5
	s["eff"] = minf(1.6, float(s["eff"]) * (1.0 + gain * 0.5))
	return cost


static func set_incentive(c: CountryState, iid: String, rate: float) -> void:
	if c.sectors["industry"].has(iid):
		c.sectors["industry"][iid]["incentive"] = clampf(rate, 0.0, 0.1)


## Closes part of the capacity (decommissioning). Returns jobs lost (thousands).
static func decommission(c: CountryState, iid: String, share: float) -> float:
	var s: Dictionary = c.sectors["industry"].get(iid, {})
	if s.is_empty():
		return 0.0
	var cut := float(s["cap"]) * clampf(share, 0.0, 1.0)
	s["cap"] = float(s["cap"]) - cut
	return cut * float(SectorCatalog.INDUSTRIES[iid]["labour"])


## Privatization (share < current) or nationalization (share > current).
## Returns the patrimonial amount: + proceeds (reduce debt), - cost (raise debt).
static func set_state_share(c: CountryState, iid: String, share: float) -> float:
	var s: Dictionary = c.sectors["industry"].get(iid, {})
	if s.is_empty():
		return 0.0
	if not s.has("base_state_share"):
		s["base_state_share"] = s["state_share"]
	var target := clampf(share, 0.0, 1.0)
	var delta := float(s["state_share"]) - target
	s["state_share"] = target
	# Valuation: about 1.2x yearly output of the transferred stake (simplified).
	var value := delta * float(s["cap"]) * 1.2
	if delta < 0.0:
		value *= 1.15  # nationalizations pay a premium
	return value


## Completed factory project: adds capacity (USD bn per year).
static func add_capacity(c: CountryState, iid: String, amount: float, foreign: bool) -> void:
	var s: Dictionary = c.sectors["industry"].get(iid, {})
	if s.is_empty():
		return
	s["cap"] = float(s["cap"]) + amount
	if foreign:
		c.confidence_business = minf(1.0, c.confidence_business + 0.01)
