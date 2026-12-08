class_name UiSettings
extends RefCounted
## Interface preferences (section 35): six free themes and accessibility
## options, saved in user://settings.cfg. Every theme is free, with no ads.

const PATH := "user://settings.cfg"
const THEMES := {
	"presidential_dark": {"bg": Color("080F1C"), "surface": Color("101B2D"), "card": Color("16243A"), "border": Color("243450"),
		"primary": Color("D4AF37"), "secondary": Color("4F8CFF"), "positive": Color("22C55E"), "negative": Color("EF4444"),
		"warn": Color("EAB308"), "text": Color("F1F5F9"), "muted": Color("94A3B8"), "ocean": Color("0A1426")},
	"executive_blue": {"bg": Color("0B1630"), "surface": Color("12224A"), "card": Color("1A2E5E"), "border": Color("2A4580"),
		"primary": Color("8AB4FF"), "secondary": Color("4F8CFF"), "positive": Color("34D399"), "negative": Color("F87171"),
		"warn": Color("FBBF24"), "text": Color("EEF3FF"), "muted": Color("9FB0D0"), "ocean": Color("0A1838")},
	"classic_light": {"bg": Color("F4F6FA"), "surface": Color("FFFFFF"), "card": Color("EEF2F8"), "border": Color("CBD5E1"),
		"primary": Color("8A6D12"), "secondary": Color("2563EB"), "positive": Color("15803D"), "negative": Color("B91C1C"),
		"warn": Color("B45309"), "text": Color("0F172A"), "muted": Color("475569"), "ocean": Color("D6E2F0")},
	"military_green": {"bg": Color("0C140E"), "surface": Color("142017"), "card": Color("1C2B20"), "border": Color("2C3E30"),
		"primary": Color("C9B458"), "secondary": Color("7FB069"), "positive": Color("4ADE80"), "negative": Color("F87171"),
		"warn": Color("FACC15"), "text": Color("EEF2E8"), "muted": Color("9AA894"), "ocean": Color("0E1A14")},
	"royal_gold": {"bg": Color("120D05"), "surface": Color("1E160A"), "card": Color("2A1F0F"), "border": Color("3E301A"),
		"primary": Color("F2C14E"), "secondary": Color("E0A458"), "positive": Color("4ADE80"), "negative": Color("F87171"),
		"warn": Color("FB923C"), "text": Color("FBF5E6"), "muted": Color("B8A888"), "ocean": Color("160F06")},
	"midnight_black": {"bg": Color("000000"), "surface": Color("0B0B0F"), "card": Color("141419"), "border": Color("23232B"),
		"primary": Color("D4AF37"), "secondary": Color("4F8CFF"), "positive": Color("22C55E"), "negative": Color("EF4444"),
		"warn": Color("F59E0B"), "text": Color("F5F5F5"), "muted": Color("9CA3AF"), "ocean": Color("050508")},
}
const TEXT_SCALES := [0.85, 1.0, 1.15, 1.3]
## Colour-blind safe pair (blue/orange) instead of green/red.
const CB_POSITIVE := Color("3B82F6")
const CB_NEGATIVE := Color("F59E0B")
const CB_WARN := Color("FDE68A")

static var theme_id := "presidential_dark"
static var text_scale := 1.0
static var high_contrast := false
static var colorblind := false
static var reduced_motion := false
static var haptics := false
static var large_touch := false
static var tips := true
## Presidential Experience 2.0: interface size preset (UiTokens.UI_SCALES),
## auto-pause in decision editors, favourite departments and recent pages.
static var ui_scale := "default"
static var pause_on_editors := true
static var favorites: Array = []
static var recent: Array = []
static var tutorial: Dictionary = {"done": [], "last": 0, "skipped": false}
static var _loaded := false


