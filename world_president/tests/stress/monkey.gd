extends Node
## Random UI exerciser: presses buttons, picks options, moves sliders, types text.
##   godot --headless --path . res://tests/stress/monkey.tscn -- <seed> <steps> <ISO3> <mode|menu>
## Any engine or script error shows up in the output; a clean run prints MONKEY_DONE.
var rng := RandomNumberGenerator.new()
const SKIP := ["main_menu", "quit", "delete", "reset"]

func _controls(n: Node, out: Array) -> void:
	if n is Control and not (n as Control).is_visible_in_tree():
		return
	if n is BaseButton and not (n as BaseButton).disabled:
		out.append(n)
	elif n is Slider and (n as Slider).editable:
		out.append(n)
	elif n is LineEdit and (n as LineEdit).editable:
		out.append(n)
	elif n is TextEdit:
		out.append(n)
	for c in n.get_children():
		_controls(c, out)

func _poke(c: Node) -> void:
	if c is OptionButton:
		var ob := c as OptionButton
		if ob.item_count > 0:
			ob.select(rng.randi() % ob.item_count)
			ob.item_selected.emit(ob.selected)
	elif c is BaseButton:
		var b := c as BaseButton
		if b.toggle_mode:
			b.button_pressed = not b.button_pressed
		else:
			b.pressed.emit()
	elif c is Slider:
		var r := c as Slider
		r.value = r.min_value + rng.randf() * (r.max_value - r.min_value)
	elif c is LineEdit:
		(c as LineEdit).text = ["Teste", "", "12", "-5", "ção"][rng.randi() % 5]
		(c as LineEdit).text_changed.emit((c as LineEdit).text)
		(c as LineEdit).text_submitted.emit((c as LineEdit).text)

var tree: SceneTree

func _adopt() -> void:
	get_parent().remove_child(self)
	tree.root.add_child(self)
	_run()

func _ready() -> void:
	tree = get_tree()
	_adopt.call_deferred()

func _run() -> void:
	await tree.process_frame
	var args := OS.get_cmdline_user_args()
	var seed_v := int(args[0]) if args.size() > 0 else 1
	var steps := int(args[1]) if args.size() > 1 else 400
	var country := str(args[2]) if args.size() > 2 else "BRA"
	var mode := str(args[3]) if args.size() > 3 else "sandbox"
	rng.seed = seed_v
	Loc.set_locale(["pt_BR", "en", "es"][seed_v % 3], false)
	UiSettings.persist = false
	UiSettings.tutorial_skip(true)
	var dash: Control
	if mode == "menu":
		dash = load("res://scenes/menu/main_menu.tscn").instantiate()
	else:
		GameManager.new_game(country, seed_v, mode)
		dash = load("res://scenes/dashboard/dashboard.tscn").instantiate()
	tree.root.add_child(dash)
	tree.current_scene = dash
	for i in 3:
		await tree.process_frame
	var routes: Array = ["home", "map", "news", "advisor", "more"]
	for d in Routes.DEPT_ORDER:
		routes.append("dept:" + d)
	routes.append_array(Routes.PANELS)
	routes.append_array(Routes.MORE)
	routes.erase("main_menu")
	for s in steps:
		if tree.current_scene != null and tree.current_scene != dash:
			dash = tree.current_scene
		if not is_instance_valid(dash):
			await tree.process_frame
			dash = tree.current_scene
			continue
		var r := rng.randi() % 10
		if mode == "menu" or not dash.has_method("open_screen"):
			r = 5  # main menu (or another scene): only press its controls
		if r < 2:
			dash.open_screen(str(routes[rng.randi() % routes.size()]))
		elif r == 2:
			for k in rng.randi_range(1, 40):
				GameManager._advance_one_day()
			if GameManager.world.game_over_reason != "":
				GameManager.world.game_over_reason = ""
		elif r == 3:
			dash.back()
		else:
			var list: Array = []
			_controls(dash, list)
			if not list.is_empty():
				var c: Node = list[rng.randi() % list.size()]
				if c is BaseButton and (str((c as BaseButton).text) in SKIP or str((c as BaseButton).text) == Loc.t("menu.quit")):
					continue
				_poke(c)
		await tree.process_frame
	print("MONKEY_DONE seed=", seed_v, " day=", GameManager.world.day_index)
	tree.quit()
