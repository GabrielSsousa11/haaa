extends Control
## Main menu over a live world map, with the country selection screen.

var _map: MapView
var _side: PanelContainer
var _content: VBoxContainer
var _list: ItemList
var _ids: Array[String] = []
var _detail: VBoxContainer
var _chosen := ""


func _ready() -> void:
	theme = UiKit.theme()
	_map = MapView.new()
	_map.inset_left = 540.0
	_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map.country_clicked.connect(_on_map_click)
	add_child(_map)
	_side = PanelContainer.new()
	_side.set_anchors_preset(Control.PRESET_LEFT_WIDE)
	_side.custom_minimum_size = Vector2(520, 0)
	_side.offset_left = 16
	_side.offset_top = 16
	_side.offset_bottom = -16
	add_child(_side)
	_content = UiKit.vbox(12)
	_side.add_child(_content)
	EventBus.language_changed.connect(func(_c: String) -> void: _show_menu())
	_show_menu()


func _show_menu() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.label("WORLD PRESIDENT", 44, UiKit.ACCENT))
	_content.add_child(UiKit.label("GLOBAL POWER", 22, UiKit.MUTED))
	_content.add_child(UiKit.muted(Loc.t("menu.tagline"), 18))
	_content.add_child(HSeparator.new())
	_content.add_child(UiKit.primary_button(Loc.t("menu.new_game"), _show_country_select))
	var cont := UiKit.button(Loc.t("menu.continue"), func() -> void: _load_slot("autosave"))
	cont.disabled = not FileAccess.file_exists("user://saves/autosave.sav")
	_content.add_child(cont)
	_content.add_child(UiKit.button(Loc.t("menu.load"), _open_load))
	_content.add_child(UiKit.button(Loc.t("menu.settings"), func() -> void: _popup(SettingsDialog.new())))
	_content.add_child(UiKit.button(Loc.t("menu.quit"), func() -> void: get_tree().quit()))
	var sp := Control.new()
	sp.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_content.add_child(sp)
	_content.add_child(UiKit.muted(Loc.t("menu.data_note"), 14))
	_content.add_child(UiKit.muted("v" + str(ProjectSettings.get_setting("application/config/version", "")), 14))


func _show_country_select() -> void:
	UiKit.clear(_content)
	_content.add_child(UiKit.title(Loc.t("select.title")))
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("select.search")
	search.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	search.text_changed.connect(_fill_list)
	_content.add_child(search)
	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.custom_minimum_size = Vector2(0, 260)
	_list.item_selected.connect(func(i: int) -> void: _choose(_ids[i]))
	_content.add_child(_list)
	_detail = UiKit.vbox(6)
	_content.add_child(_detail)
	var row := UiKit.hbox()
	row.add_child(UiKit.button(Loc.t("common.back"), _show_menu))
	var go := UiKit.primary_button(Loc.t("select.govern"), _start)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(go)
	_content.add_child(row)
	_fill_list("")


func _fill_list(filter: String) -> void:
	_list.clear()
	_ids.clear()
	var entries: Array = []
	for id in GameManager.repo.ids():
		var name := Loc.country_name(id)
		if filter == "" or name.to_lower().contains(filter.to_lower()) or id.to_lower().contains(filter.to_lower()):
			entries.append([name, id])
	entries.sort_custom(func(a: Array, b: Array) -> bool: return a[0].naturalnocasecmp_to(b[0]) < 0)
	for e in entries:
		_list.add_item("%s  (%s)" % [e[0], e[1]])
		_ids.append(e[1])


func _on_map_click(id: String) -> void:
	if _list == null or not is_instance_valid(_list):
		_show_country_select()
	_choose(id)


func _choose(id: String) -> void:
	_chosen = id
	_map.selected = id
	_map.queue_redraw()
	UiKit.clear(_detail)
	var repo := GameManager.repo
	var r := repo.record(id)
	var gov: Dictionary = r.get("government", {})
	_detail.add_child(UiKit.label(Loc.country_name(id), 24, UiKit.ACCENT))
	var grid := GridContainer.new()
	grid.columns = 2
	_detail.add_child(grid)
	var ind := func(key: String) -> float: return float(repo.indicator(id, key).get("v", 0.0))
	UiKit.stat(grid, Loc.t("ind.government"), Loc.t("gov." + str(gov.get("system", ""))))
	UiKit.stat(grid, Loc.t("ind.population"), Loc.population(ind.call("population")))
	UiKit.stat(grid, Loc.t("ind.gdp"), Loc.usd_bn(ind.call("gdp_nominal_usd") / 1e9))
	UiKit.stat(grid, Loc.t("ind.inflation"), Loc.num(ind.call("inflation_pct")) + "%")
	UiKit.stat(grid, Loc.t("ind.debt"), Loc.num(ind.call("debt_pct_gdp"), 0) + "%")
	UiKit.stat(grid, Loc.t("ind.difficulty"), Loc.t("difficulty." + _difficulty(id)))
	var est := 0
	for k in r.get("indicators", {}):
		if r["indicators"][k]["cls"] == "estimated":
			est += 1
	if est > 5:
		_detail.add_child(UiKit.muted(Loc.t("select.estimated_warning", {"n": est}), 14))
	if _list != null:
		var i := _ids.find(id)
		if i >= 0:
			_list.select(i)
			_list.ensure_current_is_visible()


## Simple, transparent difficulty hint from starting conditions.
func _difficulty(id: String) -> String:
	var repo := GameManager.repo
	var score := 0.0
	score += clampf(float(repo.indicator(id, "inflation_pct").get("v", 3.0)) / 20.0, 0.0, 3.0)
	score += clampf(float(repo.indicator(id, "debt_pct_gdp").get("v", 50.0)) / 80.0, 0.0, 2.0)
	score += clampf(float(repo.indicator(id, "unemployment_pct").get("v", 5.0)) / 10.0, 0.0, 2.0)
	score += 1.0 if repo.record(id).get("income_group", "") in ["LIC", "LMC"] else 0.0
	return "easy" if score < 1.5 else ("normal" if score < 3.0 else "hard")


func _start() -> void:
	if _chosen == "":
		return
	GameManager.new_game(_chosen)
	get_tree().change_scene_to_file("res://scenes/dashboard/dashboard.tscn")


func _open_load() -> void:
	var d := SaveDialog.new("load")
	d.loaded.connect(func() -> void: get_tree().change_scene_to_file("res://scenes/dashboard/dashboard.tscn"))
	_popup(d)


func _load_slot(slot: String) -> void:
	if GameManager.load_game(slot).get("ok", false):
		get_tree().change_scene_to_file("res://scenes/dashboard/dashboard.tscn")


func _popup(d: AcceptDialog) -> void:
	add_child(d)
	d.popup_centered()
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
