class_name SettingsDialog
extends AcceptDialog
## Language, autosave and data credits.

func _init() -> void:
	title = Loc.t("settings.title")
	ok_button_text = Loc.t("common.close")
	var vs := UiKit.view_size()
	min_size = Vector2i(int(minf(620.0, vs.x - 24.0)), int(minf(520.0, vs.y - 80.0)))
	var v := UiKit.vbox(12)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_child(UiKit.label(Loc.t("settings.language")))
	var codes := Loc.LOCALES.keys()
	var names: Array = codes.map(func(c: String) -> String: return Loc.LOCALES[c])
	var opt := UiKit.option(names, codes.find(Loc.locale))
	opt.item_selected.connect(func(i: int) -> void: Loc.set_locale(codes[i]))
	v.add_child(opt)
	v.add_child(UiKit.label(Loc.t("settings.ui_size")))
	var presets: Array = UiTokens.UI_SCALES.keys()
	var po := UiKit.option(presets.map(func(k: String) -> String:
		return Loc.t("uisize." + k) + " (" + str(roundi(float(UiTokens.UI_SCALES[k]) * 100.0)) + "%)"), presets.find(UiSettings.ui_scale))
	po.item_selected.connect(func(i: int) -> void:
		UiSettings.set_option("ui_scale", presets[i])
		UiSettings.apply_window_scale(Engine.get_main_loop() as SceneTree))
	v.add_child(po)
	v.add_child(UiKit.check(Loc.t("settings.autosave"), GameManager.autosave_enabled, func(on: bool) -> void: GameManager.autosave_enabled = on))
	v.add_child(UiKit.label(Loc.t("settings.credits"), 18, UiKit.ACCENT))
	var credits := ""
	for k in GameManager.repo.sources():
		var s: Dictionary = GameManager.repo.sources()[k]
		credits += "• %s — %s\n" % [s.get("name", k), s.get("license", "")]
	v.add_child(UiKit.paragraph(credits + Loc.t("settings.disclaimer"), UiTokens.SECONDARY, UiKit.MUTED))
	var sc := UiKit.scroll(v)
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(sc)
