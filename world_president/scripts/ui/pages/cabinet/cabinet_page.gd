class_name CabinetPage
extends ShellPage
## WORLD CABINET interface (9.11), in the Government department:
##   wcabinet              Gabinete: summary, alerts, minister cards
##   cabinet_ministers     Ministros: one large card per minister
##   cabinet_proposals     Propostas pendentes (and decided ones)
##   cabinet_meetings      Reuniões: call a meeting, past meetings
##   cabinet_goals         Metas ministeriais
##   cabinet_evaluations   Avaliações (quarterly)
##   cabinet_appointments  Histórico de nomeações
## Ministers are fictional. They propose; the player decides through the
## existing institutions. There is no autopilot.

const SUBPAGES := ["cabinet_ministers", "cabinet_proposals", "cabinet_meetings", "cabinet_goals", "cabinet_evaluations", "cabinet_appointments"]

var mode := "wcabinet"


func setup_mode(m: String) -> CabinetPage:
	mode = m
	return self


func build() -> void:
	match mode:
		"wcabinet":
			_hub()
		"cabinet_ministers":
			_ministers()
		"cabinet_proposals":
			_proposals()
		"cabinet_meetings":
			_meetings()
		"cabinet_goals":
			_goals()
		"cabinet_evaluations":
			_evaluations()
		"cabinet_appointments":
			_appointments()


# --- Shared formatting ------------------------------------------------------------------------
## Evidence rows [key, fmt, value] → "Label: value".
static func ev_text(e: Array) -> String:
	return "%s: %s" % [Loc.t(str(e[0])), fmt_value(str(e[1]), float(e[2]))]


static func fmt_value(f: String, v: float) -> String:
	match f:
		"signed_pct":
			return Loc.signed_pct(v)
		"pct", "rate":
			return Loc.pct(v, 1)
		"pct2":
			return Loc.pct(v, 2)
		"num2", "index":
			return Loc.num(v, 2)
		"gini":
			return Loc.num(v, 3)
		"grouped", "count":
			return Loc.grouped(v)
		"level":
			return Loc.num(v, 1)
	return Loc.num(v, 2)


static func score_text(s: float) -> String:
	return "—" if s < 0.0 else "%s/100" % Loc.num(s, 0)


static func score_sev(s: float) -> String:
	if s < 0.0:
		return "info"
	return "good" if s >= 65.0 else ("warn" if s >= 45.0 else "bad")


static func event_text(ev: Dictionary) -> String:
	var args := {"area": Loc.t("ministry." + str(ev.get("area", ""))) if str(ev.get("area", "")) != "" else "",
		"cause": Loc.t("cab.cause." + str(ev.get("cause", ""))) if str(ev.get("cause", "")) != "" else ""}
	for k in ev.get("args", {}):
		args[k] = ev["args"][k]
	if args.has("value") and typeof(args["value"]) == TYPE_FLOAT:
		args["value"] = Loc.pct(float(args["value"]), 0)
	return Loc.t("cab.event." + str(ev["kind"]), args)


## Large minister card (9.11): name, office, competence, performance, trust,
## pending proposals.
func minister_card(c: CountryState, area: String) -> Control:
	var m := CabinetEngine.minister(c, area)
	var card := TapCard.new()
	var v := UiKit.vbox(6)
	card.add_child(v)
	var top := UiKit.hbox(8)
	v.add_child(top)
	var nm := UiKit.label(str(m.get("name", "—")), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(nm)
	if bool(m.get("interim", false)):
		top.add_child(StatusBadge.new().setup(Loc.t("cab.interim"), "warn"))
	elif float(m.get("satisfaction", 0.6)) < CabinetEngine.LOW_SATISFACTION:
		top.add_child(StatusBadge.new().setup(Loc.t("cab.unhappy"), "bad"))
	v.add_child(UiKit.label(Loc.t("cab.office", {"area": Loc.t("ministry." + area)}), UiTokens.SECONDARY, UiKit.MUTED))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 16)
	v.add_child(grid)
	var perf := CabinetEngine.performance(c, area)
	var pend := MinisterProposalEngine.of_area(c, area, ["pending"]).size()
	for pair in [[Loc.t("min.competence"), Loc.pct(float(m.get("competence", 0.0)), 0), UiKit.TEXT],
			[Loc.t("cab.performance"), score_text(perf), UiKit.severity_color(score_sev(perf)) if perf >= 0.0 else UiKit.MUTED],
			[Loc.t("cab.trust"), Loc.pct(float(m.get("trust", 0.6)), 0), UiKit.TEXT],
			[Loc.t("cab.pending"), str(pend), UiKit.WARN if pend > 0 else UiKit.TEXT]]:
		var cell := UiKit.vbox(0)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_child(UiKit.label(str(pair[0]), UiTokens.MIN_TEXT, UiKit.MUTED))
		cell.add_child(UiKit.label(str(pair[1]), UiTokens.BODY, pair[2], "semibold"))
		grid.add_child(cell)
	card.pressed.connect(go.bind("minister:" + area))
	return card


