extends Node
## Loads every script, scene, resource and JSON file of the project: prints LOADALL ... bad=0.
func _ready() -> void:
	await get_tree().process_frame
	var bad := 0
	var n := 0
	var stack := ["res://"]
	while not stack.is_empty():
		var d: String = stack.pop_back()
		for sub in DirAccess.get_directories_at(d):
			if sub.begins_with(".") or sub in ["builds", "addons"]:
				continue
			stack.append(d.path_join(sub))
		for f in DirAccess.get_files_at(d):
			var p := d.path_join(f)
			if f.ends_with(".gd") or f.ends_with(".tscn") or f.ends_with(".tres"):
				n += 1
				var r = ResourceLoader.load(p, "", ResourceLoader.CACHE_MODE_REPLACE)
				if r == null:
					bad += 1
					print("LOADFAIL ", p)
			elif f.ends_with(".json"):
				var t := FileAccess.get_file_as_string(p)
				if JSON.parse_string(t) == null and t.strip_edges() != "null":
					bad += 1
					print("BADJSON ", p)
	print("LOADALL checked=", n, " bad=", bad)
	get_tree().quit()
