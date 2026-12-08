class_name ResourceMarket
extends RefCounted
## Natural resources per country (reserves, extraction capacity, cost, stocks,
## demand) and the global market (sections 17 and 21).
##
## pressao_preco = elasticidade * log(demanda_global / oferta_global)
## preco_alvo    = preco_referencia * exp(pressao_preco)
## Prices move toward the target with smoothing and a monthly limit; zero supply
## is treated as a capped maximum pressure. High prices raise extraction capacity
## and reduce final demand (substitution) with lags.

const SMOOTHING := 0.25
const MAX_MONTHLY_CHANGE := 0.10
const PRICE_FLOOR := 0.2
const PRICE_CAP := 6.0
const MAX_PRESSURE_RATIO := 5.0      # used when supply is zero or demand explodes
const STATE_TAKE := {"oil": 0.35, "natural_gas": 0.3, "coal": 0.1}
## Long-run substitution (F10 audit): when a non-renewable energy resource stays
## expensive, the world slowly learns to use less of it (electrification,
## efficiency, renewables). Without it a passive world ran out of oil around
## year 45 and the price sat at the cap for decades (inflation of 5-10% with a
## negative output gap). The stock only grows, so it also persists in saves.
const SUBSTITUTION_THRESHOLD := 1.2      # relative price above which the world starts learning
const SUBSTITUTION_RATE := 0.015         # per month, per unit of relative price above the threshold
const SUBSTITUTION_MAX := 0.98           # at most 98% of the demand can be replaced (reserves can run out completely)
const INCOME_ELASTICITY := {"energy": 0.6, "metal": 0.9, "mineral": 0.6, "forest": 0.5, "water": 0.4, "food": 0.3}


static func _final_weight(c: CountryState, group: String) -> float:
	var gdp := maxf(c.gdp_usd_bn(), 0.001)
	var pop := maxf(c.population / 1e6, 0.0001)
	match group:
		"food":
			return pow(pop, 0.7) * pow(gdp, 0.3)
		"energy":
			return pow(gdp, 0.75) * pow(pop, 0.25)
		"forest":
			return pow(gdp, 0.5) * pow(pop, 0.5)
	return gdp


## Sets final demand so that the world starts balanced (supply = demand).
static func calibrate(w: WorldState) -> void:
	var g: Dictionary = w.globals
	var scale := {}
	for rid in SectorCatalog.resource_ids():
		var spec: Dictionary = SectorCatalog.RESOURCES[rid]
		var supply := 0.0
		var ind_use := 0.0
		var weights := {}
		var wsum := 0.0
		for cid in w.country_order:
			var c := w.country(cid)
			var r: Dictionary = c.sectors["resources"][rid]
			supply += float(r["prod"])
			var need := IndustryEngine.base_input_need(c, rid) + EnergyEngine.base_fuel_need(c, rid)
			r["demand_ind"] = need
			ind_use += need
			var wt := _final_weight(c, str(spec["group"]))
			weights[cid] = wt
			wsum += wt
		# Industrial coefficients are generic: if they would use more than 75% of
		# world output, scale them for this resource so the base year is consistent.
		var k := 1.0
		if ind_use > 0.75 * supply and ind_use > 0.0:
			k = 0.75 * supply / ind_use
		scale[rid] = k
		var final_total := maxf(supply - ind_use * k, 0.0)
		for cid in w.country_order:
			var c := w.country(cid)
			var r: Dictionary = c.sectors["resources"][rid]
			r["demand_ind"] = float(r["demand_ind"]) * k
			if rid == "water":
				r["demand_final"] = maxf(float(r["prod"]) - float(r["demand_ind"]), 0.0)
			else:
				r["demand_final"] = final_total * float(weights[cid]) / maxf(wsum, 1e-9)
			r["base_final"] = r["demand_final"]
		var m: Dictionary = g["market"][rid]
		m["supply"] = supply
		m["demand"] = supply
		m["ratio"] = 1.0
	g["coef_scale"] = scale


## Net trade value at reference prices at the start (for terms-of-trade changes).
static func record_base_trade(w: WorldState) -> void:
	for cid in w.country_order:
		var c := w.country(cid)
		for rid in c.sectors["resources"]:
			var r: Dictionary = c.sectors["resources"][rid]
			r["net_trade"] = float(r["prod"]) - float(r["demand_ind"]) - float(r["demand_final"])
			r["base_net_value"] = float(r["net_trade"]) * float(SectorCatalog.RESOURCES[rid]["price"]) / 1e9


