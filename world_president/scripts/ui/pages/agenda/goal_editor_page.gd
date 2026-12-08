class_name GoalEditorPage
extends ShellPage
## New goal (route goal_new:<goal_owner>; goal_owner = "president" or a ministry).
## Shows feasibility before creating (10.7): estimated difficulty, likely
## time, resources and dependencies, risks and incompatibilities with other
## goals. Difficult goals are allowed; the player is only warned. The
## optional WORLD FORECAST estimate runs the reference scenario (no new
## decision) to see where the indicator would go by itself.

const FORECAST_MAP := {"inflation": "inflation", "unemployment": "unemployment", "debt": "debt", "primary": "primary", "approval": "approval"}

static var draft: Dictionary = {}
static var draft_owner := ""

var goal_owner := "president"
var _feas: VBoxContainer
var _job := -1


func setup(o: String) -> GoalEditorPage:
	goal_owner = o
	return self


func _ready() -> void:
	var m := ForecastPage._manager()
	if m != null:
		m.job_finished.connect(_on_forecast)


static func indicators_for(owner_id: String, cat: String) -> Array:
	if owner_id != "president":
		var list := IndicatorCatalog.of_area(owner_id)
		if not list.is_empty():
			return list
	return IndicatorCatalog.of_category(cat)


## Stepper for the target in the indicator's unit; `cb` receives the target value.
static func target_stepper(ind: String, start: float, target: float, cb: Callable) -> PolicyStepper:
	var u := IndicatorCatalog.unit(ind)
	var sc := IndicatorCatalog.yearly_scale(ind, start)
	match u:
		"level":
			var rel := target / maxf(absf(start), 1e-12) - 1.0
			var st := PolicyStepper.new().setup(Loc.t("goal.target_change"), -0.5, 1.0, 0.01, snappedf(rel, 0.01), func(v: float) -> String: return Loc.signed_pct(v, 0))
			st.value_changed.connect(func(v: float) -> void: cb.call(start * (1.0 + v)))
			return st
		"count":
			var st2 := PolicyStepper.new().setup(Loc.t("goal.target"), 0.0, maxf(start * 3.0, start + 20.0), 1.0, roundf(target), func(v: float) -> String: return Loc.grouped(v))
			st2.value_changed.connect(func(v: float) -> void: cb.call(v))
			return st2
		"rate":
			var step := maxf(snappedf(sc / 4.0, 0.0005), 0.0005)
			var st3 := PolicyStepper.new().setup(Loc.t("goal.target"), maxf(start - sc * 10.0, -0.2), start + sc * 10.0, step, target,
				func(v: float) -> String: return Loc.pct(v, 1 if step >= 0.001 else 2))
			st3.value_changed.connect(func(v: float) -> void: cb.call(v))
			return st3
	var step2 := maxf(sc / 4.0, 0.001)
	var st4 := PolicyStepper.new().setup(Loc.t("goal.target"), maxf(start - sc * 10.0, 0.0), start + sc * 10.0, step2, target,
		func(v: float) -> String: return Loc.num(v, 3 if u == "gini" else 2))
	st4.value_changed.connect(func(v: float) -> void: cb.call(v))
	return st4


func _reset() -> void:
	var c := p()
	var cat := "economy"
	var inds := indicators_for(goal_owner, cat)
	var ind := str(inds[0]) if not inds.is_empty() else "growth"
	if goal_owner != "president":
		cat = str(IndicatorCatalog.spec(ind)["cat"])
	draft = {"cat": cat, "indicator": ind, "kind": "change", "months": 24, "priority": 2, "promise": false, "budget": 0.0,
		"title": "", "justification": "", "baseline": NAN}
	_default_target(c)
	draft_owner = goal_owner


func _default_target(c: CountryState) -> void:
	var ind := str(draft["indicator"])
	var v := IndicatorCatalog.value(c, w().globals, ind)
	if is_nan(v):
		v = 0.0
	var sc := IndicatorCatalog.yearly_scale(ind, v)
	draft["target"] = v + float(IndicatorCatalog.dir(ind)) * sc * float(draft["months"]) / 12.0 * 0.7 if draft["kind"] == "change" else v
	draft["baseline"] = NAN


