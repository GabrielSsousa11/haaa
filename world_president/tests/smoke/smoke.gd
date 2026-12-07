extends Node
## End-to-end smoke test with the real autoloads and scenes:
##   godot --headless --path . res://tests/smoke/smoke.tscn
## Starts a game, opens the dashboard, plays 14 months, visits every tab,
## exercises budget projection/submission and save/load. Exit code 1 on failure.

var errors: Array[String] = []


func _ready() -> void:
	await get_tree().process_frame
	for code in ["en", "es", "pt_BR"]:
		Loc.set_locale(code, false)
	GameManager.new_game("BRA", 2026)
	var dash: Control = load("res://scenes/dashboard/dashboard.tscn").instantiate()
	get_tree().root.add_child(dash)
	await get_tree().process_frame
	await get_tree().process_frame
	if dash == null:
		_fail("dashboard did not load")
		return
	var tabs: TabContainer = dash.get("_tabs")
	for i in tabs.get_tab_count():
		tabs.current_tab = i
		await get_tree().process_frame
	# Budget: raise education, project and submit.
	var budget: BudgetPanel = dash.get("_panels")[2]
	tabs.current_tab = 2
	await get_tree().process_frame
	budget._draft_sp["education"] = float(GameManager.player().spending["education"]) + 0.005
	budget._on_project()
	budget._on_submit()
	var laws: LawsPanel = dash.get("_panels")[5]
	tabs.current_tab = 5
	await get_tree().process_frame
	laws._name.text = "Escolas em tempo integral"
	laws._on_suggest()
	laws._on_project()
	laws._on_submit()
	var t0 := Time.get_ticks_msec()
	for d in 430:
		GameManager._advance_one_day()
		if d % 30 == 0:
			await get_tree().process_frame
	var ms := Time.get_ticks_msec() - t0
	for i in tabs.get_tab_count():
		tabs.current_tab = i
		await get_tree().process_frame
	var map: MapView = dash.get("_map")
	for l in MapLayers.LAYERS:
		map.set_layer(l)
	map.focus("JPN")
	var picked := map.pick(map.to_screen(Vector2(139.7 * 10.0, -35.7 * 10.0)))
	if picked != "JPN":
		_fail("map pick at Tokyo returned '%s'" % picked)
	if not GameManager.save_game("slot3"):
		_fail("save failed")
	var day := GameManager.world.day_index
	if not GameManager.load_game("slot3").get("ok", false) or GameManager.world.day_index != day:
		_fail("load failed")
	var bills := GameManager.world.bills.filter(func(b: Dictionary) -> bool: return b["country"] == "BRA")
	if bills.size() < 2:
		_fail("bills not registered")
	print("smoke: %d days in %d ms, bills: %s, approval %.2f, news %d" % [430, ms,
		str(bills.map(func(b: Dictionary) -> String: return b["status"])), GameManager.player().approval, GameManager.world.news.size()])
	get_tree().quit(1 if not errors.is_empty() else 0)


func _fail(msg: String) -> void:
	errors.append(msg)
	printerr("SMOKE FAIL: " + msg)
