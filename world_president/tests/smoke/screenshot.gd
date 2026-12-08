extends Node
## Opens every page of the shell and renders it to PNG for visual review
## (needs a display, e.g. xvfb-run). Headless it only builds each page,
## which still catches script errors in the UI. It also checks the layout:
## no visible control may extend past the right edge of the screen
## (involuntary horizontal scroll / cut content). Prints LAYOUT_OK or
## OVERFLOW lines.
##   xvfb-run godot --rendering-method gl_compatibility --resolution 412x915 --path . res://tests/smoke/screenshot.tscn -- <out_dir> [only_check|shots] [text_scale | ui=<preset>]

var out := "user://screens"
var headless := false
var only_check := false
var overflows := 0
var scroll_fails := 0
var scroll_tested := 0


## Simulates a finger dragging up at three heights of the page and checks the
## page scrolls each time (touch scrolling only works when the press reaches
## the ScrollContainer, which cards and bars can block).
func _option_buttons(root: Node) -> Array:
	var out: Array = []
	var st: Array = [root]
	while not st.is_empty():
		var n: Node = st.pop_back()
		if n is OptionButton and (n as Control).is_visible_in_tree():
			out.append(n)
		for ch in n.get_children():
			st.append(ch)
	return out


## A horizontal drag on a slider must still move it.
func _slide_test(page: Node) -> void:
	var st: Array = [page]
	var sl: HSlider = null
	var vr := get_viewport().get_visible_rect().grow(-60)
	while not st.is_empty() and sl == null:
		var n: Node = st.pop_back()
		if n is HSlider and (n as Control).is_visible_in_tree() and vr.encloses((n as Control).get_global_rect()):
			sl = n
		for ch in n.get_children():
			st.append(ch)
	if sl == null:
		print("SLIDE_TEST no visible slider")
		return
	var before := sl.value
	var r := sl.get_global_rect()
	var at := Vector2(r.position.x + r.size.x * 0.3, r.get_center().y)
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = true
	e.position = at
	e.global_position = at
	get_viewport().push_input(e, true)
	for i in 6:
		var mm := InputEventMouseMotion.new()
		at += Vector2(20, 0)
		mm.position = at
		mm.global_position = at
		mm.relative = Vector2(20, 0)
		mm.button_mask = MOUSE_BUTTON_MASK_LEFT
		get_viewport().push_input(mm, true)
		await get_tree().process_frame
	var up := e.duplicate() as InputEventMouseButton
	up.pressed = false
	up.position = at
	up.global_position = at
	get_viewport().push_input(up, true)
	await get_tree().process_frame
	print("SLIDE_MOVES " + ("yes" if sl.value != before else "NO"))
	GameManager.hold_clock(false, 0)


## A tap on a text field must still focus it (keyboard).
func _field_tap_test(page: Node) -> void:
	var st: Array = [page]
	var f: LineEdit = null
	var vr := get_viewport().get_visible_rect().grow(-60)
	while not st.is_empty() and f == null:
		var n: Node = st.pop_back()
		if n is LineEdit and (n as Control).is_visible_in_tree() and (n as Control).get_global_rect().position.y > vr.position.y and (n as Control).get_global_rect().end.y < vr.end.y:
			f = n
		for ch in n.get_children():
			st.append(ch)
	if f == null:
		print("FIELD_TAP no visible field")
		return
	var at := f.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		get_viewport().push_input(e, true)
		await get_tree().process_frame
	print("FIELD_TAP_FOCUSES " + ("yes" if f.has_focus() else "NO"))
	f.release_focus()
	GameManager.hold_clock(false, 0)


## A plain tap on a dropdown must still open it.
func _tap_test(page: Node) -> void:
	var opts := _option_buttons(page)
	if opts.is_empty():
		return
	var vr := get_viewport().get_visible_rect().grow(-60)
	var o: OptionButton = null
	for x in opts:
		if vr.encloses((x as Control).get_global_rect()):
			o = x
	if o == null:
		print("TAP_OPENS_DROPDOWN no visible dropdown")
		return
	var at := o.get_global_rect().get_center()
	for pressed in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = pressed
		e.position = at
		e.global_position = at
		get_viewport().push_input(e, true)
		await get_tree().process_frame
	await get_tree().process_frame
	print("TAP_OPENS_DROPDOWN " + ("yes" if o.get_popup().visible else "NO (hovered %s at %s)" % [get_viewport().gui_get_hovered_control(), at]))
	o.get_popup().hide()
	GameManager.hold_clock(false, 0)


