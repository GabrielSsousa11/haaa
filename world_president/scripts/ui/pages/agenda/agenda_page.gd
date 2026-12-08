class_name AgendaPage
extends ShellPage
## WORLD AGENDA interface (10.11), in the Government department:
##   agenda              Plano de governo: summary, new-term invitation, sections
##   agenda_plan         Goals of the current plan, incompatibility warnings
##   agenda_promises     Promessas eleitorais (agenda promises + campaign promises)
##   agenda_economic     Metas econômicas (economy, fiscal, industry, infrastructure, technology, diplomacy)
##   agenda_social       Metas sociais (society, politics)
##   agenda_ministerial  Metas ministeriais
##   agenda_history      Histórico: closed goals, plans and revisions
##   agenda_evaluation   Avaliação do mandato (10.10) and previous terms
##   agenda_new          Plan creation from a template (optional, skippable)

const SUBPAGES := ["agenda_plan", "agenda_promises", "agenda_economic", "agenda_social", "agenda_ministerial",
	"agenda_history", "agenda_evaluation"]
const MODES := ["agenda", "agenda_new", "agenda_plan", "agenda_promises", "agenda_economic", "agenda_social", "agenda_ministerial",
	"agenda_history", "agenda_evaluation"]

static var template_id := ""
static var drafts: Array = []

var mode := "agenda"


func setup_mode(m: String) -> AgendaPage:
	mode = m
	return self


func build() -> void:
	match mode:
		"agenda":
			_hub()
		"agenda_plan":
			_plan()
		"agenda_promises":
			_promises()
		"agenda_economic":
			_group("economic")
		"agenda_social":
			_group("social")
		"agenda_ministerial":
			_ministerial()
		"agenda_history":
			_history()
		"agenda_evaluation":
			_evaluation()
		"agenda_new":
			_new_plan()


func _list(goals: Array, empty_key: String) -> void:
	if goals.is_empty():
		body.add_child(UiKit.empty_state(Loc.t(empty_key)))
	for gl in goals:
		body.add_child(GoalPage.goal_card(self, p(), gl))


func _new_goal_button() -> void:
	var b := UiKit.primary_button(Loc.t("agenda.add_goal"), go.bind("goal_new:president"))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)


