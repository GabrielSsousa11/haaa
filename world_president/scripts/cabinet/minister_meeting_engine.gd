class_name MinisterMeetingEngine
extends RefCounted
## Ministerial meetings (9.5). A meeting gathers the ministers of a theme.
## Each one states a position taken from the simulation (with evidence), so
## positions can conflict (the finance minister may ask for restraint while the
## infrastructure minister asks for investment). The player picks one option
## or none: the chosen option becomes a proposal that still goes through the
## normal approval route, and the ministers react to the choice. The same
## meeting cannot be called again within a month, and an emergency meeting
## exists only while there is an emergency in the state.

const TYPES := ["economic", "fiscal", "infrastructure", "development", "emergency", "goals"]
const PARTICIPANTS := {
	"economic": ["economy", "industry", "foreign"],
	"fiscal": ["economy", "health", "education", "infrastructure"],
	"infrastructure": ["infrastructure", "energy", "economy"],
	"development": ["industry", "science", "education", "social"],
}
const BRIEFING := {
	"economic": ["growth", "inflation", "unemployment", "private_investment"],
	"fiscal": ["primary", "nominal", "debt"],
	"infrastructure": ["transport", "ports", "energy_capacity", "energy_dependency"],
	"development": ["industry_output", "research", "education_quality", "poverty"],
	"goals": [],
}
const COOLDOWN_DAYS := 30
const INDIVIDUAL_COOLDOWN_DAYS := 60
const HISTORY_MAX := 40
## Problems a ministry brings to a meeting (MinisterProposalEngine rules).
const AREA_RULES := {
	"economy": ["deficit", "debt_high"], "infrastructure": ["infra_gap"], "industry": ["industry_weak"], "energy": ["energy_gap"],
	"health": ["health_queue"], "education": ["education_weak"], "social": ["poverty"], "science": ["research_low"],
	"environment": ["emissions_up"], "justice": ["crime_up"], "defense": ["readiness_low"], "foreign": ["trade_access"],
}


## An emergency visible in the state: {cause, areas, evidence} or {}.
static func emergency(c: CountryState) -> Dictionary:
	var h: Dictionary = c.sectors.get("health", {})
	if c.energy_shortage > 0.02:
		return {"cause": "energy", "areas": ["energy", "infrastructure", "economy"], "evidence": [["cab.ev.shortage", "pct", c.energy_shortage]]}
	if c.in_default or c.risk_premium > 0.08:
		return {"cause": "debt", "areas": ["economy", "foreign"], "evidence": [["ind.risk_premium", "pct", c.risk_premium]]}
	if c.inflation > 0.15:
		return {"cause": "inflation", "areas": ["economy", "industry", "social"], "evidence": [["ind.inflation", "pct", c.inflation]]}
	if c.growth_yoy < -0.02:
		return {"cause": "recession", "areas": ["economy", "industry", "social"], "evidence": [["ind.growth", "signed_pct", c.growth_yoy]]}
	if float(h.get("epidemic", 0.0)) > 0.2:
		return {"cause": "epidemic", "areas": ["health", "economy"], "evidence": [["cab.ev.epidemic", "pct", float(h["epidemic"])]]}
	return {}


static func participants(c: CountryState, kind: String) -> Array:
	match kind:
		"emergency":
			return emergency(c).get("areas", [])
		"goals":
			var out: Array = []
			for gl in GoalEngine.goals(c, "ministers", GoalEngine.OPEN):
				if not str(gl["owner"]) in out:
					out.append(str(gl["owner"]))
			return out.slice(0, 4)
	return PARTICIPANTS.get(kind, [])


static func available(c: CountryState, kind: String, day: int) -> Dictionary:
	if kind == "emergency" and emergency(c).is_empty():
		return {"ok": false, "reason": "cab.meet.no_emergency"}
	if kind == "goals" and participants(c, kind).is_empty():
		return {"ok": false, "reason": "cab.meet.no_goals"}
	var last := int(CabinetEngine.cabinet(c)["cooldowns"].get("meeting:" + kind, -99999))
	if day - last < COOLDOWN_DAYS:
		return {"ok": false, "reason": "cab.meet.recent", "days": COOLDOWN_DAYS - (day - last)}
	return {"ok": true}


## Position of one minister: stance, evidence and, if they want action, the
## measure they defend (a proposal spec).
static func position(c: CountryState, g: Dictionary, area: String) -> Dictionary:
	var m := CabinetEngine.minister(c, area)
	var pos := {"area": area, "minister": str(m.get("name", "")), "stance": "steady", "evidence": [], "detected": {}}
	if area == "economy":
		var pb := c.primary_balance_ratio()
		if pb < -0.015 or c.debt_ratio() > 0.75:
			pos["stance"] = "restrain"
			pos["evidence"] = [["ind.primary_balance", "signed_pct", pb], ["ind.debt", "pct", c.debt_ratio()]]
			var d := MinisterProposalEngine.detect(c, g, "deficit")
			if d.is_empty():
				d = MinisterProposalEngine.detect(c, g, "debt_high")
			pos["detected"] = d
			return pos
		if c.growth_yoy < 0.01:
			pos["stance"] = "stimulus"
			pos["evidence"] = [["ind.growth", "signed_pct", c.growth_yoy], ["ind.debt", "pct", c.debt_ratio()]]
			pos["detected"] = MinisterProposalEngine._d("economy", "stimulus", 0.5, pos["evidence"], [["growth", 1], ["primary", -1]],
				["cab.risk.debt"], {"type": "spending", "rel": {"infrastructure": 0.05}})
			return pos
		pos["evidence"] = [["ind.primary_balance", "signed_pct", pb], ["ind.growth", "signed_pct", c.growth_yoy]]
		return pos
	for rule in AREA_RULES.get(area, []):
		var d2 := MinisterProposalEngine.detect(c, g, rule)
		if not d2.is_empty():
			pos["stance"] = "expand" if str(d2["spec"]["type"]) != "advice" else "act"
			pos["evidence"] = d2["evidence"]
			pos["detected"] = d2
			return pos
	var kpis: Array = CabinetEngine.COMPETENCES.get(area, {}).get("kpi", [])
	for k in kpis:
		var v := IndicatorCatalog.value(c, g, k)
		if not is_nan(v):
			pos["evidence"].append(["indic." + str(k), IndicatorCatalog.unit(k), v])
	return pos


