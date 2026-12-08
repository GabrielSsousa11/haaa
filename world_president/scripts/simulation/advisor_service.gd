class_name AdvisorService
extends RefCounted
## WORLD ADVISOR (section 29). Rule-based diagnosis of the player's country.
## Each insight states a problem with its real value and lists only causes
## that are present in the simulation right now (each cause carries its own
## measured value), plus the screen where the player can act. No external AI.
##
## analyse(w, cid) -> [{key, severity, value, causes: [{key, value}], screen, priority}]

const SCREENS := ["economy", "budget", "central_bank", "society", "health", "education", "industry", "resources",
	"energy", "infrastructure", "trade", "diplomacy", "defense", "security", "technology", "environment",
	"cabinet"]


static func analyse(w: WorldState, cid: String) -> Array:
	var c := w.country(cid)
	if c == null or c.sectors.is_empty():
		return []
	var out: Array = []
	_inflation(w, c, out)
	_unemployment(c, out)
	_fiscal(c, out)
	_energy(c, out)
	_industry(c, out)
	_society(c, out)
	_health(c, out)
	_security(c, out)
	_markets(w, c, out)
	_politics(w, c, out)
	_agenda(w, c, out)
	_business(w, c, out)
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["priority"]) > float(b["priority"]))
	return out


static func _insight(key: String, severity: String, value: float, causes: Array, screen: String, priority: float) -> Dictionary:
	return {"key": "advisor." + key, "severity": severity, "value": value, "causes": causes, "screen": screen, "priority": priority}


static func _cause(key: String, value: float) -> Dictionary:
	return {"key": "advisor.cause." + key, "value": value}


static func _inflation(w: WorldState, c: CountryState, out: Array) -> void:
	var gap := c.inflation - c.inflation_target
	if gap < 0.02:
		return
	var causes: Array = []
	if c.output_gap > 0.01:
		causes.append(_cause("overheating", c.output_gap))
	if c.energy_shortage > 0.01:
		causes.append(_cause("energy_shortage", c.energy_shortage))
	var food := float(c.sectors["meta"].get("food_price_pressure", 0.0))
	if food > 0.05:
		causes.append(_cause("food_prices", food))
	if c.hist_fx.size() >= 13 and float(c.hist_fx[0]) > 0.0:
		var dep := float(c.hist_fx[-1]) / float(c.hist_fx[0]) - 1.0
		if dep > 0.1:
			causes.append(_cause("depreciation", dep))
	var oil := float(w.world.get("oil_price_index", 1.0))
	if oil > 1.15:
		causes.append(_cause("oil_price", oil - 1.0))
	if c.money_financing > 0.0:
		causes.append(_cause("money_financing", c.money_financing))
	if c.inflation_expected > c.inflation_target + 0.02:
		causes.append(_cause("expectations", c.inflation_expected))
	if c.policy_rate - c.inflation_expected < c.neutral_real_rate - 0.01:
		causes.append(_cause("loose_policy", c.policy_rate - c.inflation_expected))
	out.append(_insight("inflation_high", "bad" if gap > 0.05 else "warn", c.inflation, causes, "central_bank", 3.0 + gap * 20.0))


static func _unemployment(c: CountryState, out: Array) -> void:
	var gap := c.unemployment - c.natural_unemployment
	if gap < 0.015:
		return
	var causes: Array = []
	if c.output_gap < -0.01:
		causes.append(_cause("weak_demand", c.output_gap))
	var idx := float(c.sectors["meta"].get("industry_index", 1.0))
	if idx < 0.95:
		causes.append(_cause("industry_down", idx - 1.0))
	if c.energy_shortage > 0.01:
		causes.append(_cause("energy_shortage", c.energy_shortage))
	if c.confidence_business < 0.4:
		causes.append(_cause("low_confidence", c.confidence_business))
	if c.policy_rate - c.inflation_expected > c.neutral_real_rate + 0.02:
		causes.append(_cause("tight_policy", c.policy_rate - c.inflation_expected))
	out.append(_insight("unemployment_high", "warn", c.unemployment, causes, "economy", 2.5 + gap * 30.0))