# --- Hub ---------------------------------------------------------------------------------------
func _hub() -> void:
	var c := p()
	var day := w().day_index
	body.add_child(UiKit.muted(Loc.t("agenda.intro")))
	if AgendaEngine.needs_plan(c, day):
		var a := AlertCard.new().setup("info", Loc.t("agenda.new_term_title"), Loc.t("agenda.new_term_text"))
		body.add_child(a)
		var row := UiKit.hbox(8)
		body.add_child(row)
		var make := UiKit.primary_button(Loc.t("agenda.create_plan"), go.bind("agenda_new"))
		make.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(make)
		var skip := UiKit.ghost_button(Loc.t("agenda.skip"), func() -> void:
			AgendaEngine.skip_plan(p(), w().day_index)
			update())
		skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(skip)
	var ev := AgendaEngine.term_evaluation(c, day)
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("agenda.plan_score"), AgendaEngine.score_text(float(ev["score"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("agenda.credibility"), Loc.pct(float(ev["credibility"]), 0), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("agenda.plan_goals"), "%d / %d" % [int(ev["achieved"]), int(ev["plan_n"])], 0.0, true, false,
		Loc.t("agenda.achieved_of")))
	g.add_child(MetricCard.new().setup(Loc.t("agenda.at_risk"), str(int(ev["at_risk"])), 0.0, false, false))
	var risky := GoalEngine.goals(c, "", ["at_risk", "late"])
	if not risky.is_empty():
		var al := AlertCard.new().setup("warn", Loc.t("agenda.risk_title", {"n": risky.size()}))
		for gl in risky.slice(0, 4):
			al.line("%s — %s" % [GoalPage.goal_title(gl), Loc.t("goal.st." + str(gl["status"]))])
		body.add_child(al)
	for r in SUBPAGES:
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		n.pressed.connect(go.bind(r))
		body.add_child(n)
	body.add_child(UiKit.paragraph(Loc.t("agenda.note"), UiTokens.MIN_TEXT, UiKit.MUTED))


# --- Sections ----------------------------------------------------------------------------------
func _plan() -> void:
	var c := p()
	var plan := AgendaEngine.current_plan(c)
	if plan.is_empty():
		body.add_child(UiKit.muted(Loc.t("agenda.no_plan_text")))
		var b := UiKit.primary_button(Loc.t("agenda.create_plan"), go.bind("agenda_new"))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(b)
	else:
		body.add_child(UiKit.muted(Loc.t("agenda.plan_of", {"template": Loc.t("agenda.t." + str(plan["template"])),
			"date": Loc.date_text(int(plan["day"]))})))
	for k in GoalEngine.conflicts(c):
		body.add_child(AlertCard.new().setup("warn", Loc.t("goal.conflict_title"), Loc.t(str(k))))
	_list(AgendaEngine.plan_goals(c), "agenda.no_plan_goals")
	var others := GoalEngine.goals(c, "president").filter(func(gl: Dictionary) -> bool: return str(gl.get("plan", "")) == "")
	if not others.is_empty():
		body.add_child(UiKit.section_header(Loc.t("agenda.other_goals")))
		_list(others, "agenda.no_goals")
	_new_goal_button()


func _promises() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("agenda.promises_intro")))
	body.add_child(ProgressMeter.new().setup(Loc.t("agenda.credibility") + " · " + Loc.pct(float(AgendaEngine.st(c)["credibility"]), 0),
		float(AgendaEngine.st(c)["credibility"]), UiKit.ACCENT))
	var af := AgendaEngine.approval_factor(c)
	body.add_child(UiKit.paragraph(Loc.t("agenda.approval_effect", {"value": Loc.signed_pct(af)}), UiTokens.SECONDARY, UiKit.GOOD if af >= 0.0 else UiKit.BAD))
	_list(AgendaEngine.promise_goals(c), "agenda.no_promises")
	var camp: Array = c.sectors.get("campaign", {}).get("promises", [])
	if not camp.is_empty():
		body.add_child(UiKit.section_header(Loc.t("pol.promises")))
		for pr in camp:
			body.add_child(UiKit.paragraph("• " + Loc.t("promise." + str(pr["id"])), UiTokens.BODY, UiKit.TEXT))
		body.add_child(UiKit.paragraph(Loc.t("agenda.campaign_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	_new_goal_button()


func _group(group: String) -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("agenda.group_intro." + group)))
	var list := AgendaEngine.goals_of_group(c, group)
	var open := list.filter(func(gl: Dictionary) -> bool: return str(gl["status"]) in GoalEngine.OPEN)
	_list(open, "agenda.no_goals")
	var closed := list.filter(func(gl: Dictionary) -> bool: return not str(gl["status"]) in GoalEngine.OPEN)
	if not closed.is_empty():
		body.add_child(UiKit.section_header(Loc.t("agenda.closed")))
		_list(closed, "agenda.no_goals")
	_new_goal_button()


func _ministerial() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("cab.goals_intro")))
	_list(GoalEngine.goals(c, "ministers"), "cab.no_goals")
	var n := NavigationCard.new().setup("government", Routes.title("cabinet_goals"), Loc.t("agenda.to_cabinet"))
	n.pressed.connect(go.bind("cabinet_goals"))
	body.add_child(n)


