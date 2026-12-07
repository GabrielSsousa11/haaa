extends Control
## Main game screen (section 34, landscape). Top bar with the flag, date and
## the key indicators with trends, alerts, a news ticker and speed; a left
## navigation with the 25 government areas grouped into categories, plus a
## global search over features and countries; the content area shows the map
## and/or the selected panel. Panels are created on first use.

const NAV := [
	{"cat": "government", "items": ["home", "cabinet", "politics", "ministries", "laws"]},
	{"cat": "economy", "items": ["economy", "budget", "central_bank", "trade", "industry", "resources", "energy", "infrastructure"]},
	{"cat": "society", "items": ["society", "health", "education", "technology", "environment"]},
	{"cat": "world", "items": ["map", "world", "diplomacy", "defense", "security", "intelligence", "news"]},
	{"cat": "analysis", "items": ["rankings", "reports", "diagnostics"]},
	{"cat": "system", "items": ["settings", "help"]},
]
## Screens that show the world map beside the panel.
const MAP_SCREENS := ["home", "map"]

var _map: MapView
var _map_area: Control
var _content: HSplitContainer
var _panel_host: Control
var _date: Label
var _kpis: HBoxContainer
var _alerts: Button
var _ticker: Label
var _speed_buttons: Array[Button] = []
var _panels: Dictionary = {}
var _current := ""
var _current_panel: GamePanel
var _nav_box: VBoxContainer
var _nav_buttons: Dictionary = {}
var _feature_search: LineEdit
var _toasts: VBoxContainer
var _legend: VBoxContainer
var _layer_opt: OptionButton
var _search: LineEdit
var _search_list: ItemList
var _search_ids: Array[String] = []
var _name_label: Label
var _collapsed: Dictionary = {}
var _ticker_items: Array = []
var _ticker_i := 0


func _ready() -> void:
	UiSettings.ensure_loaded()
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
	var body := HBoxContainer.new()
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 0)
	root.add_child(body)
	body.add_child(_build_nav())
	_content = HSplitContainer.new()
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(_content)
	_map_area = _build_map_area()
	_content.add_child(_map_area)
	_panel_host = MarginContainer.new()
	_panel_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right", "top", "bottom"]:
		_panel_host.add_theme_constant_override("margin_" + side, 12)
	_content.add_child(_panel_host)

	EventBus.day_passed.connect(_on_day)
	EventBus.state_changed.connect(_on_state)
	EventBus.notification_posted.connect(_on_notification)
	EventBus.speed_changed.connect(_on_speed)
	EventBus.game_over.connect(_on_game_over)
	EventBus.language_changed.connect(func(_c: String) -> void: get_tree().reload_current_scene())
	EventBus.game_loaded.connect(func(_s: String) -> void: _on_state())
	_map.highlight_player = GameManager.world.player_id
	_map.selected = GameManager.world.player_id
	var first := "home" if bool(UiSettings.tutorial.get("skipped", false)) or not UiSettings.tutorial.get("done", []).is_empty() \
		or GameManager.world.day_index > 0 else "help"
	open_screen(first)
	_on_state()
	_on_speed(GameManager.speed_index)
	call_deferred("_focus_player")
	var t := Timer.new()
	t.wait_time = 6.0
	t.autostart = true
	t.timeout.connect(_rotate_ticker)
	add_child(t)


func _focus_player() -> void:
	_map.focus(GameManager.world.player_id)


