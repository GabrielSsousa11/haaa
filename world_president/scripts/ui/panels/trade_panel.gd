class_name TradePanel
extends GamePanel
## Trade (section 21): world market prices, main partners, bilateral
## tariffs and embargo status. Prices follow preco_alvo = ref·exp(e·log(D/S)).


func refresh() -> void:
	begin("nav.trade", "trade.intro")
	var c := p()
	var d: Dictionary = w().globals["diplomacy"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.exports"), Loc.usd_bn(c.exports / maxf(c.fx, 1e-6)), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.imports"), Loc.usd_bn(c.imports / maxf(c.fx, 1e-6)), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.current_account"), Loc.pct(c.current_account / maxf(c.nominal_gdp(), 1e-6), 1), c.current_account))
	f.add_child(UiKit.stat_card(Loc.t("report.row.market_access"), Loc.pct(DiplomacyEngine.market_access(c, w().globals), 0), 0.0, true, "", false))
	section(Loc.t("trade.partners"))
	var partners: Dictionary = d["partners"].get(c.id, {})
	var rows: Array = []
	for pid in partners:
		rows.append({"id": pid, "name": Loc.country_name(pid), "share": float(partners[pid]), "rel": w().relation(c.id, pid),
			"tariff_out": float(d["tariffs"].get(c.id + ">" + pid, 0.0)), "tariff_in": float(d["tariffs"].get(pid + ">" + c.id, 0.0))})
	var pct := func(v: float) -> String: return Loc.pct(v, 0)
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("trade.partner")},
		{"key": "share", "title": Loc.t("trade.share"), "right": true, "format": pct},
		{"key": "rel", "title": Loc.t("dip.relation"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 0)},
		{"key": "tariff_out", "title": Loc.t("trade.tariff_out"), "right": true, "format": pct},
		{"key": "tariff_in", "title": Loc.t("trade.tariff_in"), "right": true, "format": pct},
	], rows, func(r: Dictionary) -> void:
		GameManager.selected_country = str(r["id"])
		refresh(), "share"))
	section(Loc.t("trade.tariffs"))
	target_picker()
	var cur := float(d["tariffs"].get(c.id + ">" + target(), 0.0))
	var rate := UiKit.slider_row(body, Loc.t("trade.tariff_rate"), 0.0, 1.0, 0.01, cur, func(x: float) -> String: return Loc.pct(x, 0))
	var row := UiKit.hbox(8)
	body.add_child(row)
	row.add_child(UiKit.button(Loc.t("trade.apply_tariff"), func() -> void: act("dip.tariff", {"target": target(), "rate": rate.value})))
	row.add_child(UiKit.button(Loc.t("dip.action.negotiate_trade"), func() -> void: act("dip.act", {"action": "negotiate_trade", "target": target()})))
	var res_ids: Array = SectorCatalog.resource_ids()
	var emb := UiKit.option(res_ids.map(func(x: String) -> String: return Loc.t("resource." + x)))
	body.add_child(emb)
	body.add_child(UiKit.button(Loc.t("trade.embargo"), func() -> void:
		act("dip.act", {"action": "apply_sanctions", "target": target(), "severity": 0.5, "embargo": res_ids[emb.selected]})))
	section(Loc.t("trade.world_prices"))
	var market: Dictionary = w().globals["market"]
	var prow: Array = []
	for rid in market:
		var m: Dictionary = market[rid]
		if float(m["ref"]) <= 0.0:
			continue
		prow.append({"name": Loc.t("resource." + rid), "idx": float(m["price"]) / float(m["ref"]), "ratio": float(m.get("ratio", 1.0))})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("resources.resource")},
		{"key": "idx", "title": Loc.t("trade.price_index"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 2) + "×"},
		{"key": "ratio", "title": Loc.t("trade.supply_ratio"), "right": true, "format": pct},
	], prow, Callable(), "idx"))
