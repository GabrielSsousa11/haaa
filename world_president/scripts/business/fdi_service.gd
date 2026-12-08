class_name FdiService
extends RefCounted
## Foreign direct investment, negotiations and fiscal evaluation of
## incentives (sections 5.10 and 5.11).
##
## A proposal is always a real plant of the simulation: when the player
## accepts, a factory project with foreign funding starts in
## InfrastructureEngine (construction time, capacity and macro effects are
## the existing ones), and the company records the plant.
##
## VPL_fiscal = soma(fluxo_fiscal_incremental_t / (1 + taxa_desconto)^t)
## The incremental flow counts extra tax revenue from the plant's value added,
## minus revenue given up, public infrastructure, its maintenance,
## administration and the expected cost of non-compliance. It is compared
## with the scenario without incentive: the investment might happen anyway
## (deadweight), so that part is not counted as a benefit of the incentive.

const MAX_OPEN := 3
const HORIZON_YEARS := 15
const ROUNDS := 3


static func _biz(w: WorldState) -> Dictionary:
	return BusinessEngine.ensure(w)


static func proposals(w: WorldState, only_open: bool = false) -> Array:
	var out: Array = []
	for p in _biz(w).get("proposals", []):
		if not only_open or p["status"] == "open":
			out.append(p)
	return out


static func proposal(w: WorldState, id: String) -> Dictionary:
	for p in _biz(w).get("proposals", []):
		if str(p["id"]) == id:
			return p
	return {}


## Industry a sector would build in a country (factory projects only exist
## for industries of the catalogue).
static func industry_for(sector_id: String) -> String:
	for d in BusinessCatalog.sector(sector_id).get("drivers", []):
		var s := str(d)
		if s.begins_with("industry:") and SectorCatalog.INDUSTRIES.has(s.substr(9)):
			return s.substr(9)
	return ""


# --- Building a proposal -----------------------------------------------------------------------
static func build_proposal(w: WorldState, co: Dictionary, cid: String, rng: SimRng) -> Dictionary:
	var c := w.country(cid)
	var iid := industry_for(co["sector"])
	if c == null or iid == "" or c.sectors.is_empty():
		return {}
	var sp := BusinessCatalog.sector(co["sector"])
	var unit := InfrastructureEngine.unit_cost(c, "factory", {}, w.globals)
	var invest := clampf(float(co["rev"]) * rng.range_f(0.02, 0.06), 0.15, 12.0)
	var cap_add := invest / maxf(unit, 1e-6)
	var q := InfrastructureEngine.quote(c, "factory", {"industry": iid, "units": cap_add, "funding": "foreign"}, w.globals)
	var months := int(q.get("months", 36))
	var spec: Dictionary = SectorCatalog.INDUSTRIES[iid]
	var jobs := cap_add * float(spec.get("labour", 2.0))
	var attr := InvestmentClimate.score_for_sector(c, w.globals, co["sector"])
	var holiday := clampf(0.25 + (60.0 - attr) / 100.0 + rng.range_f(-0.1, 0.1), 0.0, 1.0)
	if attr > 75.0:
		holiday = clampf(rng.range_f(0.0, 0.2), 0.0, 1.0)
	var years := 5 + rng.int_range(0, 5)
	var ld := float(sp.get("logistic_dep", 0.4))
	var energy_score := float(InvestmentClimate.components(c, w.globals)["energy"])
	var risks: Array = []
	if energy_score < 0.5:
		risks.append("energy")
	if ld > 0.5 and float(InvestmentClimate.components(c, w.globals)["logistics"]) < 0.55:
		risks.append("logistics")
	if float(co["distress"]) > 0.4:
		risks.append("company_finances")
	if c.stability < 0.5:
		risks.append("politics")
	if float(sp.get("import_dep", 0.3)) > 0.35:
		risks.append("imports")
	var p := {
		"id": "P%d" % int(_biz(w)["next_proposal"]), "kind": "fdi", "status": "open", "round": 0,
		"company": co["id"], "company_name": co["name"], "origin": co["country"], "country": cid, "sector": co["sector"],
		"industry": iid, "invest": invest, "cap_add": cap_add, "months": months, "jobs_direct": jobs,
		"jobs_indirect": jobs * 1.5, "energy_need": cap_add * float(spec.get("energy", 0.1)),
		"logistics": "high" if ld > 0.55 else ("medium" if ld > 0.3 else "low"),
		"infra_public": invest * (0.08 * ld + 0.1 * (1.0 - energy_score)),
		"incentive": {"tax_holiday": holiday, "years": years},
		"asked": {"tax_holiday": holiday, "years": years},
		"obligations": {"jobs_min": jobs * 0.8, "invest_min": invest, "tech_transfer": false},
		"risks": risks, "created_day": w.day_index, "expires_day": w.day_index + 180,
		"history": [], "simulated": co["kind"] == "real",
	}
	_biz(w)["next_proposal"] = int(_biz(w)["next_proposal"]) + 1
	p["fiscal"] = fiscal_npv(w, p)
	p["p_accept"] = acceptance(w, p)
	return p


