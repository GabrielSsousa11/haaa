extends TestCase
## WORLD CABINET (section 9) and goal progress (10.5–10.10): bounded efficiency,
## ministers never take forbidden decisions, resignations need a cause and a
## cooldown, evaluation does not reward spending, proposal lifecycle, meetings,
## progress formulas, maintenance goals, category-normalised plan score and
## revisions that keep the original goal.

static var _base: Dictionary = {}


static func world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		_base[seed_v] = new_world(seed_v).to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


static func neutral(c: CountryState, area: String) -> Dictionary:
	var m := CabinetEngine.minister(c, area)
	CabinetEngine.ensure_profile(c, area, m)
	m["months"] = 18
	m["experience"] = 0.5
	m["satisfaction"] = 0.6
	m["trust"] = 0.6
	m["loyalty"] = 0.6
	m["budget_ref"] = float(c.spending.get(CabinetEngine.spend_key(area), 0.0))
	c.stability = 0.6
	CabinetEngine.cabinet(c)["low_sat"] = {}
	return m


static func world_without_cabinet(w: WorldState) -> PackedByteArray:
	var d := w.to_dict()
	d.erase("day_index")
	for cd in (d.get("countries", {}) as Dictionary).values():
		var sec: Dictionary = (cd as Dictionary).get("sectors", {})
		for k in ["ministers", "cabinet", "agenda"]:
			sec.erase(k)
	return canon(d)


func test_neutral_factors_reproduce_the_previous_formula() -> void:
	var w := world()
	var c := w.player()
	for area in MinistryEngine.MINISTRIES:
		if not CabinetEngine.ministers(c).has(area):
			continue
		neutral(c, area)
		check_near(MinistryEngine.efficiency(c, area), MinistryEngine.competence_only(c, area), 1e-9, "neutral factors = competence only (%s)" % area)


func test_efficiency_is_bounded() -> void:
	var w := world()
	var c := w.player()
	var m := neutral(c, "economy")
	for comp in [0.0, 0.5, 1.0]:
		for extreme in [0.0, 1.0]:
			m["competence"] = comp
			m["experience"] = extreme
			m["satisfaction"] = extreme
			m["trust"] = extreme
			m["loyalty"] = extreme
			m["months"] = 240 if extreme > 0.5 else 0
			c.stability = extreme
			c.spending[CabinetEngine.spend_key("economy")] = float(m["budget_ref"]) * (10.0 if extreme > 0.5 else 0.0)
			var e := CabinetEngine.efficiency_parts(c, "economy")
			for k in ["experience", "resources", "stability", "coordination"]:
				check(float(e[k]) >= 0.85 and float(e[k]) <= 1.1, "%s factor bounded (%f)" % [k, float(e[k])])
			check(float(e["norm"]) >= 0.0 and float(e["norm"]) <= 1.0, "normalised product within 0..1")
			check(float(e["value"]) >= 0.7 - 1e-9 and float(e["value"]) <= 1.3 + 1e-9, "multiplier stays in the 0.7–1.3 band")
	# Ten times the budget is not ten times the efficiency.
	m["competence"] = 0.6
	neutral(c, "economy")
	m["competence"] = 0.6
	var base := CabinetEngine.efficiency_value(c, "economy")
	c.spending[CabinetEngine.spend_key("economy")] = float(m["budget_ref"]) * 10.0
	check(CabinetEngine.efficiency_value(c, "economy") - base < 0.05, "resources cannot buy an unlimited bonus")


func test_cabinet_never_takes_forbidden_decisions() -> void:
	var w := world()
	var before := world_without_cabinet(w)
	for i in 14:
		w.day_index += 30
		CabinetEngine.step_world(w)
	# Only cabinet storage changed: taxes, laws, debt, programs, state shares,
	# monetary policy, treaties and megaprojects are untouched.
	var after := world_without_cabinet(w)
	if after != before:
		var a: Dictionary = bytes_to_var(after)
		var b: Dictionary = bytes_to_var(before)
		for k in a:
			if var_to_bytes(a[k]) != var_to_bytes(b.get(k)):
				print("  differs: ", k)
	check(after == before, "the cabinet step changes nothing outside the cabinet")
	var c := w.player()
	check(not CabinetEngine.ministers(c).is_empty(), "the player still has a cabinet")
	for p in MinisterProposalEngine.proposals(c):
		check(str(p["status"]) in MinisterProposalEngine.OPEN + ["expired"], "proposals wait for the president (%s)" % str(p["status"]))


