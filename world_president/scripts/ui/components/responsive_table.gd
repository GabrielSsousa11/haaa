class_name ResponsiveTable
extends VBoxContainer
## Sortable table. On wide screens: a grid with sortable headers. On narrow
## screens: one card per row (first column as title, the others as
## label/value lines) with a sort selector, so nothing scrolls sideways.
## Long tables show 30 rows at a time ("show more") to stay light on
## entry-level phones.

const PAGE := 30

var columns: Array = []
var rows: Array = []
var on_row := Callable()
var sort_key := ""
var desc := true
var _limit := PAGE
var _compact := false


func setup(cols: Array, data: Array, row_cb: Callable = Callable(), key: String = "", descending: bool = true) -> ResponsiveTable:
	columns = cols
	rows = data
	on_row = row_cb
	sort_key = key
	desc = descending
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", 6)
	_compact = _needs_cards()
	_build()
	return self


## Cards when the columns would not fit the content width comfortably
## (phones, and wide tables on any screen). Never scrolls sideways.
func _needs_cards() -> bool:
	if columns.size() <= 2:
		return false
	var avail := minf(UiKit.view_size().x, UiTokens.CONTENT_MAX_W) - UiTokens.PAGE_MARGIN * 2.0
	return avail < float(columns.size()) * 130.0


func _sorted() -> Array:
	var data := rows.duplicate()
	if sort_key != "":
		var k := sort_key
		var d := desc
		data.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
			var va: Variant = a.get(k, 0)
			var vb: Variant = b.get(k, 0)
			if va is String or vb is String:
				return (str(va) > str(vb)) if d else (str(va) < str(vb))
			return (float(va) > float(vb)) if d else (float(va) < float(vb)))
	return data


func _cell_text(col: Dictionary, row: Dictionary) -> String:
	var v: Variant = row.get(col["key"], "")
	return str(col["format"].call(v)) if col.has("format") else str(v)


func _sort_by(k: String) -> void:
	if sort_key == k:
		desc = not desc
	else:
		sort_key = k
		desc = true
	_build()


func _build() -> void:
	UiKit.clear(self)
	var data := _sorted()
	if data.is_empty():
		add_child(UiKit.empty_state(Loc.t("common.empty")))
		return
	if _compact:
		_build_cards(data)
	else:
		_build_grid(data)
	if data.size() > _limit:
		var more := UiKit.ghost_button(Loc.t("common.show_more", {"n": data.size() - _limit}), func() -> void:
			_limit += PAGE
			_build())
		more.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add_child(more)


func _build_grid(data: Array) -> void:
	var grid := GridContainer.new()
	grid.columns = columns.size()
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_theme_constant_override("v_separation", 4)
	add_child(grid)
	for col in columns:
		var hb := Button.new()
		hb.flat = true
		hb.mouse_filter = Control.MOUSE_FILTER_PASS
		var mark := ""
		if str(col["key"]) == sort_key:
			mark = " ▼" if desc else " ▲"
		hb.text = str(col["title"]) + mark
		hb.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hb.custom_minimum_size.x = 60
		hb.custom_minimum_size.y = UiTokens.MIN_TOUCH
		hb.add_theme_font_size_override("font_size", UiKit.fs(UiTokens.SECONDARY))
		hb.add_theme_color_override("font_color", UiKit.ACCENT)
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.alignment = HORIZONTAL_ALIGNMENT_RIGHT if col.get("right", false) else HORIZONTAL_ALIGNMENT_LEFT
		hb.pressed.connect(_sort_by.bind(str(col["key"])))
		grid.add_child(hb)
	for row in data.slice(0, _limit):
		for col in columns:
			var txt := _cell_text(col, row)
			var cell: Control
			if on_row.is_valid() and col == columns[0]:
				var b := Button.new()
				b.flat = true
				b.mouse_filter = Control.MOUSE_FILTER_PASS
				b.text = txt
				b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				b.custom_minimum_size.x = 80
				b.alignment = HORIZONTAL_ALIGNMENT_LEFT
				b.custom_minimum_size.y = UiTokens.MIN_TOUCH
				b.add_theme_color_override("font_color", row.get("_color", UiKit.INFO))
				b.pressed.connect(on_row.bind(row))
				cell = b
			else:
				var l := UiKit.label(txt, UiTokens.BODY, row.get("_color", UiKit.TEXT) if col == columns[0] else UiKit.TEXT)
				l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				l.custom_minimum_size = Vector2(60, UiTokens.MIN_TOUCH * 0.8)
				l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if col.get("right", false) else HORIZONTAL_ALIGNMENT_LEFT
				cell = l
			cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(cell)


func _build_cards(data: Array) -> void:
	var keys: Array = columns.map(func(c: Dictionary) -> String: return str(c["key"]))
	var titles: Array = columns.map(func(c: Dictionary) -> String: return str(c["title"]))
	var sort_row := UiKit.hbox(8)
	add_child(sort_row)
	sort_row.add_child(UiKit.label(Loc.t("common.sort_by"), UiTokens.SECONDARY, UiKit.MUTED))
	var opt := UiKit.option(titles, maxi(0, keys.find(sort_key)))
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.item_selected.connect(func(i: int) -> void:
		sort_key = str(keys[i])
		_build())
	sort_row.add_child(opt)
	var dir := UiKit.button("▼" if desc else "▲", func() -> void:
		desc = not desc
		_build())
	dir.tooltip_text = Loc.t("common.sort_direction")
	sort_row.add_child(dir)
	for row in data.slice(0, _limit):
		var card := TapCard.new()
		card.interactive = on_row.is_valid()
		if on_row.is_valid():
			card.pressed.connect(on_row.bind(row))
		var v := UiKit.vbox(4)
		v.mouse_filter = Control.MOUSE_FILTER_IGNORE
		card.add_child(v)
		var head := UiKit.label(_cell_text(columns[0], row), UiTokens.BODY, row.get("_color", UiKit.TEXT), "semibold")
		head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		head.custom_minimum_size.x = 120
		v.add_child(head)
		var g := GridContainer.new()
		g.columns = 2
		g.mouse_filter = Control.MOUSE_FILTER_IGNORE
		g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(g)
		for col in columns.slice(1):
			UiKit.stat(g, str(col["title"]), _cell_text(col, row))
		add_child(card)