# --- Fiscal evaluation (5.11) ------------------------------------------------------------------
static func _project_numbers(w: WorldState, p: Dictionary) -> Dictionary:
	var c := w.country(p["country"])
	var co := BusinessEngine.company(w, p["company"])
	var sp := BusinessCatalog.sector(p["sector"])
	var revenue := float(p["cap_add"]) * 0.85 * BusinessCatalog.usd_price(c)
	var margin := float(sp.get("margin", 0.06))
	if not co.is_empty() and float(co["rev"]) > 0.0:
		margin = clampf(float(co["ni"]) / float(co["rev"]), 0.02, 0.3)
	var t_c := BusinessEngine.effective_tax(c)
	var pretax := revenue * margin / (1.0 - t_c)
	return {"revenue": revenue, "pretax": pretax, "corp_tax": pretax * t_c, "va": revenue * float(sp.get("va", 0.35)),
		"tax_take": c.revenue_ratio(), "t_c": t_c}


static func deadweight(w: WorldState, p: Dictionary) -> float:
	var c := w.country(p["country"])
	return clampf(InvestmentClimate.score_for_sector(c, w.globals, p["sector"]) / 100.0 * 0.8, 0.1, 0.8)


static func fiscal_npv(w: WorldState, p: Dictionary) -> Dictionary:
	var c := w.country(p["country"])
	var n := _project_numbers(w, p)
	var rate := maxf(c.avg_debt_rate, 0.03)
	var build := maxf(float(p["months"]) / 12.0, 0.5)
	var hol := float(p["incentive"]["tax_holiday"])
	var years := int(p["incentive"]["years"])
	var jobs_ratio := float(p["obligations"]["jobs_min"]) / maxf(float(p["jobs_direct"]), 1e-6)
	var breach := clampf(0.08 + 0.3 * maxf(jobs_ratio - 0.8, 0.0) + 0.3 * float(BusinessEngine.company(w, p["company"]).get("distress", 0.0)), 0.02, 0.8)
	var infra := float(p["infra_public"])
	var pv_tax := 0.0
	var pv_ren := 0.0
	var pv_infra := 0.0
	var pv_admin := 0.0
	for t in range(1, HORIZON_YEARS + 1):
		var df := pow(1.0 + rate, -float(t))
		var op_share := clampf(float(t) - build, 0.0, 1.0)  # share of year t in operation
		pv_tax += op_share * float(n["va"]) * float(n["tax_take"]) * (1.0 - 0.2 * breach) * df
		var op_year := float(t) - build
		if op_year > 0.0 and op_year <= float(years) + 1.0:
			pv_ren += op_share * hol * float(n["corp_tax"]) * df
			pv_admin += 0.002 * float(p["invest"]) * df
		if float(t) <= ceilf(build):
			pv_infra += infra / ceilf(build) * df
		else:
			pv_infra += infra * 0.02 * df
	var base := pv_tax - pv_infra - pv_admin
	var d := deadweight(w, p)
	var with_deal := base - pv_ren
	var without := d * (pv_tax - pv_infra)
	return {"npv_with": with_deal, "npv_without": without, "incremental": with_deal - without, "deadweight": d,
		"pv_tax": pv_tax, "pv_renuncia": pv_ren, "pv_infra": pv_infra, "pv_admin": pv_admin, "rate": rate,
		"breach": breach, "annual_renuncia": hol * float(n["corp_tax"]), "annual_tax": float(n["va"]) * float(n["tax_take"])}