# --- Top bar --------------------------------------------------------------------------------------
func _build_top_bar() -> Control:
	var bar := PanelContainer.new()
	bar.add_theme_stylebox_override("panel", UiKit._box(UiKit.PANEL, UiKit.BORDER, 0, 8))
	var v := UiKit.vbox(4)
	bar.add_child(v)
	var h := UiKit.hbox(10)
	v.add_child(h)
	var pid := GameManager.world.player_id
	var flag_path := "res://assets/flags/%s.svg" % pid
	if ResourceLoader.exists(flag_path):
		var flag := TextureRect.new()
		flag.texture = load(flag_path)
		flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		flag.custom_minimum_size = Vector2(48, 32)
		h.add_child(flag)
	_name_label = UiKit.label(Loc.country_name(pid), 20, UiKit.ACCENT)
	h.add_child(_name_label)
	_date = UiKit.label("", 18)
	_date.custom_minimum_size = Vector2(170, 0)
	h.add_child(_date)
	var news_btn := UiKit.button(Loc.t("nav.news"), func() -> void: open_screen("news"))
	h.add_child(news_btn)
	_ticker = UiKit.label("", 15, UiKit.MUTED)
	_ticker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ticker.custom_minimum_size = Vector2(120, 0)
	_ticker.clip_text = true
	_ticker.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	h.add_child(_ticker)
	var menu := MenuButton.new()
	menu.text = "☰"
	menu.custom_minimum_size = Vector2(UiKit.TOUCH, UiKit.TOUCH)
	var pm := menu.get_popup()
	pm.add_item(Loc.t("menu.save"), 0)
	pm.add_item(Loc.t("menu.load"), 1)
	pm.add_item(Loc.t("menu.main_menu"), 3)
	pm.id_pressed.connect(_on_menu)
	h.add_child(menu)
	var row2 := UiKit.hbox(8)
	v.add_child(row2)
	# Indicators scroll sideways on narrow screens instead of overflowing.
	var kpi_scroll := ScrollContainer.new()
	UiKit.touch_friendly(kpi_scroll)
	kpi_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	kpi_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	kpi_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row2.add_child(kpi_scroll)
	_kpis = UiKit.hbox(6)
	kpi_scroll.add_child(_kpis)
	_alerts = UiKit.button("⚠ 0", func() -> void: open_screen("cabinet"))
	_alerts.tooltip_text = Loc.t("dash.alerts")
	row2.add_child(_alerts)
	var speeds := ["⏸", "1x", "2x", "5x", "10x", "20x"]
	for i in speeds.size():
		var b := UiKit.button(speeds[i], GameManager.set_speed.bind(i))
		b.custom_minimum_size = Vector2(UiKit.TOUCH, UiKit.TOUCH)
		b.toggle_mode = true
		b.tooltip_text = Loc.t("dash.speed")
		_speed_buttons.append(b)
		row2.add_child(b)
	return bar


func _kpi(title_key: String, value: String, delta: float, good_up: bool, screen: String) -> void:
	var b := Button.new()
	b.flat = true
	b.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	var arrow := "▲" if delta > 1e-6 else ("▼" if delta < -1e-6 else "•")
	b.text = "%s %s %s" % [Loc.t(title_key), value, arrow]
	var good := (delta > 0) == good_up
	b.add_theme_color_override("font_color", UiKit.TEXT if absf(delta) < 1e-6 else (UiKit.GOOD if good else UiKit.BAD))
	b.add_theme_font_size_override("font_size", UiKit.fs(14))
	b.tooltip_text = Loc.t("dash.kpi_tip")
	b.pressed.connect(func() -> void: open_screen(screen))
	_kpis.add_child(b)


func _delta(c: CountryState, key: String, current: float) -> float:
	var h: Array = c.history.get(key, [])
	if h.size() < 2:
		return 0.0
	return current - float(h[h.size() - 2])


func _refresh_top() -> void:
	var w := GameManager.world
	var c := w.player()
	_date.text = Loc.date_text(w.day_index)
	UiKit.clear(_kpis)
	_kpi("ind.approval_short", Loc.pct(c.approval, 0), _delta(c, "approval", c.approval), true, "politics")
	var bal := ReportService.available_balance(c)
	_kpi("dash.balance", Loc.usd_bn(bal), bal, true, "budget")
	_kpi("dash.gdp", Loc.usd_bn(c.gdp_usd_bn()), _delta(c, "gdp_usd", c.gdp_usd_bn()), true, "economy")
	_kpi("ind.inflation_short", Loc.pct(c.inflation), _delta(c, "inflation", c.inflation), false, "central_bank")
	_kpi("dash.rate", Loc.pct(c.policy_rate), _delta(c, "policy_rate", c.policy_rate), false, "central_bank")
	_kpi("ind.unemployment_short", Loc.pct(c.unemployment), _delta(c, "unemployment", c.unemployment), false, "economy")
	_kpi("ind.debt_short", Loc.pct(c.debt_ratio(), 0), _delta(c, "debt", c.debt_ratio()), false, "budget")
	_kpi("ind.growth_short", Loc.signed_pct(c.growth_yoy), _delta(c, "growth", c.growth_yoy), true, "economy")
	var n_alerts := GameManager.pending_events().size()
	for ins in GameManager.advisor():
		if str(ins.get("severity", "")) in ["critical", "warning"]:
			n_alerts += 1
	_alerts.text = "⚠ %d" % n_alerts
	_alerts.add_theme_color_override("font_color", UiKit.BAD if n_alerts > 0 else UiKit.MUTED)
	_ticker_items.clear()
	for i in range(w.news.size() - 1, -1, -1):
		var n: Dictionary = w.news[i]
		_ticker_items.append(NewsPanel.text_for(n))
		if _ticker_items.size() >= 8:
			break
	if _ticker.text == "" and not _ticker_items.is_empty():
		_rotate_ticker()


