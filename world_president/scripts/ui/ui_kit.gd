class_name UiKit
extends RefCounted
## Design system entry point (Presidential Experience 2.0). Every screen is
## built from these helpers and the components in scripts/ui/components, so
## sizes, colours and spacing come from one place (UiTokens + the active
## theme). No game rules here: widgets only read values and call back.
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
static var WARN := Color("EAB308")
static var INFO := Color("4F8CFF")
static var OCEAN := Color("0A1426")
static var FIELD := Color("0B1424")
static var HOVER := Color("1D2D4A")
static var PRESSED := Color("263A60")

const BASE_FONT := UiTokens.BODY
static var FONT_SIZE := UiTokens.BODY
static var TOUCH := UiTokens.BUTTON_H
static var _scale := 1.0

static var _theme: Theme
static var _fonts := {}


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
	FIELD = BG.darkened(0.03) if light else BG.lightened(0.03)
	HOVER = PANEL_2.darkened(0.06) if light else PANEL_2.lightened(0.08)
	PRESSED = PANEL_2.darkened(0.12) if light else PANEL_2.lightened(0.16)
	_scale = clampf(text_scale, 0.8, 1.5)
	FONT_SIZE = fs(UiTokens.BODY)
	TOUCH = maxi(touch, UiTokens.MIN_TOUCH)
	_theme = null


## Font size after the reading scale; never below the minimum readable size.
static func fs(size: int) -> int:
	return roundi(maxi(size, UiTokens.MIN_TEXT) * _scale)


static func is_light() -> bool:
	return BG.get_luminance() > 0.5


## Text colour that reads on top of the accent colour.
static func on_accent() -> Color:
	return Color("14110a") if ACCENT.get_luminance() > 0.45 else Color.WHITE


# --- Fonts -------------------------------------------------------------------------------
## Inter (SIL Open Font License) with the engine font as fallback for symbols.
static func font(weight: String = "regular") -> Font:
	if _fonts.has(weight):
		return _fonts[weight]
	var path: String = {"regular": "res://assets/fonts/Inter-Regular.woff2", "semibold": "res://assets/fonts/Inter-SemiBold.woff2",
		"bold": "res://assets/fonts/Inter-Bold.woff2"}.get(weight, "res://assets/fonts/Inter-Regular.woff2")
	var f: Font = null
	if ResourceLoader.exists(path):
		var ff: FontFile = load(path)
		if ff != null:
			ff.fallbacks = [ThemeDB.fallback_font]
			f = ff
	if f == null:
		f = ThemeDB.fallback_font
	_fonts[weight] = f
	return f


# --- Layout helpers -----------------------------------------------------------------------
static func view_size() -> Vector2:
	var loop := Engine.get_main_loop() as SceneTree
	if loop == null or loop.root == null:
		return Vector2(420, 860)
	return loop.root.get_visible_rect().size


## True on phone-portrait widths: one column, cards instead of wide tables.
static func is_compact() -> bool:
	return view_size().x < UiTokens.COMPACT_WIDTH


static func is_landscape() -> bool:
	var s := view_size()
	return s.x > s.y * 1.15


