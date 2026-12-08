class_name LawsPanel
extends GamePanel
## Public policy editor. Effects come only from the structured parameters; the
## free text is kept as the law's description. The keyword analyzer only
## suggests a category: the player must confirm it.

var _name: LineEdit
var _desc: TextEdit
var _goal: LineEdit
var _cat: OptionButton
var _target: OptionButton
var _funding: OptionButton
var _scope: OptionButton
var _cost: HSlider
var _months: HSlider
var _hint: Label
var _out: VBoxContainer
var _active: VBoxContainer
var _built := false


func refresh() -> void:
	if not _built:
		_build()
	_refresh_active()


func _build() -> void:
	_built = true
	UiKit.clear(body)
	section(Loc.t("laws.title"))
	body.add_child(UiKit.muted(Loc.t("laws.note"), 14))
	_name = LineEdit.new()
	_name.placeholder_text = Loc.t("laws.name")
	_name.max_length = 80
	_name.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	body.add_child(_name)
	_desc = TextEdit.new()
	_desc.placeholder_text = Loc.t("laws.description")
	_desc.custom_minimum_size = Vector2(0, 110)
	_desc.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	body.add_child(_desc)
	var srow := UiKit.flow()
	srow.add_child(UiKit.button(Loc.t("laws.suggest"), _on_suggest))
	_hint = UiKit.muted("", 14)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(_hint)
	body.add_child(srow)
	# Classification: one full-width field per row (readable on phones).
	var cls := UiKit.card()
	body.add_child(cls)
	var cv := UiKit.vbox(6)
	cls.add_child(cv)
	cv.add_child(UiKit.label(Loc.t("laws.category"), UiTokens.SECONDARY, UiKit.MUTED))
	_cat = UiKit.option(PolicyService.CATEGORIES.map(func(k: String) -> String: return Loc.t("cat." + k)))
	_cat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_child(_cat)
	cv.add_child(UiKit.label(Loc.t("laws.target"), UiTokens.SECONDARY, UiKit.MUTED))
	_target = UiKit.option(PolicyService.TARGET_GROUPS.map(func(k: String) -> String: return Loc.t("group." + k)))
	_target.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_child(_target)
	cv.add_child(UiKit.label(Loc.t("laws.scope"), UiTokens.SECONDARY, UiKit.MUTED))
	_scope = UiKit.option([Loc.t("scope.national"), Loc.t("scope.regional")])
	_scope.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cv.add_child(_scope)
	# Money and time: big steppers (slider, -/+, tap to type).
	var money := UiKit.card()
	body.add_child(money)
	var mv := UiKit.vbox(10)
	money.add_child(mv)
	var cost_st := PolicyStepper.new().setup(Loc.t("laws.cost"), 0.05, 5.0, 0.05, 0.5,
		func(v: float) -> String: return Loc.num(v, 2) + "% " + Loc.t("unit.of_gdp") + " · " + Loc.money(v / 100.0 * p().gdp_usd_bn(), "USD"))
	mv.add_child(cost_st)
	_cost = cost_st.slider
	var months_st := PolicyStepper.new().setup(Loc.t("laws.duration"), 3, 240, 3, 48,
		func(v: float) -> String: return Loc.t("society.n_months", {"n": int(v)}))
	mv.add_child(months_st)
	_months = months_st.slider
	mv.add_child(UiKit.label(Loc.t("laws.funding"), UiTokens.SECONDARY, UiKit.MUTED))
	_funding = UiKit.option(PolicyService.FUNDING.map(func(k: String) -> String: return Loc.t("funding." + k)))
	_funding.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mv.add_child(_funding)
	_goal = LineEdit.new()
	_goal.placeholder_text = Loc.t("laws.goal")
	_goal.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	body.add_child(_goal)
	var proj := UiKit.button(Loc.t("editor.preview_impact"), _on_project)
	proj.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(proj)
	var sim := UiKit.button(Loc.t("forecast.simulate"), func() -> void:
		var params := _params()
		navigate_to.emit(ForecastPage.open({"kind": "changes", "changes": {"program": GameManager.new_program(params)}}, str(params["name"]), "laws")))
	sim.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(sim)
	var submit := UiKit.primary_button(Loc.t("laws.propose"), func() -> void:
		confirm(Loc.t("laws.propose"), Loc.t("editor.confirm_text"), Loc.t("laws.propose"), _on_submit))
	submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(submit)
	var cancel := UiKit.ghost_button(Loc.t("editor.discard"), func() -> void:
		_built = false
		refresh())
	cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(cancel)
	_out = UiKit.vbox(6)
	body.add_child(_out)
	section(Loc.t("laws.active"))
	_active = UiKit.vbox(6)
	body.add_child(_active)


func _on_suggest() -> void:
	var s := PolicyService.suggest_category(_name.text + " " + _desc.text)
	if str(s["category"]) == "":
		_hint.text = Loc.t("laws.no_suggestion")
		return
	_cat.select(PolicyService.CATEGORIES.find(s["category"]))
	_hint.text = Loc.t("laws.suggested", {"cat": Loc.t("cat." + str(s["category"])), "conf": Loc.pct(float(s["confidence"]), 0)})


func _params() -> Dictionary:
	return {
		"name": _name.text if _name.text != "" else Loc.t("cat." + PolicyService.CATEGORIES[_cat.selected]),
		"description": _desc.text,
		"category": PolicyService.CATEGORIES[_cat.selected],
		"target_group": PolicyService.TARGET_GROUPS[_target.selected],
		"cost_ratio": _cost.value / 100.0,
		"duration_months": int(_months.value),
		"funding": PolicyService.FUNDING[_funding.selected],
		"scope": "national" if _scope.selected == 0 else "regional",
		"goal": _goal.text,
	}


func _on_project() -> void:
	var prog := GameManager.new_program(_params())
	ProjectionView.render(_out, GameManager.project({"program": prog}, 24))


func _on_submit() -> void:
	var params := _params()
	var prog := GameManager.new_program(params)
	GameManager.submit_package(str(params["name"]), str(params["description"]), {"program": prog})
	UiKit.clear(_out)
	_out.add_child(UiKit.label(Loc.t("laws.sent"), 16, UiKit.GOOD))


func _refresh_active() -> void:
	UiKit.clear(_active)
	var c := p()
	if c.programs.is_empty():
		_active.add_child(UiKit.muted(Loc.t("laws.none_active")))
		return
	for prog in c.programs:
		var row := UiKit.flow()
		var l := UiKit.label("%s — %s, %s, %s" % [str(prog["name"]), Loc.t("cat." + str(prog["category"])),
			Loc.pct(float(prog["cost_ratio"]), 2), Loc.t("pol.months", {"n": int(prog["months_left"])})], 16)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(l)
		row.add_child(UiKit.button(Loc.t("laws.cancel"), func() -> void:
			confirm(Loc.t("laws.cancel"), Loc.t("laws.cancel_title", {"name": prog["name"]}), Loc.t("laws.cancel"), func() -> void:
				GameManager.submit_package(Loc.t("laws.cancel_title", {"name": prog["name"]}), "", {"program_cancel": prog["id"]}))))
		_active.add_child(row)
