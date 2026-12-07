class_name SettingsPanel
extends GamePanel
## Settings (section 35): six free themes, accessibility (text size,
## contrast, colour-blind mode, reduced motion, larger touch targets,
## optional haptics), tips, language and autosave. No ads, nothing paid.

signal reload_requested


func refresh() -> void:
	begin("nav.settings", "settings.free_note")
	section(Loc.t("settings.theme"))
	var themes: Array = UiSettings.THEMES.keys()
	var flow := HFlowContainer.new()
	body.add_child(flow)
	for t in themes:
		var b := UiKit.button(Loc.t("theme." + t), func() -> void:
			UiSettings.set_option("theme", t)
			reload_requested.emit())
		var pal: Dictionary = UiSettings.THEMES[t]
		var sb := UiKit._box(pal["card"], pal["primary"], 8, 12)
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_color_override("font_color", pal["text"])
		b.toggle_mode = true
		b.button_pressed = t == UiSettings.theme_id
		flow.add_child(b)
	section(Loc.t("settings.accessibility"))
	var scales: Array = UiSettings.TEXT_SCALES
	var idx := 1
	for i in scales.size():
		if absf(float(scales[i]) - UiSettings.text_scale) < 0.01:
			idx = i
	var so := UiKit.option(scales.map(func(x: float) -> String: return Loc.t("settings.text_size") + " " + str(roundi(x * 100)) + "%"), idx)
	so.item_selected.connect(func(i: int) -> void:
		UiSettings.set_option("text_scale", scales[i])
		reload_requested.emit())
	body.add_child(so)
	for opt in ["high_contrast", "colorblind", "reduced_motion", "large_touch", "haptics", "tips"]:
		var cb := CheckBox.new()
		cb.text = Loc.t("settings." + opt)
		cb.button_pressed = bool(UiSettings.get_option(opt))
		cb.custom_minimum_size = Vector2(0, UiKit.TOUCH)
		cb.toggled.connect(func(on: bool) -> void:
			UiSettings.set_option(opt, on)
			if opt in ["high_contrast", "colorblind", "large_touch"]:
				reload_requested.emit())
		body.add_child(cb)
	section(Loc.t("settings.language"))
	var codes := Loc.LOCALES.keys()
	var lo := UiKit.option(codes.map(func(c: String) -> String: return Loc.LOCALES[c]), codes.find(Loc.locale))
	lo.item_selected.connect(func(i: int) -> void:
		Loc.set_locale(codes[i])
		reload_requested.emit())
	body.add_child(lo)
	var auto := CheckBox.new()
	auto.text = Loc.t("settings.autosave")
	auto.button_pressed = GameManager.autosave_enabled
	auto.toggled.connect(func(on: bool) -> void: GameManager.autosave_enabled = on)
	body.add_child(auto)
	section(Loc.t("settings.credits"))
	var credits := ""
	for k in GameManager.repo.sources():
		var s: Dictionary = GameManager.repo.sources()[k]
		credits += "• %s — %s\n" % [s.get("name", k), s.get("license", "")]
	body.add_child(UiKit.muted(credits + Loc.t("settings.disclaimer"), 14))