static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) == OK:
		theme_id = str(cfg.get_value("ui", "theme", theme_id))
		text_scale = float(cfg.get_value("ui", "text_scale", text_scale))
		high_contrast = bool(cfg.get_value("ui", "high_contrast", false))
		colorblind = bool(cfg.get_value("ui", "colorblind", false))
		reduced_motion = bool(cfg.get_value("ui", "reduced_motion", false))
		haptics = bool(cfg.get_value("ui", "haptics", false))
		large_touch = bool(cfg.get_value("ui", "large_touch", false))
		tips = bool(cfg.get_value("ui", "tips", true))
		ui_scale = str(cfg.get_value("ui", "ui_scale", "default"))
		pause_on_editors = bool(cfg.get_value("ui", "pause_on_editors", true))
		var fav: Variant = cfg.get_value("ui", "favorites", [])
		favorites = fav if fav is Array else []
		var rec: Variant = cfg.get_value("ui", "recent", [])
		recent = rec if rec is Array else []
		var tut: Variant = cfg.get_value("ui", "tutorial", tutorial)
		if tut is Dictionary:
			tutorial = tut
	if not THEMES.has(theme_id):
		theme_id = "presidential_dark"
	_loaded = true
	apply()


static func ensure_loaded() -> void:
	if not _loaded:
		load_settings()


## Tests that try other scales set this to false so nothing reaches the
## player's settings file.
static var persist := true


static func save_settings() -> void:
	if not persist:
		return
	var cfg := ConfigFile.new()
	cfg.load(PATH)
	cfg.set_value("ui", "theme", theme_id)
	cfg.set_value("ui", "text_scale", text_scale)
	cfg.set_value("ui", "high_contrast", high_contrast)
	cfg.set_value("ui", "colorblind", colorblind)
	cfg.set_value("ui", "reduced_motion", reduced_motion)
	cfg.set_value("ui", "haptics", haptics)
	cfg.set_value("ui", "large_touch", large_touch)
	cfg.set_value("ui", "tips", tips)
	cfg.set_value("ui", "tutorial", tutorial)
	cfg.set_value("ui", "ui_scale", ui_scale)
	cfg.set_value("ui", "pause_on_editors", pause_on_editors)
	cfg.set_value("ui", "favorites", favorites)
	cfg.set_value("ui", "recent", recent)
	cfg.save(PATH)


## Palette after accessibility adjustments.
static func palette() -> Dictionary:
	var p: Dictionary = THEMES[theme_id].duplicate()
	if colorblind:
		p["positive"] = CB_POSITIVE
		p["negative"] = CB_NEGATIVE
		p["warn"] = CB_WARN
	if high_contrast:
		var light: bool = (p["bg"] as Color).get_luminance() > 0.5
		p["text"] = Color.BLACK if light else Color.WHITE
		p["muted"] = (p["text"] as Color).lerp(p["bg"], 0.25)
		p["border"] = (p["text"] as Color).lerp(p["bg"], 0.45)
	return p


static func apply() -> void:
	UiKit.configure(palette(), text_scale, 60 if large_touch else 48)


static func set_option(key: String, value: Variant) -> void:
	match key:
		"theme":
			if THEMES.has(str(value)):
				theme_id = str(value)
		"text_scale":
			text_scale = clampf(float(value), 0.8, 1.5)
		"high_contrast":
			high_contrast = bool(value)
		"colorblind":
			colorblind = bool(value)
		"reduced_motion":
			reduced_motion = bool(value)
		"haptics":
			haptics = bool(value)
		"large_touch":
			large_touch = bool(value)
		"tips":
			tips = bool(value)
		"ui_scale":
			if UiTokens.UI_SCALES.has(str(value)):
				ui_scale = str(value)
		"pause_on_editors":
			pause_on_editors = bool(value)
	apply()
	save_settings()


## Optional short vibration on touch (Android only; no-op elsewhere).
static func haptic() -> void:
	if haptics and OS.has_feature("mobile"):
		Input.vibrate_handheld(15)


static func animation_time(t: float) -> float:
	return 0.0 if reduced_motion else t


static func get_option(key: String) -> Variant:
	match key:
		"theme": return theme_id
		"text_scale": return text_scale
		"high_contrast": return high_contrast
		"colorblind": return colorblind
		"reduced_motion": return reduced_motion
		"haptics": return haptics
		"large_touch": return large_touch
		"tips": return tips
		"ui_scale": return ui_scale
		"pause_on_editors": return pause_on_editors
	return null


## Interface size preset applied to the whole window (no text is cut: layouts
## are containers, the logical screen just gets smaller or larger).
static func scale_factor() -> float:
	return float(UiTokens.UI_SCALES.get(ui_scale, 1.0))


static var _orientation_hooked := false


