class_name ResourcesPanel
extends GamePanel
## Natural resources (section 17): production, reserves, domestic demand,
## trade balance, availability and strategic stocks; world prices.

var _selected := "oil"


func refresh() -> void:
	begin("nav.resources", "resources.intro")
	var c := p()
	var res: Dictionary = c.sectors["resources"]
	var market: Dictionary = w().globals["market"]
	var rows: Array = []
	for rid in res:
		var r: Dictionary = res[rid]
		var m: Dictionary = market.get(rid, {})
		var unit := str(SectorCatalog.RESOURCES[rid]["unit"])
		var row := {"id": rid, "name": "%s (%s)" % [Loc.t("resource." + rid), unit], "prod": float(r.get("prod", 0.0)),
			"demand": float(r.get("demand_ind", 0.0)) + float(r.get("demand_final", 0.0)), "net": float(r.get("net_trade", 0.0)),
			"reserves": float(r.get("reserves", 0.0)), "avail": float(r.get("avail", 1.0)),
			"price": float(m.get("price", 0.0)) / maxf(float(m.get("ref", 1.0)), 1e-9), "stock": float(r.get("strategic_days", 0.0))}
		if row["avail"] < 0.95:
			row["_color"] = UiKit.BAD
		rows.append(row)
	var num := func(v: float) -> String: return Loc.grouped(v)
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("resources.resource")},
		{"key": "prod", "title": Loc.t("resources.production"), "right": true, "format": num},
		{"key": "demand", "title": Loc.t("resources.demand"), "right": true, "format": num},
		{"key": "net", "title": Loc.t("resources.net_trade"), "right": true, "format": num},
		{"key": "reserves", "title": Loc.t("resources.reserves"), "right": true, "format": num},
		{"key": "avail", "title": Loc.t("resources.avail"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)},
		{"key": "price", "title": Loc.t("resources.price"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 2) + "×"},
		{"key": "stock", "title": Loc.t("resources.stock_days"), "right": true, "format": func(v: float) -> String: return str(int(v))},
	], rows, func(r: Dictionary) -> void:
		_selected = str(r["id"])
		refresh(), "prod"))
	body.add_child(UiKit.muted(Loc.t("resources.source_note"), 14))
	section(Loc.t("resources.actions"))
	var ids: Array = SectorCatalog.resource_ids()
	var sel := UiKit.option(ids.map(func(i: String) -> String: return Loc.t("resource." + i)), maxi(0, ids.find(_selected)))
	sel.item_selected.connect(func(i: int) -> void:
		_selected = str(ids[i])
		refresh())
	body.add_child(sel)
	var days := UiKit.slider_row(body, Loc.t("resources.stock_target"), 0, 180, 5, float(res[_selected].get("strategic_days", 0.0)),
		func(x: float) -> String: return Loc.t("resources.n_days", {"n": int(x)}))
	var row := UiKit.hbox(8)
	body.add_child(row)
	row.add_child(UiKit.button(Loc.t("resources.set_stock"), func() -> void: act("resource.stock", {"resource": _selected, "days": days.value})))
	row.add_child(UiKit.button(Loc.t("resources.emergency"), func() -> void: act("resource.emergency", {"resource": _selected})))
	var quota := UiKit.slider_row(body, Loc.t("resources.quota"), -1, maxf(float(rows.filter(func(x: Dictionary) -> bool: return x["id"] == _selected)[0]["demand"]), 1.0), 1,
		float(res[_selected].get("quota", -1.0)), func(x: float) -> String: return Loc.t("resources.no_quota") if x < 0 else Loc.grouped(x))
	body.add_child(UiKit.button(Loc.t("resources.set_quota"), func() -> void: act("resource.quota", {"resource": _selected, "quota": quota.value})))