func proposal_card(p: Dictionary) -> NavigationCard:
	var desc := "%s · %s · %s" % [Loc.t("ministry." + str(p["area"])), Loc.t("cab.pstatus." + str(p["status"])),
		Loc.t("cab.cost_year", {"value": Loc.usd_bn(float(p["cost_usd"]))}) if absf(float(p["cost_usd"])) > 1e-6 else Loc.t("cab.no_direct_cost")]
	var n := NavigationCard.new().setup("government", Loc.t("cab.prob." + str(p["problem"])), desc,
		Loc.t("cab.prio_s." + str(p["priority"])) if str(p["status"]) == "pending" else "", "warn" if int(p["priority"]) == 3 else "info")
	n.pressed.connect(go.bind("cproposal:" + str(p["id"])))
	return n


# --- Hub --------------------------------------------------------------------------------------
func _hub() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("cab.intro")))
	var s := CabinetEngine.summary(c)
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("cab.avg_efficiency"), Loc.pct(float(s["efficiency"]), 0), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("cab.avg_performance"), score_text(float(s["performance"])), 0.0, true, false))
	var pend := MinisterProposalEngine.proposals(c, ["pending"]).size()
	g.add_child(MetricCard.new().setup(Loc.t("cab.pending_props"), str(pend), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("cab.crises"), str(int(s["crises"])), 0.0, false, false))
	var evs: Array = CabinetEngine.cabinet(c)["events"]
	if not evs.is_empty():
		var a := AlertCard.new().setup("info", Loc.t("cab.recent"))
		for i in range(evs.size() - 1, maxi(evs.size() - 6, -1), -1):
			a.line("%s — %s" % [Loc.date_text(int(evs[i].get("day", 0))), event_text(evs[i])])
		body.add_child(a)
	for r in SUBPAGES:
		var badge := str(pend) if r == "cabinet_proposals" and pend > 0 else ""
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r), badge, "warn")
		n.pressed.connect(go.bind(r))
		body.add_child(n)
	body.add_child(UiKit.section_header(Loc.t("nav.cabinet_ministers")))
	for area in MinistryEngine.MINISTRIES:
		if CabinetEngine.ministers(c).has(area):
			body.add_child(minister_card(c, area))
	body.add_child(UiKit.paragraph(Loc.t("cab.limits_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _ministers() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("min.fictional")))
	# Two columns only when two 300 px cards really fit (card_grid never goes below 2).
	var host: Container = body
	if UiKit.view_size().x - UiTokens.PAGE_MARGIN * 2 >= 600 + UiTokens.GAP:
		host = card_grid(300)
		body.add_child(host)
	for area in MinistryEngine.MINISTRIES:
		if CabinetEngine.ministers(c).has(area):
			host.add_child(minister_card(c, area))
	var n := NavigationCard.new().setup("government", Loc.t("cab.table"), Loc.t("cab.table_desc"))
	n.pressed.connect(go.bind("ministries"))
	body.add_child(n)


func _proposals() -> void:
	var c := p()
	var open := MinisterProposalEngine.proposals(c, MinisterProposalEngine.OPEN)
	body.add_child(UiKit.muted(Loc.t("cab.proposals_intro")))
	if open.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_proposals")))
	open.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["priority"]) > int(b["priority"]))
	for pr in open:
		body.add_child(proposal_card(pr))
	var closed := MinisterProposalEngine.proposals(c, ["submitted", "rejected", "expired"])
	if not closed.is_empty():
		body.add_child(UiKit.section_header(Loc.t("cab.decided")))
		closed.reverse()
		for pr in closed.slice(0, 15):
			body.add_child(proposal_card(pr))


func _meetings() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("cab.meetings_intro")))
	for kind in MinisterMeetingEngine.TYPES:
		var av := MinisterMeetingEngine.available(c, kind, w().day_index)
		var desc := Loc.t("cab.meet.desc." + kind)
		if not av["ok"]:
			desc = Loc.t(str(av["reason"]), {"days": int(av.get("days", 0))})
		var n := NavigationCard.new().setup("government", Loc.t("cab.meet." + kind), desc,
			Loc.t("cab.meet.available") if av["ok"] and kind == "emergency" else "", "bad")
		n.pressed.connect(go.bind("meeting:" + kind))
		if not av["ok"]:
			n.modulate.a = 0.6
		body.add_child(n)
	var hist: Array = CabinetEngine.cabinet(c)["meetings"]
	body.add_child(UiKit.section_header(Loc.t("cab.past_meetings")))
	if hist.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_meetings")))
	for i in range(hist.size() - 1, maxi(hist.size() - 12, -1), -1):
		var mt: Dictionary = hist[i]
		var who: String = ", ".join(mt["participants"].map(func(a: String) -> String: return Loc.t("ministry." + a)))
		var choice := str(mt["choice"])
		var ctext := Loc.t("cab.meet.no_choice") if choice == "" else (Loc.t("cab.meet.opt." + choice) if str(mt["kind"]) == "individual" else Loc.t("cab.meet.chose", {"area": Loc.t("ministry." + choice)}))
		body.add_child(UiKit.paragraph("%s · %s — %s. %s" % [Loc.date_text(int(mt["day"])), Loc.t("cab.meet." + str(mt["kind"])), who, ctext], UiTokens.SECONDARY, UiKit.TEXT))


