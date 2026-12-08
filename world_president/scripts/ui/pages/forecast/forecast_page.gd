class_name ForecastPage
extends ShellPage
## WORLD FORECAST interface (8.11).
##   forecast          hub: how to simulate, saved studies, comparison picker
##   forecast_result   proposed decision, horizon and detail, progress with
##                     cancellation, fiscal cost, comparison with the
##                     reference, charts, scenarios, risks, advisor
##                     explanation; Adjust, Simulate again, Save study,
##                     Approve (through the existing institutions), Cancel
##   forecast_compare  up to three saved studies side by side (8.9)
## The simulator is free and needs no ads. Nothing is approved here without
## the normal route (Congress or decree, project study and approval, company
## management rules).

const MODES := ["forecast", "forecast_result", "forecast_compare"]
const LEVEL_IDS := ["quick", "standard", "advanced"]

static var request: Dictionary = {}       # {decision, title, origin, horizon, level, salt}
static var result: ForecastResult = null
static var job_id := -1
static var compare_sel: Array = []
static var viewing_study := false

var mode := "forecast"
var _bar: ProgressMeter
var _chart_metric := "gdp"


func setup_mode(m: String) -> ForecastPage:
	mode = m
	return self


## Opens the results page for a decision coming from an editor.
static func open(decision: Dictionary, title: String, origin: String, horizon: int = 24) -> String:
	if job_id >= 0 and _manager() != null:
		_manager().cancel(job_id)
	job_id = -1
	request = {"decision": decision, "title": title, "origin": origin, "horizon": horizon, "level": str(request.get("level", "quick")), "salt": 0}
	result = null
	viewing_study = false
	return "forecast_result"


static func _manager() -> ForecastJobManager:
	var tree := Engine.get_main_loop() as SceneTree
	return tree.root.get_node_or_null("Forecast") as ForecastJobManager if tree != null else null


func _ready() -> void:
	var m := _manager()
	if m != null:
		m.job_progress.connect(_on_progress)
		m.job_finished.connect(_on_finished)


func _on_progress(id: int, frac: float) -> void:
	if id == job_id and _bar != null and is_instance_valid(_bar):
		_bar.set_value(frac)


func _on_finished(id: int, r: ForecastResult) -> void:
	if id != job_id:
		return
	job_id = -1
	result = r
	if is_inside_tree() and visible:
		update()


func build() -> void:
	match mode:
		"forecast":
			_hub()
		"forecast_result":
			_result_page()
		"forecast_compare":
			_compare()


# --- Formatting ------------------------------------------------------------------------------
static func value_text(metric: String, v: float) -> String:
	if str(ForecastEngine.METRICS[metric][0]) == "pct":
		return Loc.signed_pct(v, 2)
	return Loc.pp(v, 2)


static func value_color(metric: String, v: float) -> Color:
	if absf(v) < 1e-5:
		return UiKit.MUTED
	var good := (v > 0.0) == bool(ForecastEngine.METRICS[metric][1])
	return UiKit.GOOD if good else UiKit.BAD


## Plain description of a decision, one line per change.
static func describe(c: CountryState, decision: Dictionary) -> Array:
	var out: Array = []
	match str(decision.get("kind", "")):
		"changes":
			var ch: Dictionary = decision.get("changes", {})
			for k in ch.get("tax", {}):
				out.append(Loc.t("forecast.d.tax", {"name": Loc.t("tax." + str(k)), "from": Loc.pct(float(c.tax_rates.get(k, 0.0)), 1), "to": Loc.pct(float(ch["tax"][k]), 1)}))
			for k in ch.get("spending", {}):
				out.append(Loc.t("forecast.d.spending", {"name": Loc.t("sp." + str(k)), "from": Loc.pct(float(c.spending.get(k, 0.0)), 2), "to": Loc.pct(float(ch["spending"][k]), 2)}))
			if ch.has("spending_cap"):
				out.append(Loc.t("forecast.d.cap", {"value": Loc.pct(float(ch["spending_cap"]), 1)}))
			if ch.has("program"):
				out.append(Loc.t("forecast.d.program", {"name": str(ch["program"].get("name", ""))}))
			if ch.has("social_program"):
				var sp: Dictionary = ch["social_program"]
				out.append(Loc.t("forecast.d.social", {"name": Loc.t("social.type." + str(sp.get("type", ""))), "ben": Loc.grouped(float(sp.get("beneficiaries", 0.0))),
					"value": Loc.num(float(sp.get("monthly_value", 0.0)), 0)}))
			if ch.has("cb_independence"):
				out.append(Loc.t("forecast.d.cb", {"value": Loc.pct(float(ch["cb_independence"]), 0)}))
		"megaproject":
			var cfg: Dictionary = decision.get("cfg", {})
			out.append(Loc.t("forecast.d.megaproject", {"name": Loc.t("mega.t." + str(decision.get("template", ""))),
				"scale": Loc.num(float(cfg.get("scale", 1.0)), 2), "funding": Loc.t("mega.funding." + str(cfg.get("funding", "budget")))}))
		"megaproject_action":
			out.append(Loc.t("forecast.d.mega_action", {"action": Loc.t("mega.act." + str(decision.get("action", ""))), "name": str(decision.get("name", ""))}))
		"state_share":
			out.append(Loc.t("forecast.d.state_share", {"name": str(decision.get("name", "")), "value": Loc.pct(float(decision.get("share", 0.0)), 0)}))
		"package":
			for it in decision.get("items", []):
				out.append_array(describe(c, it))
	if out.is_empty():
		out.append(Loc.t("forecast.d.none"))
	return out


