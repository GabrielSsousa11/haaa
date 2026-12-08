class_name WorldAI
extends RefCounted
## WORLD AI — strategic layer for countries not controlled by the player
## (section 27). Local, deterministic, rule- and utility-based: no external
## service and no language model.
##
## Each evaluation:
##   1. reads the country's state and turns it into needs (0..1) for the nine
##      objectives (growth, fiscal stability, low inflation, energy security,
##      industrial development, poverty reduction, reelection, regional
##      influence, national security);
##   2. generates candidate actions, each with expected benefits per objective,
##      a confidence, a cost and a risk;
##   3. scores them:  utilidade = Σ beneficio·peso·necessidade·confianca − custo − risco,
##      normalised to 0..1, where peso comes from the government personality;
##   4. filters by budget, institutional limits, cooldowns, memory (no
##      contradictory decisions within 12 months) and executes the best one or
##      two through ActionService — the same entry point the player uses.
##
## A long-term plan (dominant objective) is kept for ~2 years unless a crisis
## forces adaptation. Level of detail: big economies, neighbours and partners
## of the player are evaluated monthly; others every 3 or 6 months.
## The tactical fiscal reaction stays in WorldAIManager (monthly, every country).

const MEMORY := 24
const MIN_UTILITY := 0.18
const MAX_ACTIONS := 2
const CONTRADICTIONS := {
	"tariff_up": "tariff_down", "tariff_down": "tariff_up",
	"mobilize": "demobilize", "demobilize": "mobilize",
	"ration_on": "ration_off", "ration_off": "ration_on",
	"spend_more": "austerity", "austerity": "spend_more",
}


## Evaluation period in months for a country (simulation LOD).
static func tier_period(w: WorldState, c: CountryState) -> int:
	if c.gdp_usd_bn() > 600.0:
		return 1
	var player := w.player()
	if player != null:
		var partners: Dictionary = w.globals.get("diplomacy", {}).get("partners", {}).get(w.player_id, {})
		if partners.has(c.id) or _neighbour(player, c):
			return 1
	if c.gdp_usd_bn() > 60.0:
		return 3
	return 6


static func _neighbour(a: CountryState, b: CountryState) -> bool:
	return absf(a.lat - b.lat) < 12.0 and absf(a.lon - b.lon) < 15.0


## Nearby countries (cached in the AI state; geography does not change).
static func neighbours(w: WorldState, c: CountryState) -> Array:
	var ai: Dictionary = c.sectors["ai"]
	if not ai.has("neighbours"):
		var list: Array = []
		for cid in w.country_order:
			if cid != c.id and _neighbour(c, w.country(cid)):
				list.append(cid)
		ai["neighbours"] = list
	return ai["neighbours"]


## Called from the sector batch after the country's sector step.
static func step_country(w: WorldState, c: CountryState, month_index: int) -> Array:
	var ai: Dictionary = c.sectors.get("ai", {})
	if ai.is_empty():
		return []
	var period := tier_period(w, c)
	if month_index - int(ai.get("last_eval_month", -99)) < period:
		return []
	var t0 := Time.get_ticks_usec()
	ai["last_eval_month"] = month_index
	var needs := analyse(w, c)
	ai["needs"] = needs
	_update_plan(ai, needs, c, month_index)
	var weights := objective_weights(c, ai)
	var options := candidates(w, c, needs)
	var scored: Array = []
	for o in options:
		var u := utility(o, weights, needs)
		if u >= MIN_UTILITY and _allowed(ai, o, month_index):
			scored.append([u, o])
	scored.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
	var done: Array = []
	for s in scored:
		if done.size() >= MAX_ACTIONS:
			break
		var o: Dictionary = s[1]
		if _contradicts_any(done, o):
			continue
		var r := _execute(w, c, o)
		if r.get("ok", false):
			_remember(ai, o, float(s[0]), month_index)
			done.append(o)
			SimDiagnostics.count("ai.decision")
		else:
			SimDiagnostics.count("ai.rejected")
	ai["decisions"] = int(ai.get("decisions", 0)) + done.size()
	SimDiagnostics.record("ai_country", Time.get_ticks_usec() - t0, 1)
	return done


