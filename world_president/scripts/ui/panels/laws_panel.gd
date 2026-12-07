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
var _cost: SpinBox
var _months: SpinBox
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
	var srow := UiKit.hbox()
	srow.add_child(UiKit.button(Loc.t("laws.suggest"), _on_suggest))
	_hint = UiKit.muted("", 14)
	_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	srow.add_child(_hint)
	body.add_child(srow)
	var g := grid()
	g.add_child(UiKit.label(Loc.t("laws.category"), 16, UiKit.MUTED))
	_cat = UiKit.option(PolicyService.CATEGORIES.map(func(k: String) -> String: return Loc.t("cat." + k)))
	g.add_child(_cat)
	g.add_child(UiKit.label(Loc.t("laws.target"), 16, UiKit.MUTED))
	_target = UiKit.option(PolicyService.TARGET_GROUPS.map(func(k: String) -> String: return Loc.t("group." + k)))
	g.add_child(_target)
	g.add_child(UiKit.label(Loc.t("laws.cost"), 16, UiKit.MUTED))
	_cost = SpinBox.new()
	_cost.min_value = 0.05
	_cost.max_value = 5.0
	_cost.step = 0.05
	_cost.value = 0.5
	_cost.suffix = "% PIB" if Loc.locale != "en" else "% GDP"
	g.add_child(_cost)
	g.add_child(UiKit.label(Loc.t("laws.duration"), 16, UiKit.MUTED))
	_months = SpinBox.new()
	_months.min_value = 3
	_months.max_value = 240
	_months.step = 3
	_months.value = 48
	_months.suffix = Loc.t("laws.months_suffix")
	g.add_child(_months)
	g.add_child(UiKit.label(Loc.t("laws.funding"), 16, UiKit.MUTED))
	_funding = UiKit.option(PolicyService.FUNDING.map(func(k: String) -> String: return Loc.t("funding." + k)))
	g.add_child(_funding)
	g.add_child(UiKit.label(Loc.t("laws.scope"), 16, UiKit.MUTED))
	_scope = UiKit.option([Loc.t("scope.national"), Loc.t("scope.regional")])
	g.add_child(_scope)
	_goal = LineEdit.new()
	_goal.placeholder_text = Loc.t("laws.goal")
	_goal.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	body.add_child(_goal)
	var actions := UiKit.hbox()
	actions.add_child(UiKit.button(Loc.t("budget.project"), _on_project))
	var submit := UiKit.primary_button(Loc.t("laws.propose"), _on_submit)
	submit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(submit)
	body.add_child(actions)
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
		var row := UiKit.hbox()
		var l := UiKit.label("%s — %s, %s, %s" % [str(prog["name"]), Loc.t("cat." + str(prog["category"])),
			Loc.pct(float(prog["cost_ratio"]), 2), Loc.t("pol.months", {"n": int(prog["months_left"])})], 16)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		row.add_child(l)
		row.add_child(UiKit.button(Loc.t("laws.cancel"), func() -> void:
			GameManager.submit_package(Loc.t("laws.cancel_title", {"name": prog["name"]}), "", {"program_cancel": prog["id"]})))
		_active.add_child(row)
