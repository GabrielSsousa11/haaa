extends SceneTree
## Balancing report: godot --headless --path . --script res://tests/balance_report.gd -- [years] [seed]
## Prints yearly trajectories of reference countries under pure AI play.

const IDS := ["USA", "CHN", "DEU", "JPN", "BRA", "IND", "ARG", "TUR", "NGA", "VEN", "GRC", "ZAF"]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var years := int(args[0]) if args.size() > 0 else 10
	var seed_v := int(args[1]) if args.size() > 1 else 2026
	var w := TestCase.new_world(seed_v)
	w.player_id = ""
	var r := SimulationRunner.new()
	print("id   yr  growth  infl   unemp  rate   debt   prim   rp     fx     appr")
	for y in years + 1:
		for id in IDS:
			var c := w.country(id)
			print("%s %3d %6.1f%% %6.1f%% %5.1f%% %5.1f%% %5.0f%% %5.1f%% %5.2f%% %6.2f %4.0f%%" % [
				id, y, c.growth_yoy * 100, c.inflation * 100, c.unemployment * 100, c.policy_rate * 100,
				c.debt_ratio() * 100, c.primary_balance_ratio() * 100, c.risk_premium * 100, c.fx, c.approval * 100])
		print("world growth %.2f%%  inflation %.2f%%  events %s" % [float(w.world["growth"]) * 100, float(w.world["inflation"]) * 100, str(w.active_world_events.map(func(e): return e["id"]))])
		for d in 365:
			r.advance_day(w)
	var defaults := 0
	for id in w.country_order:
		if w.country(id).in_default:
			defaults += 1
	print("countries in default at the end: %d" % defaults)
	quit()
