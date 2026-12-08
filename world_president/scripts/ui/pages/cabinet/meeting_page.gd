class_name MeetingPage
extends ShellPage
## A ministerial meeting (route meeting:<type>, 9.5): the briefing, then each
## minister's position with the evidence behind it. Conflicting positions are
## marked. The player chooses one option (it becomes a proposal that still
## needs approval) or decides nothing; ministers react to the choice.

var kind := "economic"
var _meeting: Dictionary = {}


func setup(k: String) -> MeetingPage:
	kind = k
	return self


func build() -> void:
	var c := p()
	var av := MinisterMeetingEngine.available(c, kind, w().day_index)
	body.add_child(UiKit.muted(Loc.t("cab.meet.desc." + kind)))
	if not av["ok"]:
		body.add_child(UiKit.empty_state(Loc.t(str(av["reason"]), {"days": int(av.get("days", 0))})))
		return
	_meeting = MinisterMeetingEngine.prepare(c, w().globals, kind)
	if not (_meeting["emergency"] as Dictionary).is_empty():
		var em: Dictionary = _meeting["emergency"]
		var a := AlertCard.new().setup("bad", Loc.t("cab.emerg." + str(em["cause"])))
		for e in em["evidence"]:
			a.line(CabinetPage.ev_text(e))
		body.add_child(a)
	if not (_meeting["briefing"] as Array).is_empty():
		body.add_child(UiKit.section_header(Loc.t("cab.briefing")))
		var g := card_grid(150)
		body.add_child(g)
		for b in _meeting["briefing"]:
			g.add_child(MetricCard.new().setup(Loc.t("indic." + str(b[0])), CabinetPage.fmt_value(IndicatorCatalog.unit(str(b[0])), float(b[1])), 0.0, true, false))
	if kind == "goals":
		for gl in GoalEngine.goals(c, "ministers", GoalEngine.OPEN):
			body.add_child(GoalPage.goal_card(self, c, gl))
	body.add_child(UiKit.section_header(Loc.t("cab.positions")))
	for x in _meeting["positions"]:
		var card := UiKit.card()
		var v := UiKit.vbox(4)
		card.add_child(v)
		v.add_child(UiKit.label("%s — %s" % [Loc.t("ministry." + str(x["area"])), str(x["minister"])], UiTokens.BODY, UiKit.TEXT, "semibold"))
		var stance := Loc.t("cab.stance." + str(x["stance"]))
		var d: Dictionary = x["detected"]
		if not d.is_empty() and str(x["stance"]) != "restrain":
			stance += " " + Loc.t("cab.stance_on", {"problem": Loc.t("cab.prob." + str(d["problem"]))})
		v.add_child(UiKit.paragraph(stance, UiTokens.SECONDARY, UiKit.TEXT))
		for e in x["evidence"]:
			v.add_child(UiKit.label("• " + CabinetPage.ev_text(e), UiTokens.MIN_TEXT, UiKit.MUTED))
		if bool(x.get("conflict", false)):
			v.add_child(StatusBadge.new().setup(Loc.t("cab.conflict"), "warn"))
		body.add_child(card)
	body.add_child(UiKit.section_header(Loc.t("cab.decision")))
	for a in _meeting["options"]:
		var b := UiKit.button(Loc.t("cab.meet.follow", {"area": Loc.t("ministry." + str(a))}), _decide.bind(str(a)))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(b)
	var none := UiKit.ghost_button(Loc.t("cab.meet.no_decision"), _decide.bind(""))
	none.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(none)
	body.add_child(UiKit.paragraph(Loc.t("cab.meet.note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _decide(area: String) -> void:
	var r := MinisterMeetingEngine.decide(p(), w().globals, _meeting, area, w().day_index)
	EventBus.state_changed.emit()
	if str(r.get("proposal", "")) != "":
		go("cproposal:" + str(r["proposal"]))
	else:
		go("cabinet_meetings")