# --- Theme resource ---------------------------------------------------------------------
static func theme() -> Theme:
	UiSettings.ensure_loaded()
	if _theme != null:
		return _theme
	var t := Theme.new()
	t.default_font = font("regular")
	t.default_font_size = FONT_SIZE
	var panel := _box(PANEL, BORDER, UiTokens.RADIUS)
	t.set_stylebox("panel", "PanelContainer", panel)
	t.set_stylebox("panel", "Panel", panel)
	t.set_color("font_color", "Label", TEXT)
	for type in ["Button", "OptionButton", "MenuButton", "CheckBox", "CheckButton"]:
		t.set_stylebox("normal", type, _box(PANEL_2, BORDER, UiTokens.RADIUS_SMALL, 16))
		t.set_stylebox("hover", type, _box(HOVER, ACCENT.darkened(0.3), UiTokens.RADIUS_SMALL, 16))
		t.set_stylebox("pressed", type, _box(PRESSED, ACCENT, UiTokens.RADIUS_SMALL, 16))
		t.set_stylebox("hover_pressed", type, _box(PRESSED, ACCENT, UiTokens.RADIUS_SMALL, 16))
		t.set_stylebox("disabled", type, _box(PANEL, BORDER, UiTokens.RADIUS_SMALL, 16))
		t.set_stylebox("focus", type, _box(Color(0, 0, 0, 0), ACCENT, UiTokens.RADIUS_SMALL, 16))
		t.set_color("font_color", type, TEXT)
		t.set_color("font_hover_color", type, TEXT)
		t.set_color("font_pressed_color", type, ACCENT)
		t.set_color("font_hover_pressed_color", type, ACCENT)
		t.set_color("font_focus_color", type, TEXT)
		t.set_color("font_disabled_color", type, MUTED.darkened(0.3) if not is_light() else MUTED.lightened(0.3))
		t.set_font_size("font_size", type, FONT_SIZE)
		t.set_constant("h_separation", type, 10)
	t.set_constant("check_v_offset", "CheckBox", 0)
	for type in ["LineEdit", "TextEdit", "SpinBox"]:
		t.set_stylebox("normal", type, _box(FIELD, BORDER, UiTokens.RADIUS_SMALL, 14))
		t.set_stylebox("focus", type, _box(FIELD, ACCENT, UiTokens.RADIUS_SMALL, 14))
		t.set_stylebox("read_only", type, _box(PANEL, BORDER, UiTokens.RADIUS_SMALL, 14))
		t.set_color("font_color", type, TEXT)
		t.set_color("font_placeholder_color", type, MUTED)
		t.set_font_size("font_size", type, FONT_SIZE)
	t.set_stylebox("panel", "TabContainer", _box(PANEL, BORDER, UiTokens.RADIUS, 10))
	t.set_stylebox("tab_selected", "TabContainer", _box(PANEL_2, ACCENT, UiTokens.RADIUS_SMALL, 14))
	t.set_stylebox("tab_unselected", "TabContainer", _box(PANEL, BORDER, UiTokens.RADIUS_SMALL, 14))
	t.set_stylebox("tab_hovered", "TabContainer", _box(HOVER, BORDER, UiTokens.RADIUS_SMALL, 14))
	t.set_color("font_selected_color", "TabContainer", ACCENT)
	t.set_color("font_unselected_color", "TabContainer", MUTED)
	# Large slider: thick track and a big round grabber that is easy to hit.
	var track := _box(FIELD, BORDER, 6, 0)
	track.content_margin_top = 5
	track.content_margin_bottom = 5
	t.set_stylebox("slider", "HSlider", track)
	var fill := _box(ACCENT.darkened(0.25), ACCENT.darkened(0.25), 6, 0)
	fill.content_margin_top = 5
	fill.content_margin_bottom = 5
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", fill)
	var grab := _circle_texture(28, ACCENT)
	t.set_icon("grabber", "HSlider", grab)
	t.set_icon("grabber_highlight", "HSlider", _circle_texture(32, ACCENT.lightened(0.15)))
	t.set_stylebox("background", "ProgressBar", _box(FIELD, BORDER, 6, 0))
	t.set_stylebox("fill", "ProgressBar", _box(ACCENT, ACCENT, 6, 0))
	t.set_stylebox("panel", "PopupMenu", _box(PANEL_2, BORDER, UiTokens.RADIUS_SMALL, 8))
	t.set_font_size("font_size", "PopupMenu", FONT_SIZE)
	t.set_constant("v_separation", "PopupMenu", 18)
	t.set_color("font_color", "PopupMenu", TEXT)
	t.set_color("font_hover_color", "PopupMenu", ACCENT)
	t.set_stylebox("panel", "ItemList", _box(FIELD, BORDER, UiTokens.RADIUS_SMALL, 8))
	t.set_color("font_color", "ItemList", TEXT)
	t.set_constant("v_separation", "ItemList", 16)
	t.set_font_size("font_size", "ItemList", FONT_SIZE)
	t.set_stylebox("selected", "ItemList", _box(PRESSED, ACCENT, 8, 4))
	t.set_stylebox("selected_focus", "ItemList", _box(PRESSED, ACCENT, 8, 4))
	t.set_stylebox("panel", "AcceptDialog", _box(PANEL, ACCENT.darkened(0.3), UiTokens.RADIUS, 16))
	t.set_stylebox("panel", "TooltipPanel", _box(PANEL_2, ACCENT.darkened(0.3), 8, 10))
	t.set_color("font_color", "TooltipLabel", TEXT)
	t.set_font_size("font_size", "TooltipLabel", fs(UiTokens.SECONDARY))
	t.set_constant("separation", "VBoxContainer", UiTokens.GAP)
	t.set_constant("separation", "HBoxContainer", UiTokens.GAP)
	t.set_constant("h_separation", "GridContainer", 14)
	t.set_constant("v_separation", "GridContainer", 10)
	t.set_constant("h_separation", "HFlowContainer", UiTokens.GAP)
	t.set_constant("v_separation", "HFlowContainer", UiTokens.GAP)
	var sb := StyleBoxFlat.new()
	sb.bg_color = ACCENT.darkened(0.2)
	sb.set_corner_radius_all(3)
	sb.content_margin_left = 3
	sb.content_margin_right = 3
	t.set_stylebox("grabber", "VScrollBar", sb)
	t.set_stylebox("grabber_highlight", "VScrollBar", sb)
	t.set_stylebox("grabber_pressed", "VScrollBar", sb)
	var sc := StyleBoxEmpty.new()
	sc.content_margin_left = 3
	sc.content_margin_right = 3
	t.set_stylebox("scroll", "VScrollBar", sc)
	_theme = t
	return t