# --- 1. Analysis ----------------------------------------------------------------------------
static func analyse(w: WorldState, c: CountryState) -> Dictionary:
	var energy: Dictionary = c.sectors["energy"]
	var ind: Dictionary = c.sectors["industry"]
	var meta: Dictionary = c.sectors["meta"]
	var soc: Dictionary = c.sectors["society"]
	var sec: Dictionary = c.sectors["security"]
	var stress := maxf(0.0, c.risk_premium - c.reference_risk_premium)
	var over := maxf(0.0, c.debt_ratio() - c.debt_tolerance)
	var threat := threat_level(w, c)
	var infl: Dictionary = w.globals.get("diplomacy", {}).get("influence", {})
	var my_infl := float(infl.get(c.id, 0.0))
	var region_max := 0.0
	for cid in infl:
		var o := w.country(str(cid))
		if o != null and o.region == c.region:
			region_max = maxf(region_max, float(infl[cid]))
	var input_short := 0.0
	for iid in ["steel", "chemicals", "electronics", "food_processing", "fertilizers"]:
		if ind.has(iid):
			input_short = maxf(input_short, 1.0 - float(ind[iid].get("input_avail", 1.0)))
	var election_pressure := 0.0
	if c.has_elections() and c.months_to_election <= 18:
		election_pressure = clampf((0.5 - c.approval) * 3.0 + (18.0 - c.months_to_election) / 36.0, 0.0, 1.0)
	return {
		"growth": clampf(-c.output_gap * 12.0 + maxf(0.0, c.potential_growth - c.growth_yoy) * 10.0, 0.0, 1.0),
		"fiscal_stability": clampf(stress * 15.0 + over * 3.0 + (1.0 if c.in_default else 0.0), 0.0, 1.0),
		"low_inflation": clampf((c.inflation - c.inflation_target) * 8.0, 0.0, 1.0),
		"energy_security": clampf(c.energy_shortage * 8.0 + maxf(0.0, 0.15 - float(energy.get("reserve_margin", 0.2))) * 3.0
			+ maxf(0.0, 0.7 - float(energy.get("security", 0.8))), 0.0, 1.0),
		"industrial_development": clampf(maxf(0.0, 1.0 - float(meta.get("industry_index", 1.0))) * 4.0 + input_short + 0.15, 0.0, 1.0),
		"poverty_reduction": clampf(c.poverty * 1.5 + (1.0 - float(soc.get("food_security", 1.0))) * 2.0, 0.0, 1.0),
		"reelection": election_pressure,
		"regional_influence": clampf(1.0 - my_infl / maxf(region_max, 1e-6), 0.0, 1.0) * 0.6,
		"national_security": clampf(threat + float(sec.get("crime", 0.3)) * 0.3, 0.0, 1.0),
	}


## 0..1: hostile neighbours, active conflicts involving the country, military gap.
static func threat_level(w: WorldState, c: CountryState) -> float:
	var t := 0.0
	for cf in w.globals.get("conflicts", []):
		if c.id in [cf["a"], cf["b"]]:
			t += 0.8
	var my_power := float(c.sectors["military"].get("power", 1.0))
	for cid in neighbours(w, c):
		var rel := w.relation(c.id, str(cid))
		if rel > -40.0:
			continue
		var o := w.country(str(cid))
		var ratio := float(o.sectors["military"].get("power", 1.0)) / maxf(my_power, 1e-6)
		t += clampf((-rel - 40.0) / 60.0, 0.0, 1.0) * clampf(ratio, 0.2, 2.0) * 0.3
	return clampf(t, 0.0, 1.0)


# --- 2. Plan and weights --------------------------------------------------------------------
static func _update_plan(ai: Dictionary, needs: Dictionary, c: CountryState, month_index: int) -> void:
	var plan: Dictionary = ai.get("plan", {})
	var crisis := float(needs["fiscal_stability"]) > 0.6 or float(needs["energy_security"]) > 0.6 or float(needs["national_security"]) > 0.7
	if plan.is_empty() or month_index >= int(plan.get("until", 0)) or (crisis and not plan.get("crisis", false)):
		var pers: Dictionary = SectorCatalog.PERSONALITIES.get(c.personality, SectorCatalog.PERSONALITIES["pragmatic"])
		var best := ""
		var best_v := -1.0
		for o in SectorCatalog.OBJECTIVES:
			var v := float(needs[o]) * float(pers.get(o, 1.0))
			if v > best_v:
				best_v = v
				best = o
		plan = {"goal": best, "since": month_index, "until": month_index + (6 if crisis else 24), "crisis": crisis}
	ai["plan"] = plan