## Applies the size preset and keeps the logical screen right for the
## orientation: 420x860 reference in portrait, 860x420 in landscape, so a
## phone turned sideways keeps readable text instead of shrinking to fit.
static func apply_window_scale(tree: SceneTree) -> void:
	if tree == null or tree.root == null:
		return
	var root := tree.root
	root.content_scale_factor = scale_factor()
	_fit_orientation(root)
	if not _orientation_hooked:
		_orientation_hooked = true
		root.size_changed.connect(func() -> void: _fit_orientation(root))
		tree.node_added.connect(_touch_scroll_friendly)


## Controls the finger can start a scroll drag on. In Godot a touch drag only
## scrolls a ScrollContainer if the press reaches it; cards (PanelContainer),
## progress bars, separators, colour blocks and buttons stop it by default,
## so on phones pages full of cards could not be scrolled. Every such
## control inside a scroll area is switched to PASS: it still gets its taps,
## and the drag also reaches the scroll container. Text fields, sliders and
## the map keep handling drags themselves.
static func _touch_scroll_friendly(n: Node) -> void:
	# Dropdowns open on press by default, so a scroll that starts on one
	# opened the list instead: open on release, like every other button.
	if n is OptionButton:
		(n as OptionButton).action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE
	var c := n as Control
	if c == null or c.mouse_filter != Control.MOUSE_FILTER_STOP:
		return
	if c is ActionSheet or c is ScrollContainer or c is Slider or c is ScrollBar or c is SpinBox:
		return
	if c.get_script() != null and (c.get_script() as Script).get_global_name() == &"MapView":
		return
	var a := c.get_parent()
	while a != null:
		if a is ScrollContainer:
			if c is LineEdit or c is TextEdit:
				# Text fields take every press; a guard lets drags scroll.
				FieldTouchGuard.attach(c)
			else:
				c.mouse_filter = Control.MOUSE_FILTER_PASS
			return
		if a is Window or a is ActionSheet:
			return
		a = a.get_parent()


## Screen insets (notch, camera cut-out, gesture bar) in logical pixels.
## The app runs full screen (immersive), so the UI must keep clear of them.
static func safe_insets(root: Window) -> Dictionary:
	var out := {"top": 0.0, "bottom": 0.0, "left": 0.0, "right": 0.0}
	if root == null or not OS.has_feature("mobile"):
		return out
	var screen := Vector2(DisplayServer.screen_get_size())
	var safe := DisplayServer.get_display_safe_area()
	if screen.x <= 0.0 or safe.size.x <= 0 or root.size.x <= 0:
		return out
	var f := root.get_visible_rect().size.x / float(root.size.x)
	out["top"] = maxf(float(safe.position.y), 0.0) * f
	out["left"] = maxf(float(safe.position.x), 0.0) * f
	out["bottom"] = maxf(screen.y - float(safe.end.y), 0.0) * f
	out["right"] = maxf(screen.x - float(safe.end.x), 0.0) * f
	return out


## Pins a full-screen control to the screen minus the safe-area insets.
static func pin_to_safe_area(c: Control) -> void:
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var i := safe_insets(c.get_tree().root if c.is_inside_tree() else null)
	c.offset_top = i["top"]
	c.offset_bottom = -i["bottom"]
	c.offset_left = i["left"]
	c.offset_right = -i["right"]


static func _fit_orientation(root: Window) -> void:
	var s := root.size
	var landscape := s.x > s.y
	var want := Vector2i(860, 420) if landscape else Vector2i(420, 860)
	if root.content_scale_size != want:
		root.content_scale_size = want


static func toggle_favorite(id: String) -> void:
	if id in favorites:
		favorites.erase(id)
	else:
		favorites.append(id)
	save_settings()


## Most recent first, at most 6 entries.
static func push_recent(id: String) -> void:
	recent.erase(id)
	recent.push_front(id)
	if recent.size() > 6:
		recent.resize(6)
	save_settings()


## Tutorial progress: mark a chapter done, skip, or restart.
static func tutorial_mark(chapter: int) -> void:
	var done: Array = tutorial.get("done", [])
	if not chapter in done:
		done.append(chapter)
	tutorial["done"] = done
	tutorial["last"] = chapter
	save_settings()


static func tutorial_skip(on: bool) -> void:
	tutorial["skipped"] = on
	save_settings()


static func tutorial_reset() -> void:
	tutorial = {"done": [], "last": 0, "skipped": false}
	save_settings()
