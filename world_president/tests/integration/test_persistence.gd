extends TestCase

const DIR := "user://test_saves"


func _service() -> SaveService:
	var s := SaveService.new(DIR)
	for slot in ["slot1", "slot2", "imp"]:
		s.delete_slot(slot)
	return s


func test_roundtrip() -> void:
	var s := _service()
	var w := new_world(11)
	var r := SimulationRunner.new()
	for i in 45:
		r.advance_day(w)
	var d := w.to_dict()
	check(s.save("slot1", d, {"country": "BRA"}) == OK, "save ok")
	var loaded := s.load_slot("slot1")
	check(loaded["ok"], "load ok")
	var w2 := WorldState.from_dict(loaded["data"])
	check(canon(w2.to_dict()) == canon(d), "state identical after roundtrip")


func test_corruption_recovery() -> void:
	var s := _service()
	var w := new_world(12)
	check(s.save("slot2", w.to_dict(), {}) == OK, "first save")
	w.day_index = 99
	check(s.save("slot2", w.to_dict(), {}) == OK, "second save")
	# Corrupt the main file: loading must fall back to the backup.
	var f := FileAccess.open(DIR.path_join("slot2.sav"), FileAccess.WRITE)
	f.store_string("garbage")
	f.close()
	var loaded := s.load_slot("slot2")
	check(loaded["ok"], "recovered from backup")
	check(str(loaded["recovered_from"]) == "slot2.bak1", "used newest backup")
	check(int(loaded["data"]["day_index"]) == 0, "backup holds the previous state")


func test_invalid_slots_rejected() -> void:
	var s := _service()
	check(s.save("../evil", {}, {}) == ERR_INVALID_PARAMETER, "path traversal rejected")
	check(s.save("", {}, {}) == ERR_INVALID_PARAMETER, "empty slot rejected")
	check(not s.load_slot("missing")["ok"], "missing slot")


func test_migration_and_newer_version() -> void:
	var m := SaveService.migrate({"schema_version": 0})
	check(m["ok"] and m["data"].has("relation_deltas"), "v0 migrated")
	check(not SaveService.migrate({"schema_version": 999})["ok"], "future saves refused")


func test_export_import() -> void:
	var s := _service()
	var w := new_world(13)
	s.save("slot1", w.to_dict(), {"country": "BRA"})
	var dest := DIR.path_join("exported.wpsave")
	check(s.export_slot("slot1", dest) == OK, "export")
	check(s.import_file(dest, "imp") == OK, "import")
	check(s.load_slot("imp")["ok"], "imported slot loads")
	var bad := FileAccess.open(DIR.path_join("bad.wpsave"), FileAccess.WRITE)
	bad.store_string("{}")
	bad.close()
	check(s.import_file(DIR.path_join("bad.wpsave"), "imp") != OK, "invalid import refused")