static func objective_weights(c: CountryState, ai: Dictionary) -> Dictionary:
	var pers: Dictionary = SectorCatalog.PERSONALITIES.get(c.personality, SectorCatalog.PERSONALITIES["pragmatic"])
	var wts := {}
	var goal := str(ai.get("plan", {}).get("goal", ""))
	for o in SectorCatalog.OBJECTIVES:
		wts[o] = float(pers.get(o, 1.0)) * (1.3 if o == goal else 1.0)
	return wts


# --- 3. Candidates and utility --------------------------------------------------------------
## Candidate: {action, params, benefits {objective: 0..1}, confidence, cost_ratio, risk, tag, cooldown}
static func candidates(w: WorldState, c: CountryState, needs: Dictionary) -> Array:
	var out: Array = []
	var g := w.globals
	var fiscal_room := 1.0 - float(needs["fiscal_stability"])
	var energy: Dictionary = c.sectors["energy"]
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	# Energy: new capacity when margins are thin; rationing in a shortage.
	if float(needs["energy_security"]) > 0.15:
		var src := _preferred_source(c)
		var margin := float(energy.get("reserve_margin", 0.2))
		# Thin firm capacity (F10 audit): wind and solar count for only 15% of
		# their size in the reserve margin, so building them never closed a
		# margin of -37% and blackouts dragged output for decades. Build
		# dispatchable capacity, and more of it, until the margin recovers.
		if margin < 0.10:
			src = "gas"
		var gw := clampf(float(energy.get("demand", 10.0)) / 8760.0 * 1000.0 * (0.05 + 0.25 * clampf(0.10 - margin, 0.0, 0.4)), 0.05, 40.0)
		var q := InfrastructureEngine.quote(c, "power_plant", {"source": src, "units": gw}, g)
		if q.get("ok", false):
			out.append(_cand("infra.start", {"type": "power_plant", "source": src, "units": gw, "funding": "public" if fiscal_room > 0.5 else "ppp"},
				{"energy_security": 0.9, "growth": 0.2}, 0.8, float(q["annual_cost_ratio"]), 0.05, "", "energy_build", 12))
	if c.energy_shortage > 0.05 and float(energy.get("rationing", 0.0)) < 0.01:
		out.append(_cand("energy.rationing", {"share": minf(0.2, c.energy_shortage)}, {"energy_security": 0.6}, 0.9, 0.0, 0.25, "ration_on", "ration", 6))
	elif c.energy_shortage < 0.005 and float(energy.get("rationing", 0.0)) > 0.0:
		out.append(_cand("energy.rationing", {"share": 0.0}, {"growth": 0.4, "reelection": 0.3}, 0.9, 0.0, 0.0, "ration_off", "ration", 6))
	# Strategic oil stock when importing and prices are moderate.
	var oil: Dictionary = c.sectors["resources"].get("oil", {})
	if not oil.is_empty() and float(oil.get("prod", 0.0)) < float(oil.get("demand_ind", 0.0)) * 0.5 \
			and float(g["market"]["oil"]["price"]) / float(g["market"]["oil"]["ref"]) < 1.05 and float(oil.get("strategic_days", 0.0)) < 60.0:
		var days := float(oil.get("strategic_days", 0.0)) + 30.0
		var need := float(oil["demand_ind"]) + float(oil.get("demand_final", 0.0))
		var cost := need * 30.0 / 365.0 * float(g["market"]["oil"]["price"]) / 1e9
		out.append(_cand("resource.stock", {"resource": "oil", "days": days}, {"energy_security": 0.5}, 0.9, cost / gdp, 0.02, "", "stock_oil", 12))
	# Emergency purchases for scarce essentials.
	for rid in ["wheat", "rice", "corn", "natural_gas", "oil"]:
		var r: Dictionary = c.sectors["resources"].get(rid, {})
		if not r.is_empty() and float(r.get("avail", 1.0)) < 0.85:
			out.append(_cand("resource.emergency", {"resource": rid}, {"poverty_reduction": 0.4, "energy_security": 0.4, "low_inflation": 0.3},
				0.85, 0.001, 0.0, "", "emergency_" + rid, 3))
	# Industry: incentives where capacity is binding, modernization of the largest sector.
	var best_iid := ""
	var best_util := 0.0
	var big_iid := ""
	var big_cap := 0.0
	for iid in c.sectors["industry"]:
		var s: Dictionary = c.sectors["industry"][iid]
		if float(s["util"]) > best_util and float(s.get("input_avail", 1.0)) > 0.9 and float(s["incentive"]) <= 0.0:
			best_util = float(s["util"])
			best_iid = iid
		if float(s["cap"]) > big_cap:
			big_cap = float(s["cap"])
			big_iid = iid
	if best_iid != "" and best_util > 0.9:
		out.append(_cand("industry.incentive", {"industry": best_iid, "rate": 0.03}, {"industrial_development": 0.7, "growth": 0.3},
			0.7, 0.03 * float(c.sectors["industry"][best_iid]["output"]) / gdp, 0.05, "spend_more", "incentive", 24))
	if big_iid != "":
		var mcost := big_cap * 0.05 * 1.5
		out.append(_cand("industry.modernize", {"industry": big_iid, "level": 0.05}, {"industrial_development": 0.6, "growth": 0.3},
			0.75, mcost / gdp, 0.03, "", "modernize", 24))
	# Infrastructure for growth; social facilities for poverty.
	var road := InfrastructureEngine.quote(c, "road", {"units": clampf(gdp / 400.0, 0.5, 30.0)}, g)
	if road.get("ok", false):
		out.append(_cand("infra.start", {"type": "road", "units": clampf(gdp / 400.0, 0.5, 30.0), "funding": "public"},
			{"growth": 0.6, "industrial_development": 0.2, "reelection": 0.2}, 0.7, float(road["annual_cost_ratio"]), 0.08, "spend_more", "infra_growth", 18))
	var schools := clampf(c.population / 2e6, 5.0, 400.0)
	var sq := InfrastructureEngine.quote(c, "school", {"units": schools}, g)
	if sq.get("ok", false):
		out.append(_cand("infra.start", {"type": "school", "units": schools, "funding": "public"},
			{"poverty_reduction": 0.5, "growth": 0.2, "reelection": 0.3}, 0.75, float(sq["annual_cost_ratio"]), 0.02, "spend_more", "infra_social", 18))
	# Social program (sent to the legislature like any government).
	if float(needs["poverty_reduction"]) > 0.3 and c.sectors["society"]["programs"].size() < 3:
		var probe := {"type": "cash_transfer", "beneficiaries": 1.0, "monthly_value": 1.0, "income_max": "poor"}
		var elig := SocietyEngine.eligible(c, probe)
		var value := c.lcu_per_usd * c.gdp_usd_bn() * 1e9 / maxf(c.population, 1.0) / 12.0 * 0.06
		var params := {"type": "cash_transfer", "beneficiaries": floorf(elig * 0.5), "monthly_value": value, "income_max": "poor",
			"conditionality": "school_attendance", "indexation": "inflation", "funding": "debt" if fiscal_room > 0.6 else "cuts"}
		if elig > 1000.0:
			out.append(_cand("social.program", params, {"poverty_reduction": 0.9, "reelection": 0.5},
				0.75, SocietyEngine.cost_ratio(c, params), 0.05, "spend_more", "social", 36))
	# Security and institutions.
	var sec: Dictionary = c.sectors["security"]
	if float(sec.get("corruption", 0.0)) > 0.5:
		out.append(_cand("sec.action", {"key": "anti_corruption"}, {"fiscal_stability": 0.3, "reelection": 0.3, "growth": 0.2},
			0.7, 0.0004, 0.05, "", "sec_corruption", 24))
	if float(sec.get("crime", 0.0)) > 0.5:
		out.append(_cand("sec.action", {"key": "police_training"}, {"national_security": 0.5, "reelection": 0.3},
			0.75, 0.0008, 0.02, "", "sec_crime", 12))
	# Technology: next affordable research when nothing is running.
	var tech: Dictionary = c.sectors["tech"]
	if str(tech.get("current", "")) == "":
		for tid in SectorCatalog.TECHS:
			if TechEngine.can_research(c, tid).get("ok", false):
				var cat := str(SectorCatalog.TECHS[tid].get("cat", ""))
				var ben := {"growth": 0.4, "industrial_development": 0.4}
				if cat in ["energy", "environment"]:
					ben["energy_security"] = 0.4
				if cat in ["defense", "space", "cyber"]:
					ben["national_security"] = 0.5
				out.append(_cand("tech.research", {"id": tid}, ben, 0.6, 0.0, 0.02, "", "research", 1))
				break
	# Defense: modernize under threat; mobilize only under real threat.
	var mil: Dictionary = c.sectors["military"]
	if float(needs["national_security"]) > 0.35:
		out.append(_cand("mil.modernize", {"level": 0.05}, {"national_security": 0.7}, 0.7, float(mil["budget"]) * 0.025 / gdp, 0.05, "", "mil_modern", 24))
	if float(needs["national_security"]) > 0.7 and not bool(mil.get("mobilized", false)):
		out.append(_cand("mil.mobilize", {"on": true}, {"national_security": 0.8}, 0.6, 0.002, 0.3, "mobilize", "mobilize", 12))
	elif float(needs["national_security"]) < 0.2 and bool(mil.get("mobilized", false)):
		out.append(_cand("mil.mobilize", {"on": false}, {"growth": 0.3, "fiscal_stability": 0.3}, 0.8, 0.0, 0.0, "demobilize", "mobilize", 12))
	# Diplomacy: trade deals with main partners, organizations, aid.
	_diplomacy_candidates(w, c, out)
	# Environment: carbon pricing for green-minded governments with room.
	if c.personality == "environmentalist" and float(c.sectors["environment"].get("carbon_tax", 0.0)) < 30.0:
		out.append(_cand("env.policy", {"key": "carbon_tax", "value": float(c.sectors["environment"].get("carbon_tax", 0.0)) + 10.0},
			{"fiscal_stability": 0.3, "energy_security": 0.2}, 0.7, 0.0, 0.15, "", "carbon", 24))
	return out


