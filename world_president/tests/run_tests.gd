extends SceneTree
## Headless test runner:
##   godot --headless --path . --script res://tests/run_tests.gd [-- filter]
## Runs every test_*.gd under tests/unit, tests/integration, tests/simulation
## and every method starting with "test_". Exit code 1 if anything fails.

const DIRS := ["res://tests/unit", "res://tests/integration", "res://tests/simulation"]


func _init() -> void:
	var filter := ""
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		filter = args[0]
	var total := 0
	var failed := 0
	var t0 := Time.get_ticks_msec()
	for dir_path in DIRS:
		var dir := DirAccess.open(dir_path)
		if dir == null:
			continue
		var files := Array(dir.get_files())
		files.sort()
		for file in files:
			if not (file.begins_with("test_") and file.ends_with(".gd")):
				continue
			var script: GDScript = load(dir_path.path_join(file))
			if script == null or not script.can_instantiate():
				total += 1
				failed += 1
				print("  FAIL %s (script failed to load)" % file)
				continue
			for m in script.get_script_method_list():
				var name: String = m["name"]
				if not name.begins_with("test_"):
					continue
				if filter != "" and not (file + ":" + name).contains(filter):
					continue
				var inst: TestCase = script.new()
				inst.current_test = file + ":" + name
				var start := Time.get_ticks_msec()
				inst.call(name)
				total += 1
				var ms := Time.get_ticks_msec() - start
				if inst.failures.is_empty():
					print("  ok   %s (%d ms)" % [inst.current_test, ms])
				else:
					failed += 1
					print("  FAIL %s" % inst.current_test)
					for f in inst.failures:
						print("       - " + f)
	print("\n%d tests, %d failed, %.1f s" % [total, failed, (Time.get_ticks_msec() - t0) / 1000.0])
	quit(1 if failed > 0 or total == 0 else 0)