func _history() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("agenda.history_intro")))
	var closed := GoalEngine.goals(c, "", ["achieved", "partial", "failed"])
	closed.reverse()
	_list(closed.slice(0, 30), "agenda.no_history")
	var revised := GoalEngine.goals(c).filter(func(gl: Dictionary) -> bool: return not (gl["revisions"] as Array).is_empty())
	if not revised.is_empty():
		body.add_child(UiKit.section_header(Loc.t("agenda.revisions")))
		for gl in revised:
			for r in gl["revisions"]:
				var just := str(r["justification"])
				body.add_child(UiKit.paragraph(Loc.t("agenda.revision_line", {"date": Loc.date_text(int(r["day"])), "goal": GoalPage.goal_title(gl),
					"from": GoalPage.val(gl, float(r["from_target"])), "to": GoalPage.val(gl, float(r["to_target"])),
					"why": just if just != "" else Loc.t("agenda.no_reason")}), UiTokens.SECONDARY, UiKit.TEXT))
	var plans: Array = AgendaEngine.st(c)["plans"]
	if not plans.is_empty():
		body.add_child(UiKit.section_header(Loc.t("agenda.plans")))
		for pl in plans:
			body.add_child(UiKit.paragraph(Loc.t("agenda.plan_line", {"template": Loc.t("agenda.t." + str(pl["template"])),
				"date": Loc.date_text(int(pl["day"])), "n": (pl["goals"] as Array).size(), "term": int(pl["term"])}), UiTokens.SECONDARY, UiKit.TEXT))


func _evaluation() -> void:
	var c := p()
	var ev := AgendaEngine.term_evaluation(c, w().day_index)
	body.add_child(UiKit.muted(Loc.t("agenda.eval_intro")))
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("agenda.plan_score"), AgendaEngine.score_text(float(ev["score"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("agenda.credibility"), Loc.pct(float(ev["credibility"]), 0), 0.0, true, false))
	var cats: Dictionary = ev["categories"]
	if cats.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("agenda.no_goals")))
	else:
		body.add_child(UiKit.section_header(Loc.t("agenda.by_category")))
		for cat in cats:
			var s := float(cats[cat]) / 100.0
			body.add_child(ProgressMeter.new().setup("%s · %s" % [Loc.t("goal.cat." + str(cat)), AgendaEngine.score_text(float(cats[cat]))], s,
				UiKit.severity_color(CabinetPage.score_sev(float(cats[cat])))))
	body.add_child(UiKit.paragraph(Loc.t("agenda.eval_formula"), UiTokens.MIN_TEXT, UiKit.MUTED))
	var terms: Array = AgendaEngine.st(c)["terms"]
	body.add_child(UiKit.section_header(Loc.t("agenda.past_terms")))
	if terms.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("agenda.no_terms")))
	for i in range(terms.size() - 1, -1, -1):
		var t: Dictionary = terms[i]
		var pr: Dictionary = t["promises"]
		var a := AlertCard.new().setup(CabinetPage.score_sev(float(t["score"])), Loc.t("agenda.term_n", {"n": int(t["index"]),
			"from": Loc.date_text(int(t["start_day"])), "to": Loc.date_text(int(t["end_day"]))}))
		a.line(Loc.t("agenda.term_score", {"score": AgendaEngine.score_text(float(t["score"])), "reason": Loc.t("agenda.reason." + str(t["reason"]))}))
		a.line(Loc.t("agenda.term_promises", {"kept": int(pr["kept"]), "partial": int(pr["partial"]), "broken": int(pr["broken"])}))
		a.line(Loc.t("agenda.term_cred", {"value": Loc.pct(float(t["credibility"]), 0)}))
		body.add_child(a)


