class_name BizSectorsPage
extends ShellPage
## Business sectors of the country: companies, revenue, employment and the
## sector's investment attractiveness (weights differ per sector profile).


func build() -> void:
	var world := w()
	var c := p()
	body.add_child(UiKit.muted(Loc.t("biz.sectors_intro")))
	var agg := {}
	for co in BusinessEngine.of_country(world, c.id):
		if co["status"] == "bankrupt":
			continue
		var sid := str(co["sector"])
		if not agg.has(sid):
			agg[sid] = {"n": 0, "rev": 0.0, "emp": 0.0}
		agg[sid]["n"] = int(agg[sid]["n"]) + 1
		agg[sid]["rev"] = float(agg[sid]["rev"]) + float(co["rev"])
		agg[sid]["emp"] = float(agg[sid]["emp"]) + float(co["employees"])
	var rows: Array = []
	for sid in BusinessCatalog.sectors():
		var a: Dictionary = agg.get(sid, {"n": 0, "rev": 0.0, "emp": 0.0})
		rows.append({"id": sid, "name": BizUi.sector_name(sid), "n": a["n"], "rev": a["rev"], "emp": float(a["emp"]) * 1000.0,
			"attr": InvestmentClimate.score_for_sector(c, world.globals, sid)})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("biz.sector")},
		{"key": "n", "title": Loc.t("biz.companies"), "right": true, "format": func(v: Variant) -> String: return str(int(v))},
		{"key": "rev", "title": Loc.t("biz.revenue"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)},
		{"key": "emp", "title": Loc.t("biz.employees"), "right": true, "format": func(v: float) -> String: return Loc.grouped(v)},
		{"key": "attr", "title": Loc.t("biz.attractiveness"), "right": true, "format": func(v: float) -> String: return Loc.num(v, 0)},
	], rows, Callable(), "rev"))
	body.add_child(UiKit.paragraph(Loc.t("biz.attr_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