# --- Hub ------------------------------------------------------------------------------------
func _hub() -> void:
	body.add_child(UiKit.muted(Loc.t("forecast.intro")))
	body.add_child(UiKit.section_header(Loc.t("forecast.where")))
	for r in ["budget", "social_editor", "laws", "projects_available"]:
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Loc.t("forecast.where." + r))
		n.pressed.connect(go.bind(r))
		body.add_child(n)
	var list := ForecastEngine.studies(w())
	body.add_child(UiKit.section_header(Loc.t("forecast.studies")))
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("forecast.no_studies")))
	for i in list.size():
		var st: Dictionary = list[i]
		var r := ForecastResult.from_dict(st["result"])
		var n := NavigationCard.new().setup("chart", str(st["title"]), Loc.t("forecast.study_line", {"date": Loc.date_text(int(st["day"])),
			"months": r.horizon, "gdp": value_text("gdp", r.central("gdp")), "debt": value_text("debt", r.central("debt"))}))
		n.pressed.connect(func() -> void:
			result = r
			request = {"decision": r.decision, "title": str(st["title"]), "origin": "forecast", "horizon": r.horizon, "level": r.level, "salt": 0}
			viewing_study = true
			go("forecast_result"))
		body.add_child(n)
		var row := UiKit.hbox(8)
		var chk := UiKit.check(Loc.t("forecast.select"), i in compare_sel, func(on: bool) -> void:
			if on and not i in compare_sel and compare_sel.size() < ForecastEngine.MAX_COMPARE:
				compare_sel.append(i)
			elif not on:
				compare_sel.erase(i)
			update())
		chk.disabled = not (i in compare_sel) and compare_sel.size() >= ForecastEngine.MAX_COMPARE
		chk.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(chk)
		row.add_child(UiKit.ghost_button(Loc.t("forecast.delete"), func() -> void:
			ConfirmSheet.ask(get_tree().current_scene, Loc.t("forecast.delete"), str(st["title"]), Loc.t("forecast.delete"), func() -> void:
				ForecastEngine.delete_study(w(), i)
				compare_sel.clear()
				update(), true)))
		body.add_child(row)
	if compare_sel.size() >= 2:
		var b := UiKit.primary_button(Loc.t("forecast.compare_n", {"n": compare_sel.size()}), go.bind("forecast_compare"))
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(b)
	elif not list.is_empty():
		body.add_child(UiKit.muted(Loc.t("forecast.compare_hint")))
	body.add_child(UiKit.paragraph(Loc.t("forecast.free_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


# --- Results -----------------------------------------------------------------------------------
func _result_page() -> void:
	var c := p()
	if request.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("forecast.no_request")))
		return
	var decision: Dictionary = request["decision"]
	body.add_child(UiKit.label(str(request.get("title", Loc.t("forecast.decision"))), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
	for line in describe(c, decision):
		body.add_child(UiKit.label("• " + str(line), UiTokens.SECONDARY, UiKit.TEXT))
	# Horizon and detail.
	var level := str(request.get("level", "quick"))
	var hs: Array = ForecastEngine.HORIZONS.filter(func(h: int) -> bool: return h <= 48 or level == "advanced")
	var row := UiKit.hbox(8)
	body.add_child(row)
	var ho := UiKit.option(hs.map(func(h: int) -> String: return Loc.t("forecast.h", {"n": h}) if h < 120 else Loc.t("forecast.h10")), hs.find(int(request.get("horizon", 24))))
	ho.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ho.item_selected.connect(func(i: int) -> void: _rerun({"horizon": hs[i]}))
	row.add_child(ho)
	var lo := UiKit.option(LEVEL_IDS.map(func(x: String) -> String: return Loc.t("forecast.level." + x)), LEVEL_IDS.find(level))
	lo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lo.item_selected.connect(func(i: int) -> void: _rerun({"level": LEVEL_IDS[i], "horizon": mini(int(request.get("horizon", 24)), 48) if LEVEL_IDS[i] != "advanced" else int(request.get("horizon", 24))}))
	row.add_child(lo)
	if result == null:
		_start_job()
		_bar = ProgressMeter.new().setup(Loc.t("forecast.running"), _manager().progress(job_id) if _manager() != null and job_id >= 0 else 0.0)
		body.add_child(_bar)
		body.add_child(UiKit.muted(Loc.t("forecast.running_note")))
		var cancel := UiKit.button(Loc.t("forecast.cancel_run"), _cancel_run)
		cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(cancel)
		return
	_results(c, result)


func _start_job() -> void:
	var m := _manager()
	if job_id >= 0 and m != null and m.is_running(job_id):
		return
	var req := request.duplicate(true)
	req["country"] = w().player_id
	if m != null:
		job_id = m.submit(w(), req)
	else:
		result = ForecastEngine.run_sync(w(), req)


func _cancel_run() -> void:
	if job_id >= 0 and _manager() != null:
		_manager().cancel(job_id)
	job_id = -1
	go(str(request.get("origin", "forecast")))


func _rerun(changes: Dictionary) -> void:
	for k in changes:
		request[k] = changes[k]
	if job_id >= 0 and _manager() != null:
		_manager().cancel(job_id)
	job_id = -1
	result = null
	viewing_study = false
	update()


func _results(c: CountryState, r: ForecastResult) -> void:
	body.add_child(StatusBadge.new().setup(Loc.t("forecast.illustrative") if r.illustrative else Loc.t("forecast.percentiles", {"n": r.samples}),
		"warn" if r.illustrative else "info"))
	if viewing_study:
		body.add_child(UiKit.muted(Loc.t("forecast.saved_note", {"date": Loc.date_text(r.day_index)})))
	# Fiscal cost.
	body.add_child(UiKit.section_header(Loc.t("forecast.fiscal")))
	var g := card_grid(150)
	body.add_child(g)
	var annual := float(r.fiscal.get("annual_ratio", 0.0))
	g.add_child(MetricCard.new().setup(Loc.t("forecast.annual_cost"), Loc.pct(absf(annual), 2), 0.0, false, false,
		Loc.t("forecast.cost_dir." + ("cost" if annual > 0.0 else "saving")) + " · " + Loc.usd_bn(absf(float(r.fiscal.get("annual_usd", 0.0))))))
	g.add_child(MetricCard.new().setup(Loc.t("forecast.dynamic"), Loc.usd_bn(float(r.fiscal.get("dynamic_usd", 0.0))), 0.0, true, false,
		Loc.t("forecast.in_months", {"n": r.horizon})))
	if r.fiscal.has("social"):
		var s: Dictionary = r.fiscal["social"]
		g.add_child(MetricCard.new().setup(Loc.t("forecast.beneficiaries"), Loc.grouped(float(s["beneficiaries"])), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("forecast.direct_cost"), Loc.usd_bn(float(s["direct_year"])), 0.0, false, false, Loc.t("biz.per_year")))
		g.add_child(MetricCard.new().setup(Loc.t("forecast.admin_cost"), Loc.usd_bn(float(s["admin_year"])), 0.0, false, false, Loc.t("biz.per_year")))
		g.add_child(MetricCard.new().setup(Loc.t("forecast.total_cost"), Loc.usd_bn(float(s["total_horizon"])), 0.0, false, false,
			Loc.t("forecast.over_months", {"n": int(s["months"])})))
		body.add_child(UiKit.paragraph(Loc.t("forecast.social_formula"), UiTokens.MIN_TEXT, UiKit.MUTED))
	if r.fiscal.has("project_cost"):
		g.add_child(MetricCard.new().setup(Loc.t("mega.cost_expected"), Loc.usd_bn(float(r.fiscal["project_cost"])), 0.0, false, false))
	if r.fiscal.has("one_off_usd"):
		g.add_child(MetricCard.new().setup(Loc.t("forecast.one_off"), Loc.usd_bn(float(r.fiscal["one_off_usd"])), 0.0, true, false, Loc.t("forecast.debt_effect")))
	# Institutional route.
	var inst: Dictionary = r.institutional
	body.add_child(UiKit.label(Loc.t("forecast.route." + str(inst.get("route", "executive")), {"value": Loc.pct(float(inst.get("probability", 1.0)), 0)}),
		UiTokens.SECONDARY, UiKit.MUTED))
	# Comparison with the reference (central scenario) and by scenario.
	body.add_child(UiKit.section_header(Loc.t("forecast.vs_reference", {"n": r.horizon})))
	var rows: Array = []
	for k in ForecastEngine.METRICS:
		var row := {"metric": Loc.t("forecast.m." + k), "central": float(r.impacts["central"][k]), "fav": float(r.impacts["favorable"][k]),
			"unf": float(r.impacts["unfavorable"][k]), "_k": k}
		if r.percentiles.has(k):
			row["range"] = "%s … %s" % [value_text(k, float(r.percentiles[k][0])), value_text(k, float(r.percentiles[k][2]))]
		else:
			var band: Array = r.fiscal.get("band", {}).get(k, [row["central"], row["central"]])
			row["range"] = "%s … %s" % [value_text(k, float(band[0])), value_text(k, float(band[1]))]
		rows.append(row)
	var cols: Array = [{"key": "metric", "title": Loc.t("forecast.metric")},
		{"key": "central", "title": Loc.t("forecast.sc.central"), "right": true, "format": _fmt_for(rows, "central")},
		{"key": "fav", "title": Loc.t("forecast.sc.favorable"), "right": true, "format": _fmt_for(rows, "fav")},
		{"key": "unf", "title": Loc.t("forecast.sc.unfavorable"), "right": true, "format": _fmt_for(rows, "unf")},
		{"key": "range", "title": Loc.t("forecast.range_col"), "right": true}]
	body.add_child(ResponsiveTable.new().setup(cols, rows, Callable(), "", false))
	body.add_child(UiKit.paragraph(Loc.t("forecast.units_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	# Charts.
	if not r.paths.is_empty():
		body.add_child(UiKit.section_header(Loc.t("forecast.charts")))
		var cm: Array = ForecastEngine.CHART_METRICS
		var co := UiKit.option(cm.map(func(k: String) -> String: return Loc.t("forecast.m." + k)), cm.find(_chart_metric))
		co.item_selected.connect(func(i: int) -> void:
			_chart_metric = cm[i]
			update())
		body.add_child(co)
		var unit := "index" if _chart_metric == "gdp" else "pct"
		body.add_child(CompareChart.new().setup(Loc.t("forecast.m." + _chart_metric) + (" (" + Loc.t("forecast.index100") + ")" if unit == "index" else ""),
			r.paths["reference"][_chart_metric], r.paths["policy"][_chart_metric], unit))
	# Risks and the advisor.
	if not r.risks.is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("forecast.risks"))
		for rk in r.risks:
			a.line(MarketPage.finding_text(rk))
		body.add_child(a)
	body.add_child(UiKit.section_header(Loc.t("forecast.advisor")))
	for f in r.advice:
		body.add_child(UiKit.paragraph("• " + MarketPage.finding_text(_adv_args(f)), UiTokens.SECONDARY, UiKit.severity_color(str(f[0]))))
	body.add_child(UiKit.paragraph(Loc.t("forecast.method"), UiTokens.MIN_TEXT, UiKit.MUTED))
	# Buttons.
	var ap := UiKit.primary_button(Loc.t("forecast.approve"), _approve)
	ap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(ap)
	var row2 := UiKit.hbox(8)
	body.add_child(row2)
	for b in [[Loc.t("forecast.adjust"), go.bind(str(request.get("origin", "forecast")))],
			[Loc.t("forecast.again"), func() -> void: _rerun({"salt": int(request.get("salt", 0)) + 1})]]:
		var bt := UiKit.button(str(b[0]), b[1])
		bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row2.add_child(bt)
	var row3 := UiKit.hbox(8)
	body.add_child(row3)
	var sv := UiKit.button(Loc.t("forecast.save"), _save)
	sv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(sv)
	var cn := UiKit.ghost_button(Loc.t("common.cancel"), func() -> void: go(str(request.get("origin", "forecast"))))
	cn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row3.add_child(cn)


static func _fmt_for(rows: Array, key: String) -> Callable:
	# ResponsiveTable formats by value only: map each value back to its row metric.
	var lookup := {}
	for r in rows:
		lookup[var_to_str(float(r[key]))] = str(r["_k"])
	return func(v: float) -> String: return value_text(str(lookup.get(var_to_str(v), "gdp")), v)


## "dir" in the cost line is a text key, not a number.
static func _adv_args(f: Array) -> Array:
	var args: Dictionary = (f[2] as Dictionary).duplicate()
	if args.has("dir"):
		args["dir"] = Loc.t("forecast.cost_dir." + str(args["dir"]))
	return [f[0], f[1], args]


func _save() -> void:
	if result == null:
		return
	ForecastEngine.save_study(w(), str(request.get("title", Loc.t("forecast.decision"))), result)
	EventBus.notification_posted.emit({"type": "report", "key": "forecast.saved", "country": w().player_id, "severity": "good", "args": {}})


## Approval always goes through the institution that already decides it.
func _approve() -> void:
	var c := p()
	var decision: Dictionary = request["decision"]
	var kind := str(decision.get("kind", ""))
	var title := str(request.get("title", Loc.t("forecast.decision")))
	match kind:
		"changes", "package":
			var ch: Dictionary = decision.get("changes", {}) if kind == "changes" else ForecastEngine._merged_changes(decision)
			var route_key := "forecast.confirm_bill_decree" if LegislativeEngine.uses_decree(c) else "forecast.confirm_bill"
			ConfirmSheet.ask(get_tree().current_scene, Loc.t("forecast.approve"), Loc.t(route_key), Loc.t("forecast.approve"), func() -> void:
				GameManager.submit_package(title, "", ch)
				go(str(request.get("origin", "home"))))
		"megaproject":
			ConfirmSheet.ask(get_tree().current_scene, Loc.t("forecast.approve"), Loc.t("forecast.confirm_project"), Loc.t("mega.propose"), func() -> void:
				var r := MegaprojectEngine.propose(w(), c, str(decision.get("template", "")), decision.get("cfg", {}))
				if r["ok"]:
					EventBus.state_changed.emit()
					go("mproject:" + str(r["id"]))
				else:
					EventBus.notification_posted.emit({"type": "infra", "key": str(r["error"]), "country": c.id, "severity": "bad", "args": {}}))
		_:
			# Actions on projects and companies are confirmed on their own pages.
			go(str(request.get("origin", "forecast")))


# --- Comparison ------------------------------------------------------------------------------
func _compare() -> void:
	var list := ForecastEngine.studies(w())
	var res: Array = []
	var names: Array = []
	for i in compare_sel:
		if int(i) < list.size():
			res.append(ForecastResult.from_dict(list[int(i)]["result"]))
			names.append(str(list[int(i)]["title"]))
	if res.size() < 2:
		body.add_child(UiKit.empty_state(Loc.t("forecast.compare_hint")))
		return
	body.add_child(UiKit.muted(Loc.t("forecast.compare_intro")))
	var cmp := ForecastEngine.compare(res)
	var letters := ["A", "B", "C"]
	for i in names.size():
		body.add_child(UiKit.label("%s: %s (%s)" % [letters[i], names[i], Loc.t("forecast.h", {"n": (res[i] as ForecastResult).horizon})], UiTokens.SECONDARY, UiKit.TEXT, "semibold"))
	var rows: Array = []
	for k in ForecastEngine.METRICS:
		var row := {"metric": Loc.t("forecast.m." + k), "_k": k}
		for i in res.size():
			row[letters[i]] = value_text(k, float(cmp["rows"][k][i]))
		rows.append(row)
	var cols: Array = [{"key": "metric", "title": Loc.t("forecast.metric")}]
	for i in res.size():
		cols.append({"key": letters[i], "title": letters[i], "right": true})
	body.add_child(ResponsiveTable.new().setup(cols, rows, Callable(), "", false))
	for i in res.size():
		var note: Dictionary = cmp["notes"][i]
		var a := AlertCard.new().setup("info", "%s — %s" % [letters[i], names[i]])
		a.line(Loc.t("forecast.pros", {"list": ", ".join(note["pros"].map(func(k: String) -> String: return Loc.t("forecast.m." + k))) if not note["pros"].is_empty() else "—"}))
		a.line(Loc.t("forecast.cons", {"list": ", ".join(note["cons"].map(func(k: String) -> String: return Loc.t("forecast.m." + k))) if not note["cons"].is_empty() else "—"}))
		a.line(Loc.t("forecast.cost_line", {"value": Loc.usd_bn(float(note["cost"])), "risks": int(note["risks"])}))
		body.add_child(a)
	body.add_child(UiKit.paragraph(Loc.t("forecast.your_choice"), UiTokens.SECONDARY, UiKit.MUTED))