static func _fiscal(c: CountryState, out: Array) -> void:
	var stress := c.risk_premium - c.reference_risk_premium
	if c.debt_ratio() < c.debt_tolerance and stress < 0.01:
		return
	var causes: Array = []
	if c.primary_balance < 0.0:
		causes.append(_cause("primary_deficit", c.primary_balance / maxf(c.nominal_gdp(), 1e-6)))
	if c.interest_paid / maxf(c.revenue, 1e-6) > 0.15:
		causes.append(_cause("interest_burden", c.interest_paid / maxf(c.revenue, 1e-6)))
	if c.debt_ratio() > c.debt_tolerance:
		causes.append(_cause("debt_above_tolerance", c.debt_ratio() - c.debt_tolerance))
	if c.sector_spending_ratio > 0.01:
		causes.append(_cause("sector_programs", c.sector_spending_ratio))
	if c.debt_fx_share > 0.4 and c.hist_fx.size() >= 2:
		causes.append(_cause("fx_debt", c.debt_fx_share))
	out.append(_insight("debt_pressure", "bad" if stress > 0.03 else "warn", c.debt_ratio(), causes, "budget", 3.0 + stress * 40.0))


static func _energy(c: CountryState, out: Array) -> void:
	var e: Dictionary = c.sectors["energy"]
	var margin := float(e.get("reserve_margin", 0.2))
	if margin > 0.05 and c.energy_shortage < 0.005:
		return
	var causes: Array = []
	var res: Dictionary = c.sectors["resources"]
	for fuel in ["natural_gas", "coal", "oil", "uranium"]:
		if res.has(fuel) and float(res[fuel].get("avail", 1.0)) < 0.95:
			causes.append(_cause("fuel_" + fuel, float(res[fuel]["avail"])))
	var building := 0.0
	for src in e["sources"]:
		building += float(e["sources"][src].get("building", 0.0))
	if building <= 0.0:
		causes.append(_cause("no_new_capacity", 0.0))
	if float(c.sectors["environment"].get("drought", 0.0)) > 0.1:
		causes.append(_cause("drought_hydro", float(c.sectors["environment"]["drought"])))
	if float(e.get("tariff_index", 1.0)) < 0.9:
		causes.append(_cause("low_tariff", float(e["tariff_index"])))
	out.append(_insight("energy_tight", "bad" if c.energy_shortage > 0.01 else "warn", margin, causes, "energy", 3.5 + c.energy_shortage * 50.0))


static func _industry(c: CountryState, out: Array) -> void:
	var ind: Dictionary = c.sectors["industry"]
	var worst := ""
	var worst_v := 0.85
	for iid in ind:
		var a := float(ind[iid].get("input_avail", 1.0))
		if a < worst_v and float(ind[iid]["cap"]) > 0.0:
			worst_v = a
			worst = iid
	if worst == "":
		return
	var causes: Array = []
	for rid in SectorCatalog.INDUSTRIES[worst]["inputs"]:
		if c.sectors["resources"].has(rid):
			var av := float(c.sectors["resources"][rid].get("avail", 1.0))
			if av < 0.95:
				causes.append(_cause("input_resource", av).merged({"item": rid}))
		elif ind.has(rid) and float(ind[rid].get("supply_avail", 1.0)) < 0.95:
			causes.append(_cause("input_industry", float(ind[rid]["supply_avail"])).merged({"item": rid}))
	var r := _insight("industry_inputs", "warn", worst_v, causes, "industry", 2.0 + (1.0 - worst_v) * 5.0)
	r["item"] = worst
	out.append(r)


static func _society(c: CountryState, out: Array) -> void:
	var soc: Dictionary = c.sectors["society"]
	var food := float(soc.get("food_security", 1.0))
	if food < 0.8:
		var causes: Array = []
		if c.poverty > 0.2:
			causes.append(_cause("poverty", c.poverty))
		var press := float(c.sectors["meta"].get("food_price_pressure", 0.0))
		if press > 0.03:
			causes.append(_cause("food_prices", press))
		if float(c.sectors["environment"].get("drought", 0.0)) > 0.1:
			causes.append(_cause("drought", float(c.sectors["environment"]["drought"])))
		out.append(_insight("food_insecurity", "bad", food, causes, "society", 3.0 + (0.8 - food) * 10.0))
	# Least satisfied large segment.
	var worst := ""
	var worst_s := 0.35
	for k in soc["segments"]:
		var s: Dictionary = soc["segments"][k]
		if float(s.get("size", 0.0)) > c.population * 0.05 and float(s.get("satisfaction", 1.0)) < worst_s:
			worst_s = float(s["satisfaction"])
			worst = k
	if worst != "":
		var r := _insight("segment_unhappy", "warn", worst_s, [], "society", 1.5 + (0.35 - worst_s) * 5.0)
		r["item"] = worst
		out.append(r)


