extends Control
## Main game screen (landscape): top bar, interactive map, government tabs.

var _map: MapView
var _date: Label
var _stats: Label
var _speed_buttons: Array[Button] = []
var _tabs: TabContainer
var _panels: Array[GamePanel] = []
var _toasts: VBoxContainer
var _legend: VBoxContainer
var _layer_opt: OptionButton
var _search: LineEdit
var _search_list: ItemList
var _search_ids: Array[String] = []
var _name_label: Label

const TAB_KEYS := ["tab.overview", "tab.economy", "tab.budget", "tab.central_bank", "tab.politics", "tab.laws", "tab.news", "tab.world"]


func _ready() -> void:
	theme = UiKit.theme()
	if not GameManager.has_game():
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
		return
	var bg := ColorRect.new()
	bg.color = UiKit.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := UiKit.vbox(0)
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.add_child(_build_top_bar())
	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(split)
	split.add_child(_build_map_area())
	_tabs = TabContainer.new()
	_tabs.custom_minimum_size = Vector2(600, 0)
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.size_flags_stretch_ratio = 0.75
	split.add_child(_tabs)
	for panel in [OverviewPanel.new(), EconomyPanel.new(), BudgetPanel.new(), CentralBankPanel.new(),
			PoliticsPanel.new(), LawsPanel.new(), NewsPanel.new(), WorldPanel.new()]:
		_panels.append(panel)
		_tabs.add_child(panel)
	_tabs.tab_changed.connect(func(_i: int) -> void: _refresh_current())
	_retitle_tabs()

	EventBus.day_passed.connect(_on_day)
	EventBus.state_changed.connect(_on_state)
	EventBus.notification_posted.connect(_on_notification)
	EventBus.speed_changed.connect(_on_speed)
	EventBus.game_over.connect(_on_game_over)
	EventBus.language_changed.connect(_on_language)
	EventBus.game_loaded.connect(func(_s: String) -> void: _on_state())
	_map.highlight_player = GameManager.world.player_id
	_map.selected = GameManager.world.player_id
	_on_state()
	_on_speed(GameManager.speed_index)
	call_deferred("_focus_player")


func _focus_player() -> void:
	_map.focus(GameManager.world.player_id)


func _build_top_bar() -> Control:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UiKit._box(Color("0d1426"), UiKit.BORDER, 0, 10))
	var h := UiKit.hbox(12)
	bar.add_child(h)
	var badge := PanelContainer.new()
	badge.add_theme_stylebox_override("panel", UiKit._box(UiKit.ACCENT, UiKit.ACCENT, 6, 8))
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var badge_text := UiKit.label(GameManager.world.player_id, 18, UiKit.BG)
	badge.add_child(badge_text)
	h.add_child(badge)
	_name_label = UiKit.label(Loc.country_name(GameManager.world.player_id), 22, UiKit.ACCENT)
	h.add_child(_name_label)
	_date = UiKit.label("", 20)
	_date.custom_minimum_size = Vector2(210, 0)
	h.add_child(_date)
	var speeds := ["⏸", "1x", "2x", "5x", "10x", "20x"]
	for i in speeds.size():
		var b := UiKit.button(speeds[i], GameManager.set_speed.bind(i))
		b.custom_minimum_size = Vector2(UiKit.TOUCH + 6, UiKit.TOUCH)
		b.toggle_mode = true
		_speed_buttons.append(b)
		h.add_child(b)
	_stats = UiKit.label("", 17, UiKit.MUTED)
	_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_stats.clip_text = true
	h.add_child(_stats)
	var menu := MenuButton.new()
	menu.text = "☰ " + Loc.t("menu.menu")
	menu.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	var pm := menu.get_popup()
	pm.add_item(Loc.t("menu.save"), 0)
	pm.add_item(Loc.t("menu.load"), 1)
	pm.add_item(Loc.t("menu.settings"), 2)
	pm.add_item(Loc.t("menu.main_menu"), 3)
	pm.id_pressed.connect(_on_menu)
	h.add_child(menu)
	return bar


