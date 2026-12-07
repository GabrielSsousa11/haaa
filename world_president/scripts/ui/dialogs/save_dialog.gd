class_name SaveDialog
extends AcceptDialog
## Save / load slots. mode = "save" or "load".

signal loaded

const SLOTS := ["slot1", "slot2", "slot3", "autosave"]

var _mode := "load"
var _list: VBoxContainer
var _status: Label


func _init(m: String) -> void:
	_mode = m
	title = Loc.t("save.title_" + _mode)
	ok_button_text = Loc.t("common.close")
	min_size = Vector2i(640, 420)
	var v := UiKit.vbox(10)
	_list = UiKit.vbox(8)
	v.add_child(_list)
	_status = UiKit.muted("")
	v.add_child(_status)
	add_child(v)
	_refresh()


func _refresh() -> void:
	UiKit.clear(_list)
	var existing := {}
	for s in GameManager.saves.list_slots():
		existing[s["slot"]] = s
	for slot in SLOTS:
		if _mode == "save" and slot == "autosave":
			continue
		var row := UiKit.hbox(8)
		var info := Loc.t("save.empty")
		if existing.has(slot):
			var e: Dictionary = existing[slot]
			var m: Dictionary = e["meta"]
			info = Loc.t("save.corrupt") if not e["ok"] else "%s — %s" % [Loc.country_name(str(m.get("country", ""))), Loc.date_text(int(m.get("day_index", 0)))]
		var name_l := UiKit.label(Loc.t("save.slot_" + slot) + ": " + info, 18)
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(name_l)
		if _mode == "save":
			row.add_child(UiKit.button(Loc.t("save.save"), _on_save.bind(slot)))
		else:
			var b := UiKit.button(Loc.t("save.load"), _on_load.bind(slot))
			b.disabled = not existing.has(slot)
			row.add_child(b)
		if existing.has(slot):
			row.add_child(UiKit.button(Loc.t("save.export"), _on_export.bind(slot)))
			row.add_child(UiKit.button(Loc.t("save.delete"), _on_delete.bind(slot)))
		_list.add_child(row)


func _on_save(slot: String) -> void:
	_status.text = Loc.t("save.saved") if GameManager.save_game(slot) else Loc.t("save.failed")
	_refresh()


func _on_load(slot: String) -> void:
	var r := GameManager.load_game(slot)
	if r.get("ok", false):
		if str(r.get("recovered_from", "")) != "":
			_status.text = Loc.t("save.recovered")
		loaded.emit()
		hide()
	else:
		_status.text = Loc.t("save.load_failed") + " (" + str(r.get("error", "")) + ")"


func _on_export(slot: String) -> void:
	DirAccess.make_dir_recursive_absolute("user://exports")
	var dest := "user://exports/%s.wpsave" % slot
	if GameManager.saves.export_slot(slot, dest) == OK:
		_status.text = Loc.t("save.exported", {"path": ProjectSettings.globalize_path(dest)})
	else:
		_status.text = Loc.t("save.failed")


func _on_delete(slot: String) -> void:
	GameManager.saves.delete_slot(slot)
	_refresh()
