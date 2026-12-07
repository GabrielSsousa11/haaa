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
	section(Loc.t("settings.ui_size"))
	var presets: Array = UiTokens.UI_SCALES.keys()
	var po := UiKit.option(presets.map(func(k: String) -> String:
		return Loc.t("uisize." + k) + " (" + str(roundi(float(UiTokens.UI_SCALES[k]) * 100.0)) + "%)"), presets.find(UiSettings.ui_scale))
	po.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	po.item_selected.connect(func(i: int) -> void:
		UiSettings.set_option("ui_scale", presets[i])
		reload_requested.emit())
	body.add_child(po)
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
	for opt in ["high_contrast", "colorblind", "reduced_motion", "large_touch", "haptics", "tips", "pause_on_editors"]:
		body.add_child(UiKit.check(Loc.t("settings." + opt), bool(UiSettings.get_option(opt)), func(on: bool) -> void:
			UiSettings.set_option(opt, on)
			if opt in ["high_contrast", "colorblind", "large_touch"]:
				reload_requested.emit()))
	section(Loc.t("settings.language"))
	var codes := Loc.LOCALES.keys()
	var lo := UiKit.option(codes.map(func(c: String) -> String: return Loc.LOCALES[c]), codes.find(Loc.locale))
	lo.item_selected.connect(func(i: int) -> void:
		Loc.set_locale(codes[i])
		reload_requested.emit())
	body.add_child(lo)
	body.add_child(UiKit.check(Loc.t("settings.autosave"), GameManager.autosave_enabled, func(on: bool) -> void: GameManager.autosave_enabled = on))
	section(Loc.t("settings.credits"))
	var credits := ""
	for k in GameManager.repo.sources():
		var s: Dictionary = GameManager.repo.sources()[k]
		credits += "• %s — %s\n" % [s.get("name", k), s.get("license", "")]
	body.add_child(UiKit.muted(credits + Loc.t("settings.disclaimer"), 14))
