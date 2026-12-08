class_name MegaprojectPage
extends ShellPage
## One megaproject (7.11): progress bar (physical and financial), cost spent and
## remaining, schedule, next stage, stages, main risks, current and future
## benefits, recorded overruns with their causes and delays. Actions depend on
## the state: commission the feasibility study, approve, revise, expand,
## suspend, resume and cancel. Every action shows its financial consequences
## (computed on a copy) before it is confirmed.

var project_id := ""


func setup(id: String) -> MegaprojectPage:
	project_id = id
	route = "mproject:" + id
	return self


func _p() -> Dictionary:
	return MegaprojectEngine.project(p(), project_id)


func build() -> void:
	var c := p()
	var pr := _p()
	if pr.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.unknown")))
		return
	var st := str(pr["status"])
	body.add_child(StatusBadge.new().setup(Loc.t("mega.status." + st), ProjectsPage.status_sev(st)))
	body.add_child(UiKit.label(Loc.t("mega.cat." + str(pr["cat"])) + " · " + Loc.t("mega.funding." + str(pr["funding"])) + " · " +
		Loc.t("mega.pace." + str(pr["pace"])), UiTokens.SECONDARY, UiKit.MUTED))
	body.add_child(UiKit.paragraph(Loc.t("mega.d." + str(pr["template"])), UiTokens.SECONDARY, UiKit.TEXT))
	if str(pr["blocked"]) != "" and st in ["planning", "construction", "partial", "study"]:
		body.add_child(AlertCard.new().setup("warn", Loc.t("mega.blocked_title"), Loc.t("mega.blocked." + str(pr["blocked"]))))
	_actions(pr)
	# Progress.
	var ev: Dictionary = pr.get("eval", MegaprojectEngine.evaluate(c, pr))
	var remaining := MegaprojectEngine.remaining_cost(c, w().globals, pr)
	var fin_prog := float(pr["spent_usd"]) / maxf(float(pr["spent_usd"]) + remaining, 1e-9)
	body.add_child(ProgressMeter.new().setup(Loc.t("mega.physical", {"value": Loc.pct(float(pr["progress"]), 0)}), float(pr["progress"]),
		UiKit.WARN if int(pr["months_late"]) > 0 else UiKit.ACCENT))
	body.add_child(ProgressMeter.new().setup(Loc.t("mega.financial", {"value": Loc.pct(fin_prog, 0)}), fin_prog, UiKit.INFO, 10.0))
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("mega.spent"), Loc.usd_bn(float(pr["spent_usd"])), 0.0, false, false,
		Loc.t("mega.public_part", {"value": Loc.usd_bn(float(pr["spent_public_usd"]))})))
	g.add_child(MetricCard.new().setup(Loc.t("mega.remaining"), Loc.usd_bn(remaining), 0.0, false, false, Loc.t("mega.at_today_prices")))
	var today := w().day_index
	var end_text := Loc.t("mega.status.done") if st == "done" else Loc.date_text(MegaprojectEngine.expected_end_day(c, pr, today))
	g.add_child(MetricCard.new().setup(Loc.t("mega.expected_end"), end_text, 0.0, true, false,
		Loc.t("mega.late_n", {"n": int(pr["months_late"])}) if int(pr["months_late"]) > 0 else Loc.t("mega.on_time")))
	var nxt := MegaprojectEngine.next_stage(pr)
	g.add_child(MetricCard.new().setup(Loc.t("mega.current_stage"), Loc.t("mega.stage." + nxt) if nxt != "" else "—", 0.0, true, false,
		Loc.t("mega.stage_n", {"n": int(pr["stage"]) + 1, "of": MegaprojectEngine.STAGES.size()})))
	g.add_child(MetricCard.new().setup(Loc.t("biz.jobs_direct"), Loc.grouped(float(pr["jobs"]) * 1000.0), 0.0, true, false, Loc.t("mega.construction")))
	g.add_child(MetricCard.new().setup(Loc.t("mega.operational"), Loc.pct(float(pr["op"]), 0), 0.0, true, false,
		Loc.t("mega.quality", {"value": Loc.pct(float(pr["op"]) / maxf(float(pr["built"]), 1e-9), 0)}) if float(pr["built"]) > 0.0 else Loc.t("mega.not_operating")))
	# Stages.
	body.add_child(UiKit.section_header(Loc.t("mega.stages")))
	for i in MegaprojectEngine.STAGES.size():
		var s: Array = MegaprojectEngine.STAGES[i]
		var sp := float(pr["stage_prog"][i])
		var col := UiKit.GOOD if sp >= 1.0 else (UiKit.ACCENT if i == int(pr["stage"]) else UiKit.MUTED)
		body.add_child(ProgressMeter.new().setup("%d. %s · %s" % [i + 1, Loc.t("mega.stage." + str(s[0])), Loc.pct(sp, 0)], sp, col, 8.0))
	# Benefits.
	body.add_child(UiKit.section_header(Loc.t("mega.benefits")))
	var full := float(ev["potential"]) * float(ev["utilisation"]) * float(ev["efficiency"])
	var bg := card_grid(150)
	body.add_child(bg)
	bg.add_child(MetricCard.new().setup(Loc.t("mega.benefit_now"), Loc.usd_bn(float(pr["benefit_now"])), 0.0, true, false, Loc.t("biz.per_year")))
	bg.add_child(MetricCard.new().setup(Loc.t("mega.benefit_full"), Loc.usd_bn(full), 0.0, true, false, Loc.t("mega.when_complete")))
	bg.add_child(MetricCard.new().setup(Loc.t("mega.benefit_acc"), Loc.usd_bn(float(pr["benefit_acc"])), 0.0, true, false))
	bg.add_child(MetricCard.new().setup(Loc.t("mega.maint_year"), Loc.usd_bn(float(pr["maint_usd_year"]) if float(pr["built"]) > 0.0 else float(ev["maint_year"])), 0.0, false, false,
		Loc.t("mega.maint_level", {"value": Loc.pct(float(pr["maint_level"]), 0)})))
	for line in ProjectTemplatePage.effects_text(pr["effects"]):
		body.add_child(UiKit.label("• " + str(line), UiTokens.SECONDARY, UiKit.TEXT))
	ProjectTemplatePage.eval_block(body, ev)
	# Risks and overruns.
	var a := AlertCard.new().setup("warn", Loc.t("mega.risks"))
	a.line(Loc.t("mega.delay_risk", {"value": Loc.pct(float(ev["delay_risk"]), 0)}))
	a.line(Loc.t("mega.overrun_risk", {"value": Loc.pct(float(ev["overrun_risk"]), 0)}))
	for r in MegaprojectEngine.template(str(pr["template"]))["risks"]:
		a.line(Loc.t("mega.risk." + str(r)))
	body.add_child(a)
	_overruns(pr)
	if bool(pr["revealed"]) and absf(float(pr["hidden"])) > 0.005:
		body.add_child(UiKit.label(Loc.t("mega.study_revealed", {"value": Loc.signed_pct(float(pr["hidden"]), 1)}), UiTokens.SECONDARY, UiKit.MUTED))
	var lg: Array = pr["log"]
	if not lg.is_empty():
		body.add_child(UiKit.section_header(Loc.t("mega.history")))
		for i in range(lg.size() - 1, maxi(-1, lg.size() - 9), -1):
			body.add_child(UiKit.label("%s · %s" % [Loc.date_text(int(lg[i][0])), Loc.t("mega.log." + str(lg[i][1]))], UiTokens.SECONDARY, UiKit.MUTED))