static func _diplomacy_candidates(w: WorldState, c: CountryState, out: Array) -> void:
	var d: Dictionary = w.globals.get("diplomacy", {})
	var partners: Dictionary = d.get("partners", {}).get(c.id, {})
	var has_deal := {}
	for t in d.get("treaties", []):
		if c.id in t["members"] and str(t["type"]) == "trade_agreement":
			for m in t["members"]:
				has_deal[m] = true
	var best := ""
	var best_s := 0.0
	for p in partners:
		if has_deal.has(p) or DiplomacyEngine.cooldown_left(w, c.id, str(p), "negotiate_trade") > 0:
			continue
		var s := float(partners[p]) * (1.0 + w.relation(c.id, str(p)) / 100.0)
		if s > best_s:
			best_s = s
			best = str(p)
	if best != "" and w.relation(c.id, best) > 0.0:
		out.append(_cand("dip.act", {"action": "negotiate_trade", "target": best}, {"growth": 0.5, "regional_influence": 0.4},
			clampf(DiplomacyEngine.acceptance(w, c.id, best, "trade_agreement"), 0.1, 1.0), 0.0, 0.02, "", "trade_" + best, 12))
	# Humanitarian aid to a country in conflict (influence), only for richer countries.
	if c.gdp_usd_bn() > 300.0:
		for cf in w.globals.get("conflicts", []):
			var victim := str(cf["b"])
			if victim != c.id and w.relation(c.id, victim) > 0.0:
				var amount := c.gdp_usd_bn() * 0.0003
				out.append(_cand("dip.act", {"action": "humanitarian_aid", "target": victim, "amount": amount},
					{"regional_influence": 0.6}, 0.9, amount / c.gdp_usd_bn(), 0.0, "", "aid_" + victim, 12))
				break
	# Sanctions: only against very hostile states and never against main partners.
	for cid in neighbours(w, c) + SectorCatalog.UNSC_PERMANENT:
		if cid == c.id or partners.has(cid):
			continue
		if w.relation(c.id, cid) < -70.0 and not d.get("sanctions", {}).has(c.id + ">" + cid):
			out.append(_cand("dip.act", {"action": "apply_sanctions", "target": cid, "severity": 0.4},
				{"national_security": 0.4, "regional_influence": 0.3}, 0.5, 0.0, 0.35, "", "sanction_" + cid, 24))
			break