static func _circle_texture(d: int, col: Color) -> Texture2D:
	var img := Image.create(d, d, false, Image.FORMAT_RGBA8)
	var r := d * 0.5
	for y in d:
		for x in d:
			var dist := Vector2(x + 0.5 - r, y + 0.5 - r).length()
			var a := clampf(r - dist, 0.0, 1.0)
			var c := col if dist < r - 3.0 else Color.WHITE
			img.set_pixel(x, y, Color(c.r, c.g, c.b, a))
	return ImageTexture.create_from_image(img)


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
	s.anti_aliasing = true
	return s


# --- Text -------------------------------------------------------------------------------------
static func label(text: String, size: int = UiTokens.BODY, color: Color = TEXT, weight: String = "regular") -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", fs(size))
	l.add_theme_color_override("font_color", color)
	if weight != "regular":
		l.add_theme_font_override("font", font(weight))
	# Long sentences wrap instead of widening the screen.
	if text.length() > 34:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		l.custom_minimum_size.x = 120
	return l


## Label that always wraps (paragraphs, descriptions).
static func paragraph(text: String, size: int = UiTokens.BODY, color: Color = TEXT) -> Label:
	var l := label(text, size, color)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.custom_minimum_size.x = 120
	return l


static func title(text: String) -> Label:
	return label(text, UiTokens.PAGE_TITLE, ACCENT, "semibold")


static func muted(text: String, size: int = UiTokens.SECONDARY) -> Label:
	return paragraph(text, size, MUTED)


# --- Buttons ------------------------------------------------------------------------------
static func button(text: String, cb: Callable = Callable()) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(UiTokens.MIN_TOUCH, TOUCH)
	b.mouse_filter = Control.MOUSE_FILTER_PASS
	# Short labels keep their full width; long ones wrap onto more lines
	# instead of being cut.
	b.clip_text = false
	if text.length() > 30:
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size.x = 140
	if cb.is_valid():
		b.pressed.connect(cb)
	b.pressed.connect(UiSettings.haptic)
	return b


