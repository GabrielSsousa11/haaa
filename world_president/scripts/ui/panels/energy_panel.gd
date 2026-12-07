class_name EnergyPanel
extends GamePanel
## Energy (section 19): matrix of nine sources, generation, demand, reserve
## margin, imports, cost, emissions and security; tariffs, rationing and new
## plants (built through infrastructure projects, not instantly).


func refresh() -> void:
	begin("nav.energy", "energy.intro")
	var c := p()
	var e: Dictionary = c.sectors["energy"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("energy.demand"), fmt(float(e["demand"]), "twh"), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("energy.margin"), Loc.pct(float(e.get("reserve_margin", 0.0)), 0), float(e.get("reserve_margin", 0.0)) - 0.15))
	f.add_child(UiKit.stat_card(Loc.t("energy.shortage"), Loc.pct(float(e.get("shortage", 0.0)), 1), -float(e.get("shortage", 0.0))))
	f.add_child(UiKit.stat_card(Loc.t("energy.renewable"), Loc.pct(float(e.get("renewable_share", 0.0)), 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("energy.security"), Loc.pct(float(e.get("security", 1.0)), 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("energy.imports"), fmt(float(e.get("imports", 0.0)), "twh"), 0.0, false, "", false))
	if bool(e.get("blackout", false)):
		body.add_child(UiKit.label(Loc.t("energy.blackout_warning"), 18, UiKit.BAD))
	var rows: Array = []
	for src in e["sources"]:
		var s: Dictionary = e["sources"][src]
		rows.append({"name": Loc.t("energy." + src), "gw": float(s["gw"]), "gen": float(s.get("gen", 0.0)), "building": float(s.get("building", 0.0)),
			"co2": float(SectorCatalog.ENERGY_SOURCES[src]["co2"])})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("energy.source")},
		{"key": "gw", "title": Loc.t("energy.capacity"), "right": true, "format": func(v: float) -> String: return fmt(v, "gw")},
		{"key": "gen", "title": Loc.t("energy.generation"), "right": true, "format": func(v: float) -> String: return fmt(v, "twh")},
		{"key": "building", "title": Loc.t("energy.building"), "right": true, "format": func(v: float) -> String: return fmt(v, "gw")},
		{"key": "co2", "title": Loc.t("energy.co2"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 2)},
	], rows, Callable(), "gen"))
	section(Loc.t("energy.policy"))
	var tariff := UiKit.slider_row(body, Loc.t("energy.tariff"), 0.3, 3.0, 0.05, float(e.get("tariff_index", 1.0)), func(x: float) -> String: return Loc.num(x, 2) + "×")
	var ration := UiKit.slider_row(body, Loc.t("energy.rationing"), 0.0, 0.3, 0.01, float(e.get("rationing", 0.0)), func(x: float) -> String: return Loc.pct(x, 0))
	var row := UiKit.hbox(8)
	body.add_child(row)
	row.add_child(UiKit.button(Loc.t("energy.apply_tariff"), func() -> void: act("energy.tariff", {"index": tariff.value})))
	row.add_child(UiKit.button(Loc.t("energy.apply_rationing"), func() -> void: act("energy.rationing", {"share": ration.value})))
	body.add_child(UiKit.muted(Loc.t("energy.subsidy_note", {"value": Loc.usd_bn(float(e.get("subsidy", 0.0)))}), 15))
	section(Loc.t("energy.build"))
	var srcs: Array = SectorCatalog.ENERGY_SOURCES.keys()
	var src_opt := UiKit.option(srcs.map(func(s: String) -> String: return Loc.t("energy." + s)))
	body.add_child(src_opt)
	build_row(["power_plant", "energy_storage", "power_grid"], func(t: String) -> Dictionary:
		return {"source": srcs[src_opt.selected]} if t == "power_plant" else {})
	section(Loc.t("infra.active"))
	project_list(["power_plant", "energy_storage", "power_grid", "oil_pipeline", "gas_pipeline"])
