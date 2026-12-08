class_name ProposalPage
extends ShellPage
## One investment proposal and its negotiation (5.10 / 5.11): project data,
## fiscal evaluation (VPL fiscal with and without the incentive, deadweight)
## and the player's answer: accept, reject, ask for a revision or send a
## counter-proposal (smaller incentive, more obligations, job and investment
## targets, technology transfer). The company answers with a probability that
## follows its own project value against its best alternative.

var proposal_id := ""
var _terms := {}
var _preview: VBoxContainer


func setup(id: String) -> ProposalPage:
	proposal_id = id
	route = "proposal:" + id
	return self


func build() -> void:
	var pr := FdiService.proposal(w(), proposal_id)
	if pr.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("biz.no_proposals")))
		return
	var co := BusinessEngine.company(w(), pr["company"])
	body.add_child(UiKit.label(Loc.t("biz.pkind." + str(pr["kind"])), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
	body.add_child(StatusBadge.new().setup(Loc.t("biz.pstatus." + str(pr["status"])), "warn" if pr["status"] == "open" else "info"))
	var cn := NavigationCard.new().setup("industry", str(pr["company_name"]), "%s · %s" % [Loc.country_name(str(pr["origin"])), BizUi.kind_text(co)])
	cn.pressed.connect(go.bind("company:" + str(pr["company"])))
	body.add_child(cn)
	if co.get("kind", "") == "real":
		body.add_child(UiKit.paragraph(Loc.t("biz.proposal_sim_notice"), UiTokens.SECONDARY, UiKit.MUTED))
	match str(pr["kind"]):
		"fdi":
			_fdi(pr)
		"incentive":
			body.add_child(UiKit.paragraph(Loc.t("biz.incentive_detail", {"industry": Loc.t("industry." + str(pr["industry"])),
				"rate": Loc.pct(float(pr["rate"]), 0), "cost": Loc.usd_bn(float(pr["annual_cost_usd"]))}), UiTokens.BODY, UiKit.TEXT))
			_simple_answers(pr)
		"rescue":
			body.add_child(UiKit.paragraph(Loc.t("biz.rescue_detail", {"amount": Loc.usd_bn(float(pr["invest"])),
				"jobs": Loc.grouped(float(pr["jobs_direct"]) * 1000.0)}), UiTokens.BODY, UiKit.TEXT))
			_simple_answers(pr)
	var hist: Array = pr.get("history", [])
	if not hist.is_empty():
		body.add_child(UiKit.section_header(Loc.t("biz.negotiation")))
		for h in hist:
			var dt := SimCalendar.date_of(int(h["day"]))
			body.add_child(UiKit.label("%02d/%02d/%d · %s" % [int(dt["day"]), int(dt["month"]), int(dt["year"]), Loc.t("biz.answer." + str(h["action"]))], UiTokens.SECONDARY, UiKit.MUTED))


func _fdi(pr: Dictionary) -> void:
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("biz.invest_value"), Loc.usd_bn(float(pr["invest"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.build_time"), Loc.t("biz.n_months", {"n": int(pr["months"])}), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.jobs_direct"), Loc.grouped(float(pr["jobs_direct"]) * 1000.0), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.jobs_indirect"), Loc.grouped(float(pr["jobs_indirect"]) * 1000.0), 0.0, true, false, Loc.t("biz.estimate")))
	g.add_child(MetricCard.new().setup(Loc.t("biz.capacity"), Loc.usd_bn(float(pr["cap_add"])), 0.0, true, false, Loc.t("industry." + str(pr["industry"]))))
	g.add_child(MetricCard.new().setup(Loc.t("biz.energy_need"), Loc.num(float(pr["energy_need"]), 2) + " " + Loc.t("biz.twh"), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.logistics"), Loc.t("biz.level." + str(pr["logistics"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.public_infra"), Loc.usd_bn(float(pr["infra_public"])), 0.0, false, false))
	body.add_child(UiKit.label(Loc.t("biz.asked", {"holiday": Loc.pct(float(pr["asked"]["tax_holiday"]), 0), "years": int(pr["asked"]["years"])}), UiTokens.BODY, UiKit.TEXT, "semibold"))
	if not pr["risks"].is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("biz.risks"))
		for r in pr["risks"]:
			a.line(Loc.t("biz.risk." + str(r)))
		body.add_child(a)
	if pr["status"] != "open":
		_fiscal_block(body, pr)
		return
	# Negotiation editor.
	body.add_child(UiKit.section_header(Loc.t("biz.your_terms")))
	_terms = {"tax_holiday": float(pr["incentive"]["tax_holiday"]), "years": int(pr["incentive"]["years"]),
		"jobs_min": float(pr["obligations"]["jobs_min"]), "invest_min": float(pr["obligations"]["invest_min"]),
		"tech_transfer": bool(pr["obligations"]["tech_transfer"])}
	var hol := PolicyStepper.new().setup(Loc.t("biz.tax_holiday"), 0.0, 1.0, 0.05, float(_terms["tax_holiday"]), func(v: float) -> String: return Loc.pct(v, 0))
	hol.value_changed.connect(func(v: float) -> void: _set_term("tax_holiday", v))
	body.add_child(hol)
	var yrs := PolicyStepper.new().setup(Loc.t("biz.years"), 0.0, 15.0, 1.0, float(_terms["years"]), func(v: float) -> String: return Loc.t("biz.n_years", {"n": int(v)}))
	yrs.value_changed.connect(func(v: float) -> void: _set_term("years", int(v)))
	body.add_child(yrs)
	var jd := float(pr["jobs_direct"])
	var jobs := PolicyStepper.new().setup(Loc.t("biz.jobs_target"), 0.0, jd * 1.5, maxf(jd * 0.05, 0.001), float(_terms["jobs_min"]),
		func(v: float) -> String: return Loc.grouped(v * 1000.0))
	jobs.value_changed.connect(func(v: float) -> void: _set_term("jobs_min", v))
	body.add_child(jobs)
	var inv := float(pr["invest"])
	var invs := PolicyStepper.new().setup(Loc.t("biz.invest_target"), inv * 0.5, inv * 1.5, maxf(inv * 0.05, 0.001), float(_terms["invest_min"]),
		func(v: float) -> String: return Loc.usd_bn(v))
	invs.value_changed.connect(func(v: float) -> void: _set_term("invest_min", v))
	body.add_child(invs)
	if FdiService.tech_transfer_allowed(pr):
		body.add_child(UiKit.check(Loc.t("biz.tech_transfer"), bool(_terms["tech_transfer"]), func(on: bool) -> void: _set_term("tech_transfer", on)))
	_preview = UiKit.vbox(6)
	body.add_child(_preview)
	_update_preview()
	var acc := UiKit.primary_button(Loc.t("biz.accept_terms"), _answer.bind("accept"))
	acc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(acc)
	var cnt := UiKit.large_button(Loc.t("biz.send_counter"), _answer.bind("counter"))
	cnt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(cnt)
	var row := UiKit.hbox(8)
	body.add_child(row)
	var rev := UiKit.button(Loc.t("biz.ask_revision"), _answer.bind("revise"))
	rev.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(rev)
	var rej := UiKit.ghost_button(Loc.t("biz.reject"), _answer.bind("reject"))
	rej.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(rej)


func _set_term(k: String, v: Variant) -> void:
	_terms[k] = v
	_update_preview()


## Evaluation of the terms being edited, on a copy (nothing changes until the
## player sends them).
func _update_preview() -> void:
	if _preview == null:
		return
	UiKit.clear(_preview)
	var pr := FdiService.proposal(w(), proposal_id).duplicate(true)
	pr["incentive"]["tax_holiday"] = float(_terms["tax_holiday"])
	pr["incentive"]["years"] = int(_terms["years"])
	pr["obligations"]["jobs_min"] = float(_terms["jobs_min"])
	pr["obligations"]["invest_min"] = float(_terms["invest_min"])
	pr["obligations"]["tech_transfer"] = bool(_terms["tech_transfer"])
	pr["fiscal"] = FdiService.fiscal_npv(w(), pr)
	_fiscal_block(_preview, pr)
	var pa := FdiService.acceptance(w(), pr)
	_preview.add_child(ProgressMeter.new().setup(Loc.t("biz.p_accept", {"value": Loc.pct(pa, 0)}), pa, UiKit.GOOD if pa >= 0.5 else UiKit.WARN))


func _fiscal_block(parent: Control, pr: Dictionary) -> void:
	var f: Dictionary = pr["fiscal"]
	parent.add_child(UiKit.section_header(Loc.t("biz.fiscal_eval")))
	var g := card_grid(150)
	parent.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("biz.npv_with"), Loc.usd_bn(float(f["npv_with"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("biz.npv_without"), Loc.usd_bn(float(f["npv_without"])), 0.0, true, false, Loc.t("biz.deadweight", {"value": Loc.pct(float(f["deadweight"]), 0)})))
	var inc := float(f["incremental"])
	var ic := MetricCard.new().setup(Loc.t("biz.npv_incremental"), Loc.usd_bn(inc), 0.0, true, false, Loc.t("biz.good_deal") if inc > 0.0 else Loc.t("biz.bad_deal"))
	g.add_child(ic)
	g.add_child(MetricCard.new().setup(Loc.t("biz.renuncia"), Loc.usd_bn(float(f["annual_renuncia"])), 0.0, false, false, Loc.t("biz.per_year")))
	parent.add_child(UiKit.paragraph(Loc.t("biz.npv_formula", {"rate": Loc.pct(float(f["rate"]), 1)}), UiTokens.MIN_TEXT, UiKit.MUTED))


func _simple_answers(pr: Dictionary) -> void:
	if pr["status"] != "open":
		return
	var acc := UiKit.primary_button(Loc.t("biz.accept"), _answer.bind("accept"))
	acc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(acc)
	var rej := UiKit.ghost_button(Loc.t("biz.reject"), _answer.bind("reject"))
	rej.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(rej)


func _answer(action: String) -> void:
	var terms := _terms.duplicate() if action == "counter" else {}
	var r := FdiService.respond(w(), proposal_id, action, terms)
	var res := str(r.get("result", "error"))
	var sev := "good" if res == "accepted" or res == "revised" else ("bad" if res in ["withdrawn", "error"] else "info")
	EventBus.notification_posted.emit({"type": "business", "key": "biz.result." + res, "country": w().player_id, "severity": sev,
		"args": {"company": str(FdiService.proposal(w(), proposal_id).get("company_name", ""))}})
	w().add_action_log({"type": "business", "action": "proposal_" + action, "company": proposal_id, "value": 0.0})
	EventBus.state_changed.emit()
	update()