func _overruns(pr: Dictionary) -> void:
	var ex: Dictionary = pr["excess"]
	var any := false
	for k in ex:
		if absf(float(ex[k])) > 1e-4:
			any = true
	if not any and pr["delays"].is_empty():
		return
	body.add_child(UiKit.section_header(Loc.t("mega.overruns")))
	for k in ex:
		if absf(float(ex[k])) > 1e-4:
			body.add_child(UiKit.label("%s: %s" % [Loc.t("mega.cause." + str(k)), Loc.usd_bn(float(ex[k]))], UiTokens.SECONDARY,
				UiKit.BAD if float(ex[k]) > 0.0 else UiKit.GOOD))
	for o in pr["overruns"].slice(maxi(0, pr["overruns"].size() - 5)):
		body.add_child(UiKit.label(Loc.t("mega.overrun_line", {"month": int(o[0]), "stage": Loc.t("mega.stage." + str(MegaprojectEngine.STAGES[int(o[1])][0])),
			"value": Loc.usd_bn(float(o[2])), "why": Loc.t("mega.risk." + str(o[3]))}), UiTokens.SECONDARY, UiKit.MUTED))
	for d in pr["delays"].slice(maxi(0, pr["delays"].size() - 5)):
		body.add_child(UiKit.label(Loc.t("mega.delay_line", {"month": int(d[0]), "stage": Loc.t("mega.stage." + str(MegaprojectEngine.STAGES[int(d[1])][0])),
			"why": Loc.t("mega.risk." + str(d[2]))}), UiTokens.SECONDARY, UiKit.MUTED))


