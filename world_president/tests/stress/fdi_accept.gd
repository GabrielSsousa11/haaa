extends Node
## Regression for "the game closes when accepting a foreign investment":
## creates proposals of every kind for the player, opens each on the
## dashboard, presses accept and then plays on. Prints FDI_DONE.
##   godot --headless --path . res://tests/stress/fdi_accept.tscn


func _ready() -> void:
	await get_tree().process_frame
	GameManager.new_game("BRA", 2026)
	var dash: Control = load("res://scenes/dashboard/dashboard.tscn").instantiate()
	get_tree().root.add_child(dash)
	await get_tree().process_frame
	var w: WorldState = GameManager.world
	var rng := SimRng.new(11)
	var biz: Dictionary = BusinessEngine.ensure(w)
	var made := 0
	var cos: Array = BusinessEngine.companies(w).values()
	for co in cos:
		if made >= 6:
			break
		var p := FdiService.build_proposal(w, co, w.player_id, rng)
		if p.is_empty() or str(co["country"]) == w.player_id:
			continue
		biz["proposals"].append(p)
		made += 1
	for co in cos.filter(func(x: Dictionary) -> bool: return str(x["country"]) == w.player_id).slice(0, 3):
		FdiService.add_incentive_request(w, co)
		FdiService.add_rescue_request(w, co)
	print("FDI proposals: ", FdiService.proposals(w, true).size())
	for p in FdiService.proposals(w, true):
		var id := str(p["id"])
		dash.open_screen("proposal:" + id)
		await get_tree().process_frame
		var page: Node = dash.get("_pages")["proposal:" + id] if dash.get("_pages").has("proposal:" + id) else null
		print("accept ", id, " kind=", p["kind"], " page=", page != null)
		if page != null and page.has_method("_answer"):
			if str(p["kind"]) == "fdi" and made % 2 == 0:
				page._answer("counter")
				await get_tree().process_frame
				page._answer("revise")
				await get_tree().process_frame
			made += 1
			var btn := _find_button(page, Loc.t("biz.accept_terms") if str(p["kind"]) == "fdi" else Loc.t("biz.accept"))
			if btn != null:
				btn.pressed.emit()
			elif FdiService.proposal(w, id)["status"] == "open":
				print("  no accept button found")
		else:
			FdiService.respond(w, id, "accept")
		await get_tree().process_frame
		print("  -> ", FdiService.proposal(w, id).get("status"))
	for d in 400:
		GameManager._advance_one_day()
		if d % 30 == 0:
			await get_tree().process_frame
	var routes: Array = ["business", "market", "home", "news", "advisor"]
	routes.append_array(Routes.BUSINESS_PAGES)
	for p in FdiService.proposals(w):
		routes.append("proposal:" + str(p["id"]))
		routes.append("company:" + str(p["company"]))
	for r in Routes.MORE:
		if r != "main_menu":
			routes.append(r)
	for r in routes:
		dash.open_screen(r)
		await get_tree().process_frame
	for d in 800:
		GameManager._advance_one_day()
		if d % 30 == 0:
			dash.open_screen(routes[(d / 30) % routes.size()])
			await get_tree().process_frame
	print("FDI_DONE")
	get_tree().quit(0)


func _find_button(n: Node, text: String) -> Button:
	if n is Button and (n as Button).text == text:
		return n
	for ch in n.get_children():
		var b := _find_button(ch, text)
		if b != null:
			return b
	return null
