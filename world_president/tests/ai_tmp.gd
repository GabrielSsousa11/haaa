extends SceneTree
func _init() -> void:
	var t := TestCase.new()
	var w := TestCase.new_world(7, "BRA")
	var r := SimulationRunner.new()
	SimDiagnostics.reset()
	var t0 := Time.get_ticks_msec()
	for d in 365:
		r.advance_day(w)
	print("3y ms ", Time.get_ticks_msec() - t0)
	var rep := SimDiagnostics.report()
	print(rep["counters"])
	print(rep["phases"])
	var acts := {}
	for cid in w.country_order:
		for m in w.country(cid).sectors["ai"]["memory"]:
			acts[m["action"]] = int(acts.get(m["action"], 0)) + 1
	print(acts)
	for cid in ["USA", "CHN", "DEU", "IND", "NGA", "ARG"]:
		var c := w.country(cid)
		print("%s %s infl %.3f growth %.3f debt %.2f short %.3f plan %s" % [cid, c.personality, c.inflation, c.growth_yoy, c.debt_ratio(), c.energy_shortage, c.sectors["ai"]["plan"]])
	print("conflicts ", w.globals["conflicts"].size(), " treaties ", w.globals["diplomacy"]["treaties"].size(), " oil ", w.world["market_oil_index"])
	var bad := 0
	for cid in w.country_order:
		var c := w.country(cid)
		if c.inflation > 0.5 or c.debt_ratio() > 3.0 or is_nan(c.real_gdp):
			bad += 1
			print("bad ", cid, " ", c.inflation, " ", c.debt_ratio())
	print("bad ", bad, " bills ", w.bills.size())
	quit()