## Prepares a meeting (no state change). Positions that ask for spending
## conflict with a finance minister asking for restraint.
static func prepare(c: CountryState, g: Dictionary, kind: String) -> Dictionary:
	var parts := participants(c, kind)
	var positions: Array = []
	for a in parts:
		positions.append(position(c, g, str(a)))
	var restrain := positions.any(func(x: Dictionary) -> bool: return str(x["stance"]) == "restrain")
	for x in positions:
		x["conflict"] = restrain and str(x["stance"]) in ["expand", "stimulus"]
	var brief: Array = []
	for k in BRIEFING.get(kind, []):
		var v := IndicatorCatalog.value(c, g, k)
		if not is_nan(v):
			brief.append([k, v])
	var em := emergency(c) if kind == "emergency" else {}
	return {"kind": kind, "participants": parts, "positions": positions, "briefing": brief, "emergency": em,
		"options": positions.filter(func(x: Dictionary) -> bool: return not (x["detected"] as Dictionary).is_empty()).map(func(x: Dictionary) -> String: return str(x["area"]))}


## The player picks the option of one minister ("" = no decision). The option
## becomes a pending proposal (it still needs approval); ministers react.
static func decide(c: CountryState, g: Dictionary, meeting: Dictionary, choice: String, day: int) -> Dictionary:
	var cab := CabinetEngine.cabinet(c)
	cab["cooldowns"]["meeting:" + str(meeting["kind"])] = day
	var out := {"ok": true, "proposal": ""}
	for x in meeting["positions"]:
		var a := str(x["area"])
		var m := CabinetEngine.minister(c, a)
		if m.is_empty():
			continue
		if a == choice:
			m["trust"] = clampf(float(m["trust"]) + 0.04, 0.0, 1.0)
			m["satisfaction"] = clampf(float(m["satisfaction"]) + 0.05, 0.0, 1.0)
		elif choice != "" and str(x["stance"]) != "steady":
			m["satisfaction"] = clampf(float(m["satisfaction"]) - 0.03, 0.0, 1.0)
	if choice != "":
		var pos: Array = meeting["positions"].filter(func(x: Dictionary) -> bool: return str(x["area"]) == choice)
		if not pos.is_empty() and not (pos[0]["detected"] as Dictionary).is_empty():
			var d: Dictionary = pos[0]["detected"]
			var existing: Array = MinisterProposalEngine.of_area(c, choice).filter(func(p: Dictionary) -> bool: return str(p["problem"]) == str(d["problem"]))
			if existing.is_empty():
				out["proposal"] = str(MinisterProposalEngine.create(c, g, d, day, "meeting")["id"])
			else:
				out["proposal"] = str(existing[0]["id"])
	cab["meetings"].append({"day": day, "kind": str(meeting["kind"]), "participants": meeting["participants"],
		"stances": meeting["positions"].map(func(x: Dictionary) -> Array: return [str(x["area"]), str(x["stance"])]),
		"choice": choice, "proposal": out["proposal"]})
	if cab["meetings"].size() > HISTORY_MAX:
		cab["meetings"].pop_front()
	return out


# --- Individual meeting ------------------------------------------------------------------
const INDIVIDUAL_OPTIONS := ["confidence", "demand_results", "review_goals"]


static func individual_available(c: CountryState, area: String, day: int) -> bool:
	return day - int(CabinetEngine.cabinet(c)["cooldowns"].get("meet1:" + area, -99999)) >= INDIVIDUAL_COOLDOWN_DAYS


## confidence: more trust and satisfaction; demand_results: closer alignment,
## less satisfaction; review_goals: the minister's late goals are flagged for
## revision (the player revises them in the goals page).
static func individual(c: CountryState, area: String, option: String, day: int) -> Dictionary:
	var m := CabinetEngine.minister(c, area)
	if m.is_empty() or not option in INDIVIDUAL_OPTIONS:
		return {"ok": false, "error": "cab.err_state"}
	if not individual_available(c, area, day):
		return {"ok": false, "error": "cab.meet.recent"}
	var cab := CabinetEngine.cabinet(c)
	cab["cooldowns"]["meet1:" + area] = day
	match option:
		"confidence":
			m["trust"] = clampf(float(m["trust"]) + 0.05, 0.0, 1.0)
			m["satisfaction"] = clampf(float(m["satisfaction"]) + 0.05, 0.0, 1.0)
		"demand_results":
			m["loyalty"] = clampf(float(m.get("loyalty", 0.6)) + 0.04, 0.0, 1.0)
			m["satisfaction"] = clampf(float(m["satisfaction"]) - 0.04, 0.0, 1.0)
		"review_goals":
			for gl in GoalEngine.goals(c, area, ["at_risk", "late"]):
				gl["revision_requested"] = true
	cab["meetings"].append({"day": day, "kind": "individual", "participants": [area], "stances": [], "choice": option, "proposal": ""})
	if cab["meetings"].size() > HISTORY_MAX:
		cab["meetings"].pop_front()
	return {"ok": true}