# --- Company side of the negotiation -------------------------------------------------------------
## Probability that the company accepts the current terms: its project value
## under these terms against its best alternative elsewhere.
static func acceptance(w: WorldState, p: Dictionary) -> float:
	var co := BusinessEngine.company(w, p["company"])
	if co.is_empty() or co["status"] == "bankrupt":
		return 0.0
	if str(p.get("kind", "fdi")) != "fdi":
		return clampf(0.95 - 0.5 * float(co.get("distress", 0.0)), 0.03, 0.97)
	var c := w.country(p["country"])
	var hq := w.country(co["country"])
	var n := _project_numbers(w, p)
	var k := BusinessDecisionEngine.wacc(w, co, hq)
	var build := maxf(float(p["months"]) / 12.0, 0.5)
	var after_tax := float(n["pretax"]) - float(n["corp_tax"])
	var value := 0.0
	var value_alt := 0.0
	var attr := InvestmentClimate.score_for_sector(c, w.globals, p["sector"])
	var alt := BusinessDecisionEngine._best_destination(w, co)
	var attr_alt := float(alt[0]) if not alt.is_empty() and str(alt[1]) != p["country"] else attr * 0.9
	for t in range(1, HORIZON_YEARS + 1):
		var df := pow(1.0 + k, -float(t))
		var op_share := clampf(float(t) - build, 0.0, 1.0)
		var saved := 0.0
		if float(t) - build > 0.0 and float(t) - build <= float(p["incentive"]["years"]) + 1.0:
			saved = float(p["incentive"]["tax_holiday"]) * float(n["corp_tax"])
		value += op_share * (after_tax + saved) * df
		value_alt += op_share * after_tax * (attr_alt / maxf(attr, 1.0)) * df
	# Obligations: extra jobs above the efficient level, more investment, technology transfer.
	var ob: Dictionary = p["obligations"]
	var extra_jobs := maxf(float(ob["jobs_min"]) - float(p["jobs_direct"]), 0.0)
	var wage := float(co.get("wage", 0.02))
	var ob_cost := extra_jobs * wage * 6.0 + maxf(float(ob["invest_min"]) - float(p["invest"]), 0.0) \
		+ (0.03 * float(p["invest"]) + 0.05 * value if bool(ob["tech_transfer"]) else 0.0)
	var npv := value - float(p["invest"]) - ob_cost
	var npv_alt := value_alt - float(p["invest"])
	var z := (npv - npv_alt) / maxf(0.15 * float(p["invest"]), 1e-6)
	return clampf(1.0 / (1.0 + exp(-z)), 0.03, 0.97)


static func tech_transfer_allowed(p: Dictionary) -> bool:
	return p["origin"] != p["country"] and str(BusinessCatalog.sector(p["sector"]).get("profile", "")) in ["tech", "tech_manufacturing", "manufacturing_export"]


# --- Player responses ----------------------------------------------------------------------------
## action: accept | reject | counter | revise. `terms` (counter): tax_holiday,
## years, jobs_min, invest_min, tech_transfer. Returns {"ok", "result", ...}.
static func respond(w: WorldState, id: String, action: String, terms: Dictionary = {}) -> Dictionary:
	var p := proposal(w, id)
	if p.is_empty() or p["status"] != "open":
		return {"ok": false}
	var rng := SimRng.new(absi(("%d|%s|%d|%s" % [w.seed_value, id, int(p["round"]), action]).hash()) + 1)
	p["history"].append({"day": w.day_index, "action": action, "terms": terms.duplicate()})
	match action:
		"reject":
			p["status"] = "rejected"
			return {"ok": true, "result": "rejected"}
		"accept":
			# The company offered these terms; it only withdraws if its own
			# situation changed (small chance, higher when in distress).
			var co := BusinessEngine.company(w, p["company"])
			if co.is_empty() or str(co.get("status", "")) == "bankrupt":
				# The company failed while the proposal was open: nothing to sign.
				p["status"] = "withdrawn"
				return {"ok": true, "result": "withdrawn"}
			# Incentive and rescue requests come from the company itself and
			# carry no project terms to value (no cap_add, months or obligations).
			var keep := 0.95 - 0.5 * float(co.get("distress", 0.0)) if p["kind"] != "fdi" or int(p["round"]) == 0 else acceptance(w, p)
			if rng.chance(keep):
				return _execute(w, p)
			p["status"] = "withdrawn"
			return {"ok": true, "result": "withdrawn"}
		"counter":
			var ob: Dictionary = p["obligations"]
			var inc: Dictionary = p["incentive"]
			if terms.has("tax_holiday"):
				inc["tax_holiday"] = clampf(float(terms["tax_holiday"]), 0.0, 1.0)
			if terms.has("years"):
				inc["years"] = clampi(int(terms["years"]), 0, 15)
			if terms.has("jobs_min"):
				ob["jobs_min"] = maxf(float(terms["jobs_min"]), 0.0)
			if terms.has("invest_min"):
				ob["invest_min"] = maxf(float(terms["invest_min"]), 0.0)
			if terms.has("tech_transfer"):
				ob["tech_transfer"] = bool(terms["tech_transfer"]) and tech_transfer_allowed(p)
			p["round"] = int(p["round"]) + 1
			p["fiscal"] = fiscal_npv(w, p)
			var pa := acceptance(w, p)
			p["p_accept"] = pa
			if rng.chance(pa):
				return _execute(w, p)
			if int(p["round"]) >= ROUNDS or rng.chance(0.35):
				p["status"] = "withdrawn"
				return {"ok": true, "result": "withdrawn"}
			# The company keeps negotiating: back to its own terms.
			inc["tax_holiday"] = p["asked"]["tax_holiday"]
			inc["years"] = p["asked"]["years"]
			p["fiscal"] = fiscal_npv(w, p)
			p["p_accept"] = acceptance(w, p)
			return {"ok": true, "result": "refused_counter"}
		"revise":
			p["round"] = int(p["round"]) + 1
			if rng.chance(0.55):
				var inc2: Dictionary = p["incentive"]
				inc2["tax_holiday"] = float(inc2["tax_holiday"]) * 0.7
				inc2["years"] = maxi(int(inc2["years"]) - 1, 0)
				p["asked"] = inc2.duplicate()
				p["fiscal"] = fiscal_npv(w, p)
				p["p_accept"] = acceptance(w, p)
				return {"ok": true, "result": "revised"}
			if int(p["round"]) >= ROUNDS:
				p["status"] = "withdrawn"
				return {"ok": true, "result": "withdrawn"}
			return {"ok": true, "result": "kept"}
	return {"ok": false}