func _build_map_area() -> Control:
	var area := Control.new()
	area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	area.size_flags_stretch_ratio = 1.25
	area.custom_minimum_size = Vector2(420, 300)
	_map = MapView.new()
	_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map.country_clicked.connect(_on_country_clicked)
	area.add_child(_map)
	# Overlay: layer selector + search (top-left), legend (bottom-left), toasts (top-right)
	var top := UiKit.hbox(8)
	top.position = Vector2(12, 12)
	area.add_child(top)
	_layer_opt = UiKit.option(MapLayers.LAYERS.map(func(l: String) -> String: return Loc.t("layer." + l)))
	_layer_opt.item_selected.connect(func(i: int) -> void:
		_map.set_layer(MapLayers.LAYERS[i])
		_update_legend())
	top.add_child(_layer_opt)
	var search_box := UiKit.vbox(2)
	top.add_child(search_box)
	_search = LineEdit.new()
	_search.placeholder_text = Loc.t("select.search")
	_search.custom_minimum_size = Vector2(240, UiKit.TOUCH)
	_search.text_changed.connect(_on_search)
	search_box.add_child(_search)
	_search_list = ItemList.new()
	_search_list.custom_minimum_size = Vector2(240, 0)
	_search_list.auto_height = true
	_search_list.visible = false
	_search_list.item_selected.connect(func(i: int) -> void:
		_on_country_clicked(_search_ids[i])
		_map.focus(_search_ids[i])
		_search.text = ""
		_search_list.visible = false)
	search_box.add_child(_search_list)
	var legend_panel := UiKit.card()
	legend_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	legend_panel.position = Vector2(12, -12)
	legend_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	legend_panel.offset_left = 12
	legend_panel.offset_bottom = -12
	area.add_child(legend_panel)
	_legend = UiKit.vbox(4)
	_legend.custom_minimum_size = Vector2(230, 0)
	legend_panel.add_child(_legend)
	_toasts = UiKit.vbox(6)
	_toasts.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toasts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toasts.offset_right = -12
	_toasts.offset_top = 12
	_toasts.custom_minimum_size = Vector2(360, 0)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(_toasts)
	_update_legend()
	return area


func _update_legend() -> void:
	UiKit.clear(_legend)
	var layer := MapLayers.LAYERS[_layer_opt.selected]
	_legend.add_child(UiKit.label(Loc.t("layer." + layer), 15, UiKit.ACCENT))
	for e in MapLayers.legend(layer):
		if e.has("gradient"):
			var row := UiKit.hbox(4)
			row.add_child(UiKit.label(Loc.t(e["low"]), 13, UiKit.MUTED))
			for col in e["gradient"]:
				var sw := ColorRect.new()
				sw.color = col
				sw.custom_minimum_size = Vector2(22, 12)
				row.add_child(sw)
			row.add_child(UiKit.label(Loc.t(e["high"]), 13, UiKit.MUTED))
			_legend.add_child(row)
		elif e.has("color"):
			var row2 := UiKit.hbox(6)
			var sw2 := ColorRect.new()
			sw2.color = e["color"]
			sw2.custom_minimum_size = Vector2(14, 14)
			row2.add_child(sw2)
			row2.add_child(UiKit.label(Loc.t(e["key"]) if e.has("key") else str(e["text"]), 13))
			_legend.add_child(row2)
		else:
			_legend.add_child(UiKit.muted(Loc.t(e["key"]) if e.has("key") else str(e["text"]), 13))


func _on_search(text: String) -> void:
	_search_list.clear()
	_search_ids.clear()
	if text.length() < 2:
		_search_list.visible = false
		return
	for id in GameManager.world.country_order:
		var name := Loc.country_name(id)
		if name.to_lower().contains(text.to_lower()):
			_search_list.add_item(name)
			_search_ids.append(id)
			if _search_ids.size() >= 8:
				break
	_search_list.visible = not _search_ids.is_empty()


