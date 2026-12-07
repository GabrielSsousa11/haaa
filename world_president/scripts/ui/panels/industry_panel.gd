class_name IndustryPanel
extends GamePanel
## Industry (section 18): 50 sectors with capacity, utilisation, efficiency,
## input and energy availability. producao = capacidade × utilizacao ×
## eficiencia × insumos × energia × mao_de_obra (IndustryEngine).

var _selected := ""


func refresh() -> void:
	begin("nav.industry", "industry.intro")
	var c := p()
	var ind: Dictionary = c.sectors["industry"]
	var meta: Dictionary = c.sectors["meta"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.industry_index"), Loc.num(float(meta.get("industry_index", 1.0)), 3), float(meta.get("industry_index", 1.0)) - 1.0))
	f.add_child(UiKit.stat_card(Loc.t("report.row.industry_output"), Loc.usd_bn(ReportService.metric(w(), c, "industry")), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.energy_shortage"), Loc.pct(c.energy_shortage, 1), -c.energy_shortage))
	var rows: Array = []
	for iid in ind:
		var s: Dictionary = ind[iid]
		if float(s["cap"]) <= 0.0:
			continue
		var row := {"id": iid, "name": Loc.t("industry." + iid), "output": float(s.get("output", 0.0)), "util": float(s["util"]),
			"eff": float(s["eff"]), "inputs": float(s.get("input_avail", 1.0)), "energy": float(s.get("energy_avail", 1.0)),
			"state": float(s.get("state_share", 0.0))}
		if row["inputs"] < 0.9:
			row["_color"] = UiKit.BAD
		rows.append(row)
	section(Loc.t("industry.sectors"))
	var pct := func(v: float) -> String: return Loc.pct(v, 0)
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("industry.sector")},
		{"key": "output", "title": Loc.t("industry.output"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)},
		{"key": "util", "title": Loc.t("industry.util"), "right": true, "format": pct},
		{"key": "eff", "title": Loc.t("industry.eff"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 2)},
		{"key": "inputs", "title": Loc.t("industry.inputs"), "right": true, "format": pct},
		{"key": "energy", "title": Loc.t("industry.energy"), "right": true, "format": pct},
		{"key": "state", "title": Loc.t("industry.state"), "right": true, "format": pct},
	], rows, func(r: Dictionary) -> void:
		_selected = str(r["id"])
		refresh(), "output"))
	_actions(c)


func _actions(c: CountryState) -> void:
	var ids: Array = SectorCatalog.industry_ids()
	if _selected == "" or not _selected in ids:
		_selected = str(ids[0])
	section(Loc.t("industry.actions"))
	var sel := UiKit.option(ids.map(func(i: String) -> String: return Loc.t("industry." + i)), ids.find(_selected))
	sel.item_selected.connect(func(i: int) -> void:
		_selected = str(ids[i])
		refresh())
	body.add_child(sel)
	var s: Dictionary = c.sectors["industry"][_selected]
	var spec: Dictionary = SectorCatalog.INDUSTRIES[_selected]
	var inputs: Array = []
	for k in spec["inputs"]:
		inputs.append(Loc.t(("resource." if SectorCatalog.RESOURCES.has(k) else "industry.") + str(k)))
	body.add_child(UiKit.muted(Loc.t("industry.chain", {"inputs": ", ".join(inputs) if not inputs.is_empty() else "—",
		"incentive": Loc.pct(float(s["incentive"]), 1)}), 15))
	var row := UiKit.flow(8)
	body.add_child(row)
	row.add_child(UiKit.button(Loc.t("industry.modernize"), func() -> void: act("industry.modernize", {"industry": _selected, "level": 0.05})))
	row.add_child(UiKit.button(Loc.t("industry.incentive_on"), func() -> void: act("industry.incentive", {"industry": _selected, "rate": 0.03})))
	row.add_child(UiKit.button(Loc.t("industry.incentive_off"), func() -> void: act("industry.incentive", {"industry": _selected, "rate": 0.0})))
	var row2 := UiKit.flow(8)
	body.add_child(row2)
	row2.add_child(UiKit.button(Loc.t("industry.privatize"), func() -> void:
		act("industry.state_share", {"industry": _selected, "share": maxf(0.0, float(s.get("state_share", 0.0)) - 0.25)})))
	row2.add_child(UiKit.button(Loc.t("industry.nationalize"), func() -> void:
		act("industry.state_share", {"industry": _selected, "share": minf(1.0, float(s.get("state_share", 0.0)) + 0.25)})))
	row2.add_child(UiKit.button(Loc.t("industry.decommission"), func() -> void: act("industry.decommission", {"industry": _selected, "share": 0.1})))
	section(Loc.t("industry.build"))
	build_row(["factory"], func(_t: String) -> Dictionary: return {"industry": _selected})