## Country step: extraction, depletion, discoveries, final demand, trade, effects.
static func step_country(c: CountryState, g: Dictionary, rng: SimRng, month_of_year: int) -> Dictionary:
	var market: Dictionary = g.get("market", {})
	var meta: Dictionary = c.sectors["meta"]
	var mods: Dictionary = c.sectors["tech"]["mods"]
	var growth_factor := c.real_gdp / maxf(float(meta.get("base_gdp", c.real_gdp)), 1e-9)
	var access := DiplomacyEngine.market_access(c, g)
	var climate: Dictionary = g.get("climate", {})
	var climate_yield := 1.0 - 0.03 * maxf(0.0, float(climate.get("temp_anomaly", 1.35)) - 1.35)
	var fert := IndustryEngine.availability(c, "fertilizers")
	var disaster := float(c.sectors["environment"].get("disaster_damage", 0.0))
	var gains := 0.0
	var royalties := 0.0
	var food_press := 0.0
	var food_w := 0.0
	for rid in c.sectors["resources"]:
		var r: Dictionary = c.sectors["resources"][rid]
		var spec: Dictionary = SectorCatalog.RESOURCES[rid]
		var m: Dictionary = market.get(rid, {"price": spec["price"], "ref": spec["price"], "ratio": 1.0})
		var ref := maxf(float(m["ref"]), 1e-9)
		var rel := float(m["price"]) / ref if ref > 1e-6 else 1.0
		# --- Supply ---------------------------------------------------------------
		if float(r["cap"]) > 0.0:
			# Investment follows the expected growth of world demand (trend) plus
			# the price signal: high prices attract capacity, low ones close it.
			var margin := rel / maxf(float(r["cost"]) / 0.55, 0.2)
			var cap_g := clampf(float(m.get("trend", 0.0)), -0.003, 0.004)
			cap_g += clampf(0.012 * (rel - 1.0), -0.004, 0.008)
			if margin < 0.85:
				cap_g -= 0.003
			r["cap"] = float(r["cap"]) * (1.0 + cap_g)
			if not spec["renewable"]:
				r["cap"] = minf(float(r["cap"]), maxf(float(r["reserves"]), 0.0) / 6.0)
			var util := clampf(0.92 + 0.25 * (rel - 1.0), 0.45, 1.0)
			var prod := float(r["cap"]) * util
			if spec["group"] == "food":
				prod *= (1.0 + float(mods.get("agri_yield", 0.0))) * climate_yield * (0.75 + 0.25 * fert) * (1.0 - disaster)
			if rid == "water":
				prod *= 1.0 + float(mods.get("water_efficiency", 0.0))
			# Exporters under sanctions cannot sell everything abroad.
			var exportable := maxf(0.0, prod - float(r["demand_ind"]) - float(r["demand_final"]))
			prod -= exportable * (1.0 - access) * 0.6
			r["prod"] = maxf(prod, 0.0)
			if not spec["renewable"]:
				r["reserves"] = maxf(0.0, float(r["reserves"]) - float(r["prod"]) / 12.0)
				# Discoveries: checked once a year, more likely when prices are high.
				if rng != null and month_of_year == 6 and float(r["base_prod"]) > 0.0:
					if rng.chance(clampf(0.04 * rel, 0.01, 0.15)):
						var found := float(r["base_prod"]) * rng.range_f(2.0, 12.0)
						r["reserves"] = float(r["reserves"]) + found
						r["cap"] = float(r["cap"]) * 1.03
						r["discovery"] = found
		# --- Demand ------------------------------------------------------------------
		var inc_el := float(INCOME_ELASTICITY.get(str(spec["group"]), 0.6))
		var subst := 1.0
		if rid == "oil":
			subst = 1.0 + float(mods.get("oil_demand", 0.0))  # negative modifier: electrification
		var final_d := float(r["base_final"]) * pow(maxf(growth_factor, 0.1), inc_el) * pow(maxf(rel, 0.05), -float(spec["demand_elasticity"])) * subst
		if rid == "water":
			final_d = maxf(float(r["prod"]) - float(r["demand_ind"]), 0.0)
		r["demand_final"] = final_d
		var need := float(r["demand_ind"]) + final_d
		var net := float(r["prod"]) - need
		# Quota: maximum imports (units per year); -1 = none.
		if float(r["quota"]) >= 0.0 and net < -float(r["quota"]):
			net = -float(r["quota"])
		# Strategic stocks smooth shortages (days of consumption).
		var ratio := float(m.get("ratio", 1.0))
		if net < 0.0 and ratio < 0.98 and float(r["stock"]) > 0.0:
			var use := minf(float(r["stock"]), -net * (1.0 - ratio) / 12.0)  # one month of the gap
			r["stock"] = float(r["stock"]) - use
			net += use * 12.0
		r["net_trade"] = net
		r["avail"] = 1.0 if net >= 0.0 else clampf(1.0 - (-net / maxf(need, 1e-9)) * (1.0 - ratio * access), 0.0, 1.0)
		var price_usd := float(m["price"]) * (1.0 if net >= 0.0 else (2.0 - access))
		if ref > 0.0:
			var value := net * price_usd / 1e9
			gains += value - float(r["base_net_value"])
			if net > 0.0:
				royalties += float(STATE_TAKE.get(rid, 0.08)) * net * (float(m["price"]) - ref) / 1e9
		if spec["group"] == "food" and need > 0.0:
			var dep := clampf(-net / need, 0.0, 1.0)
			food_press += (rel - 1.0) * (0.3 + dep)
			food_w += 1.0
	c.commodity_balance_adj = gains * 0.8
	meta["food_price_pressure"] = food_press / maxf(food_w, 1.0)
	var gdp_usd := maxf(c.gdp_usd_bn(), 1e-6)
	return {
		"revenue": royalties / gdp_usd,
		"demand": clampf(0.15 * gains / gdp_usd, -0.03, 0.03),
		"supply_shock": clampf(0.02 * maxf(0.0, float(meta["food_price_pressure"])), 0.0, 0.01) / 12.0,
	}