func test_resignation_needs_a_cause_and_respects_the_cooldown() -> void:
	var w := world()
	var c := w.player()
	var cab := CabinetEngine.cabinet(c)
	# A content cabinet: nobody resigns over a year.
	var events: Array = []
	for i in 12:
		w.day_index += 30
		events.append_array(CabinetEngine.step_country(c, w.globals, w.day_index, true))
	check(events.filter(func(e: Dictionary) -> bool: return str(e["kind"]) == "resigned").is_empty(), "no random resignations")
	# Two ministers with sustained low satisfaction and a budget cut.
	for area in ["health", "education"]:
		var m := neutral(c, area)
		m["months"] = 12
		m["satisfaction"] = 0.05
		m["trust"] = 0.2
		cab["low_sat"][area] = CabinetEngine.LOW_SATISFACTION_MONTHS
		c.spending[CabinetEngine.spend_key(area)] = float(m["budget_ref"]) * 0.6
	var resigned: Array = []
	for i in 2:
		w.day_index += 30
		for e in CabinetEngine.step_country(c, w.globals, w.day_index, true):
			if str(e["kind"]) == "resigned":
				resigned.append(e)
	check(resigned.size() == 1, "one resignation, then the cabinet cooldown (got %d)" % resigned.size())
	if not resigned.is_empty():
		check(str(resigned[0]["cause"]) == "budget_cuts", "the cause is the verifiable budget cut")
		check(bool(CabinetEngine.minister(c, str(resigned[0]["area"]))["interim"]), "an interim takes over")
		check(not cab["appointments"].is_empty(), "the appointment history records it")


func test_evaluation_rewards_results_not_spending() -> void:
	var w := world()
	var a := w.player()
	var b := world().player()
	for c in [a, b]:
		neutral(c, "health")
	var key := CabinetEngine.spend_key("health")
	b.spending[key] = float(CabinetEngine.minister(b, "health")["budget_ref"]) * 1.5
	var ea := CabinetEngine.evaluate(a, "health", w.day_index, w.globals)
	var eb := CabinetEngine.evaluate(b, "health", w.day_index, w.globals)
	check(float(eb["score"]) < float(ea["score"]), "same results with 50%% more money score lower (%.1f vs %.1f)" % [float(eb["score"]), float(ea["score"])])
	check(float(ea["score"]) >= 0.0 and float(ea["score"]) <= 100.0, "score on a 0–100 scale")


func _proposal(c: CountryState, g: Dictionary, day: int, spec: Dictionary) -> Dictionary:
	var d := MinisterProposalEngine._d("economy", "deficit", 0.8, [], [], [], spec)
	return MinisterProposalEngine.create(c, g, d, day, "minister")


func test_proposal_lifecycle() -> void:
	var w := world()
	var c := w.player()
	var p := _proposal(c, w.globals, w.day_index, {"type": "spending", "rel": {"administration": -0.08}})
	check(str(p["status"]) == "pending" and int(p["priority"]) == 3, "a severe problem is a pending high-priority proposal")
	var cost := float(p["cost_usd"])
	check(MinisterProposalEngine.adjust(c, w.globals, str(p["id"]), 0.5)["ok"], "budget adjustable")
	check_near(float(p["cost_usd"]), cost * 0.5, absf(cost) * 1e-6 + 1e-12, "cost follows the scale")
	check(not MinisterProposalEngine.adjust(c, w.globals, str(p["id"]), 9.0).is_empty() and float(p["scale"]) == 1.5, "scale limited to 150%")
	check(MinisterProposalEngine.postpone(c, str(p["id"]), w.day_index, 1)["ok"], "postpone")
	MinisterProposalEngine.step_month(c, w.globals, w.day_index + 31)
	check(str(p["status"]) == "pending", "a postponed proposal comes back")
	check(MinisterProposalEngine.request_revision(c, str(p["id"]), w.day_index)["ok"], "ask for a revision")
	var scale := float(p["scale"])
	MinisterProposalEngine.step_month(c, w.globals, w.day_index + MinisterProposalEngine.REVISION_DAYS)
	check(str(p["status"]) == "pending" and int(p["revisions"]) == 1 and float(p["scale"]) < scale, "the minister returns a smaller version")
	var sat := float(CabinetEngine.minister(c, "economy")["satisfaction"])
	var r := MinisterProposalEngine.approve(w, c, str(p["id"]), "Ajuste")
	check(r["ok"] and str(p["status"]) == "submitted", "approval submits it")
	check(r.has("bill") and str(r["route"]) in ["congress", "decree"], "spending goes through the legislative route")
	check(float(CabinetEngine.minister(c, "economy")["satisfaction"]) > sat, "the minister is pleased")
	var q := _proposal(c, w.globals, w.day_index, {"type": "advice", "route": "diplomacy"})
	check(MinisterProposalEngine.reject(c, str(q["id"]), w.day_index)["ok"] and str(q["status"]) == "rejected", "reject")
	check(not MinisterProposalEngine.reject(c, str(q["id"]), w.day_index)["ok"], "a closed proposal cannot be decided twice")
	check(not MinisterProposalEngine.adjust(c, w.globals, str(q["id"]), 1.2)["ok"], "no budget changes after the decision")


