class_name UiKit
extends RefCounted
## Visual identity and small widget builders. UI is built in code so every
## screen stays consistent and responsive. No game rules here.

const BG := Color("0a1020")
const PANEL := Color("121a2e")
const PANEL_2 := Color("18223a")
const BORDER := Color("26324f")
const TEXT := Color("e6eaf2")
const MUTED := Color("8d99b5")
const ACCENT := Color("d9b45a")
const GOOD := Color("4fbf8a")
const BAD := Color("e0605a")
const WARN := Color("e8a33d")
const INFO := Color("6fa8ff")
const OCEAN := Color("0c162b")

const FONT_SIZE := 20
const TOUCH := 48  # minimum touch target (px at 1600x900 reference)

static var _theme: Theme


static func theme() -> Theme:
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
		t.set_stylebox("hover", type, _box(Color("1f2b48"), ACCENT.darkened(0.3), 8, 12))
		t.set_stylebox("pressed", type, _box(Color("2a3760"), ACCENT, 8, 12))
		t.set_stylebox("disabled", type, _box(PANEL, BORDER, 8, 12))
		t.set_stylebox("focus", type, _box(Color(0, 0, 0, 0), ACCENT, 8, 12))
		t.set_color("font_color", type, TEXT)
		t.set_color("font_hover_color", type, ACCENT.lightened(0.2))
		t.set_color("font_pressed_color", type, ACCENT)
		t.set_color("font_disabled_color", type, MUTED.darkened(0.3))
	t.set_stylebox("normal", "LineEdit", _box(Color("0e1527"), BORDER, 8, 10))
	t.set_stylebox("focus", "LineEdit", _box(Color("0e1527"), ACCENT, 8, 10))
	t.set_stylebox("normal", "TextEdit", _box(Color("0e1527"), BORDER, 8, 10))
	t.set_stylebox("focus", "TextEdit", _box(Color("0e1527"), ACCENT, 8, 10))
	t.set_color("font_color", "LineEdit", TEXT)
	t.set_color("font_color", "TextEdit", TEXT)
	t.set_stylebox("panel", "TabContainer", _box(PANEL, BORDER, 10, 10))
	t.set_stylebox("tab_selected", "TabContainer", _box(PANEL_2, ACCENT, 8, 14))
	t.set_stylebox("tab_unselected", "TabContainer", _box(PANEL, BORDER, 8, 14))
	t.set_stylebox("tab_hovered", "TabContainer", _box(Color("1f2b48"), BORDER, 8, 14))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", MUTED)
	t.set_stylebox("slider", "HSlider", _box(Color("0e1527"), BORDER, 4, 2))
	t.set_stylebox("grabber_area", "HSlider", _box(ACCENT.darkened(0.35), ACCENT.darkened(0.35), 4, 2))
	t.set_stylebox("grabber_area_highlight", "HSlider", _box(ACCENT.darkened(0.2), ACCENT, 4, 2))
	t.set_stylebox("panel", "PopupMenu", _box(PANEL_2, BORDER, 8, 6))
	t.set_stylebox("panel", "ItemList", _box(Color("0e1527"), BORDER, 8, 6))
	t.set_color("font_color", "ItemList", TEXT)
	t.set_stylebox("selected", "ItemList", _box(Color("2a3760"), ACCENT, 6, 4))
	t.set_stylebox("selected_focus", "ItemList", _box(Color("2a3760"), ACCENT, 6, 4))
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
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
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
	return b


static func primary_button(text: String, cb: Callable = Callable()) -> Button:
	var b := button(text, cb)
	b.add_theme_stylebox_override("normal", _box(ACCENT.darkened(0.45), ACCENT, 8, 14))
	b.add_theme_color_override("font_color", Color("fff4d6"))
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


static func scroll(child: Control) -> ScrollContainer:
	var s := ScrollContainer.new()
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