func _rotate_ticker() -> void:
	if _ticker_items.is_empty():
		_ticker.text = Loc.t("news.empty")
		return
	_ticker_i = (_ticker_i + 1) % _ticker_items.size()
	_ticker.text = "• " + str(_ticker_items[_ticker_i])


# --- Navigation -----------------------------------------------------------------------------------
func _build_nav() -> Control:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", UiKit._box(UiKit.PANEL, UiKit.BORDER, 0, 6))
	panel.custom_minimum_size = Vector2(230, 0)
	var v := UiKit.vbox(4)
	panel.add_child(v)
	_feature_search = LineEdit.new()
	_feature_search.placeholder_text = Loc.t("dash.search_features")
	_feature_search.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	_feature_search.clear_button_enabled = true
	_feature_search.text_changed.connect(func(_t: String) -> void: _fill_nav())
	_feature_search.text_submitted.connect(func(_t: String) -> void:
		var hits := search_features(_feature_search.text)
		if not hits.is_empty():
			open_screen(str(hits[0])))
	v.add_child(_feature_search)
	_nav_box = UiKit.vbox(2)
	_nav_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sc := UiKit.scroll(_nav_box)
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(sc)
	_fill_nav()
	return panel


## Feature ids whose name or description matches the query (global search).
static func search_features(query: String) -> Array:
	var q := query.strip_edges().to_lower()
	var out: Array = []
	for group in NAV:
		for id in group["items"]:
			if q == "" or Loc.t("nav." + id).to_lower().contains(q) or Loc.t("navdesc." + id).to_lower().contains(q) \
					or Loc.t("navcat." + str(group["cat"])).to_lower().contains(q):
				out.append(id)
	return out


func _fill_nav() -> void:
	UiKit.clear(_nav_box)
	_nav_buttons.clear()
	var query := _feature_search.text
	var hits := search_features(query)
	for group in NAV:
		var items: Array = (group["items"] as Array).filter(func(x: String) -> bool: return x in hits)
		if items.is_empty():
			continue
		var cat := str(group["cat"])
		var head := Button.new()
		head.flat = true
		head.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var open: bool = query != "" or not _collapsed.get(cat, false)
		head.text = ("▾ " if open else "▸ ") + Loc.t("navcat." + cat).to_upper()
		head.add_theme_color_override("font_color", UiKit.MUTED)
		head.add_theme_font_size_override("font_size", UiKit.fs(13))
		head.pressed.connect(func() -> void:
			_collapsed[cat] = not _collapsed.get(cat, false)
			_fill_nav())
		_nav_box.add_child(head)
		if not open:
			continue
		for id in items:
			var b := Button.new()
			b.text = "  " + Loc.t("nav." + id)
			b.alignment = HORIZONTAL_ALIGNMENT_LEFT
			b.toggle_mode = true
			b.button_pressed = id == _current
			b.custom_minimum_size = Vector2(0, UiKit.TOUCH - 6)
			b.tooltip_text = Loc.t("navdesc." + id)
			b.add_theme_font_size_override("font_size", UiKit.fs(15))
			b.pressed.connect(open_screen.bind(id))
			_nav_box.add_child(b)
			_nav_buttons[id] = b


func _make_panel(id: String) -> GamePanel:
	match id:
		"home", "cabinet":
			var cab := CabinetPanel.new()
			cab.open_screen.connect(open_screen)
			return cab
		"map": return OverviewPanel.new()
		"economy": return EconomyPanel.new()
		"budget": return BudgetPanel.new()
		"central_bank": return CentralBankPanel.new()
		"politics": return PoliticsPanel.new()
		"ministries": return MinistriesPanel.new()
		"laws": return LawsPanel.new()
		"society": return SocietyPanel.new()
		"health": return HealthPanel.new()
		"education": return EducationPanel.new()
		"industry": return IndustryPanel.new()
		"resources": return ResourcesPanel.new()
		"energy": return EnergyPanel.new()
		"infrastructure": return InfrastructurePanel.new()
		"trade": return TradePanel.new()
		"diplomacy": return DiplomacyPanel.new()
		"defense": return DefensePanel.new()
		"security": return SecurityPanel.new()
		"intelligence": return IntelligencePanel.new()
		"technology": return TechnologyPanel.new()
		"environment": return EnvironmentPanel.new()
		"news": return NewsPanel.new()
		"world": return WorldPanel.new()
		"rankings": return RankingsPanel.new()
		"reports": return ReportsPanel.new()
		"diagnostics": return DiagnosticsPanel.new()
		"settings":
			var s := SettingsPanel.new()
			s.reload_requested.connect(func() -> void: get_tree().reload_current_scene())
			return s
		"help":
			var hp := HelpPanel.new()
			hp.open_screen.connect(open_screen)
			return hp
	return CabinetPanel.new()