static func _execute(w: WorldState, p: Dictionary) -> Dictionary:
	match str(p["kind"]):
		"incentive":
			var c := w.country(p["country"])
			IndustryEngine.set_incentive(c, p["industry"], maxf(float(c.sectors["industry"][p["industry"]]["incentive"]), float(p["rate"])))
			var co := BusinessEngine.company(w, p["company"])
			co["growth_capex"] = float(co.get("growth_capex", 0.0)) + float(co["rev"]) * 0.02
			p["status"] = "accepted"
			return {"ok": true, "result": "accepted"}
		"rescue":
			var r := BusinessEngine.inject_capital(w, p["company"], float(p["invest"]))
			p["status"] = "accepted" if r.get("ok", false) else "rejected"
			var co2 := BusinessEngine.company(w, p["company"])
			co2["distress_months"] = 0
			return {"ok": true, "result": p["status"]}
	var c2 := w.country(p["country"])
	var co3 := BusinessEngine.company(w, p["company"])
	var start := InfrastructureEngine.start_project(c2, "factory",
		{"industry": p["industry"], "units": p["cap_add"], "funding": "foreign", "name": str(p["company_name"])}, w.globals)
	if not start.get("ok", false):
		p["status"] = "withdrawn"
		return {"ok": true, "result": "withdrawn", "error": start.get("error", "")}
	p["status"] = "accepted"
	p["project_id"] = start["id"]
	co3["plants"].append({"country": p["country"], "driver": "industry:" + str(p["industry"]), "invest": p["invest"],
		"cap_add": p["cap_add"] * BusinessCatalog.usd_price(c2), "months_left": p["months"], "months_total": p["months"], "proposal": p["id"]})
	var biz := _biz(w)
	if float(p["incentive"]["tax_holiday"]) > 0.0 and int(p["incentive"]["years"]) > 0:
		biz["incentives"].append({"id": p["id"], "country": p["country"], "company": p["company"],
			"annual_cost": float(p["fiscal"]["annual_renuncia"]), "months_left": int(p["incentive"]["years"]) * 12,
			"active": false, "starts_in": p["months"], "paid": 0.0})
	if not biz.has("contracts"):
		biz["contracts"] = []
	biz["contracts"].append({"id": p["id"], "country": p["country"], "company": p["company"], "check_in": int(p["months"]) + 6,
		"jobs_min": p["obligations"]["jobs_min"], "invest_min": p["obligations"]["invest_min"],
		"tech_transfer": p["obligations"]["tech_transfer"], "status": "running"})
	w.add_action_log({"type": "business", "action": "fdi_accept", "company": p["company"], "value": p["invest"]})
	if str(p["country"]) == w.player_id:
		w.add_news({"type": "business", "key": "biz.news_fdi_accepted", "country": str(p["country"]), "severity": "good",
			"args": {"company": str(p["company_name"]), "invest": float(p["invest"]), "jobs": float(p.get("jobs_direct", 0.0)) * 1000.0}})
	DomainEvents.emit_w(w, "company_investment_approved", {"proposal": str(p["id"]), "company": str(p["company"]),
		"country": str(p["country"]), "invest_usd_bn": float(p["invest"]), "project": str(p["project_id"])})
	return {"ok": true, "result": "accepted"}


