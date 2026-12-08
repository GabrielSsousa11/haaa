class_name SaveService
extends RefCounted
## Local save games. File-based persistence (no SQLite dependency: see
## docs/ARCHITECTURE.md for the decision), designed to be safe on mobile:
##   * compressed (ZSTD) binary envelope: magic, schema, sha256, meta (JSON), body
##     The body uses Godot's binary Variant encoding (var_to_bytes) without
##     objects: doubles and int/float types survive bit-for-bit, which keeps the
##     simulation deterministic after loading. JSON is not used for the body
##     because Godot 4.3 does not keep full float precision in nested values.
##   * atomic write: write <slot>.tmp, re-read and verify, then rotate backups
##     (<slot>.bak1, <slot>.bak2) and rename tmp -> <slot>.sav
##   * a valid save is never replaced before the new one is verified
##   * loading falls back to the newest valid backup if the main file is corrupt
##   * schema migrations upgrade old saves step by step
## The checksum detects corruption and casual tampering; it is not DRM.

const MAGIC := "WPSAVE"
const EXT := ".sav"
const BACKUPS := 2
const AUTOSAVE_SLOT := "autosave"

var base_dir: String


func _init(dir: String = "user://saves") -> void:
	base_dir = dir
	DirAccess.make_dir_recursive_absolute(base_dir)


static func is_valid_slot(slot: String) -> bool:
	if slot.is_empty() or slot.length() > 40:
		return false
	for ch in slot:
		if not (ch.is_valid_identifier() or ch in "0123456789-"):
			return false
	return true


func _path(slot: String, suffix: String = EXT) -> String:
	return base_dir.path_join(slot + suffix)


func save(slot: String, world_dict: Dictionary, meta: Dictionary) -> Error:
	if not is_valid_slot(slot):
		return ERR_INVALID_PARAMETER
	var body := var_to_bytes(world_dict)
	var tmp := _path(slot, ".tmp")
	var err := _write_envelope(tmp, int(world_dict.get("schema_version", WorldState.SCHEMA_VERSION)), meta, body)
	if err != OK:
		return err
	# Verify what actually reached the disk before touching the existing save.
	var check := _read_envelope(tmp)
	if not check.get("ok", false):
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CORRUPT
	_rotate_backups(slot)
	return DirAccess.rename_absolute(tmp, _path(slot))


static func _sha256(bytes: PackedByteArray) -> String:
	var ctx := HashingContext.new()
	ctx.start(HashingContext.HASH_SHA256)
	ctx.update(bytes)
	return ctx.finish().hex_encode()