static func _preferred_source(c: CountryState) -> String:
	var res: Dictionary = c.sectors["resources"]
	if c.personality == "environmentalist":
		return "solar" if absf(c.lat) < 40.0 else "wind"
	if float(res.get("natural_gas", {}).get("prod", 0.0)) > float(res.get("natural_gas", {}).get("demand_ind", 0.0)):
		return "gas"
	if float(res.get("coal", {}).get("prod", 0.0)) > float(res.get("coal", {}).get("demand_ind", 0.0)) and c.personality in ["nationalist", "developmentalist"]:
		return "coal"
	return "solar" if absf(c.lat) < 45.0 else "wind"


static func _cand(action: String, params: Dictionary, benefits: Dictionary, confidence: float, cost_ratio: float,
		risk: float, tag: String, cooldown_key: String, cooldown: int) -> Dictionary:
	return {"action": action, "params": params, "benefits": benefits, "confidence": confidence,
		"cost_ratio": cost_ratio, "risk": risk, "tag": tag, "key": cooldown_key, "cooldown": cooldown}


## utilidade = Σ beneficio·peso·necessidade·confianca − custo − risco, in 0..1.
static func utility(o: Dictionary, weights: Dictionary, needs: Dictionary) -> float:
	var gain := 0.0
	var ben: Dictionary = o["benefits"]
	for k in ben:
		gain += float(ben[k]) * float(weights.get(k, 1.0)) * float(needs.get(k, 0.0))
	gain *= float(o["confidence"])
	var fiscal_w := float(weights.get("fiscal_stability", 1.0)) * (0.5 + float(needs.get("fiscal_stability", 0.0)))
	var cost := float(o["cost_ratio"]) * 40.0 * fiscal_w
	var risk := float(o["risk"])
	return clampf((gain - cost - risk) / 1.5, 0.0, 1.0)


