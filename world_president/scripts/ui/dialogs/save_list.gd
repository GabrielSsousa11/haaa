class_name SaveList
extends VBoxContainer
## Save slots as large cards (used by the in-game Save page and the main
## menu). mode: "save", "load" or "both". Deleting a slot asks first.

signal loaded

const SLOTS := ["slot1", "slot2", "slot3", "autosave"]

var _mode := "both"
var _status: Label


func setup(m: String) -> SaveList:
	_mode = m
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_theme_constant_override("separation", UiTokens.GAP)
	_refresh()
	return self


func _refresh(status := "") -> void:
	UiKit.clear(self)
	_status = UiKit.label(status, UiTokens.BODY, UiKit.INFO)
	_status.visible = status != ""
	add_child(_status)
	var existing := {}
	for s in GameManager.saves.list_slots():
		existing[s["slot"]] = s
	for slot in SLOTS:
		var can_save: bool = _mode != "load" and slot != "autosave" and GameManager.has_game()
		var can_load: bool = _mode != "save"
		if not can_save and not (can_load and existing.has(slot)) and slot == "autosave":
			continue
		var card := UiKit.card()
		var v := UiKit.vbox(8)
		card.add_child(v)
		v.add_child(UiKit.label(Loc.t("save.slot_" + slot), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
		var info := Loc.t("save.empty")
		if existing.has(slot):
			var e: Dictionary = existing[slot]
			var m: Dictionary = e["meta"]
			info = Loc.t("save.corrupt") if not e["ok"] else "%s — %s" % [Loc.country_name(str(m.get("country", ""))), Loc.date_text(int(m.get("day_index", 0)))]
		v.add_child(UiKit.muted(info))
		var f := UiKit.flow(8)
		v.add_child(f)
		if can_save:
			f.add_child(UiKit.primary_button(Loc.t("save.save"), _on_save.bind(slot, existing.has(slot))))
		if can_load and existing.has(slot):
			f.add_child(UiKit.button(Loc.t("save.load"), _on_load.bind(slot)))
		if existing.has(slot):
			f.add_child(UiKit.button(Loc.t("save.export"), _on_export.bind(slot)))
			f.add_child(UiKit.ghost_button(Loc.t("save.delete"), _on_delete.bind(slot)))
		add_child(card)


func _host() -> Node:
	return get_tree().current_scene


func _on_save(slot: String, overwrite: bool) -> void:
	var do_save := func() -> void:
		_refresh(Loc.t("save.saved") if GameManager.save_game(slot) else Loc.t("save.failed"))
	if overwrite:
		ConfirmSheet.ask(_host(), Loc.t("save.overwrite_title"), Loc.t("save.overwrite_text"), Loc.t("save.save"), do_save)
	else:
		do_save.call()


func _on_load(slot: String) -> void:
	var do_load := func() -> void:
		var r := GameManager.load_game(slot)
		if r.get("ok", false):
			loaded.emit()
		else:
			_refresh(Loc.t("save.load_failed") + " (" + str(r.get("error", "")) + ")")
	if GameManager.has_game() and _mode != "load":
		ConfirmSheet.ask(_host(), Loc.t("save.load"), Loc.t("save.load_confirm"), Loc.t("save.load"), do_load)
	else:
		do_load.call()


func _on_export(slot: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://exports")
	var dest := "user://exports/%s.wpsave" % slot
	if GameManager.saves.export_slot(slot, dest) == OK:
		_refresh(Loc.t("save.exported", {"path": ProjectSettings.globalize_path(dest)}))
	else:
		_refresh(Loc.t("save.failed"))


func _on_delete(slot: String) -> void:
	ConfirmSheet.ask(_host(), Loc.t("save.delete"), Loc.t("save.delete_confirm"), Loc.t("save.delete"), func() -> void:
		GameManager.saves.delete_slot(slot)
		_refresh(), true)