# --- Actions ----------------------------------------------------------------------------------
func _actions(pr: Dictionary) -> void:
	var st := str(pr["status"])
	var row := UiKit.vbox(6)
	body.add_child(row)
	match st:
		"proposed":
			_btn(row, "mega.act.study", _study, true)
			_btn(row, "mega.act.revise", _revise_sheet)
			_btn(row, "mega.act.cancel", _confirm.bind("cancel"))
		"awaiting":
			_btn(row, "mega.act.approve", _approve, true)
			_btn(row, "mega.act.revise", _revise_sheet)
			_btn(row, "mega.act.cancel", _confirm.bind("cancel"))
		"study", "approved", "planning", "construction", "partial":
			_btn(row, "mega.act.revise", _revise_sheet)
			if st != "study":
				_btn(row, "mega.act.expand", _expand_sheet)
			_btn(row, "mega.act.suspend", _confirm.bind("suspend"))
			_btn(row, "mega.act.cancel", _confirm.bind("cancel"))
		"suspended":
			_btn(row, "mega.act.resume", _resume, true)
			_btn(row, "mega.act.cancel", _confirm.bind("cancel"))
		"done":
			_btn(row, "mega.act.maintenance", _revise_sheet)
			_btn(row, "mega.act.expand", _expand_sheet)
		"cancelled":
			if float(pr["built"]) > 0.0:
				_btn(row, "mega.act.maintenance", _revise_sheet)
	# WORLD FORECAST: simulate the action before deciding (8.2).
	var sims: Array = []
	match st:
		"study", "approved", "planning", "construction", "partial":
			sims = ["suspend", "cancel"]
		"suspended":
			sims = ["resume", "cancel"]
	for a in sims:
		_btn(row, "forecast.sim." + str(a), func() -> void:
			go(ForecastPage.open({"kind": "megaproject_action", "id": project_id, "action": a, "name": ProjectsPage.project_name(pr)},
				Loc.t("mega.act." + str(a)) + " · " + ProjectsPage.project_name(pr), "mproject:" + project_id, 48)))


func _btn(parent: Control, key: String, cb: Callable, primary := false) -> void:
	var b := UiKit.primary_button(Loc.t(key), cb) if primary else UiKit.button(Loc.t(key), cb)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(b)


func _after(r: Dictionary, action: String) -> void:
	var c := p()
	if not bool(r.get("ok", false)):
		EventBus.notification_posted.emit({"type": "infra", "key": str(r.get("error", "mega.err.state")), "country": c.id, "severity": "bad", "args": {}})
	else:
		w().add_action_log({"type": "projects", "action": action, "project": project_id, "value": 0.0})
	EventBus.state_changed.emit()
	if action == "expand" and str(r.get("id", project_id)) != project_id:
		go("mproject:" + str(r["id"]))
		return
	update()