## LargeButton: primary call to action, full width, 64 dp.
static func primary_button(text: String, cb: Callable = Callable()) -> Button:
	var b := button(text, cb)
	b.custom_minimum_size.y = maxf(TOUCH, UiTokens.BUTTON_PRIMARY_H)
	var n := _box(ACCENT, ACCENT, UiTokens.RADIUS_SMALL, 18)
	b.add_theme_stylebox_override("normal", n)
	b.add_theme_stylebox_override("hover", _box(ACCENT.lightened(0.08), ACCENT, UiTokens.RADIUS_SMALL, 18))
	b.add_theme_stylebox_override("pressed", _box(ACCENT.darkened(0.15), ACCENT, UiTokens.RADIUS_SMALL, 18))
	b.add_theme_stylebox_override("hover_pressed", _box(ACCENT.darkened(0.15), ACCENT, UiTokens.RADIUS_SMALL, 18))
	for c in ["font_color", "font_hover_color", "font_pressed_color", "font_hover_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(c, on_accent())
	b.add_theme_font_override("font", font("semibold"))
	return b


static func large_button(text: String, cb: Callable = Callable()) -> Button:
	var b := primary_button(text, cb)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return b


## Secondary outlined button.
static func ghost_button(text: String, cb: Callable = Callable()) -> Button:
	var b := button(text, cb)
	b.add_theme_stylebox_override("normal", _box(Color(0, 0, 0, 0), BORDER.lightened(0.15), UiTokens.RADIUS_SMALL, 16))
	return b


## Square icon button (header, map tools).
static func icon_button(icon_name: String, tip: String, cb: Callable, size_v: float = UiTokens.MIN_TOUCH) -> Button:
	var b := button("", cb)
	b.custom_minimum_size = Vector2(size_v, size_v)
	b.tooltip_text = tip
	var ic := UiIcon.new(icon_name, TEXT, UiTokens.ICON)
	ic.size = ic.custom_minimum_size
	ic.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
	ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(ic)
	b.set_meta("icon", ic)
	return b


## Changes the icon of a button made by icon_button().
static func set_button_icon(b: Button, icon_name: String, col: Color) -> void:
	if b != null and b.has_meta("icon"):
		(b.get_meta("icon") as UiIcon).set_icon(icon_name, col)


static func card() -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _box(PANEL_2, BORDER, UiTokens.RADIUS, UiTokens.CARD_PADDING))
	return p


static func vbox(sep: int = UiTokens.GAP) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", sep)
	return v


static func hbox(sep: int = UiTokens.GAP) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", sep)
	return h


## Row of controls that wraps to new lines on narrow screens.
static func flow(sep: int = UiTokens.GAP) -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", sep)
	f.add_theme_constant_override("v_separation", sep)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return f


## Finger movement (px) tolerated before a touch becomes a scroll. Without
## it, the tiny drift of a real tap starts a drag and the button press is
## cancelled, so buttons needed a second tap on phones.
const SCROLL_DEADZONE := 10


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


## Key/value row for indicator grids. The key wraps; the value never does.
static func stat(grid: GridContainer, key: String, value: String, color: Color = TEXT) -> void:
	var k := label(key, UiTokens.SECONDARY, MUTED)
	k.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.custom_minimum_size.x = 110
	grid.add_child(k)
	var v := label(value, UiTokens.BODY, color, "semibold")
	v.autowrap_mode = TextServer.AUTOWRAP_OFF
	v.custom_minimum_size.x = 0
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size_flags_horizontal = Control.SIZE_FILL
	grid.add_child(v)


static func severity_color(sev: String) -> Color:
	match sev:
		"good":
			return GOOD
		"bad", "critical":
			return BAD
		"warn":
			return WARN
	return INFO


## Icon that accompanies a severity, so state is never shown by colour alone.
static func severity_icon(sev: String) -> String:
	match sev:
		"good":
			return "check"
		"bad", "critical", "warn":
			return "alert"
	return "info"