func build() -> void:
	var c := p()
	if draft.is_empty() or draft_owner != goal_owner:
		_reset()
	body.add_child(UiKit.muted(Loc.t("goal.editor_intro_" + ("president" if goal_owner == "president" else "minister"), {"area": Loc.t("ministry." + goal_owner)})))
	# Indicator.
	if goal_owner == "president":
		var cats := IndicatorCatalog.CATEGORIES
		var co := UiKit.option(cats.map(func(k: String) -> String: return Loc.t("goal.cat." + k)), cats.find(str(draft["cat"])))
		co.item_selected.connect(func(i: int) -> void:
			draft["cat"] = cats[i]
			draft["indicator"] = str(indicators_for(goal_owner, cats[i])[0])
			_default_target(p())
			update())
		body.add_child(co)
	var inds := indicators_for(goal_owner, str(draft["cat"]))
	var io := UiKit.option(inds.map(func(k: String) -> String: return Loc.t("indic." + k)), inds.find(str(draft["indicator"])))
	io.item_selected.connect(func(i: int) -> void:
		draft["indicator"] = inds[i]
		_default_target(p())
		update())
	body.add_child(io)
	var ind := str(draft["indicator"])
	var v0 := IndicatorCatalog.value(c, w().globals, ind)
	if is_nan(v0):
		body.add_child(UiKit.empty_state(Loc.t("goal.err_no_data")))
		return
	var tmp := {"unit": IndicatorCatalog.unit(ind), "initial": v0}
	body.add_child(UiKit.label(Loc.t("goal.today", {"value": GoalPage.val(tmp, v0)}), UiTokens.SECONDARY, UiKit.TEXT))
	var kinds := ["change", "maintain"]
	var ko := UiKit.option(kinds.map(func(k: String) -> String: return Loc.t("goal.kind." + k)), kinds.find(str(draft["kind"])))
	ko.item_selected.connect(func(i: int) -> void:
		draft["kind"] = kinds[i]
		_default_target(p())
		update())
	body.add_child(ko)
	body.add_child(target_stepper(ind, v0, float(draft["target"]), func(x: float) -> void:
		draft["target"] = x
		_refresh_feas()))
	if str(draft["kind"]) == "maintain":
		body.add_child(UiKit.paragraph(Loc.t("goal.maintain_note_" + ("below" if IndicatorCatalog.dir(ind) < 0 else "above")), UiTokens.MIN_TEXT, UiKit.MUTED))
	var ms := PolicyStepper.new().setup(Loc.t("goal.months"), 3, 120, 3, int(draft["months"]), func(x: float) -> String: return Loc.t("forecast.h", {"n": int(x)}))
	ms.value_changed.connect(func(x: float) -> void:
		draft["months"] = int(x)
		draft["baseline"] = NAN
		_refresh_feas())
	body.add_child(ms)
	var po := UiKit.option([1, 2, 3].map(func(k: int) -> String: return Loc.t("goal.prio.%d" % k)), int(draft["priority"]) - 1)
	po.item_selected.connect(func(i: int) -> void:
		draft["priority"] = i + 1)
	body.add_child(po)
	if goal_owner == "president":
		body.add_child(UiKit.check(Loc.t("goal.promise_check"), bool(draft["promise"]), func(on: bool) -> void: draft["promise"] = on))
		body.add_child(UiKit.paragraph(Loc.t("goal.promise_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	else:
		var bs := PolicyStepper.new().setup(Loc.t("goal.budget_title"), 0.0, 0.01, 0.0005, float(draft["budget"]), func(x: float) -> String: return Loc.pct(x, 2))
		bs.value_changed.connect(func(x: float) -> void: draft["budget"] = x)
		body.add_child(bs)
		body.add_child(UiKit.paragraph(Loc.t("goal.budget_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	for f in [["title", "goal.title_ph"], ["justification", "goal.justification_ph"]]:
		var le := LineEdit.new()
		le.placeholder_text = Loc.t(str(f[1]))
		le.text = str(draft[f[0]])
		le.custom_minimum_size = Vector2(0, UiKit.TOUCH)
		le.text_changed.connect(func(t: String) -> void: draft[f[0]] = t)
		body.add_child(le)
	# Feasibility.
	body.add_child(UiKit.section_header(Loc.t("goal.feasibility")))
	_feas = UiKit.vbox(6)
	body.add_child(_feas)
	_refresh_feas()
	if FORECAST_MAP.has(ind) or ind == "growth":
		var fb := UiKit.button(Loc.t("goal.estimate_forecast"), _run_forecast)
		fb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fb.disabled = _job >= 0
		body.add_child(fb)
	var ok := UiKit.primary_button(Loc.t("goal.create"), _create)
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(ok)


func _params() -> Dictionary:
	var pr := draft.duplicate()
	pr["owner"] = goal_owner
	pr["origin"] = "agenda" if goal_owner == "president" else "cabinet"
	return pr


func _refresh_feas() -> void:
	if _feas == null or not is_instance_valid(_feas):
		return
	UiKit.clear(_feas)
	var c := p()
	var r := GoalEngine.make(c, w().globals, _params(), w().day_index)
	if not r["ok"]:
		_feas.add_child(UiKit.muted(Loc.t(str(r["error"]))))
		return
	var f: Dictionary = r["feasibility"]
	var gl: Dictionary = r["goal"]
	var sev: String = {"conservative": "good", "moderate": "info", "ambitious": "warn", "extreme": "bad"}[str(f["class"])]
	_feas.add_child(StatusBadge.new().setup(Loc.t("goal.diff." + str(f["class"])), sev))
	_feas.add_child(UiKit.paragraph(Loc.t("goal.diffdesc." + str(f["class"])), UiTokens.SECONDARY, UiKit.TEXT))
	if str(gl["kind"]) == "change" and int(f["likely_months"]) > 0:
		_feas.add_child(UiKit.label(Loc.t("goal.likely", {"n": int(f["likely_months"])}), UiTokens.SECONDARY, UiKit.TEXT))
	var area := str(IndicatorCatalog.spec(str(gl["indicator"]))["area"])
	_feas.add_child(UiKit.paragraph(Loc.t("goal.resources", {"levers": Loc.t("goal.lever." + (area if area != "" else "politics"))}), UiTokens.SECONDARY, UiKit.TEXT))
	if not is_nan(float(draft["baseline"])):
		_feas.add_child(UiKit.label(Loc.t("goal.baseline", {"value": GoalPage.val(gl, float(draft["baseline"])), "n": mini(int(draft["months"]), 48)}),
			UiTokens.SECONDARY, UiKit.ACCENT))
	var warn: Array = []
	if bool(f["wrong_way"]):
		warn.append(Loc.t("goal.warn.wrong_way"))
	if str(f["class"]) == "extreme":
		warn.append(Loc.t("goal.warn.extreme"))
	for k in GoalEngine.conflicts(c, gl):
		warn.append(Loc.t(str(k)))
	if not warn.is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("forecast.risks"))
		for x in warn:
			a.line(str(x))
		_feas.add_child(a)
	_feas.add_child(UiKit.paragraph(Loc.t("goal.feas_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _run_forecast() -> void:
	var m := ForecastPage._manager()
	if m == null:
		return
	_job = m.submit(w(), {"decision": {"kind": "changes", "changes": {}}, "horizon": clampi(int(draft["months"]), 3, 48), "level": "quick",
		"country": w().player_id, "salt": 0})
	update()


func _on_forecast(id: int, r: ForecastResult) -> void:
	if id != _job:
		return
	_job = -1
	var ind := str(draft["indicator"])
	var paths: Dictionary = r.paths.get("reference", {})
	if FORECAST_MAP.has(ind) and paths.has(FORECAST_MAP[ind]):
		var a: Array = paths[FORECAST_MAP[ind]]
		if not a.is_empty():
			draft["baseline"] = float(a[-1])
	elif ind == "growth" and paths.has("gdp"):
		var gp: Array = paths["gdp"]
		if gp.size() >= 13:
			draft["baseline"] = float(gp[-1]) / maxf(float(gp[-13]), 1e-12) - 1.0
	if is_inside_tree():
		update()


func _create() -> void:
	var pr := _params()
	var r := GoalEngine.add(p(), w().globals, pr, w().day_index)
	EventBus.notification_posted.emit({"type": "agenda", "key": "goal.created" if r.get("ok", false) else str(r.get("error", "")),
		"country": w().player_id, "severity": "good" if r.get("ok", false) else "bad", "args": {}})
	if r.get("ok", false):
		draft = {}
		EventBus.state_changed.emit()
		go("goal:" + str(r["id"]))