# --- Monthly: new proposals, expiry, contracts -------------------------------------------------
static func step_month(w: WorldState, rng: SimRng) -> Array:
	var biz := _biz(w)
	var notes: Array = []
	for p in biz["proposals"]:
		if p["status"] == "open" and w.day_index > int(p["expires_day"]):
			p["status"] = "expired"
	# Keep the list bounded (closed proposals older than ~3 years go).
	biz["proposals"] = biz["proposals"].filter(func(p: Dictionary) -> bool:
		return p["status"] == "open" or w.day_index - int(p["created_day"]) < 1100)
	var open_n := proposals(w, true).size()
	var pc := w.player()
	if pc != null and open_n < MAX_OPEN:
		var attr := InvestmentClimate.score(pc, w.globals)
		if rng.chance(0.04 + 0.16 * attr / 100.0):
			var co := _candidate(w, rng)
			if not co.is_empty():
				var prop := build_proposal(w, co, w.player_id, rng)
				if not prop.is_empty():
					biz["proposals"].append(prop)
					notes.append(_proposal_note(prop))
	notes.append_array(_contracts(w, rng))
	for inc in biz["incentives"]:
		if not bool(inc["active"]):
			inc["starts_in"] = int(inc["starts_in"]) - 1
			if int(inc["starts_in"]) <= 0:
				inc["active"] = true
		else:
			inc["paid"] = float(inc["paid"]) + float(inc["annual_cost"]) / 12.0
	biz["incentives"] = biz["incentives"].filter(func(i: Dictionary) -> bool: return int(i["months_left"]) > 0)
	return notes


static func _proposal_note(p: Dictionary) -> Dictionary:
	return {"type": "business", "key": "biz.proposal_" + str(p["kind"]), "country": p["country"], "severity": "info",
		"args": {"company": p["company_name"], "company_id": p["company"], "invest": p["invest"], "jobs": float(p["jobs_direct"]) * 1000.0,
			"proposal": p["id"], "simulated": p.get("simulated", false)}}


## A foreign company that could build in the player's country.
static func _candidate(w: WorldState, rng: SimRng) -> Dictionary:
	var biz := _biz(w)
	var pc := w.player()
	var weights: Array = []
	var ids: Array = []
	var busy := {}
	for p in proposals(w, true):
		busy[p["company"]] = true
	for id in biz["order"]:
		var co: Dictionary = biz["companies"][id]
		if co["country"] == w.player_id or co["status"] != "active" or co["model"] != "industrial" or busy.has(id):
			continue
		if industry_for(co["sector"]) == "" or float(co["rev"]) < 0.5:
			continue
		var a := InvestmentClimate.score_for_sector(pc, w.globals, co["sector"])
		weights.append(sqrt(float(co["rev"])) * pow(a / 100.0, 2.0))
		ids.append(id)
	var i := rng.pick_weighted(weights)
	return biz["companies"][ids[i]] if i >= 0 else {}


## Decision engine wants a plant in `target`. Player's country: a proposal.
## Another country: its government accepts with a probability that follows
## its attractiveness, and the plant starts there.
static func company_plans_plant(w: WorldState, co: Dictionary, target: String, transfer: bool, rng: SimRng) -> Array:
	if target == w.player_id and co["country"] != w.player_id:
		if proposals(w, true).size() >= MAX_OPEN:
			return []
		for p in proposals(w, true):
			if p["company"] == co["id"]:
				return []
		var prop := build_proposal(w, co, target, rng)
		if prop.is_empty():
			return []
		_biz(w)["proposals"].append(prop)
		return [_proposal_note(prop)]
	var c := w.country(target)
	var iid := industry_for(co["sector"])
	if c == null or iid == "" or c.sectors.is_empty():
		return []
	if not rng.chance(InvestmentClimate.score_for_sector(c, w.globals, co["sector"]) / 100.0):
		return []
	var unit := InfrastructureEngine.unit_cost(c, "factory", {}, w.globals)
	var invest := clampf(float(co["rev"]) * 0.04, 0.1, 10.0)
	if invest > BusinessDecisionEngine.funding_room(co):
		return []
	var units := invest / maxf(unit, 1e-6)
	var start := InfrastructureEngine.start_project(c, "factory", {"industry": iid, "units": units, "funding": "foreign" if target != co["country"] else "ppp", "name": str(co["name"])}, w.globals)
	if not start.get("ok", false):
		return []
	var months := int(start["quote"]["months"])
	co["plants"].append({"country": target, "driver": "industry:" + iid, "invest": invest, "cap_add": units * BusinessCatalog.usd_price(c),
		"months_left": months, "months_total": months, "proposal": ""})
	var notes: Array = []
	if transfer and target != co["country"]:
		notes.append_array(BusinessDecisionEngine.close_worst(w, co))
	return notes