func _write_envelope(path: String, schema: int, meta: Dictionary, body: PackedByteArray) -> Error:
	var f := FileAccess.open_compressed(path, FileAccess.WRITE, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return FileAccess.get_open_error()
	f.store_pascal_string(MAGIC)
	f.store_32(schema)
	f.store_pascal_string(_sha256(body))
	f.store_pascal_string(JSON.stringify(meta))
	f.store_32(body.size())
	f.store_buffer(body)
	var err := f.get_error()
	f.close()
	return err


func _rotate_backups(slot: String) -> void:
	for i in range(BACKUPS, 0, -1):
		var src := _path(slot) if i == 1 else _path(slot, ".bak%d" % (i - 1))
		var dst := _path(slot, ".bak%d" % i)
		if FileAccess.file_exists(src):
			if FileAccess.file_exists(dst):
				DirAccess.remove_absolute(dst)
			if i == 1:
				DirAccess.copy_absolute(src, dst)
			else:
				DirAccess.rename_absolute(src, dst)


func _read_envelope(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "missing"}
	var f := FileAccess.open_compressed(path, FileAccess.READ, FileAccess.COMPRESSION_ZSTD)
	if f == null:
		return {"ok": false, "error": "open"}
	if f.get_length() < 16 or f.get_pascal_string() != MAGIC:
		f.close()
		return {"ok": false, "error": "format"}
	var schema := f.get_32()
	var sha := f.get_pascal_string()
	var meta: Variant = JSON.parse_string(f.get_pascal_string())
	var size := f.get_32()
	if size <= 0 or size > 256 * 1024 * 1024:
		f.close()
		return {"ok": false, "error": "format"}
	var body := f.get_buffer(size)
	f.close()
	if body.size() != size or _sha256(body) != sha:
		return {"ok": false, "error": "checksum"}
	# Objects are never decoded: a crafted save cannot inject code.
	var data: Variant = bytes_to_var(body)
	if not data is Dictionary:
		return {"ok": false, "error": "body"}
	return {"ok": true, "data": data, "meta": meta if meta is Dictionary else {}, "schema": schema}


## Loads a slot. Returns {ok, data, meta, recovered_from} or {ok: false, error}.
func load_slot(slot: String) -> Dictionary:
	if not is_valid_slot(slot):
		return {"ok": false, "error": "slot"}
	var candidates := [_path(slot)]
	for i in range(1, BACKUPS + 1):
		candidates.append(_path(slot, ".bak%d" % i))
	var first_error := ""
	for path in candidates:
		var r := _read_envelope(path)
		if r.get("ok", false):
			var from_schema := int(r["data"].get("schema_version", 0))
			if from_schema < WorldState.SCHEMA_VERSION:
				# Keep the file exactly as the older version wrote it, once,
				# before any migrated save can overwrite the slot.
				var keep := _path(slot, ".pre_v%d" % from_schema)
				if not FileAccess.file_exists(keep):
					DirAccess.copy_absolute(path, keep)
			var migrated := migrate(r["data"])
			if not migrated.get("ok", false):
				return migrated
			var problem := validate(migrated["data"])
			if problem != "":
				return {"ok": false, "error": "invalid:" + problem}
			return {"ok": true, "data": migrated["data"], "meta": r["meta"],
				"recovered_from": "" if path == candidates[0] else path.get_file()}
		if first_error == "":
			first_error = str(r.get("error"))
	return {"ok": false, "error": first_error}


## Upgrades old schemas one version at a time. Add a branch per new version.
static func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("schema_version", 0))
	if v > WorldState.SCHEMA_VERSION:
		return {"ok": false, "error": "newer_version"}
	while v < WorldState.SCHEMA_VERSION:
		match v:
			0:
				# v0 (pre-release) saves had no relation table.
				if not data.has("relation_deltas"):
					data["relation_deltas"] = {}
			1:
				# v1 saves predate the sector systems: they are rebuilt from the
				# country database on load (GameManager.ensure_sectors), flagged here.
				data["globals"] = {"needs_sector_init": true}
			2:
				# v2 saves predate BEYOND POWER. Companies, market, projects,
				# cabinet, agenda and legacy are created lazily from the world
				# state on first use; nothing already simulated is rewritten.
				# LEGACY marks the running term as partially observed.
				var g: Dictionary = data.get("globals", {})
				g["bp3_migrated_from"] = 2
				data["globals"] = g
		v += 1
		data["schema_version"] = v
	return {"ok": true, "data": data}


## Structural check after migration. Returns "" when the data is usable.
static func validate(data: Dictionary) -> String:
	var cs: Variant = data.get("countries")
	if not cs is Dictionary or (cs as Dictionary).is_empty():
		return "countries"
	if not (cs as Dictionary).has(str(data.get("player_id", ""))):
		return "player"
	if int(data.get("day_index", -1)) < 0:
		return "date"
	if not data.get("globals", {}) is Dictionary:
		return "globals"
	return ""


func list_slots() -> Array:
	var out: Array = []
	var dir := DirAccess.open(base_dir)
	if dir == null:
		return out
	for file in dir.get_files():
		if file.ends_with(EXT):
			var slot := file.trim_suffix(EXT)
			var r := _read_envelope(_path(slot))
			out.append({"slot": slot, "ok": r.get("ok", false), "meta": r.get("meta", {})})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["slot"]) < str(b["slot"]))
	return out


func delete_slot(slot: String) -> void:
	if not is_valid_slot(slot):
		return
	var suffixes: Array = [EXT, ".tmp", ".bak1", ".bak2"]
	for v in WorldState.SCHEMA_VERSION:
		suffixes.append(".pre_v%d" % v)
	for suffix in suffixes:
		if FileAccess.file_exists(_path(slot, suffix)):
			DirAccess.remove_absolute(_path(slot, suffix))


## Copies a verified save to an external path (sharing / backup by the player).
func export_slot(slot: String, dest_path: String) -> Error:
	var r := _read_envelope(_path(slot))
	if not r.get("ok", false):
		return ERR_FILE_CORRUPT
	return DirAccess.copy_absolute(_path(slot), dest_path)


## Imports an external file into a slot after full validation.
func import_file(src_path: String, slot: String) -> Error:
	var r := _read_envelope(src_path)
	if not r.get("ok", false):
		return ERR_FILE_CORRUPT
	var m := migrate(r["data"])
	if not m.get("ok", false):
		return ERR_FILE_UNRECOGNIZED
	return save(slot, m["data"], r["meta"])
