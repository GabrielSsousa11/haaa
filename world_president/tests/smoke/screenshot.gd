extends Node
## Opens every dashboard screen and renders it to PNG for visual review
## (needs a display, e.g. xvfb-run). Headless it only builds each screen,
## which still catches script errors in the UI:
##   xvfb-run godot --rendering-method gl_compatibility --path . res://tests/smoke/screenshot.tscn -- <out_dir>

var out := "user://screens"
var headless := false


func _shot(name: String) -> void:
	for i in 4:
		await get_tree().process_frame
	if headless:
		print("built ", name)
		return
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("saved ", out.path_join(name + ".png"))


func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	DirAccess.make_dir_recursive_absolute(out)
	Loc.set_locale("pt_BR", false)
	UiSettings.ensure_loaded()
	UiSettings.tutorial_skip(true)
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
	await _shot("03_home")
	var n := 4
	for group in dash.NAV:
		for id in group["items"]:
			if id == "home":
				continue
			dash.open_screen(id)
			await _shot("%02d_%s" % [n, id])
			n += 1
	var opt: OptionButton = dash.get("_layer_opt")
	dash.open_screen("map")
	opt.select(MapLayers.LAYERS.find("hdi"))
	opt.item_selected.emit(opt.selected)
	await _shot("%02d_layer_hdi" % n)
	print("SCREENS_OK")
	get_tree().quit()
