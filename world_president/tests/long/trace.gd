extends SceneTree
## Prints growth, inflation, policy rate, output gap, debt and money financing of five economies every 5 years of a passive 100-year run.
##   godot --headless --path <copy> --script res://tests/long/trace.gd
func _init() -> void:
	var w := TestCase.new_world(7, "BRA")
	GameModes.setup(w, "sandbox")
	var r := SimulationRunner.new()
	var ids := ["USA", "DEU", "JPN", "BRA", "CHN"]
	for d in 100 * 365:
		r.advance_day(w)
		if (d + 1) % (365 * 5) == 0:
			var y := (d + 1) / 365
			var line := "TR y%d " % y
			for id in ids:
				var c := w.country(id)
				line += "| %s g=%.3f inf=%.3f rate=%.3f gap=%.3f debt=%.2f pb=%.3f mf=%.3f def=%s " % [id, c.growth_yoy, c.inflation, c.policy_rate, c.output_gap, c.debt_ratio(), c.primary_balance, c.money_financing, str(c.in_default)]
			print(line)
	quit()