static func _health(c: CountryState, out: Array) -> void:
	var h: Dictionary = c.sectors["health"]
	var epi := float(h.get("epidemic", 0.0))
	if epi > 0.08:
		var causes: Array = []
		if float(h.get("vaccination", 1.0)) < 0.85:
			causes.append(_cause("low_vaccination", float(h["vaccination"])))
		if float(h.get("medicines", 1.0)) < 0.9:
			causes.append(_cause("medicine_shortage", float(h["medicines"])))
		if float(h.get("queue", 1.0)) > 1.2:
			causes.append(_cause("hospital_queues", float(h["queue"])))
		out.append(_insight("epidemic", "bad", epi, causes, "health", 3.0 + epi * 10.0))


static func _security(c: CountryState, out: Array) -> void:
	var s: Dictionary = c.sectors["security"]
	var crime := float(s.get("crime", 0.0))
	if crime > 0.5:
		var causes: Array = []
		if c.unemployment > 0.1:
			causes.append(_cause("unemployment", c.unemployment))
		if float(s.get("police", 1.0)) < 0.5:
			causes.append(_cause("weak_police", float(s["police"])))
		if float(s.get("organized_crime", 0.0)) > 0.4:
			causes.append(_cause("organized_crime", float(s["organized_crime"])))
		out.append(_insight("crime_high", "warn", crime, causes, "security", 1.5 + crime))


static func _markets(w: WorldState, c: CountryState, out: Array) -> void:
	var g := w.globals
	for rid in c.sectors["resources"]:
		var r: Dictionary = c.sectors["resources"][rid]
		var m: Dictionary = g["market"].get(rid, {})
		if m.is_empty() or float(m["ref"]) <= 0.0:
			continue
		var rel := float(m["price"]) / float(m["ref"])
		if rel > 1.3 and float(r.get("net_trade", 0.0)) < 0.0:
			var i := _insight("import_price", "warn", rel, [_cause("import_dependence", -float(r["net_trade"]) / maxf(float(r["demand_ind"]) + float(r["demand_final"]), 1e-9))],
				"resources", 1.5 + (rel - 1.0) * 2.0)
			i["item"] = rid
			out.append(i)


static func _politics(w: WorldState, c: CountryState, out: Array) -> void:
	var pending := ProceduralEvents.pending_for(w, c.id)
	if not pending.is_empty():
		out.append(_insight("events_pending", "warn", float(pending.size()), [], "cabinet", 4.0))
	if c.approval < 0.4:
		var causes: Array = []
		if c.inflation > c.inflation_target + 0.02:
			causes.append(_cause("inflation", c.inflation))
		if c.unemployment > c.natural_unemployment + 0.015:
			causes.append(_cause("unemployment", c.unemployment))
		if c.protest_level > 0.2:
			causes.append(_cause("protests", c.protest_level))
		if float(c.sectors["security"].get("corruption", 0.0)) > 0.5:
			causes.append(_cause("corruption", float(c.sectors["security"]["corruption"])))
		var screen := "elections" if c.has_elections() and c.months_to_election <= 12 else "society"
		out.append(_insight("approval_low", "bad" if c.approval < 0.3 else "warn", c.approval, causes, screen, 3.0 + (0.4 - c.approval) * 10.0))


