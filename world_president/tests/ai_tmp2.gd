extends SceneTree
func _init() -> void:
	var w := TestCase.new_world(7, "BRA")
	var r := SimulationRunner.new()
	for m in 120:
		for d in 30:
			r.advance_day(w)
			w.game_over_reason = ""
		if m % 24 == 23:
			var line := "m%d " % m
			for rid in ["oil", "natural_gas", "coal", "wheat", "iron_ore", "copper", "lithium"]:
				var mk: Dictionary = w.globals["market"][rid]
				line += "%s p%.2f r%.3f | " % [rid, float(mk["price"]) / float(mk["ref"]), mk["ratio"]]
			var c := w.country("DEU")
			line += " DEU gas avail %.3f coal %.3f short %.3f" % [c.sectors["resources"]["natural_gas"].get("avail", -1), c.sectors["resources"]["coal"].get("avail", -1), c.energy_shortage]
			print(line)
	quit()
