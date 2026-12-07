class_name MapPage
extends ShellPage
## Fullscreen world map: search, layers, zoom +/-, centre, legend toggle and a
## "back to cabinet" button over the map; tapping a country opens a bottom
## sheet (flag, name, population, GDP, relation, political situation and
## actions) that can be expanded to the full country page. All map layers of
## MapLayers are available.

var map: MapView
var _layer := "political"
var _legend_card: PanelContainer
var _legend: VBoxContainer
var _sheet: PanelContainer
var _sheet_box: VBoxContainer
var _sheet_open := false


func _init() -> void:
	super._init()
	remove_child(scroll)
	scroll.queue_free()
	var area := Control.new()
	area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	area.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	area.clip_contents = true
	add_child(area)
	map = MapView.new()
	map.set_anchors_preset(Control.PRESET_FULL_RECT)
	map.country_clicked.connect(_on_country)
	area.add_child(map)
	# MapView refits the whole world on resize; start centred on the player.
	map.resized.connect(func() -> void:
		if GameManager.has_game():
			map.call_deferred("focus", GameManager.selected_country if GameManager.selected_country != "" else GameManager.world.player_id))
	# Top controls.
	var top := UiKit.hbox(8)
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 10
	top.offset_right = -10
	top.offset_top = 10
	area.add_child(top)
	top.add_child(UiKit.icon_button("back", Loc.t("map.back_cabinet"), go.bind("home"), 52))
	var search := UiKit.button(Loc.t("select.search"), _search)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.custom_minimum_size.y = 52
	search.alignment = HORIZONTAL_ALIGNMENT_LEFT
	top.add_child(search)
	top.add_child(UiKit.icon_button("layers", Loc.t("map.layers"), _layers, 52))
	# Right-side zoom column.
	var side := UiKit.vbox(8)
	side.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	side.offset_right = -10
	side.offset_left = -62
	side.offset_top = 74
	area.add_child(side)
	side.add_child(UiKit.icon_button("plus", Loc.t("map.zoom_in"), func() -> void: map.zoom_by(1.5), 52))
	side.add_child(UiKit.icon_button("minus", Loc.t("map.zoom_out"), func() -> void: map.zoom_by(1.0 / 1.5), 52))
	side.add_child(UiKit.icon_button("center", Loc.t("map.center"), func() -> void: map.focus(GameManager.world.player_id), 52))
	side.add_child(UiKit.icon_button("info", Loc.t("map.legend"), _toggle_legend, 52))
	# Legend (bottom left, toggled).
	_legend_card = UiKit.card()
	_legend_card.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_legend_card.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_legend_card.offset_left = 10
	_legend_card.offset_bottom = -10
	_legend_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(_legend_card)
	_legend = UiKit.vbox(4)
	_legend.custom_minimum_size.x = 200
	_legend_card.add_child(_legend)
	# Country bottom sheet.
	_sheet = PanelContainer.new()
	var sb := UiKit._box(UiKit.PANEL, UiKit.BORDER, UiTokens.RADIUS + 4, UiTokens.CARD_PADDING)
	sb.corner_radius_bottom_left = 0
	sb.corner_radius_bottom_right = 0
	_sheet.add_theme_stylebox_override("panel", sb)
	_sheet.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_sheet.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_sheet.visible = false
	area.add_child(_sheet)
	_sheet_box = UiKit.vbox(8)
	_sheet.add_child(_sheet_box)


func build() -> void:
	route = "map"
	map.highlight_player = GameManager.world.player_id
	map.selected = GameManager.selected_country
	map.set_layer(_layer)
	_update_legend()


func update() -> void:
	map.recolor()
	if _sheet.visible:
		_fill_sheet(GameManager.selected_country)


func _search() -> void:
	var sel := CountrySelector.new().setup(GameManager.world.country_order, GameManager.selected_country)
	sel.visible = false
	add_child(sel)
	sel.country_chosen.connect(func(id: String) -> void:
		_on_country(id)
		map.focus(id)
		sel.queue_free())
	sel.call("_open")