func _study() -> void:
	var c := p()
	var pr := _p()
	var cost := float(pr["cost_base"]) * float(MegaprojectEngine.STAGES[0][1])
	ConfirmSheet.ask(get_tree().current_scene, Loc.t("mega.act.study"), Loc.t("mega.confirm_study", {"cost": Loc.usd_bn(cost),
		"months": int(ceil(MegaprojectEngine.stage_months(pr, 0)))}), Loc.t("mega.act.study"), func() -> void:
		_after(MegaprojectEngine.start_study(w(), c, project_id), "study"))


func _approve() -> void:
	var c := p()
	var pr := _p()
	var ev: Dictionary = pr.get("eval", MegaprojectEngine.evaluate(c, pr))
	var cm := MegaprojectEngine.commitments(c, pr)
	var text := Loc.t("mega.confirm_approve", {"cost": Loc.usd_bn(float(ev["cost_expected"])), "years": cm.size(),
		"first": Loc.usd_bn(float(cm[0]) if not cm.is_empty() else 0.0), "npv": Loc.usd_bn(float(ev["econ_npv"])), "fiscal": Loc.usd_bn(float(ev["fiscal_npv"]))})
	ConfirmSheet.ask(get_tree().current_scene, Loc.t("mega.act.approve"), text, Loc.t("mega.act.approve"), func() -> void:
		_after(MegaprojectEngine.approve(w(), c, project_id), "approve"))


func _resume() -> void:
	_after(MegaprojectEngine.resume(w(), p(), project_id), "resume")


func consequences_text(pv: Dictionary) -> String:
	var lines: Array = []
	lines.append(Loc.t("mega.cq.cost", {"value": Loc.usd_bn(float(pv["cost_delta"]))}))
	lines.append(Loc.t("mega.cq.public", {"value": Loc.usd_bn(float(pv["public_delta"]))}))
	if int(pv["months_delta"]) != 0:
		lines.append(Loc.t("mega.cq.months", {"n": int(pv["months_delta"])}))
	lines.append(Loc.t("mega.cq.npv", {"value": Loc.usd_bn(float(pv["npv_delta"]))}))
	lines.append(Loc.t("mega.cq.fiscal", {"value": Loc.usd_bn(float(pv["fiscal_delta"]))}))
	if float(pv["penalty"]) > 0.0:
		lines.append(Loc.t("mega.cq.penalty", {"value": Loc.usd_bn(float(pv["penalty"]))}))
	if float(pv["sunk"]) > 0.0:
		lines.append(Loc.t("mega.cq.sunk", {"value": Loc.usd_bn(float(pv["sunk"]))}))
	if not bool(pv["funding_ok"]):
		lines.append(Loc.t("mega.why.funding"))
	return "\n".join(lines)


func _confirm(action: String) -> void:
	var c := p()
	var pv := MegaprojectEngine.preview(w(), c, project_id, action)
	var text := Loc.t("mega.cq_intro." + action) + "\n\n" + consequences_text(pv)
	ConfirmSheet.ask(get_tree().current_scene, Loc.t("mega.act." + action), text, Loc.t("mega.act." + action), func() -> void:
		var r: Dictionary = MegaprojectEngine.suspend(w(), c, project_id) if action == "suspend" else MegaprojectEngine.cancel(w(), c, project_id)
		_after(r, action), action == "cancel")


