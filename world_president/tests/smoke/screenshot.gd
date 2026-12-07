extends Node
## Renders screens to PNG for visual review (needs a display, e.g. xvfb-run):
##   xvfb-run godot --rendering-method gl_compatibility --path . res://tests/smoke/screenshot.tscn -- <out_dir>

var out := "user://screens"


func _shot(name: String) -> void:
	for i in 4:
		await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("saved ", out.path_join(name + ".png"))


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Loc.set_locale("pt_BR", false)
	var menu: Control = load("res://scenes/menu/main_menu.tscn").instantiate()
	add_child(menu)
	await _shot("01_menu")
	menu.call("_show_country_select")
	menu.call("_choose", "BRA")
	await _shot("02_select")
	menu.queue_free()
	GameManager.new_game("BRA", 2026)
	for d in 200:
		GameManager._advance_one_day()
	var dash: Control = load("res://scenes/dashboard/dashboard.tscn").instantiate()
	add_child(dash)
	await _shot("03_dashboard")
	var tabs: TabContainer = dash.get("_tabs")
	var names := ["country", "economy", "budget", "central_bank", "politics", "laws", "news", "world"]
	for i in [1, 2, 4, 5]:
		tabs.current_tab = i
		if i == 2:
			var budget: BudgetPanel = dash.get("_panels")[2]
			await get_tree().process_frame
			budget._draft_sp["education"] = float(GameManager.player().spending["education"]) + 0.01
			budget._on_project()
			await get_tree().process_frame
			(budget as ScrollContainer).scroll_vertical = 100000
		await _shot("04_tab_" + names[i])
	var map: MapView = dash.get("_map")
	var opt: OptionButton = dash.get("_layer_opt")
	opt.select(MapLayers.LAYERS.find("hdi"))
	opt.item_selected.emit(opt.selected)
	map.call("_fit_view")
	tabs.current_tab = 7
	await _shot("05_layer_hdi")
	get_tree().quit()