func _layers() -> void:
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("map.layers"))
	for l in MapLayers.LAYERS:
		var n := s.add_action("check" if l == _layer else "layers", Loc.t("layer." + l), func() -> void:
			_layer = l
			map.set_layer(l)
			_update_legend())
		n.set_highlight(l == _layer)


func _toggle_legend() -> void:
	_legend_card.visible = not _legend_card.visible


func _update_legend() -> void:
	UiKit.clear(_legend)
	_legend.add_child(UiKit.label(Loc.t("layer." + _layer), UiTokens.SECONDARY, UiKit.ACCENT, "semibold"))
	for e in MapLayers.legend(_layer):
		if e.has("gradient"):
			var row := UiKit.hbox(4)
			row.add_child(UiKit.label(Loc.t(e["low"]), UiTokens.MIN_TEXT, UiKit.MUTED))
			for col in e["gradient"]:
				var sw := ColorRect.new()
				sw.color = col
				sw.custom_minimum_size = Vector2(18, 14)
				row.add_child(sw)
			row.add_child(UiKit.label(Loc.t(e["high"]), UiTokens.MIN_TEXT, UiKit.MUTED))
			_legend.add_child(row)
		elif e.has("color"):
			var row2 := UiKit.hbox(6)
			var sw2 := ColorRect.new()
			sw2.color = e["color"]
			sw2.custom_minimum_size = Vector2(16, 16)
			row2.add_child(sw2)
			row2.add_child(UiKit.label(Loc.t(e["key"]) if e.has("key") else str(e["text"]), UiTokens.MIN_TEXT))
			_legend.add_child(row2)
		else:
			_legend.add_child(UiKit.muted(Loc.t(e["key"]) if e.has("key") else str(e["text"]), UiTokens.MIN_TEXT))


func _on_country(id: String) -> void:
	GameManager.select_country(id)
	map.selected = id
	map.queue_redraw()
	_legend_card.visible = false
	_fill_sheet(id)
	_sheet.visible = true
	UiKit.animate_in(_sheet, 0.0)


func _fill_sheet(id: String) -> void:
	UiKit.clear(_sheet_box)
	var w := GameManager.world
	var c := w.country(id)
	if c == null:
		return
	var head := UiKit.hbox(10)
	_sheet_box.add_child(head)
	var flag := TextureRect.new()
	flag.texture = CountrySelector.flag_texture(id)
	flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	flag.custom_minimum_size = Vector2(48, 32)
	head.add_child(flag)
	var nm := UiKit.label(Loc.country_name(id), UiTokens.CARD_TITLE, UiKit.TEXT, "bold")
	nm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(nm)
	head.add_child(UiKit.icon_button("close", Loc.t("common.close"), func() -> void:
		_sheet.visible = false
		_legend_card.visible = true))
	var g := GridContainer.new()
	g.columns = 2
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sheet_box.add_child(g)
	UiKit.stat(g, Loc.t("ind.population"), Loc.population(c.population))
	UiKit.stat(g, Loc.t("ind.gdp"), Loc.money(c.gdp_usd_bn(), "USD"))
	if id != w.player_id:
		var rel := w.relation(w.player_id, id)
		UiKit.stat(g, Loc.t("map.relation"), "%s (%s)" % [Loc.num(rel, 0), Loc.t("map.rel_" + ("good" if rel > 25 else ("bad" if rel < -25 else "neutral")))],
			UiKit.GOOD if rel > 25 else (UiKit.BAD if rel < -25 else UiKit.TEXT))
	UiKit.stat(g, Loc.t("ind.government"), Loc.t("gov." + c.gov_system))
	UiKit.stat(g, Loc.t("map.stability"), Loc.pct(c.stability, 0), UiKit.GOOD if c.stability > 0.55 else (UiKit.WARN if c.stability > 0.35 else UiKit.BAD))
	var actions := UiKit.hbox(8)
	_sheet_box.add_child(actions)
	var details := UiKit.primary_button(Loc.t("map.details"), go.bind("country"))
	details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(details)
	if id != w.player_id:
		var dip := UiKit.button(Loc.t("nav.diplomacy"), go.bind("diplomacy"))
		dip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		actions.add_child(dip)