func _revise_sheet() -> void:
	var c := p()
	var pr := _p()
	var cfg := {"funding": str(pr["funding"]), "pace": str(pr["pace"]), "maint": float(pr["maint_level"])}
	if pr["status"] in ["proposed", "awaiting"]:
		cfg["scale"] = float(pr["scale"])
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("mega.act.revise"))
	var out := UiKit.vbox(4)
	var refresh := func() -> void:
		UiKit.clear(out)
		var pv := MegaprojectEngine.preview(w(), c, project_id, "revise", cfg)
		out.add_child(UiKit.paragraph(consequences_text(pv), UiTokens.SECONDARY, UiKit.TEXT))
	if pr["status"] in ["proposed", "awaiting"]:
		var sc := PolicyStepper.new().setup(Loc.t("mega.scale"), 0.5, 2.0, 0.25, float(cfg["scale"]), func(v: float) -> String: return Loc.t("mega.scale_x", {"value": Loc.num(v, 2)}))
		sc.value_changed.connect(func(v: float) -> void:
			cfg["scale"] = v
			refresh.call())
		s.content.add_child(sc)
	if not pr["status"] in ["done", "cancelled"]:
		var funds: Array = MegaprojectEngine.FUNDING
		s.content.add_child(UiKit.label(Loc.t("mega.funding"), UiTokens.SECONDARY, UiKit.MUTED))
		var fo := UiKit.option(funds.map(func(f: String) -> String: return Loc.t("mega.funding." + f)), funds.find(str(cfg["funding"])))
		fo.item_selected.connect(func(i: int) -> void:
			cfg["funding"] = funds[i]
			refresh.call())
		s.content.add_child(fo)
		var paces: Array = MegaprojectEngine.PACE.keys()
		s.content.add_child(UiKit.label(Loc.t("mega.pace"), UiTokens.SECONDARY, UiKit.MUTED))
		var po := UiKit.option(paces.map(func(x: String) -> String: return Loc.t("mega.pace." + x)), paces.find(str(cfg["pace"])))
		po.item_selected.connect(func(i: int) -> void:
			cfg["pace"] = paces[i]
			refresh.call())
		s.content.add_child(po)
	var mt := PolicyStepper.new().setup(Loc.t("mega.maintenance"), 0.0, 1.5, 0.25, float(cfg["maint"]), func(v: float) -> String: return Loc.pct(v, 0))
	mt.value_changed.connect(func(v: float) -> void:
		cfg["maint"] = v
		refresh.call())
	s.content.add_child(mt)
	s.content.add_child(UiKit.paragraph(Loc.t("mega.maint_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	s.content.add_child(out)
	refresh.call()
	var ok := UiKit.primary_button(Loc.t("mega.confirm_changes"), func() -> void:
		s.dismiss()
		_after(MegaprojectEngine.revise(w(), c, project_id, cfg), "revise"))
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(ok)


func _expand_sheet() -> void:
	var c := p()
	var pr := _p()
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("mega.act.expand"))
	if pr["status"] == "done":
		s.content.add_child(UiKit.paragraph(Loc.t("mega.expand_done_note"), UiTokens.SECONDARY, UiKit.MUTED))
	var choice := {"extra": 0.5}
	var out := UiKit.vbox(4)
	var refresh := func() -> void:
		UiKit.clear(out)
		if pr["status"] == "done":
			var q := MegaprojectEngine.quote(c, w().globals, str(pr["template"]), {"scale": float(choice["extra"]), "funding": pr["funding"],
				"pace": pr["pace"], "maint": pr["maint_level"], "components": pr["cfg"].get("components", {}), "source": pr["cfg"].get("source", "solar")})
			out.add_child(UiKit.paragraph(Loc.t("mega.cq.new_project", {"cost": Loc.usd_bn(float(q["cost"])), "months": int(q["months_expected"])}), UiTokens.SECONDARY, UiKit.TEXT))
		else:
			out.add_child(UiKit.paragraph(consequences_text(MegaprojectEngine.preview(w(), c, project_id, "expand", choice)), UiTokens.SECONDARY, UiKit.TEXT))
	var st := PolicyStepper.new().setup(Loc.t("mega.extra_scale"), 0.25, 1.0, 0.25, 0.5, func(v: float) -> String: return "+" + Loc.pct(v / maxf(float(pr["scale"]), 1e-9), 0))
	st.value_changed.connect(func(v: float) -> void:
		choice["extra"] = v
		refresh.call())
	s.content.add_child(st)
	s.content.add_child(out)
	refresh.call()
	var ok := UiKit.primary_button(Loc.t("mega.act.expand"), func() -> void:
		s.dismiss()
		_after(MegaprojectEngine.expand(w(), c, project_id, float(choice["extra"])), "expand"))
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(ok)
