extends Control
## Main menu over a live world map, with the country selection screen.
## Portrait: the map fills the top of the screen and the menu is a card
## below it. Landscape/tablet: the menu is a side panel beside the map.

var _map: MapView
var _side: PanelContainer
var _scroll: ScrollContainer
var _content: VBoxContainer
var _footer: HBoxContainer
var _list: VBoxContainer
var _ids: Array[String] = []
var _detail: VBoxContainer
var _chosen := ""
var _mode := "realista"
var _challenge := "recession"
var _options: Dictionary = {}
var _unlimited_terms := false
var _mode_extra: VBoxContainer
var _search_text := ""


func _ready() -> void:
	UiSettings.ensure_loaded()
	UiSettings.apply_window_scale(get_tree())
	theme = UiKit.theme()
	var bg := ColorRect.new()
	bg.color = UiKit.OCEAN
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	_map = MapView.new()
	_map.country_clicked.connect(_on_map_click)
	add_child(_map)
	_side = PanelContainer.new()
	_side.add_theme_stylebox_override("panel", UiKit._box(UiKit.PANEL, UiKit.BORDER, UiTokens.RADIUS + 4, UiTokens.CARD_PADDING))
	add_child(_side)
	var v := UiKit.vbox(10)
	_side.add_child(v)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	UiKit.touch_friendly(_scroll)
	v.add_child(_scroll)
	_content = UiKit.vbox(12)
	_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_scroll.add_child(_content)
	_footer = UiKit.hbox(10)
	v.add_child(_footer)
	resized.connect(_layout)
	get_viewport().size_changed.connect(_layout)
	EventBus.language_changed.connect(func(_c: String) -> void: _show_menu())
	_show_menu()
	_layout()


## Places the map and the menu card for the current orientation.
func _layout() -> void:
	var s := size if size.x > 0 else UiKit.view_size()
	var landscape := s.x >= 700.0 and s.x > s.y
	var i := UiSettings.safe_insets(get_tree().root if is_inside_tree() else null)
	var top: float = i["top"]
	var bottom: float = i["bottom"]
	var left: float = i["left"]
	if landscape:
		var w := minf(520.0, s.x * 0.45)
		_side.set_anchors_and_offsets_preset(Control.PRESET_LEFT_WIDE)
		_side.offset_left = 16 + left
		_side.offset_top = 16 + top
		_side.offset_bottom = -16 - bottom
		_side.offset_right = 16 + left + w
		_map.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_map.inset_left = left + w + 32.0
	else:
		var map_h := clampf(s.y * 0.3, 160.0, 320.0)
		_map.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
		_map.offset_top = top
		_map.offset_bottom = top + map_h + 20.0
		_map.inset_left = 0.0
		_side.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_side.offset_top = top + map_h
		_side.offset_left = 8 + left
		_side.offset_right = -8 - float(i["right"])
		_side.offset_bottom = -8 - bottom


func _show_menu() -> void:
	UiKit.clear(_content)
	UiKit.clear(_footer)
	_list = null
	var t := UiKit.label("WORLD PRESIDENT", UiTokens.DISPLAY, UiKit.ACCENT, "bold")
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t.custom_minimum_size.x = 120
	_content.add_child(t)
	_content.add_child(UiKit.label("GLOBAL POWER", UiTokens.CARD_TITLE, UiKit.MUTED, "semibold"))
	_content.add_child(UiKit.paragraph(Loc.t("menu.tagline"), UiTokens.BODY, UiKit.MUTED))
	var ng := UiKit.large_button(Loc.t("menu.new_game"), _show_country_select)
	_content.add_child(ng)
	var cont := UiKit.button(Loc.t("menu.continue"), func() -> void: _load_slot("autosave"))
	cont.disabled = not FileAccess.file_exists("user://saves/autosave.sav")
	cont.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(cont)
	for item in [["menu.load", _open_load], ["menu.settings", func() -> void: _popup(SettingsDialog.new())]]:
		var b := UiKit.button(Loc.t(item[0]), item[1])
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_content.add_child(b)
	_content.add_child(UiKit.muted(Loc.t("menu.free_note"), UiTokens.MIN_TEXT))
	var q := UiKit.ghost_button(Loc.t("menu.quit"), func() -> void: get_tree().quit())
	q.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_content.add_child(q)
	_content.add_child(UiKit.muted(Loc.t("menu.data_note"), UiTokens.MIN_TEXT))
	_content.add_child(UiKit.muted("v" + str(ProjectSettings.get_setting("application/config/version", "")), UiTokens.MIN_TEXT))


func _show_country_select() -> void:
	UiKit.clear(_content)
	UiKit.clear(_footer)
	_content.add_child(UiKit.title(Loc.t("select.title")))
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("select.search")
	search.custom_minimum_size = Vector2(0, UiTokens.BUTTON_H)
	search.clear_button_enabled = true
	search.text_changed.connect(_fill_list)
	_content.add_child(search)
	_detail = UiKit.vbox(6)
	_content.add_child(_detail)
	_content.add_child(_build_mode_picker())
	_list = UiKit.vbox(4)
	_content.add_child(_list)
	_footer.add_child(UiKit.icon_button("back", Loc.t("common.back"), _show_menu, UiTokens.BUTTON_PRIMARY_H))
	var go := UiKit.primary_button(Loc.t("select.govern"), _start)
	go.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_footer.add_child(go)
	_fill_list("")


