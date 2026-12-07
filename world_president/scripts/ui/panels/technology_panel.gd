class_name TechnologyPanel
extends GamePanel
## Technology tree (section 25): 13 categories, prerequisites, capacity,
## time and research institutions.


func refresh() -> void:
	begin("nav.technology", "tech.intro")
	var c := p()
	var t: Dictionary = c.sectors["tech"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("tech.level"), Loc.num(float(t.get("level", 0.0)), 2), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("tech.capacity"), Loc.num(TechEngine.capacity(c), 2), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("tech.points"), Loc.num(TechEngine.research_points(c), 1), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("tech.done"), str(t["done"].size()) + " / " + str(SectorCatalog.TECHS.size()), 0.0, true, "", false))
	if str(t.get("current", "")) != "":
		var spec: Dictionary = SectorCatalog.TECHS[t["current"]]
		body.add_child(UiKit.label(Loc.t("tech.researching", {"name": Loc.t("tech." + str(t["current"])),
			"progress": Loc.pct(float(t["progress"]) / maxf(float(spec["cost"]), 1e-6), 0)}), 17, UiKit.INFO))
	if not t["queue"].is_empty():
		body.add_child(UiKit.muted(Loc.t("tech.queue") + ": " + ", ".join(t["queue"].map(func(x: String) -> String: return Loc.t("tech." + x))), 15))
	var rows: Array = []
	for id in SectorCatalog.TECHS:
		var spec2: Dictionary = SectorCatalog.TECHS[id]
		var can := TechEngine.can_research(c, id)
		var status := "done" if id in t["done"] else ("available" if can["ok"] else str(can["error"]).replace("tech.err_", ""))
		var row := {"id": id, "name": Loc.t("tech." + id), "cat": Loc.t("techcat." + str(spec2["cat"])), "cost": float(spec2["cost"]),
			"months": float(spec2["months"]), "status": Loc.t("tech.status." + status)}
		if status == "done":
			row["_color"] = UiKit.GOOD
		elif status != "available":
			row["_color"] = UiKit.MUTED
		rows.append(row)
	section(Loc.t("tech.tree"))
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("tech.name")}, {"key": "cat", "title": Loc.t("tech.category")},
		{"key": "cost", "title": Loc.t("tech.cost"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 0)},
		{"key": "months", "title": Loc.t("tech.months"), "right": true, "format": func(v: float) -> String: return str(int(v))},
		{"key": "status", "title": Loc.t("tech.status")},
	], rows, func(r: Dictionary) -> void: act("tech.research", {"id": r["id"]}), "cat", false))
	body.add_child(UiKit.muted(Loc.t("tech.click_hint"), 14))
	section(Loc.t("tech.institutions"))
	var inst: Dictionary = t["institutions"]
	var g := grid(4)
	for k in inst:
		UiKit.stat(g, Loc.t("tech.inst." + k), Loc.num(float(inst[k]), 1))
	build_row(["research_center", "tech_park", "university", "space_agency"])