## Global market clearing after every country produced and consumed this month.
static func step_world(w: WorldState) -> void:
	var g: Dictionary = w.globals
	for rid in SectorCatalog.resource_ids():
		var spec: Dictionary = SectorCatalog.RESOURCES[rid]
		var m: Dictionary = g["market"][rid]
		var supply := 0.0
		var demand := 0.0
		for cid in w.country_order:
			var r: Dictionary = w.country(cid).sectors["resources"][rid]
			supply += float(r["prod"])
			demand += float(r["demand_ind"]) + float(r["demand_final"])
		var shock := float(m.get("shock", 0.0))
		supply *= maxf(0.0, 1.0 - shock)
		demand *= 1.0 - float(m.get("substitution", 0.0))
		# Smoothed monthly growth of world demand: producers' investment trend.
		var prev_d := float(m.get("demand", demand))
		if prev_d > 0.0 and demand > 0.0:
			m["trend"] = float(m.get("trend", 0.0)) * 0.9 + 0.1 * clampf(demand / prev_d - 1.0, -0.02, 0.02)
		m["supply"] = supply
		m["demand"] = demand
		var ref := float(m["ref"])
		if ref <= 0.0:
			m["ratio"] = 1.0
			continue
		m["price"] = next_price(float(m["price"]), ref, float(spec["elasticity"]), demand, supply)
		m["ratio"] = clampf(supply / maxf(demand, 1e-9), 0.0, 1.0)
		m["shock"] = shock * 0.9 if shock > 0.001 else 0.0
		m["substitution"] = substitution_after(float(m.get("substitution", 0.0)), float(m["price"]) / ref, spec)
		var hist: Array = m["history"]
		hist.append(float(m["price"]) / ref)
		while hist.size() > 120:
			hist.pop_front()
	# The macro model reads oil through the world oil index.
	var oil: Dictionary = g["market"]["oil"]
	w.world["market_oil_index"] = float(oil["price"]) / float(oil["ref"])


## Substitution stock after one month at the given relative price.
static func substitution_after(current: float, rel_price: float, spec: Dictionary) -> float:
	if bool(spec["renewable"]) or str(spec["group"]) != "energy":
		return current
	return minf(SUBSTITUTION_MAX, current + SUBSTITUTION_RATE * clampf(rel_price - SUBSTITUTION_THRESHOLD, 0.0, 2.0))


## preco_alvo = ref * exp(elasticidade * log(D/S)), with the log ratio capped
## at ±ln(MAX_PRESSURE_RATIO) (also used for zero supply or zero demand).
static func target_price(ref: float, elasticity: float, demand: float, supply: float) -> float:
	var cap := log(MAX_PRESSURE_RATIO)
	var lr := 0.0
	if demand <= 0.0 and supply <= 0.0:
		lr = 0.0
	elif demand <= 0.0:
		lr = -cap
	elif supply <= 0.0:
		lr = cap
	else:
		lr = clampf(log(demand / supply), -cap, cap)
	return ref * exp(elasticity * lr)


## One monthly price step: smoothing toward the target, ±10%/month, floor/cap.
static func next_price(price: float, ref: float, elasticity: float, demand: float, supply: float) -> float:
	var step := (target_price(ref, elasticity, demand, supply) - price) * SMOOTHING
	step = clampf(step, -price * MAX_MONTHLY_CHANGE, price * MAX_MONTHLY_CHANGE)
	return clampf(price + step, ref * PRICE_FLOOR, ref * PRICE_CAP)


## Buys or sells strategic stocks (days of annual consumption). Returns cost in USD bn (+ = spend).
static func set_strategic_stock(c: CountryState, g: Dictionary, rid: String, days: float) -> float:
	var r: Dictionary = c.sectors["resources"].get(rid, {})
	if r.is_empty():
		return 0.0
	var need := float(r["demand_ind"]) + float(r["demand_final"])
	var target := need * clampf(days, 0.0, 180.0) / 365.0
	var delta := target - float(r["stock"])
	r["stock"] = target
	r["strategic_days"] = clampf(days, 0.0, 180.0)
	var price := float(g["market"][rid]["price"])
	return delta * price / 1e9


## Emergency purchase: covers a shortage now at a 20% premium. Returns cost in USD bn.
static func emergency_purchase(c: CountryState, g: Dictionary, rid: String) -> float:
	var r: Dictionary = c.sectors["resources"].get(rid, {})
	if r.is_empty():
		return 0.0
	var need := float(r["demand_ind"]) + float(r["demand_final"])
	var missing := need * (1.0 - float(r.get("avail", 1.0))) / 12.0 * 3.0  # three months of the gap
	r["stock"] = float(r["stock"]) + missing
	return missing * float(g["market"][rid]["price"]) * 1.2 / 1e9
