class_name DefensePanel
extends GamePanel
## Defense (section 23), abstract and non-graphic: branches, readiness,
## equipment categories, budget and missions. Strength depends on training,
## morale, logistics and technology, not only on numbers.


func refresh() -> void:
	begin("nav.defense", "mil.intro")
	var c := p()
	var m: Dictionary = c.sectors["military"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.power"), Loc.num(float(m.get("power", 0.0)), 1), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("mil.rank"), "#%d" % ReportService.rank_of(w(), "military", c.id), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.military_budget"), Loc.usd_bn(float(m.get("budget", 0.0))), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.threat"), Loc.pct(WorldAI.threat_level(w(), c), 0), 0.0, false, "", false))
	var rows: Array = []
	for br in m["branches"]:
		var s: Dictionary = m["branches"][br]
		rows.append({"name": Loc.t("mil.branch." + br), "personnel": float(s.get("personnel", 0.0)), "training": float(s.get("training", 0.0)),
			"morale": float(s.get("morale", 0.0)), "readiness": float(s.get("readiness", 0.0)), "logistics": float(s.get("logistics", 0.0)),
			"tech": float(s.get("tech", 0.0))})
	var pct := func(v: float) -> String: return Loc.pct(v, 0)
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("mil.branch")},
		{"key": "personnel", "title": Loc.t("mil.personnel"), "right": true, "format": func(v: float) -> String: return Loc.grouped(v)},
		{"key": "training", "title": Loc.t("mil.training"), "right": true, "format": pct},
		{"key": "morale", "title": Loc.t("mil.morale"), "right": true, "format": pct},
		{"key": "readiness", "title": Loc.t("mil.readiness"), "right": true, "format": pct},
		{"key": "logistics", "title": Loc.t("mil.logistics"), "right": true, "format": pct},
		{"key": "tech", "title": Loc.t("mil.tech"), "right": true, "format": pct},
	], rows, Callable(), "personnel"))
	section(Loc.t("mil.equipment"))
	var g := grid(4)
	for cat in m["equipment"]:
		UiKit.stat(g, Loc.t("mil.eq." + cat), Loc.grouped(float(m["equipment"][cat])))
	section(Loc.t("mil.actions"))
	var flow := HFlowContainer.new()
	body.add_child(flow)
	flow.add_child(UiKit.button(Loc.t("mil.exercise"), func() -> void: act("mil.exercise", {})))
	flow.add_child(UiKit.button(Loc.t("mil.modernize"), func() -> void: act("mil.modernize", {"level": 0.05})))
	flow.add_child(UiKit.button(Loc.t("mil.mobilize_off") if m.get("mobilized", false) else Loc.t("mil.mobilize_on"), func() -> void:
		act("mil.mobilize", {"on": not bool(m.get("mobilized", false))})))
	flow.add_child(UiKit.button(Loc.t("mil.peace_mission"), func() -> void: act("mil.peace_mission", {"months": 12})))
	var brs: Array = SectorCatalog.BRANCHES
	choice_action(brs, func(b: String) -> String: return Loc.t("mil.branch." + b), "mil.recruit", func(b: String) -> void:
		act("mil.recruit", {"branch": b, "persons": maxf(1000.0, float(m["branches"][b].get("personnel", 0.0)) * 0.05)}))
	var cats: Array = SectorCatalog.EQUIPMENT.keys()
	section(Loc.t("mil.acquire"))
	var sel := UiKit.option(cats.map(func(x: String) -> String: return Loc.t("mil.eq." + x)))
	body.add_child(sel)
	var units := UiKit.slider_row(body, Loc.t("mil.units"), 1, 200, 1, 10, func(x: float) -> String: return str(int(x)))
	var row := UiKit.flow(8)
	body.add_child(row)
	row.add_child(UiKit.button(Loc.t("mil.buy_national"), func() -> void: act("mil.acquire", {"category": cats[sel.selected], "units": units.value})))
	target_picker(row)
	row.add_child(UiKit.button(Loc.t("mil.buy_abroad"), func() -> void:
		act("mil.acquire", {"category": cats[sel.selected], "units": units.value, "seller": target()})))
	section(Loc.t("mil.conflicts"))
	var inv := ConflictEngine.involved(w(), c.id)
	if inv.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mil.no_conflicts")))
	for cf in inv:
		body.add_child(UiKit.label(Loc.t("mil.conflict_line", {"a": Loc.country_name(cf["a"]), "b": Loc.country_name(cf["b"]),
			"months": int(cf["months"]), "intensity": Loc.pct(float(cf["intensity"]), 0)}), 16, UiKit.BAD))
	body.add_child(UiKit.muted(Loc.t("mil.conflict_rules"), 14))
