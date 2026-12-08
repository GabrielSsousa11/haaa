class_name ProjectTemplatePage
extends ShellPage
## One megaproject type: description, objective, what it delivers through the
## existing systems, prerequisites and an editor (scale, funding, pace,
## maintenance; components for energy independence) with the quote and the
## economic, financial and fiscal evaluation before anything is decided.
## Proposing only creates the project; it then needs a feasibility study and
## an approval.

var tid := ""
var _cfg := {}
var _preview: VBoxContainer


func setup(id: String) -> ProjectTemplatePage:
	tid = id
	route = "ptemplate:" + id
	return self


func build() -> void:
	var c := p()
	var t := MegaprojectEngine.template(tid)
	if t.is_empty() or c.sectors.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.unknown")))
		return
	if _cfg.is_empty():
		_cfg = MegaprojectEngine.default_cfg(c, tid)
	body.add_child(StatusBadge.new().setup(Loc.t("mega.cat." + str(t["cat"])), "info"))
	body.add_child(UiKit.paragraph(Loc.t("mega.d." + tid), UiTokens.BODY, UiKit.TEXT))
	body.add_child(UiKit.label(Loc.t("mega.objective") + ": " + Loc.t("mega.bk." + str(t["bk"])), UiTokens.SECONDARY, UiKit.MUTED))
	var av := MegaprojectEngine.availability(c, tid)
	if not av["ok"]:
		var a := AlertCard.new().setup("warn", Loc.t("mega.unavailable"))
		for r in av["reasons"]:
			a.line(Loc.t(str(r)))
		body.add_child(a)
	if not t["prereq"].is_empty():
		body.add_child(UiKit.section_header(Loc.t("mega.prereqs")))
		for r in t["prereq"]:
			var ok := MegaprojectEngine.prereq_ok(c, r)
			body.add_child(UiKit.label(("✓ " if ok else "✗ ") + prereq_text(r), UiTokens.SECONDARY, UiKit.GOOD if ok else UiKit.BAD))
	body.add_child(UiKit.section_header(Loc.t("mega.configure")))
	var sc := PolicyStepper.new().setup(Loc.t("mega.scale"), 0.5, 2.0, 0.25, float(_cfg["scale"]), func(v: float) -> String: return Loc.t("mega.scale_x", {"value": Loc.num(v, 2)}))
	sc.value_changed.connect(func(v: float) -> void: _set_cfg("scale", v))
	body.add_child(sc)
	body.add_child(UiKit.label(Loc.t("mega.funding"), UiTokens.SECONDARY, UiKit.MUTED))
	var funds: Array = MegaprojectEngine.FUNDING
	var fo := UiKit.option(funds.map(func(f: String) -> String: return Loc.t("mega.funding." + f)), funds.find(str(_cfg["funding"])))
	fo.item_selected.connect(func(i: int) -> void: _set_cfg("funding", funds[i]))
	body.add_child(fo)
	body.add_child(UiKit.label(Loc.t("mega.pace"), UiTokens.SECONDARY, UiKit.MUTED))
	var paces: Array = MegaprojectEngine.PACE.keys()
	var po := UiKit.option(paces.map(func(x: String) -> String: return Loc.t("mega.pace." + x)), paces.find(str(_cfg["pace"])))
	po.item_selected.connect(func(i: int) -> void: _set_cfg("pace", paces[i]))
	body.add_child(po)
	var mt := PolicyStepper.new().setup(Loc.t("mega.maintenance"), 0.0, 1.5, 0.25, float(_cfg["maint"]), func(v: float) -> String: return Loc.pct(v, 0))
	mt.value_changed.connect(func(v: float) -> void: _set_cfg("maint", v))
	body.add_child(mt)
	if tid == "energy_independence":
		_ei_editor()
	_preview = UiKit.vbox(6)
	body.add_child(_preview)
	_update_preview()
	var b := UiKit.primary_button(Loc.t("mega.propose"), _propose)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = not av["ok"]
	body.add_child(b)
	var sim := UiKit.button(Loc.t("forecast.simulate"), func() -> void:
		go(ForecastPage.open({"kind": "megaproject", "template": tid, "cfg": _cfg.duplicate(true)}, Loc.t("mega.t." + tid), "ptemplate:" + tid, 48)))
	sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sim.disabled = not av["ok"]
	body.add_child(sim)
	body.add_child(UiKit.paragraph(Loc.t("mega.propose_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _ei_editor() -> void:
	body.add_child(UiKit.section_header(Loc.t("mega.ei.components")))
	var comps: Dictionary = _cfg["components"]
	for k in (MegaprojectEngine.data().get("ei_components", {}) as Dictionary).keys():
		var st := PolicyStepper.new().setup(Loc.t("mega.eic." + str(k)), 0.0, 1.0, 0.05, float(comps.get(k, 0.0)), func(v: float) -> String: return Loc.pct(v, 0))
		st.value_changed.connect(func(v: float) -> void:
			comps[k] = v
			_update_preview())
		body.add_child(st)
	var srcs := ["solar", "wind", "hydro", "nuclear", "gas", "biomass", "geothermal"]
	body.add_child(UiKit.label(Loc.t("mega.ei.source"), UiTokens.SECONDARY, UiKit.MUTED))
	var so := UiKit.option(srcs.map(func(s: String) -> String: return Loc.t("energy." + s) if Loc.has_key("energy." + s) else s), srcs.find(str(_cfg["source"])))
	so.item_selected.connect(func(i: int) -> void: _set_cfg("source", srcs[i]))
	body.add_child(so)


func _set_cfg(k: String, v: Variant) -> void:
	_cfg[k] = v
	_update_preview()


static func prereq_text(r: Dictionary) -> String:
	match str(r["k"]):
		"tech":
			return Loc.t("mega.pr.tech", {"value": Loc.num(float(r["min"]) * 100.0, 0)})
		"component":
			return Loc.t("mega.pr.component", {"name": Loc.t("infra.component." + str(r["id"])) if Loc.has_key("infra.component." + str(r["id"])) else str(r["id"])})
		"inst":
			return Loc.t("mega.pr.inst", {"n": int(r["min"])})
		"industry":
			return Loc.t("mega.pr.industry", {"name": Loc.t("industry." + str(r["id"]))})
		"coast":
			return Loc.t("mega.pr.coast")
	return str(r["k"])


func _update_preview() -> void:
	if _preview == null:
		return
	UiKit.clear(_preview)
	var c := p()
	var q := MegaprojectEngine.quote(c, w().globals, tid, _cfg)
	quote_block(_preview, c, q, card_grid(150))
	if not bool(q["funding_ok"]):
		_preview.add_child(AlertCard.new().setup("bad", Loc.t("mega.why.funding"), Loc.t("mega.funding_why." + str(_cfg["funding"]))))


## Cost, schedule, fiscal weight, jobs, maintenance, evaluation, deliverables
## and risks of a quote (also used for revisions on the project page).
static func quote_block(parent: Control, c: CountryState, q: Dictionary, g: GridContainer) -> void:
	parent.add_child(UiKit.section_header(Loc.t("mega.quote")))
	parent.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("mega.cost_expected"), Loc.usd_bn(float(q["cost"])), 0.0, false, false,
		Loc.t("mega.base", {"value": Loc.usd_bn(float(q["cost_base"]))})))
	g.add_child(MetricCard.new().setup(Loc.t("mega.public_cost"), Loc.usd_bn(float(q["public_cost"])), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.duration"), Loc.t("biz.n_months", {"n": int(q["months_expected"])}), 0.0, false, false,
		Loc.t("mega.planned", {"n": int(q["months"])})))
	g.add_child(MetricCard.new().setup(Loc.t("mega.annual_public"), Loc.pct(float(q["annual_public_gdp"]), 2), 0.0, false, false, Loc.t("mega.of_gdp_year")))
	g.add_child(MetricCard.new().setup(Loc.t("biz.jobs_direct"), Loc.grouped(float(q["jobs"]) * 1000.0), 0.0, true, false, Loc.t("mega.construction")))
	g.add_child(MetricCard.new().setup(Loc.t("mega.maint_year"), Loc.usd_bn(float(q["maint_year"])), 0.0, false, false, Loc.t("biz.per_year")))
	eval_block(parent, q["eval"])
	parent.add_child(UiKit.section_header(Loc.t("mega.delivers")))
	for line in effects_text(q["effects"]):
		parent.add_child(UiKit.label("• " + str(line), UiTokens.SECONDARY, UiKit.TEXT))
	if float(q["energy_need"]) > 0.0:
		parent.add_child(UiKit.label(Loc.t("mega.energy_need", {"value": Loc.num(float(q["energy_need"]), 2)}), UiTokens.SECONDARY, UiKit.MUTED))
	var a := AlertCard.new().setup("warn", Loc.t("mega.risks"))
	a.line(Loc.t("mega.delay_risk", {"value": Loc.pct(float(q["delay_risk"]), 0)}))
	a.line(Loc.t("mega.overrun_risk", {"value": Loc.pct(float(q["overrun_risk"]), 0)}))
	for r in q["risks"]:
		a.line(Loc.t("mega.risk." + str(r)))
	a.line(Loc.t("mega.env_impact." + ("high" if float(q["env"]) >= 0.4 else ("medium" if float(q["env"]) >= 0.15 else "low"))))
	parent.add_child(a)


static func eval_block(parent: Control, ev: Dictionary) -> void:
	parent.add_child(UiKit.section_header(Loc.t("mega.evaluation")))
	var econ := float(ev["econ_npv"])
	parent.add_child(UiKit.label(Loc.t("mega.npv_econ") + ": " + Loc.usd_bn(econ) + " · " + Loc.t("mega.bcr", {"value": Loc.num(float(ev["bcr"]), 2)}),
		UiTokens.BODY, UiKit.GOOD if econ > 0.0 else UiKit.BAD, "semibold"))
	parent.add_child(UiKit.label(Loc.t("mega.npv_fin") + ": " + Loc.usd_bn(float(ev["fin_npv"])), UiTokens.SECONDARY, UiKit.GOOD if float(ev["fin_npv"]) > 0.0 else UiKit.MUTED))
	parent.add_child(UiKit.label(Loc.t("mega.npv_fiscal") + ": " + Loc.usd_bn(float(ev["fiscal_npv"])), UiTokens.SECONDARY, UiKit.GOOD if float(ev["fiscal_npv"]) > 0.0 else UiKit.MUTED))
	if int(ev["payback"]) > 0:
		parent.add_child(UiKit.label(Loc.t("mega.payback", {"n": int(ev["payback"])}), UiTokens.SECONDARY, UiKit.MUTED))
	parent.add_child(UiKit.label(Loc.t("mega.util_eff", {"util": Loc.pct(float(ev["utilisation"]), 0), "eff": Loc.pct(float(ev["efficiency"]), 0)}), UiTokens.SECONDARY, UiKit.MUTED))
	parent.add_child(UiKit.paragraph(Loc.t("mega.npv_note", {"social": Loc.pct(float(ev["rate_social"]), 0), "fin": Loc.pct(float(ev["rate_fin"]), 1),
		"gov": Loc.pct(float(ev["rate_gov"]), 1), "years": MegaprojectEngine.HORIZON_YEARS}), UiTokens.MIN_TEXT, UiKit.MUTED))


static func effects_text(effects: Array) -> Array:
	var out: Array = []
	for e in effects:
		var amt := float(e[2])
		match str(e[0]):
			"gw":
				out.append(Loc.t("mega.fx.gw", {"value": Loc.num(amt, 2), "source": Loc.t("energy." + str(e[1])) if Loc.has_key("energy." + str(e[1])) else str(e[1])}))
			"storage":
				out.append(Loc.t("mega.fx.storage", {"value": Loc.num(amt, 1)}))
			"interconnect":
				out.append(Loc.t("mega.fx.interconnect", {"value": Loc.num(amt, 1)}))
			"eff":
				out.append(Loc.t("mega.fx.eff", {"value": Loc.pct(amt, 1)}))
			"comp":
				out.append(Loc.t("mega.fx.comp", {"name": Loc.t("infra.component." + str(e[1])) if Loc.has_key("infra.component." + str(e[1])) else str(e[1]), "value": Loc.pct(amt, 1)}))
			"housing":
				out.append(Loc.t("mega.fx.housing", {"value": Loc.pp(amt, 1)}))
			"coverage":
				out.append(Loc.t("mega.fx.coverage", {"value": Loc.pp(amt, 1)}))
			"facility", "inst":
				out.append(Loc.t("mega.fx.facility", {"value": Loc.num(amt, 1), "name": Loc.t("mega.fac." + str(e[1]))}))
			"ind":
				out.append(Loc.t("mega.fx.ind", {"value": Loc.usd_bn(amt), "name": Loc.t("industry." + str(e[1]))}))
	return out


func _propose() -> void:
	var c := p()
	var q := MegaprojectEngine.quote(c, w().globals, tid, _cfg)
	var text := Loc.t("mega.confirm_propose", {"cost": Loc.usd_bn(float(q["cost"])), "public": Loc.usd_bn(float(q["public_cost"])),
		"months": int(q["months_expected"]), "gdp": Loc.pct(float(q["annual_public_gdp"]), 2)})
	ConfirmSheet.ask(get_tree().current_scene, Loc.t("mega.propose"), text, Loc.t("mega.propose"), func() -> void:
		var r := MegaprojectEngine.propose(w(), c, tid, _cfg)
		if not r["ok"]:
			EventBus.notification_posted.emit({"type": "infra", "key": str(r["error"]), "country": c.id, "severity": "bad", "args": {}})
			return
		w().add_action_log({"type": "projects", "action": "propose", "project": tid, "value": float(q["cost"])})
		EventBus.state_changed.emit()
		go("mproject:" + str(r["id"])))
