class_name CabinetPanel
extends GamePanel
## Cabinet (home of the government): WORLD ADVISOR diagnosis, events that
## need a decision, challenge progress and the start-of-term comparison.
## The advisor only cites causes measured in the simulation.

signal open_screen(id: String)


func refresh() -> void:
	begin("nav.cabinet", "cabinet.intro")
	_events()
	_advisor()
	_challenge()
	_mandate()


func _events() -> void:
	var pending := GameManager.pending_events()
	if pending.is_empty():
		return
	section(Loc.t("cabinet.decisions"))
	var defs: Dictionary = GameManager.runner.events_v2.by_id
	for a in pending:
		var d: Dictionary = defs.get(str(a["id"]), {})
		var card := UiKit.card()
		body.add_child(card)
		var v := UiKit.vbox(4)
		card.add_child(v)
		v.add_child(UiKit.label(Loc.t("event.%s.title" % a["id"]), 19, UiKit.WARN))
		v.add_child(UiKit.muted(Loc.t("event.%s.desc" % a["id"]) + " " + Loc.t("cabinet.intensity", {"value": Loc.pct(float(a["intensity"]), 0),
			"months": int(a["months_left"])}), 15))
		var flow := HFlowContainer.new()
		v.add_child(flow)
		for r in ProceduralEvents.responses(d):
			var cost := float(r.get("cost_gdp", 0.0)) * p().gdp_usd_bn()
			var b := UiKit.button(Loc.t("response." + str(r["id"])), func() -> void:
				show_result(GameManager.respond_event(int(a["uid"]), str(r["id"]))))
			b.tooltip_text = Loc.t("cabinet.response_tip", {"cost": Loc.usd_bn(cost), "mitigation": Loc.pct(float(r.get("mitigation", 0.0)), 0)})
			flow.add_child(b)


func _advisor() -> void:
	section(Loc.t("advisor.title"))
	var ins := GameManager.advisor()
	if ins.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("advisor.all_good")))
		return
	for i in ins.slice(0, 6):
		var card := UiKit.card()
		body.add_child(card)
		var v := UiKit.vbox(4)
		card.add_child(v)
		var item := str(i.get("item", ""))
		var item_name := ""
		if item != "":
			for prefix in ["industry.", "resource.", "segment."]:
				if Loc.has_key(prefix + item):
					item_name = Loc.t(prefix + item)
		v.add_child(UiKit.label(Loc.t(str(i["key"]), {"value": Loc.pct(float(i["value"]), 1), "item": item_name}), 18,
			UiKit.severity_color(str(i["severity"]))))
		for cause in i["causes"]:
			var cname := ""
			if cause.has("item"):
				var it := str(cause["item"])
				cname = Loc.t(("resource." if SectorCatalog.RESOURCES.has(it) else "industry.") + it)
			v.add_child(UiKit.label("• " + Loc.t(str(cause["key"]), {"value": Loc.pct(float(cause["value"]), 1), "item": cname}), 15, UiKit.MUTED))
		if i["causes"].is_empty() and Loc.has_key(str(i["key"]) + ".hint"):
			v.add_child(UiKit.muted(Loc.t(str(i["key"]) + ".hint"), 15))
		var screen := str(i["screen"])
		v.add_child(UiKit.button(Loc.t("advisor.open", {"screen": Loc.t("nav." + screen)}), func() -> void: open_screen.emit(screen)))


func _challenge() -> void:
	var ch: Dictionary = w().globals.get("challenge", {})
	if ch.is_empty():
		return
	section(Loc.t("challenge.title", {"name": Loc.t("challenge." + str(ch["id"]))}))
	var vals := GameModes.goal_values(w())
	var goals: Dictionary = GameModes.CHALLENGES[ch["id"]]["goal"]
	for g in goals:
		var rule: Array = goals[g]
		body.add_child(UiKit.label(Loc.t("goal." + str(g)) + ": " + Loc.num(float(vals.get(g, 0.0)), 3) + " " + str(rule[0]) + " " + Loc.num(float(rule[1]), 3), 16))
	body.add_child(UiKit.muted(Loc.t("challenge.deadline", {"date": Loc.date_text(int(ch["deadline"]) * 30), "status": Loc.t("challenge.status." + str(ch["status"]))}), 15))


func _mandate() -> void:
	var rows := ReportService.mandate_comparison(w())
	if rows.is_empty():
		return
	section(Loc.t("cabinet.mandate"))
	var g := GridContainer.new()
	g.columns = 4
	body.add_child(g)
	for h in ["report.indicator", "cabinet.start", "cabinet.now", "cabinet.change"]:
		g.add_child(UiKit.label(Loc.t(h), 15, UiKit.ACCENT))
	for r in rows:
		var key := str(r["key"]).replace("report.row.", "")
		var unit := "pct" if key in ["growth", "inflation", "unemployment", "debt", "approval", "poverty"] else ("usd_bn" if key in ["gdp", "reserves"] else "index")
		g.add_child(UiKit.label(Loc.t(str(r["key"])), 15))
		g.add_child(UiKit.label(fmt(float(r["start"]), unit), 15, UiKit.MUTED))
		g.add_child(UiKit.label(fmt(float(r["now"]), unit), 15))
		g.add_child(UiKit.trend(fmt(float(r["delta"]), unit), float(r["delta"]), bool(r["good_when_up"]), 15))
