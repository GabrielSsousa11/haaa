class_name UiKit
extends RefCounted
## Visual identity and small widget builders. UI is built in code so every
## screen stays consistent and responsive. No game rules here.
## Colours come from the active theme (UiSettings); they are variables so a
## theme change or an accessibility option applies to every screen.

static var BG := Color("080F1C")
static var PANEL := Color("101B2D")
static var PANEL_2 := Color("16243A")
static var BORDER := Color("243450")
static var TEXT := Color("F1F5F9")
static var MUTED := Color("94A3B8")
static var ACCENT := Color("D4AF37")
static var GOOD := Color("22C55E")
static var BAD := Color("EF4444")
static var WARN := Color("F59E0B")
static var INFO := Color("4F8CFF")
static var OCEAN := Color("0A1426")
static var FIELD := Color("0B1424")
static var HOVER := Color("1D2D4A")
static var PRESSED := Color("263A60")

const BASE_FONT := 20
static var FONT_SIZE := 20
static var TOUCH := 48  # minimum touch target (px at 1600x900 reference)
static var _scale := 1.0

static var _theme: Theme


## Applies a palette and accessibility options (called by UiSettings).
static func configure(palette: Dictionary, text_scale: float, touch: int) -> void:
	for k in palette:
		match str(k):
			"bg":
				BG = palette[k]
			"surface":
				PANEL = palette[k]
			"card":
				PANEL_2 = palette[k]
			"border":
				BORDER = palette[k]
			"text":
				TEXT = palette[k]
			"muted":
				MUTED = palette[k]
			"primary":
				ACCENT = palette[k]
			"secondary":
				INFO = palette[k]
			"positive":
				GOOD = palette[k]
			"negative":
				BAD = palette[k]
			"warn":
				WARN = palette[k]
			"ocean":
				OCEAN = palette[k]
	var light := BG.get_luminance() > 0.5
	FIELD = BG.lightened(0.02) if light else BG.lightened(0.03)
	HOVER = PANEL_2.darkened(0.06) if light else PANEL_2.lightened(0.08)
	PRESSED = PANEL_2.darkened(0.12) if light else PANEL_2.lightened(0.16)
	_scale = clampf(text_scale, 0.8, 1.5)
	FONT_SIZE = roundi(BASE_FONT * _scale)
	TOUCH = maxi(touch, 44)
	_theme = null


static func fs(size: int) -> int:
	return roundi(size * _scale)


static func theme() -> Theme:
	UiSettings.ensure_loaded()
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font_size = FONT_SIZE
	var panel := _box(PANEL, BORDER, 10)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_color("font_color", "Label", TEXT)
	for type in ["Button", "OptionButton", "MenuButton", "CheckBox"]:
		t.set_stylebox("normal", type, _box(PANEL_2, BORDER, 8, 12))
		t.set_stylebox("hover", type, _box(HOVER, ACCENT.darkened(0.3), 8, 12))
		t.set_stylebox("pressed", type, _box(PRESSED, ACCENT, 8, 12))
		t.set_stylebox("disabled", type, _box(PANEL, BORDER, 8, 12))
		t.set_stylebox("focus", type, _box(Color(0, 0, 0, 0), ACCENT, 8, 12))
		t.set_color("font_color", type, TEXT)
		t.set_color("font_hover_color", type, ACCENT.lightened(0.2))
		t.set_color("font_pressed_color", type, ACCENT)
		t.set_color("font_disabled_color", type, MUTED.darkened(0.3))
	t.set_stylebox("normal", "LineEdit", _box(FIELD, BORDER, 8, 10))
	t.set_stylebox("focus", "LineEdit", _box(FIELD, ACCENT, 8, 10))
	t.set_stylebox("normal", "TextEdit", _box(FIELD, BORDER, 8, 10))
	t.set_stylebox("focus", "TextEdit", _box(FIELD, ACCENT, 8, 10))
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_color", "TextEdit", TEXT)
	t.set_stylebox("panel", "TabContainer", _box(PANEL, BORDER, 10, 10))
	t.set_stylebox("tab_selected", "TabContainer", _box(PANEL_2, ACCENT, 8, 14))
	t.set_stylebox("tab_unselected", "TabContainer", _box(PANEL, BORDER, 8, 14))
	t.set_stylebox("tab_hovered", "TabContainer", _box(HOVER, BORDER, 8, 14))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", MUTED)
	t.set_stylebox("slider", "HSlider", _box(FIELD, BORDER, 4, 2))
	t.set_stylebox("grabber_area", "HSlider", _box(ACCENT.darkened(0.35), ACCENT.darkened(0.35), 4, 2))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box(ACCENT.darkened(0.2), ACCENT, 4, 2))
	t.set_stylebox("panel", "PopupMenu", _box(PANEL_2, BORDER, 8, 6))
	t.set_stylebox("panel", "ItemList", _box(FIELD, BORDER, 8, 6))
	t.set_color("font_color", "ItemList", TEXT)
	t.set_stylebox("selected", "ItemList", _box(PRESSED, ACCENT, 6, 4))
	t.set_stylebox("selected_focus", "ItemList", _box(PRESSED, ACCENT, 6, 4))
	t.set_stylebox("panel", "AcceptDialog", _box(PANEL, ACCENT.darkened(0.3), 12, 16))
	t.set_constant("separation", "VBoxContainer", 8)
	t.set_constant("separation", "HBoxContainer", 8)
	t.set_constant("h_separation", "GridContainer", 16)
	t.set_constant("v_separation", "GridContainer", 6)
	_theme = t
	return t