func test_proposals_expire_without_immediate_recreation() -> void:
	var w := world()
	var c := w.player()
	var p := _proposal(c, w.globals, w.day_index, {"type": "advice", "route": "diplomacy"})
	var day := w.day_index + MinisterProposalEngine.EXPIRY_DAYS + 1
	MinisterProposalEngine.step_month(c, w.globals, day)
	check(str(p["status"]) == "expired", "unanswered proposals expire")
	var again := MinisterProposalEngine.proposals(c, MinisterProposalEngine.OPEN).filter(func(x: Dictionary) -> bool: return str(x["problem"]) == "deficit")
	check(again.is_empty(), "the same problem is not raised again right away")


func test_meetings() -> void:
	var w := world()
	var c := w.player()
	var g := w.globals
	var mt := MinisterMeetingEngine.prepare(c, g, "fiscal")
	check(not (mt["participants"] as Array).is_empty() and (mt["positions"] as Array).size() == (mt["participants"] as Array).size(), "every participant states a position")
	check(MinisterMeetingEngine.available(c, "fiscal", w.day_index)["ok"], "available before the first meeting")
	var r := MinisterMeetingEngine.decide(c, g, mt, "", w.day_index)
	check(r["ok"] and str(r["proposal"]) == "", "no decision creates nothing")
	check(not MinisterMeetingEngine.available(c, "fiscal", w.day_index + 5)["ok"], "cooldown between meetings")
	check(MinisterMeetingEngine.available(c, "fiscal", w.day_index + MinisterMeetingEngine.COOLDOWN_DAYS)["ok"], "available again later")
	if not (mt["options"] as Array).is_empty():
		var area := str(mt["options"][0])
		var r2 := MinisterMeetingEngine.decide(c, g, mt, area, w.day_index + 40)
		var p := MinisterProposalEngine.proposal(c, str(r2["proposal"]))
		check(not p.is_empty() and str(p["status"]) == "pending", "the chosen option still needs approval")
	var t := float(CabinetEngine.minister(c, "health")["trust"])
	check(MinisterMeetingEngine.individual(c, "health", "confidence", w.day_index)["ok"], "individual meeting")
	check(float(CabinetEngine.minister(c, "health")["trust"]) > t, "a vote of confidence raises trust")
	check(not MinisterMeetingEngine.individual(c, "health", "confidence", w.day_index + 10)["ok"], "individual meetings have a cooldown")


# --- Goals (10.5–10.10) --------------------------------------------------------------------
static func g_change(initial: float, target: float, dir: int) -> Dictionary:
	return {"kind": "change", "initial": initial, "target": target, "dir": dir, "compliance": [0, 0], "bound": ""}