func _goals() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("cab.goals_intro")))
	var list := GoalEngine.goals(c, "ministers")
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_goals")))
	for gl in list:
		body.add_child(GoalPage.goal_card(self, c, gl))
	var b := UiKit.primary_button(Loc.t("cab.new_goal"), func() -> void:
		var sheet := ActionSheet.open_on(get_tree().current_scene, Loc.t("cab.choose_minister"))
		for area in MinistryEngine.MINISTRIES:
			sheet.add_action("government", Loc.t("ministry." + area), go.bind("goal_new:" + area), str(CabinetEngine.minister(c, area).get("name", ""))))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(b)


func _evaluations() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("cab.eval_intro")))
	var rows: Array = []
	for area in MinistryEngine.MINISTRIES:
		var evs: Array = CabinetEngine.cabinet(c)["evaluations"].get(area, [])
		if evs.is_empty():
			continue
		var last: Dictionary = evs[-1]
		var prev := float(evs[-2]["score"]) if evs.size() > 1 else float(last["score"])
		rows.append({"area": area, "name": Loc.t("ministry." + area), "score": float(last["score"]), "delta": float(last["score"]) - prev,
			"results": float(last["parts"]["results"]), "goals": float(last["parts"]["goals"])})
	if rows.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_evals")))
		return
	body.add_child(ResponsiveTable.new().setup([
		{"key": "name", "title": Loc.t("min.area")},
		{"key": "score", "title": Loc.t("cab.score"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 0)},
		{"key": "delta", "title": Loc.t("cab.change"), "right": true, "format": func(v: float) -> String: return ("+" if v >= 0.0 else "") + Loc.num(v, 1)},
		{"key": "results", "title": Loc.t("cab.part.results"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)},
		{"key": "goals", "title": Loc.t("cab.part.goals"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)},
	], rows, func(r: Dictionary) -> void: go("minister:" + str(r["area"])), "score", true))
	body.add_child(UiKit.paragraph(Loc.t("cab.eval_method"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _appointments() -> void:
	var c := p()
	var list: Array = CabinetEngine.cabinet(c)["appointments"]
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_appointments")))
	for i in range(list.size() - 1, -1, -1):
		var ap: Dictionary = list[i]
		var txt := Loc.t("cab.appointed", {"name": str(ap["name"]), "area": Loc.t("ministry." + str(ap["area"])),
			"previous": str(ap["previous"]) if str(ap["previous"]) != "" else "—"})
		var row := UiKit.vbox(2)
		row.add_child(UiKit.label(txt, UiTokens.SECONDARY, UiKit.TEXT))
		row.add_child(UiKit.label("%s · %s · %s %s" % [Loc.date_text(int(ap["day"])), Loc.t("cab.reason." + str(ap["reason"])),
			Loc.t("min.competence"), Loc.pct(float(ap["competence"]), 0)], UiTokens.MIN_TEXT, UiKit.MUTED))
		body.add_child(row)
