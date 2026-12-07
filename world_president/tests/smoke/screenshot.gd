extends Node
## Opens every page of the shell and renders it to PNG for visual review
## (needs a display, e.g. xvfb-run). Headless it only builds each page,
## which still catches script errors in the UI. It also checks the layout:
## no visible control may extend past the right edge of the screen
## (involuntary horizontal scroll / cut content). Prints LAYOUT_OK or
## OVERFLOW lines.
##   xvfb-run godot --rendering-method gl_compatibility --resolution 412x915 --path . res://tests/smoke/screenshot.tscn -- <out_dir> [only_check]

var out := "user://screens"
var headless := false
var only_check := false
var overflows := 0


func _shot(name: String) -> void:
	for i in 4:
		await get_tree().process_frame
	_check_layout(name)
	if headless or only_check:
		print("built ", name)
		return
	get_viewport().get_texture().get_image().save_png(out.path_join(name + ".png"))
	print("saved ", out.path_join(name + ".png"))


func _check_layout(name: String) -> void:
	var vw := get_viewport().get_visible_rect().size.x
	var stack: Array = [get_tree().current_scene if get_tree().current_scene != null else get_tree().root]
	stack = [get_tree().root]
	var bad: Array = []
	while not stack.is_empty():
		var n: Node = stack.pop_back()
		if n is CanvasItem and not (n as CanvasItem).is_visible_in_tree():
			continue
		if n is Control and n.get_parent() != null:
			var c := n as Control
			var r := c.get_global_rect()
			# Map overlays and drawn charts are clipped by design.
			if r.end.x > vw + 2.0 and r.size.x > 0 and not _clipped(c):
				bad.append(c)
				overflows += 1
		for ch in n.get_children():
			stack.append(ch)
	# Report the controls whose minimum width is too large (the cause).
	if bad.is_empty():
		return
	print("OVERFLOW %s: %d controls, first %s right=%d min=%d" % [name, bad.size(), str(bad[0].get_path()).right(60), int(bad[0].get_global_rect().end.x), int(bad[0].get_combined_minimum_size().x)])
	var limit := vw - 8.0
	var found: Array = []
	var st2: Array = [get_tree().root]
	while not st2.is_empty():
		var n2: Node = st2.pop_back()
		if n2 is CanvasItem and not (n2 as CanvasItem).is_visible_in_tree():
			continue
		var wide_child := false
		for ch in n2.get_children():
			if ch is Window:
				continue
			st2.append(ch)
			if ch is Control and (ch as Control).is_visible_in_tree() and (ch as Control).get_combined_minimum_size().x > limit and not _clipped(ch):
				wide_child = true
		if not wide_child and n2 is Control and (n2 as Control).get_combined_minimum_size().x > limit:
			found.append(n2)
	for c in found.slice(0, 4):
		var txt := ""
		if c is Label or c is Button:
			txt = str(c.get("text")).left(50)
		print("OVERFLOW %s: %s '%s' min=%d path=%s" % [name, c.get_class(), txt, int(c.get_combined_minimum_size().x), str(c.get_path()).right(90)])


func _clipped(c: Control) -> bool:
	var p := c.get_parent()
	while p != null:
		if p is Control and ((p as Control).clip_contents or p is ScrollContainer and (p as ScrollContainer).horizontal_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED):
			var pr := (p as Control).get_global_rect()
			if pr.end.x <= get_viewport().get_visible_rect().size.x + 2.0:
				return p is ScrollContainer or p.get_parent() is MapPage or p.get_class() == "Control"
		p = p.get_parent()
	return false


func _ready() -> void:
	headless = DisplayServer.get_name() == "headless"
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	only_check = args.size() > 1 and args[1] == "only_check"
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
	var routes: Array = ["map", "news", "advisor", "more"]
	for d in Routes.DEPT_ORDER:
		routes.append("dept:" + d)
	for m in Routes.METRICS:
		routes.append("metric:" + m)
	for r in Routes.PANELS:
		if not r in routes:
			routes.append(r)
	for r in Routes.MORE:
		if not r in routes and r != "main_menu":
			routes.append(r)
	var n := 4
	for r in routes:
		dash.open_screen(r)
		await _shot("%02d_%s" % [n, str(r).replace(":", "_")])
		n += 1
	dash.open_screen("map")
	var mp: MapPage = dash.get("_pages")["map"]
	mp.map.set_layer("hdi")
	mp.call("_on_country", "ARG")
	await _shot("%02d_map_sheet" % n)
	print("LAYOUT_OK" if overflows == 0 else "LAYOUT_OVERFLOWS %d" % overflows)
	print("SCREENS_OK")
	get_tree().quit()