func test_progress_formulas() -> void:
	var down := g_change(8.0, 5.0, -1)
	check_near(GoalEngine.progress_raw(down, 6.0), 2.0 / 3.0, 1e-9, "unemployment 8 → 6 with target 5 = 66.67%")
	var up := g_change(10.0, 20.0, 1)
	check_near(GoalEngine.progress_raw(up, 15.0), 0.5, 1e-9, "increase halfway")
	check_near(GoalEngine.progress_raw(up, 25.0), 1.5, 1e-9, "exceeding stays visible internally")
	check_near(GoalEngine.progress_shown(up, 25.0), 1.0, 1e-9, "shown capped at 100%")
	check_near(GoalEngine.progress_raw(up, 5.0), -0.5, 1e-9, "going backwards stays negative internally")
	check_near(GoalEngine.progress_shown(up, 5.0), 0.0, 1e-9, "shown floored at 0%")
	var flat := g_change(10.0, 10.0, 1)
	check(GoalEngine.progress_raw(flat, 10.0) == 1.0 and GoalEngine.progress_raw(flat, 9.0) == 0.0, "no division by zero")
	check_finite(GoalEngine.progress_raw(flat, 11.0), "finite with target = initial")


func test_maintenance_goal_uses_compliant_periods() -> void:
	var w := world()
	var c := w.player()
	var r := GoalEngine.add(c, w.globals, {"indicator": "inflation", "kind": "maintain", "target": 0.04, "months": 12}, w.day_index)
	check(r["ok"], "maintenance goal created")
	var gl := GoalEngine.goal(c, str(r["id"]))
	check(str(gl["bound"]) == "below", "lower-is-better indicators keep a ceiling")
	gl["compliance"] = [3, 4]
	check_near(GoalEngine.progress_raw(gl, 0.10), 0.75, 1e-9, "share of compliant periods")


func test_plan_score_is_normalised_by_category() -> void:
	var w := world()
	var c := w.player()
	var econ := GoalEngine.add(c, w.globals, {"indicator": "growth", "target": 0.05, "months": 24}, w.day_index)
	GoalEngine.goal(c, str(econ["id"]))["final"] = 0.0
	for i in 5:
		var s := GoalEngine.add(c, w.globals, {"indicator": "health_coverage", "target": IndicatorCatalog.value(c, w.globals, "health_coverage"), "months": 24}, w.day_index)
		GoalEngine.goal(c, str(s["id"]))["final"] = 1.0
	var ps := GoalEngine.plan_score(c, GoalEngine.month_index(w.day_index))
	check_near(float(ps["score"]), 50.0, 1e-6, "five trivial goals do not outweigh a failed economy goal")
	check(int(ps["n"]) == 6 and (ps["categories"] as Dictionary).size() == 2, "two categories, six goals")


func test_revision_keeps_the_original_and_costs_credibility() -> void:
	var w := world()
	var c := w.player()
	var r := GoalEngine.add(c, w.globals, {"indicator": "poverty", "target": 0.05, "months": 24, "promise": true}, w.day_index)
	var gl := GoalEngine.goal(c, str(r["id"]))
	var orig_target := float(gl["target"])
	var cred := float(GoalEngine.state(c)["credibility"])
	var rv := GoalEngine.revise(c, str(r["id"]), 0.08, 12, 0.001, "", w.day_index + 60)
	check(rv["ok"], "revised")
	check(float(gl["original"]["target"]) == orig_target and (gl["revisions"] as Array).size() == 1, "original kept, revision recorded")
	check(str(gl["status"]) == "revised" and float(gl["target"]) == 0.08, "new target in force")
	check_near(float(GoalEngine.state(c)["credibility"]), cred - 0.06, 1e-9, "an unjustified revision of a promise costs double")
	var cred2 := float(GoalEngine.state(c)["credibility"])
	GoalEngine.revise(c, str(r["id"]), 0.07, 0, 0.001, "Choque externo de preços de alimentos", w.day_index + 90)
	check_near(float(GoalEngine.state(c)["credibility"]), cred2, 1e-9, "a justified, infrequent revision costs nothing")


func test_new_goal_risk_uses_feasibility_before_a_trend_exists() -> void:
	var w := world()
	var c := w.player()
	var r := GoalEngine.add(c, w.globals, {"indicator": "growth", "target": 0.03, "months": 24}, w.day_index)
	var gl := GoalEngine.goal(c, str(r["id"]))
	var rk := GoalEngine.risk(gl, GoalEngine.month_index(w.day_index))
	check_near(rk, float(GoalEngine.PRIOR_RISK[str(gl["difficulty"])]), 1e-9, "no trend yet: risk from the feasibility class")
	check(rk < 1.0, "a new goal is not reported as certain failure")
