class_name MinisterPage
extends ShellPage
## One minister (route minister:<area>): profile (9.2), competences (9.3),
## efficiency and its factors (9.8), indicators, goals (9.6), proposals,
## evaluations (9.10) and the actions of 9.11: call a meeting, adjust goals,
## replace the minister.

var area := ""


func setup(a: String) -> MinisterPage:
	area = a
	return self


func build() -> void:
	var c := p()
	var m := CabinetEngine.minister(c, area)
	if m.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_minister")))
		return
	body.add_child(UiKit.label(str(m["name"]), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
	var line := Loc.t("cab.office", {"area": Loc.t("ministry." + area)}) + " · " + Loc.t("cab.months_in_office", {"n": int(m.get("months", 0))})
	body.add_child(UiKit.label(line, UiTokens.SECONDARY, UiKit.MUTED))
	if bool(m.get("interim", false)):
		body.add_child(AlertCard.new().setup("warn", Loc.t("cab.interim"), Loc.t("cab.interim_desc")))
	body.add_child(UiKit.muted(Loc.t("min.fictional")))
	# Profile.
	body.add_child(UiKit.section_header(Loc.t("cab.profile")))
	var g := card_grid(140)
	body.add_child(g)
	var perf := CabinetEngine.performance(c, area)
	g.add_child(MetricCard.new().setup(Loc.t("cab.performance"), CabinetPage.score_text(perf), 0.0, true, false))
	for k in ["competence", "experience", "execution", "planning", "negotiation", "integrity", "support", "loyalty", "popularity", "trust", "satisfaction", "risk_tolerance"]:
		var title := Loc.t("cab.attr." + k)
		g.add_child(MetricCard.new().setup(title, Loc.pct(float(m.get(k, 0.0)), 0), 0.0, true, false))
	var pri: Array = m.get("priorities", [])
	body.add_child(UiKit.label(Loc.t("cab.priorities", {"list": ", ".join(pri.map(func(x: String) -> String: return Loc.t("cab.pri." + x)))}),
		UiTokens.SECONDARY, UiKit.TEXT))
	# Competences.
	var skills: Array = CabinetEngine.COMPETENCES.get(area, {}).get("skills", [])
	body.add_child(UiKit.label(Loc.t("cab.competences", {"list": ", ".join(skills.map(func(x: String) -> String: return Loc.t("cab.skill." + x)))}),
		UiTokens.SECONDARY, UiKit.MUTED))
	# Efficiency (9.8).
	var e := CabinetEngine.efficiency_parts(c, area)
	body.add_child(UiKit.section_header(Loc.t("cab.efficiency")))
	body.add_child(ProgressMeter.new().setup(Loc.t("cab.efficiency_value", {"value": Loc.pct(float(e["norm"]), 0), "mult": Loc.num(float(e["value"]), 2)}), float(e["norm"])))
	var rows: Array = []
	for k in ["competence", "experience", "resources", "stability", "coordination"]:
		rows.append({"f": Loc.t("cab.factor." + k), "v": float(e[k])})
	body.add_child(ResponsiveTable.new().setup([{"key": "f", "title": Loc.t("cab.factor")},
		{"key": "v", "title": Loc.t("cab.value"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 2)}], rows, Callable(), "", false))
	body.add_child(UiKit.paragraph(Loc.t("cab.efficiency_note", {"waste": Loc.usd_bn(CabinetEngine.waste_usd(c, area))}), UiTokens.MIN_TEXT, UiKit.MUTED))
	# Indicators of the area.
	var kpis: Array = CabinetEngine.COMPETENCES.get(area, {}).get("kpi", [])
	if not kpis.is_empty():
		body.add_child(UiKit.section_header(Loc.t("cab.indicators")))
		for k in kpis:
			var v := IndicatorCatalog.value(c, w().globals, k)
			if not is_nan(v):
				body.add_child(UiKit.label("%s: %s" % [Loc.t("indic." + str(k)), CabinetPage.fmt_value(IndicatorCatalog.unit(k), v)], UiTokens.SECONDARY, UiKit.TEXT))
	# Goals.
	body.add_child(UiKit.section_header(Loc.t("cab.goals"), Loc.t("cab.new_goal"), go.bind("goal_new:" + area)))
	var goals := GoalEngine.goals(c, area)
	if goals.is_empty():
		body.add_child(UiKit.muted(Loc.t("cab.no_goals_minister")))
	for gl in goals:
		body.add_child(GoalPage.goal_card(self, c, gl))
	# Proposals.
	var props := MinisterProposalEngine.of_area(c, area, [])
	if not props.is_empty():
		body.add_child(UiKit.section_header(Loc.t("cab.proposals")))
		props.reverse()
		for pr in props.slice(0, 6):
			var n := NavigationCard.new().setup("government", Loc.t("cab.prob." + str(pr["problem"])), Loc.t("cab.pstatus." + str(pr["status"])))
			n.pressed.connect(go.bind("cproposal:" + str(pr["id"])))
			body.add_child(n)
	# Evaluations.
	var evs: Array = CabinetEngine.cabinet(c)["evaluations"].get(area, [])
	if not evs.is_empty():
		body.add_child(UiKit.section_header(Loc.t("nav.cabinet_evaluations")))
		var last: Dictionary = evs[-1]
		for k in CabinetEngine.EVAL_WEIGHTS:
			body.add_child(ProgressMeter.new().setup("%s (%s)" % [Loc.t("cab.part." + k), Loc.pct(float(CabinetEngine.EVAL_WEIGHTS[k]), 0)], float(last["parts"][k])))
		var hist: Array = m.get("history", [])
		if hist.size() >= 2:
			body.add_child(UiKit.label(Loc.t("cab.history", {"list": " → ".join(hist.map(func(x: float) -> String: return Loc.num(x, 0)))}), UiTokens.SECONDARY, UiKit.MUTED))
	# Actions (9.11).
	body.add_child(UiKit.section_header(Loc.t("cab.actions")))
	var meet := UiKit.primary_button(Loc.t("cab.call_meeting"), _meeting_sheet)
	meet.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	meet.disabled = not MinisterMeetingEngine.individual_available(c, area, w().day_index)
	body.add_child(meet)
	var adj := UiKit.button(Loc.t("cab.adjust_goals"), go.bind("goal_new:" + area))
	adj.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(adj)
	var rep := UiKit.button(Loc.t("cab.replace"), _replace_sheet)
	rep.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(rep)


func _meeting_sheet() -> void:
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("cab.call_meeting"))
	s.content.add_child(UiKit.paragraph(Loc.t("cab.meet.individual_intro"), UiTokens.SECONDARY, UiKit.MUTED))
	for opt in MinisterMeetingEngine.INDIVIDUAL_OPTIONS:
		s.add_action("government", Loc.t("cab.meet.opt." + opt), func() -> void:
			var r := MinisterMeetingEngine.individual(p(), area, opt, w().day_index)
			_done(r), Loc.t("cab.meet.opt_desc." + opt))


func _replace_sheet() -> void:
	var c := p()
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("cab.replace"))
	s.content.add_child(UiKit.paragraph(Loc.t("cab.replace_note"), UiTokens.SECONDARY, UiKit.MUTED))
	for cand in CabinetEngine.candidates(c, area, w().day_index):
		var desc := "%s %s · %s %s · %s %s · %s %s" % [Loc.t("min.competence"), Loc.pct(float(cand["competence"]), 0),
			Loc.t("cab.attr.experience"), Loc.pct(float(cand["experience"]), 0), Loc.t("cab.attr.integrity"), Loc.pct(float(cand["integrity"]), 0),
			Loc.t("cab.attr.loyalty"), Loc.pct(float(cand["loyalty"]), 0)]
		s.add_action("government", str(cand["name"]), func() -> void:
			ConfirmSheet.ask(get_tree().current_scene, Loc.t("cab.replace"), Loc.t("cab.replace_confirm", {"name": str(cand["name"])}),
				Loc.t("min.appoint"), func() -> void:
					_done(GameManager.act("minister.appoint", {"area": area, "person": cand}))), desc)


func _done(r: Dictionary) -> void:
	EventBus.notification_posted.emit({"type": "cabinet", "key": "cab.done" if r.get("ok", false) else str(r.get("error", "cab.err_state")),
		"country": w().player_id, "severity": "good" if r.get("ok", false) else "bad", "args": {}})
	EventBus.state_changed.emit()
	update()