static func _contracts(w: WorldState, rng: SimRng) -> Array:
	var biz := _biz(w)
	var notes: Array = []
	for k in biz.get("contracts", []):
		if k["status"] != "running":
			continue
		k["check_in"] = int(k["check_in"]) - 1
		if int(k["check_in"]) > 0:
			continue
		var co := BusinessEngine.company(w, k["company"])
		var comply := clampf(0.92 - float(co.get("distress", 0.0)) * 0.8, 0.3, 0.98) if co["status"] != "bankrupt" else 0.0
		if rng.chance(comply):
			k["status"] = "fulfilled"
			if k["country"] == w.player_id:
				notes.append({"type": "business", "key": "biz.contract_fulfilled", "country": k["country"], "severity": "good",
					"args": {"company": co.get("name", ""), "simulated": co.get("kind", "") == "real"}})
		else:
			k["status"] = "breached"
			# Penalty: the incentive ends and half of what was given up is recovered.
			var recovered := 0.0
			for inc in biz["incentives"]:
				if inc["id"] == k["id"]:
					recovered = float(inc["paid"]) * 0.5
					inc["months_left"] = 0
			var c := w.country(k["country"])
			c.debt -= recovered * c.fx
			if k["country"] == w.player_id:
				notes.append({"type": "business", "key": "biz.contract_breached", "country": k["country"], "severity": "warn",
					"args": {"company": co.get("name", ""), "recovered": recovered, "simulated": co.get("kind", "") == "real"}})
	return notes


# --- Requests from companies of the player's country -------------------------------------------
static func add_incentive_request(w: WorldState, co: Dictionary) -> void:
	var iid := industry_for(co["sector"])
	if iid == "" or co["country"] != w.player_id or proposals(w, true).size() >= MAX_OPEN:
		return
	for p in proposals(w, true):
		if p["company"] == co["id"]:
			return
	var biz := _biz(w)
	var rate := 0.02
	var c := w.country(co["country"])
	var out := float(c.sectors["industry"][iid]["output"])
	biz["proposals"].append({"id": "P%d" % int(biz["next_proposal"]), "kind": "incentive", "status": "open", "round": 0,
		"company": co["id"], "company_name": co["name"], "origin": co["country"], "country": co["country"], "sector": co["sector"],
		"industry": iid, "rate": rate, "annual_cost_usd": rate * out * BusinessCatalog.usd_price(c), "invest": float(co["rev"]) * 0.02,
		"jobs_direct": 0.0, "created_day": w.day_index, "expires_day": w.day_index + 120, "history": [], "risks": [],
		"simulated": false})
	biz["next_proposal"] = int(biz["next_proposal"]) + 1


static func has_rescue_request(w: WorldState, company_id: String) -> bool:
	for p in proposals(w, true):
		if p["company"] == company_id and p["kind"] == "rescue":
			return true
	return false


static func add_rescue_request(w: WorldState, co: Dictionary) -> void:
	var biz := _biz(w)
	var need := maxf(float(co["rev"]) * 0.1 - float(co["cash"]), float(co["rev"]) * 0.03)
	biz["proposals"].append({"id": "P%d" % int(biz["next_proposal"]), "kind": "rescue", "status": "open", "round": 0,
		"company": co["id"], "company_name": co["name"], "origin": co["country"], "country": co["country"], "sector": co["sector"],
		"invest": need, "jobs_direct": float(co["employees"]), "created_day": w.day_index, "expires_day": w.day_index + 90,
		"history": [], "risks": ["company_finances"], "simulated": co["kind"] == "real"})
	biz["next_proposal"] = int(biz["next_proposal"]) + 1