# --- 4. Limits, memory and execution --------------------------------------------------------
static func _allowed(ai: Dictionary, o: Dictionary, month_index: int) -> bool:
	if int(ai.get("cooldowns", {}).get(str(o["key"]), -1)) > month_index:
		return false
	var tag := str(o["tag"])
	if tag != "" and CONTRADICTIONS.has(tag):
		var opposite: String = CONTRADICTIONS[tag]
		for m in ai.get("memory", []):
			if str(m.get("tag", "")) == opposite and month_index - int(m["month"]) < 12:
				return false
	return true


static func _contradicts_any(done: Array, o: Dictionary) -> bool:
	var tag := str(o["tag"])
	for d in done:
		if tag != "" and CONTRADICTIONS.get(tag, "") == str(d["tag"]):
			return true
		if str(d["key"]) == str(o["key"]):
			return true
	return false


static func _remember(ai: Dictionary, o: Dictionary, u: float, month_index: int) -> void:
	ai["cooldowns"][str(o["key"])] = month_index + int(o["cooldown"])
	ai["memory"].append({"month": month_index, "action": o["action"], "tag": o["tag"], "key": o["key"], "utility": snappedf(u, 0.001)})
	while ai["memory"].size() > MEMORY:
		ai["memory"].pop_front()


static func _execute(w: WorldState, c: CountryState, o: Dictionary) -> Dictionary:
	if str(o["action"]) == "social.program":
		var r := SocietyEngine.make_program(c, o["params"])
		if not r["ok"]:
			return r
		LegislativeEngine.submit(w, c.id, "social_program", "", {"social_program": o["params"]})
		return {"ok": true}
	return ActionService.perform(w, c.id, str(o["action"]), o["params"], w.rng)
