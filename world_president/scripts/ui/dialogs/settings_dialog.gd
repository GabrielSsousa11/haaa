class_name SettingsDialog
extends AcceptDialog
## Language, autosave and data credits.

func _init() -> void:
	title = Loc.t("settings.title")
	ok_button_text = Loc.t("common.close")
	min_size = Vector2i(620, 420)
	var v := UiKit.vbox(12)
	v.add_child(UiKit.label(Loc.t("settings.language")))
	var codes := Loc.LOCALES.keys()
	var names: Array = codes.map(func(c: String) -> String: return Loc.LOCALES[c])
	var opt := UiKit.option(names, codes.find(Loc.locale))
	opt.item_selected.connect(func(i: int) -> void: Loc.set_locale(codes[i]))
	v.add_child(opt)
	var auto := CheckBox.new()
	auto.text = Loc.t("settings.autosave")
	auto.button_pressed = GameManager.autosave_enabled
	auto.toggled.connect(func(on: bool) -> void: GameManager.autosave_enabled = on)
	v.add_child(auto)
	v.add_child(UiKit.label(Loc.t("settings.credits"), 18, UiKit.ACCENT))
	var credits := ""
	for k in GameManager.repo.sources():
		var s: Dictionary = GameManager.repo.sources()[k]
		credits += "• %s — %s\n" % [s.get("name", k), s.get("license", "")]
	v.add_child(UiKit.muted(credits + Loc.t("settings.disclaimer"), 15))
	add_child(UiKit.scroll(v))