static func option(items: Array, selected: int = 0) -> OptionButton:
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(150, TOUCH)
	o.mouse_filter = Control.MOUSE_FILTER_PASS
	o.fit_to_longest_item = false
	o.clip_text = true
	o.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	for it in items:
		o.add_item(str(it))
	if items.size() > 0:
		o.select(clampi(selected, 0, items.size() - 1))
	return o


static func check(text: String, on: bool, cb: Callable) -> CheckButton:
	var c := CheckButton.new()
	c.text = text
	c.button_pressed = on
	c.custom_minimum_size = Vector2(0, TOUCH)
	c.mouse_filter = Control.MOUSE_FILTER_PASS
	c.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	c.toggled.connect(cb)
	return c


## Trend arrow text: arrows complement colour (accessibility).
static func arrow(delta: float) -> String:
	return " ▲" if delta > 1e-9 else (" ▼" if delta < -1e-9 else " =")


static func trend_color(delta: float, good_when_up: bool) -> Color:
	if absf(delta) <= 1e-9:
		return TEXT
	return GOOD if (delta > 0.0) == good_when_up else BAD


static func trend(value: String, delta: float, good_when_up: bool = true, size: int = UiTokens.METRIC_SECONDARY) -> Label:
	return label(value + arrow(delta), size, trend_color(delta, good_when_up), "semibold")


## Indicator card (kept for older screens; MetricCard is the tappable form).
static func stat_card(title_text: String, value: String, delta: float = 0.0, good_when_up: bool = true,
		tip: String = "", show_trend: bool = true) -> Control:
	var m := MetricCard.new()
	m.setup(title_text, value, delta if show_trend else 0.0, good_when_up, show_trend)
	m.tooltip_text = tip
	return m


## Empty state: a muted message centred in the content.
static func empty_state(text: String) -> Control:
	var c := CenterContainer.new()
	c.custom_minimum_size = Vector2(0, 110)
	var l := muted(text, UiTokens.BODY)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.custom_minimum_size.x = 240
	c.add_child(l)
	return c


## Sortable table that turns into a card list on narrow screens.
static func table(columns: Array, rows: Array, on_row: Callable = Callable(), sort_key: String = "", desc: bool = true) -> Control:
	var t := ResponsiveTable.new()
	t.setup(columns, rows, on_row, sort_key, desc)
	return t


## Labelled value editor (large slider, - / + buttons, manual entry). Returns the HSlider.
static func slider_row(parent: Control, title_text: String, min_v: float, max_v: float, step_v: float, value: float,
		fmt: Callable) -> HSlider:
	var s := PolicyStepper.new()
	s.setup(title_text, min_v, max_v, step_v, value, fmt)
	parent.add_child(s)
	return s.slider


## Section title with optional action on the right.
static func section_header(text: String, action_text: String = "", action: Callable = Callable()) -> Control:
	var h := SectionHeader.new()
	h.setup(text, action_text, action)
	return h


## Result feedback line for an action (ok / error key).
static func result_text(r: Dictionary) -> String:
	if r.get("ok", false):
		return Loc.t("common.done")
	return Loc.t(str(r.get("error", "common.error")), r)


## Fade/slide-in used for page and card entry; skipped with reduced motion.
static func animate_in(c: Control, dx: float = 18.0) -> void:
	var t := UiSettings.animation_time(UiTokens.ANIM_NORMAL)
	if t <= 0.0 or not c.is_inside_tree():
		return
	c.modulate.a = 0.0
	var tw := c.create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tw.tween_property(c, "modulate:a", 1.0, t)
	if dx != 0.0:
		var base := c.position
		c.position = base + Vector2(dx, 0)
		tw.tween_property(c, "position", base, t)


## Brief highlight when an indicator value changes.
static func flash(c: CanvasItem) -> void:
	var t := UiSettings.animation_time(UiTokens.ANIM_SLOW)
	if t <= 0.0 or not c.is_inside_tree():
		return
	c.modulate = Color(1.35, 1.35, 1.35)
	c.create_tween().tween_property(c, "modulate", Color.WHITE, t)