## WORLD AGENDA / CABINET alerts (section 14). Each carries the goal or
## proposal as evidence ("args") and a shortcut to its own page.
static func _agenda(w: WorldState, c: CountryState, out: Array) -> void:
	var month := GoalEngine.month_index(w.day_index)
	if AgendaEngine.needs_plan(c, w.day_index):
		out.append(_insight("agenda_no_plan", "info", 0.0, [], "agenda", 0.5))
	for gl in GoalEngine.goals(c, "", ["at_risk", "late"]):
		var h: Array = gl["history"]
		var v := float(h[-1][1]) if not h.is_empty() else float(gl["initial"])
		var causes: Array = [_cause("goal_progress", GoalEngine.progress_shown(gl, v)), _cause("goal_elapsed", GoalEngine.elapsed(gl, month))]
		if float(gl.get("shock", 0.0)) > 1.0:
			causes.append(_cause("goal_shock", float(gl["shock"]) / maxf(float(month - int(gl["start_month"])), 1.0)))
		var key := "promise_at_risk" if bool(gl["promise"]) else ("goal_late" if str(gl["status"]) == "late" else "goal_at_risk")
		var i := _insight(key, "bad" if key != "goal_at_risk" else "warn", GoalEngine.risk(gl, month), causes, "goal:" + str(gl["id"]),
			2.0 + float(gl["weight"]) + (1.5 if bool(gl["promise"]) else 0.0))
		i["args"] = {"goal": str(gl.get("title", "")), "indicator": str(gl["indicator"])}
		out.append(i)
	for gl in GoalEngine.goals(c, "ministers", GoalEngine.OPEN):
		if bool(gl["revision_requested"]):
			var i2 := _insight("goal_revision_requested", "info", 0.0, [], "goal:" + str(gl["id"]), 1.0)
			i2["args"] = {"goal": str(gl.get("title", "")), "indicator": str(gl["indicator"]), "area": str(gl["owner"])}
			out.append(i2)
	var high := MinisterProposalEngine.proposals(c, ["pending"]).filter(func(p: Dictionary) -> bool: return int(p["priority"]) == 3)
	if not high.is_empty():
		var i3 := _insight("proposals_urgent", "warn", float(high.size()), [], "cabinet_proposals", 2.5)
		i3["args"] = {"value": str(high.size())}
		out.append(i3)


## BEYOND POWER: stock market, companies, investment proposals and
## megaprojects. Read-only: only reported when the data exists (lazy systems
## are never created by the advisor) and each cause carries its measured value.
static func _business(w: WorldState, c: CountryState, out: Array) -> void:
	if w.globals.has("fin"):
		var ix := MarketEngine.index_of(w, c.id)
		if not ix.is_empty():
			var dd := 1.0 - float(ix["value"]) / maxf(float(ix["peak"]), 1e-9)
			if dd > 0.15:
				var causes: Array = [_cause("market_drawdown", dd), _cause("risk_premium", c.risk_premium)]
				var ra := float(w.world.get("risk_aversion", 0.0))
				if ra > 0.2:
					causes.append(_cause("global_stress", ra))
				out.append(_insight("market_fall", "bad" if dd > 0.3 else "warn", dd, causes, "market", 1.5 + dd * 4.0))
	if w.globals.has("biz"):
		var worst := {}
		var n := 0
		var cos := BusinessEngine.companies(w)
		for id in cos:
			var co: Dictionary = cos[id]
			if str(co["country"]) != c.id or str(co["status"]) == "bankrupt":
				continue
			if float(co.get("arrears", 0.0)) > 0.0 or float(co.get("distress", 0.0)) > 0.5:
				n += 1
				if worst.is_empty() or float(co["rev"]) > float(worst["rev"]):
					worst = co
		if n > 0:
			var i := _insight("company_distress", "warn", float(n), [_cause("company_arrears", float(worst.get("arrears", 0.0)) / maxf(float(worst["rev"]), 1e-9)),
				_cause("company_distress_level", float(worst.get("distress", 0.0)))], "company:" + str(worst["id"]), 1.8)
			i["args"] = {"value": str(n), "company": str(worst["name"])}
			out.append(i)
		for pr in FdiService.proposals(w, true):
			if str(pr["country"]) == c.id and int(pr["expires_day"]) - w.day_index <= 30:
				var i2 := _insight("fdi_expiring", "info", float(pr.get("invest", 0.0)), [], "proposal:" + str(pr["id"]), 1.6)
				i2["args"] = {"company": str(pr.get("company_name", ""))}
				out.append(i2)
				break
	if c.sectors.has("mega"):
		for p in MegaprojectEngine.projects(c, ["planning", "construction", "partial"]):
			var late := float(p["months_late"]) / maxf(float(p["months_plan"]), 1.0)
			var extra := 0.0
			for k in p["excess"]:
				extra += float(p["excess"][k])
			var over := extra / maxf(float(p["cost_base"]), 1e-9)
			if late < 0.15 and over < 0.15:
				continue
			var key := "mega_overrun" if over >= late else "mega_delayed"
			var i3 := _insight(key, "bad" if maxf(late, over) > 0.4 else "warn", maxf(late, over),
				[_cause("mega_late", late), _cause("mega_overrun", over)], "mproject:" + str(p["id"]), 1.7 + maxf(late, over))
			i3["args"] = {"project": str(p["id"])}
			out.append(i3)
