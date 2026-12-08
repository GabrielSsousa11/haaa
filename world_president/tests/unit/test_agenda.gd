extends TestCase
## WORLD AGENDA (section 10): templates with moderate targets, optional plan
## (create / skip), increase / decrease / maintenance goals through a plan,
## promises and credibility (shocks and effort reduce the penalty), bounded
## approval term that is zero without an agenda, term closing and a new
## record after re-election.

static var _base: Dictionary = {}


static func world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		_base[seed_v] = new_world(seed_v).to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


func test_templates_propose_moderate_goals() -> void:
	var w := world()
	var c := w.player()
	for tid in AgendaEngine.TEMPLATES:
		var drafts := AgendaEngine.template_drafts(c, w.globals, tid, w.day_index)
		check(not drafts.is_empty(), "template %s has goals with data" % tid)
		for d in drafts:
			check_finite(float(d["target"]), "%s target finite" % str(d["indicator"]))
			if str(d["kind"]) == "change":
				check(str(d["feasibility"]["class"]) in ["conservative", "moderate"], "%s/%s is not over-ambitious (%s)" % [tid, str(d["indicator"]), str(d["feasibility"]["class"])])
				check(not bool(d["feasibility"]["wrong_way"]), "targets point in the right direction")


func test_plan_is_optional() -> void:
	var w := world()
	var c := w.player()
	check(AgendaEngine.needs_plan(c, w.day_index), "a new game invites a plan")
	check(not c.sectors.has("agenda"), "asking does not create state")
	AgendaEngine.skip_plan(c, w.day_index)
	check(not AgendaEngine.needs_plan(c, w.day_index), "skipping is respected")
	var w2 := world()
	var c2 := w2.player()
	var drafts := AgendaEngine.template_drafts(c2, w2.globals, "growth", w2.day_index)
	drafts[0]["include"] = false
	drafts[1]["promise"] = true
	var r := AgendaEngine.create_plan(c2, w2.globals, "growth", drafts, w2.day_index)
	check(r["ok"] and (r["goals"] as Array).size() == drafts.size() - 1, "excluded drafts are left out")
	check(not AgendaEngine.needs_plan(c2, w2.day_index), "plan in force")
	check(not AgendaEngine.create_plan(c2, w2.globals, "fiscal", drafts, w2.day_index)["ok"], "one plan per term")
	check(AgendaEngine.promise_goals(c2).size() == 1, "the promise flag is kept")
	var kinds := AgendaEngine.plan_goals(c2).map(func(gl: Dictionary) -> String: return str(gl["kind"]))
	check("maintain" in kinds and "change" in kinds, "plans mix change and maintenance goals")


func test_increase_decrease_and_maintain_through_the_month_step() -> void:
	var w := world()
	var c := w.player()
	var up := GoalEngine.add(c, w.globals, {"indicator": "health_coverage", "target": IndicatorCatalog.value(c, w.globals, "health_coverage") + 0.02, "months": 3}, w.day_index)
	var down := GoalEngine.add(c, w.globals, {"indicator": "poverty", "target": IndicatorCatalog.value(c, w.globals, "poverty") - 0.01, "months": 3}, w.day_index)
	var keep := GoalEngine.add(c, w.globals, {"indicator": "inflation", "kind": "maintain", "target": 0.5, "months": 3}, w.day_index)
	var events: Array = []
	for i in 4:
		w.day_index += 31
		events.append_array(GoalEngine.step_month(c, w.globals, w.day_index))
	for r in [up, down, keep]:
		var gl := GoalEngine.goal(c, str(r["id"]))
		check(not str(gl["status"]) in GoalEngine.OPEN, "%s closed at the deadline" % str(gl["indicator"]))
		check(float(gl["final"]) >= 0.0 and float(gl["final"]) <= 1.0, "final grade within 0..1")
	var kg := GoalEngine.goal(c, str(keep["id"]))
	check(str(kg["status"]) == "achieved" and int(kg["compliance"][1]) >= 3, "an easy ceiling is kept every month")
	check(events.size() >= 3, "closing events emitted")