# --- Plan creation (10.1–10.2) -----------------------------------------------------------------
func _new_plan() -> void:
	var c := p()
	var day := w().day_index
	if not AgendaEngine.current_plan(c).is_empty():
		body.add_child(UiKit.empty_state(Loc.t("agenda.err_has_plan")))
		return
	body.add_child(UiKit.muted(Loc.t("agenda.new_intro", {"months": AgendaEngine.months_left(c, day)})))
	if template_id == "" or drafts.is_empty():
		for tid in AgendaEngine.TEMPLATES:
			var n := NavigationCard.new().setup("government", Loc.t("agenda.t." + tid), Loc.t("agenda.t." + tid + ".desc"))
			n.pressed.connect(func() -> void:
				template_id = tid
				drafts = AgendaEngine.template_drafts(p(), w().globals, tid, w().day_index)
				update())
			body.add_child(n)
		var skip := UiKit.ghost_button(Loc.t("agenda.skip"), func() -> void:
			AgendaEngine.skip_plan(p(), w().day_index)
			go("agenda"))
		skip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(skip)
		return
	body.add_child(UiKit.section_header(Loc.t("agenda.t." + template_id), Loc.t("agenda.change_template"), func() -> void:
		drafts = []
		update()))
	body.add_child(UiKit.paragraph(Loc.t("agenda.edit_hint"), UiTokens.SECONDARY, UiKit.MUTED))
	for d in drafts:
		body.add_child(_draft_card(d))
	var probe: Array = []
	for d in drafts:
		if bool(d["include"]):
			probe.append({"indicator": d["indicator"], "kind": d["kind"]})
	for k in _conflicts_of(c, probe):
		body.add_child(AlertCard.new().setup("warn", Loc.t("goal.conflict_title"), Loc.t(str(k))))
	var b := UiKit.primary_button(Loc.t("agenda.confirm_plan"), func() -> void:
		var r := AgendaEngine.create_plan(p(), w().globals, template_id, drafts, w().day_index)
		drafts = []
		template_id = ""
		if r["ok"]:
			go("agenda_plan"))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)
	var skip2 := UiKit.ghost_button(Loc.t("agenda.skip"), func() -> void:
		AgendaEngine.skip_plan(p(), w().day_index)
		drafts = []
		go("agenda"))
	skip2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(skip2)


static func _conflicts_of(c: CountryState, list: Array) -> Array:
	var out: Array = []
	for d in list:
		for k in GoalEngine.conflicts(c, d):
			if not k in out:
				out.append(k)
	# Conflicts among the drafts themselves.
	var tmp := CountryState.new()
	tmp.sectors["agenda"] = {"goals": {}, "order": []}
	var i := 0
	for d in list:
		var id := "D%d" % i
		tmp.sectors["agenda"]["goals"][id] = {"indicator": d["indicator"], "kind": d["kind"], "status": "not_started", "owner": "president"}
		tmp.sectors["agenda"]["order"].append(id)
		i += 1
	for k in GoalEngine.conflicts(tmp):
		if not k in out:
			out.append(k)
	return out


func _draft_card(d: Dictionary) -> Control:
	var card := UiKit.card()
	var v := UiKit.vbox(6)
	card.add_child(v)
	var ind := str(d["indicator"])
	var fake := {"unit": IndicatorCatalog.unit(ind), "initial": float(d["initial"])}
	var top := UiKit.hbox(8)
	v.add_child(top)
	var t := UiKit.label(Loc.t("indic." + ind), UiTokens.BODY, UiKit.TEXT, "semibold")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(t)
	var cls := str(d["feasibility"]["class"])
	top.add_child(StatusBadge.new().setup(Loc.t("goal.diff." + cls), "good" if cls == "conservative" else ("info" if cls == "moderate" else ("warn" if cls == "ambitious" else "bad"))))
	var line := Loc.t("agenda.draft_line", {"now": GoalPage.val(fake, float(d["initial"])), "target": GoalPage.val(fake, float(d["target"])), "months": int(d["months"])})
	if str(d["kind"]) == "maintain":
		line = Loc.t("agenda.draft_line_maintain", {"bound": GoalPage.val(fake, float(d["target"])), "months": int(d["months"])})
	v.add_child(UiKit.label(line, UiTokens.SECONDARY, UiKit.MUTED))
	if str(d["kind"]) != "maintain":
		v.add_child(GoalEditorPage.target_stepper(ind, float(d["initial"]), float(d["target"]), func(x: float) -> void:
			d["target"] = x
			d["feasibility"] = GoalEngine.feasibility(ind, float(d["initial"]), x, int(d["months"]), str(d["kind"]))))
	v.add_child(UiKit.check(Loc.t("agenda.include"), bool(d["include"]), func(on: bool) -> void:
		d["include"] = on
		update()))
	v.add_child(UiKit.check(Loc.t("goal.promise_check"), bool(d.get("promise", false)), func(on: bool) -> void: d["promise"] = on))
	return card
