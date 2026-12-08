class_name CabinetProposalPage
extends ShellPage
## A ministerial proposal (route cproposal:<id>, 9.4): minister, problem,
## evidence, objective, measures, cost, time, expected impacts, risks, whether
## it needs Congress, priority. Actions: Aprovar (through the institutions),
## Recusar, Solicitar revisão, Ajustar orçamento, Solicitar simulação, Adiar.

var proposal_id := ""
var _scale := 1.0


func setup(id: String) -> CabinetProposalPage:
	proposal_id = id
	return self


func build() -> void:
	var c := p()
	var pr := MinisterProposalEngine.proposal(c, proposal_id)
	if pr.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("cab.no_proposal")))
		return
	_scale = float(pr["scale"])
	var st := str(pr["status"])
	body.add_child(UiKit.label(Loc.t("cab.prob." + str(pr["problem"])), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
	var row := UiKit.flow(8)
	body.add_child(row)
	row.add_child(StatusBadge.new().setup(Loc.t("cab.pstatus." + st), "warn" if st == "pending" else "info"))
	row.add_child(StatusBadge.new().setup(Loc.t("cab.priority." + str(pr["priority"])), "bad" if int(pr["priority"]) == 3 else "info"))
	if str(pr["origin"]) == "meeting":
		row.add_child(StatusBadge.new().setup(Loc.t("cab.from_meeting"), "info"))
	var who := Loc.t("cab.by", {"name": str(pr["minister"]), "area": Loc.t("ministry." + str(pr["area"]))})
	var nav := NavigationCard.new().setup("government", who, Loc.t("cab.open_minister"))
	nav.pressed.connect(go.bind("minister:" + str(pr["area"])))
	body.add_child(nav)
	# Problem and evidence.
	body.add_child(UiKit.section_header(Loc.t("cab.problem")))
	body.add_child(UiKit.paragraph(Loc.t("cab.probdesc." + str(pr["problem"])), UiTokens.SECONDARY, UiKit.TEXT))
	for e in pr["evidence"]:
		body.add_child(UiKit.label("• " + CabinetPage.ev_text(e), UiTokens.SECONDARY, UiKit.MUTED))
	body.add_child(UiKit.section_header(Loc.t("cab.objective")))
	body.add_child(UiKit.paragraph(Loc.t("cab.obj." + str(pr["problem"])), UiTokens.SECONDARY, UiKit.TEXT))
	# Measures.
	body.add_child(UiKit.section_header(Loc.t("cab.measures")))
	var dec := MinisterProposalEngine.decision(c, pr)
	if dec.is_empty():
		body.add_child(UiKit.paragraph(Loc.t("cab.measure.advice", {"screen": Routes.title(str(pr["spec"].get("route", "diplomacy")))}), UiTokens.SECONDARY, UiKit.TEXT))
	else:
		for l in ForecastPage.describe(c, dec):
			body.add_child(UiKit.label("• " + str(l), UiTokens.SECONDARY, UiKit.TEXT))
	# Cost, time, route.
	var g := card_grid(150)
	body.add_child(g)
	var cost := float(pr["cost_usd"])
	g.add_child(MetricCard.new().setup(Loc.t("cab.cost"), Loc.usd_bn(absf(cost)) if absf(cost) > 1e-6 else "—", 0.0, false, false,
		Loc.t("cab.saving_year") if cost < 0.0 else Loc.t("biz.per_year")))
	if float(pr.get("total_usd", 0.0)) > 0.0:
		g.add_child(MetricCard.new().setup(Loc.t("mega.cost_expected"), Loc.usd_bn(float(pr["total_usd"])), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("cab.time"), Loc.t("forecast.h", {"n": int(pr["months"])}), 0.0, true, false, Loc.t("cab.time_note")))
	g.add_child(MetricCard.new().setup(Loc.t("cab.uncertainty"), "± " + Loc.pct(float(pr["uncertainty"]), 0), 0.0, false, false, Loc.t("cab.uncertainty_note")))
	body.add_child(UiKit.label(Loc.t("cab.route." + str(pr["route"])), UiTokens.SECONDARY, UiKit.MUTED))
	# Expected impacts and risks.
	body.add_child(UiKit.section_header(Loc.t("cab.impacts")))
	for im in pr["impacts"]:
		var good := int(im[1]) * IndicatorCatalog.dir(str(im[0])) > 0 if IndicatorCatalog.has(str(im[0])) else int(im[1]) < 0
		body.add_child(UiKit.label("%s %s" % ["▲" if int(im[1]) > 0 else "▼", Loc.t("indic." + str(im[0]))], UiTokens.SECONDARY, UiKit.GOOD if good else UiKit.BAD))
	body.add_child(UiKit.paragraph(Loc.t("cab.impacts_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	if not (pr["risks"] as Array).is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("forecast.risks"))
		for rk in pr["risks"]:
			a.line(Loc.t(str(rk)))
		body.add_child(a)
	if not st in ["pending", "postponed"]:
		if st == "revision":
			body.add_child(UiKit.muted(Loc.t("cab.in_revision", {"date": Loc.date_text(int(pr["until_day"]))})))
		elif st == "postponed":
			body.add_child(UiKit.muted(Loc.t("cab.postponed_until", {"date": Loc.date_text(int(pr["until_day"]))})))
		return
	# Budget adjustment.
	if not str(pr["spec"]["type"]) in ["advice", "cap"] and st == "pending":
		var stp := PolicyStepper.new().setup(Loc.t("cab.adjust_budget"), 0.5, 1.5, 0.1, _scale, func(v: float) -> String: return Loc.pct(v, 0))
		stp.value_changed.connect(func(v: float) -> void:
			MinisterProposalEngine.adjust(p(), w().globals, proposal_id, v)
			update())
		body.add_child(stp)
	# Buttons.
	var ap := UiKit.primary_button(Loc.t("cab.approve"), _approve)
	ap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(ap)
	if not dec.is_empty():
		var sim := UiKit.button(Loc.t("cab.simulate"), func() -> void:
			go(ForecastPage.open(dec, Loc.t("cab.prob." + str(pr["problem"])), "cproposal:" + proposal_id, 24 if str(dec["kind"]) != "megaproject" else 48)))
		sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(sim)
	var r2 := UiKit.hbox(8)
	body.add_child(r2)
	for b in [["cab.revise", _revise, st == "pending" and int(pr["revisions"]) < MinisterProposalEngine.MAX_REVISIONS],
			["cab.postpone", _postpone, st == "pending"]]:
		var bt := UiKit.button(Loc.t(str(b[0])), b[1])
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bt.disabled = not bool(b[2])
		r2.add_child(bt)
	var rej := UiKit.ghost_button(Loc.t("cab.reject"), func() -> void:
		ConfirmSheet.ask(get_tree().current_scene, Loc.t("cab.reject"), Loc.t("cab.reject_confirm"), Loc.t("cab.reject"), func() -> void:
			_done(MinisterProposalEngine.reject(p(), proposal_id, w().day_index)), true))
	rej.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(rej)


func _approve() -> void:
	var c := p()
	var pr := MinisterProposalEngine.proposal(c, proposal_id)
	ConfirmSheet.ask(get_tree().current_scene, Loc.t("cab.approve"), Loc.t("cab.approve_confirm." + str(pr["route"])), Loc.t("cab.approve"), func() -> void:
		var title := Loc.t("cab.bill_title", {"problem": Loc.t("cab.prob." + str(pr["problem"])), "area": Loc.t("ministry." + str(pr["area"]))})
		var r := MinisterProposalEngine.approve(w(), c, proposal_id, title)
		if r.get("ok", false) and r.has("bill"):
			var key := "bill.decreed" if str(r["bill"].get("status", "")) == "decreed" else "bill.submitted"
			var n := {"type": "bill", "key": key, "country": c.id, "severity": "info", "args": {"title": title}}
			w().add_news(n.duplicate(true))
		_done(r)
		if r.get("ok", false) and r.has("project"):
			go("mproject:" + str(r["project"]))
		elif r.get("ok", false) and r.has("screen"):
			go(str(r["screen"])))


func _revise() -> void:
	_done(MinisterProposalEngine.request_revision(p(), proposal_id, w().day_index))


func _postpone() -> void:
	_done(MinisterProposalEngine.postpone(p(), proposal_id, w().day_index))


func _done(r: Dictionary) -> void:
	EventBus.notification_posted.emit({"type": "cabinet", "key": "cab.done" if r.get("ok", false) else str(r.get("error", "cab.err_state")),
		"country": w().player_id, "severity": "good" if r.get("ok", false) else "bad", "args": {}})
	EventBus.state_changed.emit()
	update()