## Game mode (section 33): realistic, sandbox (options), lifetime president,
## challenges (goal picker) and observer.
func _build_mode_picker() -> Control:
	var v := UiKit.vbox(4)
	var modes: Array = GameModes.MODES
	var opt := UiKit.option(modes.map(func(m: String) -> String: return Loc.t("mode." + m)), modes.find(_mode))
	var desc := UiKit.muted(Loc.t("mode." + _mode + ".desc"), 14)
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_mode_extra = UiKit.vbox(2)
	opt.item_selected.connect(func(i: int) -> void:
		_mode = str(modes[i])
		desc.text = Loc.t("mode." + _mode + ".desc")
		_fill_mode_extra())
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UiKit.label(Loc.t("mode.title"), UiTokens.SECONDARY, UiKit.MUTED))
	v.add_child(opt)
	v.add_child(desc)
	v.add_child(_mode_extra)
	_fill_mode_extra()
	return v


func _fill_mode_extra() -> void:
	UiKit.clear(_mode_extra)
	if _mode == "desafios":
		var ids: Array = GameModes.CHALLENGES.keys()
		var co := UiKit.option(ids.map(func(x: String) -> String: return Loc.t("challenge." + x)), ids.find(_challenge))
		co.item_selected.connect(func(i: int) -> void: _challenge = str(ids[i]))
		_mode_extra.add_child(co)
	elif _mode == "sandbox":
		if _options.is_empty():
			_options = GameModes.SANDBOX_OPTIONS.duplicate()
		for k in GameModes.SANDBOX_OPTIONS:
			if GameModes.SANDBOX_OPTIONS[k] is bool:
				_mode_extra.add_child(UiKit.check(Loc.t("sandbox." + k), bool(_options[k]), func(on: bool) -> void: _options[k] = on))
		var res := UiKit.option(["0", "100", "500", "2000"].map(func(x: String) -> String: return Loc.t("sandbox.extra_reserves_usd_bn") + " " + Loc.usd_bn(float(x))), 0)
		res.item_selected.connect(func(i: int) -> void: _options["extra_reserves_usd_bn"] = [0.0, 100.0, 500.0, 2000.0][i])
		_mode_extra.add_child(res)
	# Any mode that has elections can lift the term limit.
	if not _mode in ["observador", "vitalicio"]:
		_mode_extra.add_child(UiKit.check(Loc.t("select.unlimited_terms"), _unlimited_terms, func(on: bool) -> void: _unlimited_terms = on))
		_mode_extra.add_child(UiKit.muted(Loc.t("select.unlimited_terms_desc"), 14))


func _fill_list(filter: String) -> void:
	_search_text = filter
	UiKit.clear(_list)
	_ids.clear()
	var entries: Array = []
	for id in GameManager.repo.ids():
		var name := Loc.country_name(id)
		if filter == "" or name.to_lower().contains(filter.to_lower()) or id.to_lower().contains(filter.to_lower()):
			entries.append([name, id])
	entries.sort_custom(func(a: Array, b: Array) -> bool: return a[0].naturalnocasecmp_to(b[0]) < 0)
	for e in entries:
		_ids.append(e[1])
		var b := Button.new()
		b.mouse_filter = Control.MOUSE_FILTER_PASS
		b.text = "  %s" % e[0]
		b.icon = CountrySelector.flag_texture(e[1])
		b.add_theme_constant_override("icon_max_width", 32)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size.y = UiTokens.BUTTON_H
		b.flat = e[1] != _chosen
		b.pressed.connect(_choose.bind(e[1]))
		_list.add_child(b)


func _on_map_click(id: String) -> void:
	if _list == null or not is_instance_valid(_list) or not _list.is_inside_tree():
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
	var card := UiKit.card()
	_detail.add_child(card)
	var cv := UiKit.vbox(6)
	card.add_child(cv)
	var head := UiKit.hbox(10)
	cv.add_child(head)
	var flag := TextureRect.new()
	flag.texture = CountrySelector.flag_texture(id)
	flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag.custom_minimum_size = Vector2(48, 32)
	head.add_child(flag)
	var nm := UiKit.label(Loc.country_name(id), UiTokens.PAGE_TITLE, UiKit.ACCENT, "bold")
	nm.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nm.custom_minimum_size.x = 100
	head.add_child(nm)
	var grid := GridContainer.new()
	grid.columns = 2
	cv.add_child(grid)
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
		cv.add_child(StatusBadge.new().setup(Loc.t("select.estimated_warning", {"n": est}), "warn"))
	if _list != null and is_instance_valid(_list):
		_fill_list(_search_text)
	_scroll.scroll_vertical = 0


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
	var opts: Dictionary = _options.duplicate() if _mode == "sandbox" else {}
	if _unlimited_terms and not _mode in ["observador", "vitalicio"]:
		opts["unlimited_terms"] = true
	GameManager.new_game(_chosen, -1, _mode, opts, _challenge if _mode == "desafios" else "")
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
