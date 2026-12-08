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
	var routes: Array = ["home", "map", "news", "advisor", "more"]
	for d in Routes.DEPT_ORDER:
		routes.append("dept:" + d)
	for m in Routes.METRICS:
		routes.append("metric:" + m)
	routes.append_array(Routes.PANELS)
	for r in Routes.MORE:
		if r != "main_menu":
			routes.append(r)
	for r in routes:
		dash.open_screen(r)
		await get_tree().process_frame
	# Back stack: every back returns somewhere and finally to the cabinet.
	for i in 80:
		dash.back()
	if dash.get("_current") != "home":
		_fail("back did not return to the cabinet")
	ActionSheet.close_top()
	# Budget: raise education, project and submit.
	dash.open_screen("budget")
	await get_tree().process_frame
	var budget: BudgetPanel = dash.get("_pages")["budget"].panel
	budget._draft_sp["education"] = float(GameManager.player().spending["education"]) + 0.005
	budget._on_project()
	budget._on_submit()
	dash.open_screen("laws")
	await get_tree().process_frame
	var laws: LawsPanel = dash.get("_pages")["laws"].panel
	laws._name.text = "Escolas em tempo integral"
	laws._on_suggest()
	laws._on_project()
	laws._on_submit()
	dash.open_screen("home")
	var t0 := Time.get_ticks_msec()
	for d in 430:
		GameManager._advance_one_day()
		if d % 30 == 0:
			await get_tree().process_frame
	var ms := Time.get_ticks_msec() - t0
	for r in routes:
		dash.open_screen(r)
		await get_tree().process_frame
	dash.open_screen("map")
	await get_tree().process_frame
	var map: MapView = dash.get("_pages")["map"].map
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
	# Background autosave: the game keeps running while the file is written.
	var saved_day := GameManager.world.day_index
	GameManager.save_game_async("slot4")
	GameManager._advance_one_day()
	GameManager.wait_for_save()
	if not GameManager.load_game("slot4").get("ok", false) or GameManager.world.day_index != saved_day:
		_fail("background save did not keep the snapshot")
	GameManager.saves.delete_slot("slot4")
	# Touch holds the clock: no day passes while a finger is down.
	GameManager.set_speed(5)
	GameManager.hold_clock(true)
	var held_day := GameManager.world.day_index
	for i in 30:
		await get_tree().process_frame
	if GameManager.world.day_index != held_day:
		_fail("clock advanced during a touch")
	GameManager.hold_clock(false, 0)
	GameManager.set_speed(0)
	# A touch whose release never arrives must not freeze the clock for good.
	GameManager.hold_clock(true)
	GameManager.set_speed(5)
	if GameManager.clock_held():
		_fail("choosing a speed did not release a stuck hold")
	GameManager.hold_clock(true)
	GameManager._last_pointer_ms -= GameManager.HOLD_TIMEOUT_MS + 100
	if GameManager.clock_held():
		_fail("a hold without pointer events never expired")
	var before := GameManager.world.day_index
	GameManager._process(1.0)
	if GameManager.world.day_index <= before:
		_fail("clock did not advance after play")
	GameManager.set_speed(0)
	var bills := GameManager.world.bills.filter(func(b: Dictionary) -> bool: return b["country"] == "BRA")
	if bills.size() < 2:
		_fail("bills not registered")
	print("smoke: %d days in %d ms, bills: %s, approval %.2f, news %d" % [430, ms,
		str(bills.map(func(b: Dictionary) -> String: return b["status"])), GameManager.player().approval, GameManager.world.news.size()])
	get_tree().quit(1 if not errors.is_empty() else 0)


func _fail(msg: String) -> void:
	errors.append(msg)
	printerr("SMOKE FAIL: " + msg)