func _on_country_clicked(id: String) -> void:
	GameManager.select_country(id)
	_map.selected = id
	_map.queue_redraw()
	_tabs.current_tab = 0
	_panels[0].refresh()


func _on_day(day: int) -> void:
	_date.text = Loc.date_text(day)


func _on_state() -> void:
	var w := GameManager.world
	if w == null:
		return
	var c := w.player()
	_date.text = Loc.date_text(w.day_index)
	_stats.text = "%s %s   %s %s   %s %s   %s %s   %s %s" % [
		Loc.t("ind.approval_short"), Loc.pct(c.approval, 0), Loc.t("ind.growth_short"), Loc.signed_pct(c.growth_yoy),
		Loc.t("ind.inflation_short"), Loc.pct(c.inflation), Loc.t("ind.unemployment_short"), Loc.pct(c.unemployment),
		Loc.t("ind.debt_short"), Loc.pct(c.debt_ratio(), 0)]
	_map.recolor()
	_refresh_current()


func _refresh_current() -> void:
	if _tabs.current_tab >= 0 and _tabs.current_tab < _panels.size():
		_panels[_tabs.current_tab].refresh()


func _on_speed(i: int) -> void:
	for k in _speed_buttons.size():
		_speed_buttons[k].button_pressed = k == i


func _on_notification(n: Dictionary) -> void:
	var c := str(n.get("country", ""))
	var player_related := c == GameManager.world.player_id or str(n.get("type")) == "world_event"
	if not player_related:
		return
	var card := UiKit.card()
	var l := UiKit.label(NewsPanel.text_for(n), 15, UiKit.severity_color(str(n.get("severity", "info"))))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(340, 0)
	card.add_child(l)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_child(card)
	while _toasts.get_child_count() > 4:
		_toasts.get_child(0).queue_free()
		_toasts.remove_child(_toasts.get_child(0))
	get_tree().create_timer(7.0).timeout.connect(func() -> void:
		if is_instance_valid(card):
			card.queue_free())


func _on_menu(id: int) -> void:
	match id:
		0:
			_popup(SaveDialog.new("save"))
		1:
			var d := SaveDialog.new("load")
			d.loaded.connect(func() -> void: get_tree().reload_current_scene())
			_popup(d)
		2:
			_popup(SettingsDialog.new())
		3:
			GameManager.set_speed(0)
			GameManager.quit_to_menu()
			get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")


func _popup(d: AcceptDialog) -> void:
	GameManager.set_speed(0)
	add_child(d)
	d.popup_centered()
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)


func _on_game_over(reason: String) -> void:
	var d := AcceptDialog.new()
	d.title = Loc.t("gameover.title")
	d.dialog_text = Loc.t("gameover." + reason) + "\n\n" + Loc.t("gameover.summary", {
		"date": Loc.date_text(GameManager.world.day_index),
		"hdi": Loc.num(GameManager.player().hdi, 3),
		"gdp": Loc.usd_bn(GameManager.player().gdp_usd_bn())})
	d.ok_button_text = Loc.t("menu.main_menu")
	d.confirmed.connect(func() -> void:
		GameManager.quit_to_menu()
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn"))
	add_child(d)
	d.popup_centered(Vector2i(640, 320))


func _on_language(_code: String) -> void:
	_retitle_tabs()
	_name_label.text = Loc.country_name(GameManager.world.player_id)
	for i in MapLayers.LAYERS.size():
		_layer_opt.set_item_text(i, Loc.t("layer." + MapLayers.LAYERS[i]))
	_update_legend()
	for p in _panels:
		if p is BudgetPanel:
			(p as BudgetPanel)._built = false
		if p is LawsPanel:
			(p as LawsPanel)._built = false
	_on_state()


func _retitle_tabs() -> void:
	for i in TAB_KEYS.size():
		_tabs.set_tab_title(i, Loc.t(TAB_KEYS[i]))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).keycode:
			KEY_SPACE:
				GameManager.toggle_pause()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				GameManager.set_speed((event as InputEventKey).keycode - KEY_0)