func test_promises_move_credibility_with_shocks_and_effort() -> void:
	var w := world()
	var c := w.player()
	var mk := func(promise: bool) -> Dictionary:
		var r := GoalEngine.add(c, w.globals, {"indicator": "poverty", "target": 0.01, "months": 12, "promise": promise}, w.day_index)
		return GoalEngine.goal(c, str(r["id"]))
	var gl: Dictionary = mk.call(true)
	gl["status"] = "failed"
	var plain := AgendaEngine.credibility_change(c, gl)
	check(plain < 0.0, "a broken promise lowers credibility")
	gl["shock"] = float(int(gl["deadline_month"]) - int(gl["start_month"]))  # shock every month
	var shocked := AgendaEngine.credibility_change(c, gl)
	check(shocked < 0.0 and shocked > plain, "a verifiable external shock reduces the penalty")
	gl["status"] = "achieved"
	check(AgendaEngine.credibility_change(c, gl) > 0.0, "a kept promise raises credibility")
	var minister_goal: Dictionary = mk.call(false)
	minister_goal["origin"] = "cabinet"
	minister_goal["status"] = "failed"
	check(AgendaEngine.credibility_change(c, minister_goal) == 0.0, "ministerial goals are not public promises")
	# Applied once through the monthly step.
	var cred := float(AgendaEngine.st(c)["credibility"])
	gl["status"] = "failed"
	gl.erase("shock")
	AgendaEngine.step_month(w, c, [{"kind": "goal_failed", "id": str(gl["id"])}])
	AgendaEngine.step_month(w, c, [{"kind": "goal_failed", "id": str(gl["id"])}])
	check(float(AgendaEngine.st(c)["credibility"]) < cred, "credibility applied")
	check_near(float(AgendaEngine.st(c)["credibility"]), cred + float(gl["cred_done"]), 1e-9, "and only once")


func test_approval_term_bounded_and_zero_without_agenda() -> void:
	var w := world()
	var c := w.player()
	check(float(ElectionEngine.sector_factors(c).get("agenda", 0.0)) == 0.0, "regression: no agenda, no change to approval")
	AgendaEngine.st(c)["credibility"] = 0.6
	check(AgendaEngine.approval_factor(c) == 0.0, "neutral credibility, no promises: zero")
	AgendaEngine.st(c)["credibility"] = 0.0
	check(AgendaEngine.approval_factor(c) >= -AgendaEngine.APPROVAL_MAX and AgendaEngine.approval_factor(c) < 0.0, "low credibility: bounded penalty")
	AgendaEngine.st(c)["credibility"] = 1.0
	check(AgendaEngine.approval_factor(c) <= AgendaEngine.APPROVAL_MAX and AgendaEngine.approval_factor(c) > 0.0, "high credibility: bounded bonus")


func test_term_closing_starts_a_new_record() -> void:
	var w := world()
	var c := w.player()
	var drafts := AgendaEngine.template_drafts(c, w.globals, "balanced", w.day_index)
	drafts[0]["promise"] = true
	AgendaEngine.create_plan(c, w.globals, "balanced", drafts, w.day_index)
	for i in 3:
		w.day_index += 31
		GoalEngine.step_month(c, w.globals, w.day_index)
	var rec := AgendaEngine.close_term(w, c, "election_won")
	check(int(rec["index"]) == 1 and str(rec["reason"]) == "election_won", "term 1 recorded")
	check(float(rec["score"]) >= 0.0 and float(rec["score"]) <= 100.0, "plan score recorded")
	var p: Dictionary = rec["promises"]
	check(int(p["kept"]) + int(p["partial"]) + int(p["broken"]) == 1, "the promise is graded at the end of the term")
	for gl in GoalEngine.goals(c):
		if str(gl.get("plan", "")) != "":
			check(not str(gl["status"]) in GoalEngine.OPEN, "plan goals are closed with the term")
	check(AgendaEngine.needs_plan(c, w.day_index), "re-election: a new term without a plan yet")
	check(int(AgendaEngine.st(c)["term"]["index"]) == 2, "new term record")
	var again := AgendaEngine.close_term(w, c, "election_lost")
	var terms: Array = AgendaEngine.st(c)["terms"]
	check(terms.size() == 2 and float(again["score"]) == -1.0, "an empty term has no grade (goals of the previous term are not counted)")
	check(float(terms[0]["score"]) == float(rec["score"]), "previous records are not rewritten")


## Integration: the real monthly loop through an election closes the term,
## records it and invites a new plan; goals are tracked every month.
func test_election_closes_the_term_in_the_real_loop() -> void:
	var w := world()
	var c := w.player()
	if not c.has_elections():
		return
	c.months_to_election = 3
	var drafts := AgendaEngine.template_drafts(c, w.globals, "growth", w.day_index)
	drafts[0]["promise"] = true
	AgendaEngine.create_plan(c, w.globals, "growth", drafts, w.day_index)
	LegacyEngine.gallery_path = "user://legacy_gallery_test.json"
	var r := SimulationRunner.new()
	for i in 130:
		r.advance_day(w)
	var s := AgendaEngine.st(c)
	check((s["terms"] as Array).size() == 1, "the election closed term 1 (%d records)" % (s["terms"] as Array).size())
	check(int(s["term"]["index"]) == 2 and AgendaEngine.needs_plan(c, w.day_index), "a new term without a plan")
	for gl in GoalEngine.goals(c):
		check((gl["history"] as Array).size() >= 3, "goal tracked monthly")
		check_finite(float(gl["history"][-1][1]), "tracked value finite")
	check_finite(c.approval, "approval finite with the agenda term")
	var lt: Array = LegacyEngine.st(c)["terms"]
	check(lt.size() == 1 and float(lt[0]["score"]) >= 0.0, "WORLD LEGACY registered the term")