static func _box(bg: Color, border: Color, radius: int, margin: int = 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = margin
	s.content_margin_right = margin
	s.content_margin_top = margin * 0.6
	s.content_margin_bottom = margin * 0.6
	return s


static func label(text: String, size: int = FONT_SIZE, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", color)
	# Long sentences wrap instead of widening the screen.
	if text.length() > 70:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 240
	return l


static func title(text: String) -> Label:
	return label(text, 26, ACCENT)


static func muted(text: String, size: int = 16) -> Label:
	var l := label(text, size, MUTED)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


static func button(text: String, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, TOUCH)
	if cb.is_valid():
		b.pressed.connect(cb)
	b.pressed.connect(UiSettings.haptic)
	return b


static func primary_button(text: String, cb: Callable = Callable()) -> Button:
	var b := button(text, cb)
	b.add_theme_stylebox_override("normal", _box(ACCENT.darkened(0.45), ACCENT, 8, 14))
	b.add_theme_color_override("font_color", TEXT if BG.get_luminance() < 0.5 else Color("1a1405"))
	return b


static func card() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(PANEL_2, BORDER, 10, 14))
	return p


static func vbox(sep: int = 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


## Finger movement (px) tolerated before a touch becomes a scroll. Without
## it, the tiny drift of a real tap starts a drag and the button press is
## cancelled, so buttons needed a second tap on phones.
const SCROLL_DEADZONE := 24


static func touch_friendly(s: ScrollContainer) -> void:
	s.scroll_deadzone = SCROLL_DEADZONE


static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
	touch_friendly(s)
	s.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	s.size_flags_vertical = Control.SIZE_EXPAND_FILL
	child.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.add_child(child)
	return s


static func spacer() -> Control:
	var c := Control.new()
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


static func clear(node: Node) -> void:
	for ch in node.get_children():
		node.remove_child(ch)
		ch.queue_free()


## Key/value row for indicator grids.
static func stat(grid: GridContainer, key: String, value: String, color: Color = TEXT) -> void:
	grid.add_child(label(key, 17, MUTED))
	var v := label(value, 19, color)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(v)


static func severity_color(sev: String) -> Color:
	match sev:
		"good":
			return GOOD
		"bad":
			return BAD
		"warn":
			return WARN
	return INFO


static func option(items: Array, selected: int = 0) -> OptionButton:
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(0, TOUCH)
	for it in items:
		o.add_item(str(it))
	if items.size() > 0:
		o.select(clampi(selected, 0, items.size() - 1))
	return o


## Value with a trend arrow; arrows are an alternative to colour (accessibility).
static func trend(value: String, delta: float, good_when_up: bool = true, size: int = 19) -> Label:
	var up := delta > 1e-9
	var down := delta < -1e-9
	var arrow := " ▲" if up else (" ▼" if down else " =")
	var good := (up and good_when_up) or (down and not good_when_up)
	var col := TEXT if not (up or down) else (GOOD if good else BAD)
	return label(value + arrow, size, col)


## Small indicator card: title, value, optional trend and tooltip.
static func stat_card(title_text: String, value: String, delta: float = 0.0, good_when_up: bool = true,
		tip: String = "", show_trend: bool = true) -> PanelContainer:
	var c := card()
	var v := vbox(2)
	c.add_child(v)
	v.add_child(label(title_text, 15, MUTED))
	v.add_child(trend(value, delta, good_when_up, 22) if show_trend else label(value, 22))
	c.tooltip_text = tip
	c.custom_minimum_size = Vector2(150, 0)
	return c


## Empty state: a muted message centred in the content.
static func empty_state(text: String) -> Control:
	var c := CenterContainer.new()
	c.custom_minimum_size = Vector2(0, 120)
	c.add_child(muted(text, 17))
	return c


## Sortable table. columns: [{key, title, align_right?, format: Callable(v)->String}],
## rows: Array of Dictionaries. Clicking a header sorts by that column.
static func table(columns: Array, rows: Array, on_row: Callable = Callable(), sort_key: String = "", desc: bool = true) -> VBoxContainer:
	var root := vbox(2)
	var state := {"key": sort_key, "desc": desc}
	var build := func(self_ref: Callable) -> void:
		clear(root)
		var data := rows.duplicate()
		if str(state["key"]) != "":
			var k := str(state["key"])
			data.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
				var va: Variant = a.get(k, 0)
				var vb: Variant = b.get(k, 0)
				if va is String or vb is String:
					return (str(va) > str(vb)) if state["desc"] else (str(va) < str(vb))
				return (float(va) > float(vb)) if state["desc"] else (float(va) < float(vb)))
		var grid := GridContainer.new()
		grid.columns = columns.size()
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		root.add_child(grid)
		for col in columns:
			var hb := Button.new()
			hb.flat = true
			var mark := ""
			if str(col["key"]) == str(state["key"]):
				mark = " ▼" if state["desc"] else " ▲"
			hb.text = str(col["title"]) + mark
			hb.add_theme_font_size_override("font_size", fs(15))
			hb.add_theme_color_override("font_color", ACCENT)
			hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hb.alignment = HORIZONTAL_ALIGNMENT_RIGHT if col.get("right", false) else HORIZONTAL_ALIGNMENT_LEFT
			hb.pressed.connect(func() -> void:
				if str(state["key"]) == str(col["key"]):
					state["desc"] = not state["desc"]
				else:
					state["key"] = str(col["key"])
					state["desc"] = true
				self_ref.call(self_ref))
			grid.add_child(hb)
		for row in data:
			for col in columns:
				var v: Variant = row.get(col["key"], "")
				var txt := str(col["format"].call(v)) if col.has("format") else str(v)
				var cell: Control
				if on_row.is_valid() and col == columns[0]:
					var b := Button.new()
					b.flat = true
					b.text = txt
					b.alignment = HORIZONTAL_ALIGNMENT_LEFT
					b.add_theme_font_size_override("font_size", fs(16))
					b.pressed.connect(on_row.bind(row))
					cell = b
				else:
					var l := label(txt, 16, row.get("_color", TEXT) if col == columns[0] else TEXT)
					l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT if col.get("right", false) else HORIZONTAL_ALIGNMENT_LEFT
					cell = l
				cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				grid.add_child(cell)
		if data.is_empty():
			root.add_child(empty_state(Loc.t("common.empty")))
	build.call(build)
	return root


## Labelled horizontal slider with value text. Returns the HSlider.
static func slider_row(parent: Control, title_text: String, min_v: float, max_v: float, step_v: float, value: float,
		fmt: Callable) -> HSlider:
	var row := hbox(8)
	parent.add_child(row)
	var l := label(title_text, 16, MUTED)
	l.custom_minimum_size = Vector2(fs(200), 0)
	row.add_child(l)
	var s := HSlider.new()
	s.min_value = min_v
	s.max_value = max_v
	s.step = step_v
	s.value = value
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(160, TOUCH * 0.6)
	row.add_child(s)
	var vl := label(str(fmt.call(value)), 16)
	vl.custom_minimum_size = Vector2(fs(110), 0)
	vl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	row.add_child(vl)
	s.value_changed.connect(func(v: float) -> void: vl.text = str(fmt.call(v)))
	return s


## Result feedback line for an action (ok / error key).
static func result_text(r: Dictionary) -> String:
	if r.get("ok", false):
		return Loc.t("common.done")
	return Loc.t(str(r.get("error", "common.error")), r)