func open_screen(id: String) -> void:
	var key := "cabinet" if id == "home" else id
	if _current_panel != null and _current_panel.get_parent() == _panel_host:
		_panel_host.remove_child(_current_panel)
	if not _panels.has(key):
		_panels[key] = _make_panel(id)
	_current = id
	_current_panel = _panels[key]
	_panel_host.add_child(_current_panel)
	_map_area.visible = id in MAP_SCREENS
	if id == "map":
		_map_area.size_flags_stretch_ratio = 1.6
	else:
		_map_area.size_flags_stretch_ratio = 1.0
	for k in _nav_buttons:
		(_nav_buttons[k] as Button).button_pressed = k == id
	_current_panel.open()


# --- Map ------------------------------------------------------------------------------------------
func _build_map_area() -> Control:
	var area := Control.new()
	area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	area.custom_minimum_size = Vector2(380, 300)
	area.clip_contents = true
	_map = MapView.new()
	_map.set_anchors_preset(Control.PRESET_FULL_RECT)
	_map.country_clicked.connect(_on_country_clicked)
	area.add_child(_map)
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
	_search.custom_minimum_size = Vector2(220, UiKit.TOUCH)
	_search.text_changed.connect(_on_search)
	search_box.add_child(_search)
	_search_list = ItemList.new()
	_search_list.custom_minimum_size = Vector2(220, 0)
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
	legend_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	legend_panel.offset_left = 12
	legend_panel.offset_bottom = -12
	area.add_child(legend_panel)
	_legend = UiKit.vbox(4)
	_legend.custom_minimum_size = Vector2(210, 0)
	legend_panel.add_child(_legend)
	_toasts = UiKit.vbox(6)
	_toasts.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_toasts.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_toasts.offset_right = -12
	_toasts.offset_top = 12
	_toasts.custom_minimum_size = Vector2(320, 0)
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(_toasts)
	_update_legend()
	return area


func _update_legend() -> void:
	UiKit.clear(_legend)
	var layer: String = MapLayers.LAYERS[_layer_opt.selected]
	_legend.add_child(UiKit.label(Loc.t("layer." + layer), 15, UiKit.ACCENT))
	for e in MapLayers.legend(layer):
		if e.has("gradient"):
			var row := UiKit.hbox(4)
			row.add_child(UiKit.label(Loc.t(e["low"]), 13, UiKit.MUTED))
			for col in e["gradient"]:
				var sw := ColorRect.new()
				sw.color = col
				sw.custom_minimum_size = Vector2(20, 12)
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
	open_screen("map")


# --- Events ---------------------------------------------------------------------------------------
func _on_day(day: int) -> void:
	_date.text = Loc.date_text(day)


## True while a finger or mouse button is down. Screens are not rebuilt
## during a tap: rebuilding would free the button between press and release
## and the tap would be lost (the "tap twice" problem at higher speeds).
var _pointer_down := false
var _refresh_pending := false


func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pressed = (event as InputEventMouseButton).pressed
	else:
		return
	_pointer_down = pressed
	if not pressed and _refresh_pending:
		# Let the release reach the button first, then rebuild.
		call_deferred("_on_state")


func _on_state() -> void:
	if GameManager.world == null:
		return
	if _pointer_down:
		_refresh_pending = true
		return
	_refresh_pending = false
	_refresh_top()
	if _map_area.visible:
		_map.recolor()
	if _current_panel != null:
		_current_panel.refresh_in_place()


func _on_speed(i: int) -> void:
	for k in _speed_buttons.size():
		_speed_buttons[k].button_pressed = k == i


func _on_notification(n: Dictionary) -> void:
	var c := str(n.get("country", ""))
	var player_related := c == GameManager.world.player_id or str(n.get("type")) == "world_event"
	if not player_related or not _map_area.visible:
		return
	var card := UiKit.card()
	var l := UiKit.label(NewsPanel.text_for(n), 14, UiKit.severity_color(str(n.get("severity", "info"))))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(300, 0)
	card.add_child(l)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_child(card)
	while _toasts.get_child_count() > 4:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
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


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).keycode:
			KEY_SPACE:
				GameManager.toggle_pause()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				GameManager.set_speed((event as InputEventKey).keycode - KEY_0)