func _drag_test(name: String, page: Node) -> void:
	var sc: ScrollContainer = null
	var best := 0.0
	var st: Array = [page]
	while not st.is_empty():
		var n: Node = st.pop_back()
		if n is ScrollContainer and (n as Control).is_visible_in_tree() and (n as ScrollContainer).vertical_scroll_mode != ScrollContainer.SCROLL_MODE_DISABLED:
			var s := n as ScrollContainer
			var over := s.get_v_scroll_bar().max_value - s.size.y
			if over > 120.0 and s.size.y > best:
				best = s.size.y
				sc = s
		for ch in n.get_children():
			st.append(ch)
	if sc == null:
		return
	scroll_tested += 1
	var r := sc.get_global_rect()
	var failed: Array = []
	for f in [0.3, 0.5, 0.7]:
		sc.scroll_vertical = 0
		await get_tree().process_frame
		var at := Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * f)
		var hit: Control = null
		var down := InputEventMouseButton.new()
		down.button_index = MOUSE_BUTTON_LEFT
		down.pressed = true
		down.position = at
		down.global_position = at
		get_viewport().push_input(down, true)
		hit = get_viewport().gui_get_hovered_control()
		for i in 8:
			var mm := InputEventMouseMotion.new()
			at += Vector2(0, -20)
			mm.position = at
			mm.global_position = at
			mm.relative = Vector2(0, -20)
			mm.button_mask = MOUSE_BUTTON_MASK_LEFT
			get_viewport().push_input(mm, true)
			await get_tree().process_frame
		var up := InputEventMouseButton.new()
		up.button_index = MOUSE_BUTTON_LEFT
		up.pressed = false
		up.position = at
		up.global_position = at
		get_viewport().push_input(up, true)
		await get_tree().process_frame
		for o in _option_buttons(page):
			if (o as OptionButton).get_popup().visible:
				print("POPUP_OPENED_BY_SCROLL %s" % name)
				(o as OptionButton).get_popup().hide()
		if sc.scroll_vertical < 40:
			var p0 := Vector2(r.position.x + r.size.x * 0.5, r.position.y + r.size.y * f)
			var stk: Array = [page]
			var who := ""
			while not stk.is_empty():
				var q: Node = stk.pop_back()
				if q is Control and (q as Control).is_visible_in_tree() and (q as Control).mouse_filter != Control.MOUSE_FILTER_IGNORE and (q as Control).get_global_rect().has_point(p0):
					who += " %s(%d)" % [q.get_class(), (q as Control).mouse_filter]
				for ch in q.get_children():
					stk.append(ch)
			print("  under finger:", who.right(300))
			failed.append("%.1f%s" % [f, "" if hit == null else " on " + str(hit.get_class())])
	sc.scroll_vertical = 0
	GameManager.hold_clock(false, 0)
	if not failed.is_empty():
		scroll_fails += 1
		print("SCROLL_FAIL %s: %s" % [name, ", ".join(failed)])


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
	# Make desktop behave like a phone: ScrollContainers only drag-scroll on
	# touch screens.
	Input.emulate_touch_from_mouse = true
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		out = args[0]
	only_check = args.size() > 1 and args[1] == "only_check"
	DirAccess.make_dir_recursive_absolute(out)
	Loc.set_locale(OS.get_environment("WP_LOCALE") if OS.get_environment("WP_LOCALE") != "" else "pt_BR", false)
	UiSettings.ensure_loaded()
	UiSettings.tutorial_skip(true)
	# Optional 3rd argument: text scale (e.g. 1.5 for the 150% accessibility
	# check). Applied in memory only, never saved to the player's settings.
	# "ui=extra_large" checks the interface scale preset (150%).
	if args.size() > 2:
		UiSettings.persist = false
	if args.size() > 2 and str(args[2]).begins_with("ui="):
		UiSettings.ui_scale = str(args[2]).substr(3)
		UiSettings.apply_window_scale(get_tree())
	elif args.size() > 2 and float(args[2]) > 0.0:
		UiSettings.text_scale = clampf(float(args[2]), 0.8, 1.5)
		UiSettings.apply()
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
	# BP3 pages: business hub and sub-pages, market, a company, a proposal.
	routes.append_array(["business"] + Routes.BUSINESS_PAGES + ["market"] + MarketPage.SUBPAGES + ["company:petrobras", "company:f_bra_banks"])
	var rng := SimRng.new(3)
	var prop := FdiService.build_proposal(GameManager.world, BusinessEngine.company(GameManager.world, "volkswagen"), "BRA", rng)
	if not prop.is_empty():
		BusinessEngine.ensure(GameManager.world)["proposals"].append(prop)
		routes.append("proposal:" + str(prop["id"]))
	# WORLD PROJECTS: one project under way (with history) and one awaiting approval.
	var wq := GameManager.world
	var pc := wq.player()
	routes.append_array(["projects"] + ProjectsPage.SUBPAGES + ["ptemplate:energy_independence", "ptemplate:rail_network"])
	for tid in ["rail_network", "solar_parks"]:
		var pr := MegaprojectEngine.propose(wq, pc, tid, MegaprojectEngine.default_cfg(pc, tid))
		if pr["ok"]:
			MegaprojectEngine.start_study(wq, pc, str(pr["id"]))
			routes.append("mproject:" + str(pr["id"]))
	for i in 10:
		MegaprojectEngine.step_country(pc, wq.globals, SimRng.new(i))
	var first := MegaprojectEngine.projects(pc)
	if not first.is_empty() and first[0]["status"] == "awaiting":
		MegaprojectEngine.approve(wq, pc, str(first[0]["id"]))
		for i in 30:
			MegaprojectEngine.step_country(pc, wq.globals, SimRng.new(100 + i))
	# WORLD FORECAST: two saved studies, a finished result and the comparison.
	ForecastEngine.studies_path = "user://forecast_studies_shot.json"
	var dec_a := {"kind": "changes", "changes": {"tax": {"consumption": maxf(float(pc.tax_rates["consumption"]) - 0.02, 0.0)}}}
	var dec_b := {"kind": "changes", "changes": {"spending": {"infrastructure": float(pc.spending.get("infrastructure", 0.02)) + 0.005}}}
	for d in [dec_a, dec_b]:
		var fr := ForecastEngine.run_sync(wq, {"decision": d, "horizon": 24, "level": "standard", "country": wq.player_id})
		ForecastEngine.save_study(wq, "Estudo %d" % (ForecastEngine.studies(wq).size() + 1), fr)
	ForecastPage.open(dec_a, "Corte de imposto sobre consumo", "budget")
	ForecastPage.request["level"] = "standard"
	ForecastPage.result = ForecastEngine.run_sync(wq, {"decision": dec_a, "horizon": 24, "level": "standard", "country": wq.player_id})
	ForecastPage.compare_sel = [0, 1]
	routes.append_array(ForecastPage.MODES)
	# WORLD CABINET: hub, sub-pages, a minister, a proposal, a meeting, goals.
	var g1 := GoalEngine.add(pc, wq.globals, {"indicator": "health_queue", "target": IndicatorCatalog.value(pc, wq.globals, "health_queue") * 0.85,
		"months": 24, "owner": "health", "budget": 0.002, "justification": "Filas acima do normal"}, wq.day_index)
	GoalEngine.add(pc, wq.globals, {"indicator": "inflation", "kind": "maintain", "target": 0.06, "months": 36, "owner": "economy"}, wq.day_index)
	routes.append_array(["wcabinet"] + CabinetPage.SUBPAGES + ["minister:economy", "minister:health", "meeting:fiscal", "goal_new:health"])
	if g1.get("ok", false):
		routes.append("goal:" + str(g1["id"]))
	var props := MinisterProposalEngine.proposals(pc, ["pending"])
	if not props.is_empty():
		routes.append("cproposal:" + str(props[0]["id"]))
	# WORLD AGENDA: plan creation (template chosen), then the plan pages.
	AgendaPage.template_id = "balanced"
	AgendaPage.drafts = AgendaEngine.template_drafts(pc, wq.globals, "balanced", wq.day_index)
	AgendaPage.drafts[0]["promise"] = true
	routes.append_array(["agenda", "agenda_new", "__make_plan"] + AgendaPage.SUBPAGES)
	# WORLD LEGACY: one closed term, then the current one.
	LegacyEngine.gallery_path = "user://legacy_gallery_shot.json"
	routes.append_array(["__close_term", "legacy"] + LegacyPage.SUBPAGES + ["legacy_term:1"])
	var n := 4
	for r in routes:
		if r == "__make_plan":
			AgendaEngine.create_plan(pc, wq.globals, AgendaPage.template_id, AgendaPage.drafts, wq.day_index)
			continue
		if r == "__close_term":
			for i in 3:
				LegacyEngine.step_month(wq, pc)
			TermService.end_term(wq, pc, "election_won")
			continue
		dash.open_screen(r)
		await _shot("%02d_%s" % [n, str(r).replace(":", "_")])
		if r != "map":
			await _drag_test(str(r), dash.get("_current_page"))
		n += 1
	dash.open_screen("social_editor")
	await get_tree().process_frame
	await _field_tap_test(dash.get("_current_page"))
	dash.open_screen("budget")
	await get_tree().process_frame
	await _slide_test(dash.get("_current_page"))
	dash.open_screen("trade")
	await get_tree().process_frame
	await _tap_test(dash.get("_current_page"))
	dash.open_screen("map")
	var mp: MapPage = dash.get("_pages")["map"]
	mp.map.set_layer("hdi")
	mp.call("_on_country", "ARG")
	await _shot("%02d_map_sheet" % n)
	print("LAYOUT_OK" if overflows == 0 else "LAYOUT_OVERFLOWS %d" % overflows)
	print("SCROLL_OK %d pages" % scroll_tested if scroll_fails == 0 else "SCROLL_FAILS %d of %d pages" % [scroll_fails, scroll_tested])
	print("SCREENS_OK")
	print("MISSING_KEYS %d %s" % [Loc.missing.size(), str(Loc.missing.keys().slice(0, 40))])
	get_tree().quit()
