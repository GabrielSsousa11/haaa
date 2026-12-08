extends Node
## Plays every country for N days, cycling the game modes; Godot prints any engine error.
##   godot --headless --path . res://tests/stress/sweep.tscn -- <days> <from> <to>
## Run one shard at a time: parallel runs share the same autosave file.
func _ready() -> void:
	await get_tree().process_frame
	var args := OS.get_cmdline_user_args()
	var days := int(args[0]) if args.size() > 0 else 400
	var from := int(args[1]) if args.size() > 1 else 0
	var to := int(args[2]) if args.size() > 2 else 9999
	var ids: Array = GameManager.repo.ids()
	ids.sort()
	var modes: Array = GameModes.MODES
	var n := 0
	for i in ids.size():
		if i < from or i >= to:
			continue
		var id: String = ids[i]
		var mode: String = modes[i % modes.size()]
		GameManager.new_game(id, 2026 + (i % 3), mode, {}, "recession" if mode == "desafios" else "")
		for d in days:
			GameManager._advance_one_day()
			if GameManager.world.game_over_reason != "":
				break
		var c := GameManager.player()
		if is_nan(c.gdp_usd_bn()) or is_nan(c.inflation) or is_nan(c.approval):
			print("SWEEP_NAN ", id)
		n += 1
		if n % 20 == 0:
			print("SWEEP ", n, " last=", id, " day=", GameManager.world.day_index, " reason=", GameManager.world.game_over_reason)
	print("SWEEP_DONE ", n)
	get_tree().quit()
