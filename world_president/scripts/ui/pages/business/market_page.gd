class_name MarketPage
extends ShellPage
## WORLD MARKET (6.10): the country's simulated index (or the financial
## confidence indicator when the country has no exchange in the game), the
## global index, biggest moves, financial events derived from the state and
## the listed companies. The player reads the market; prices are never set by
## the player (only policies move them, through the economy).

var _key := ""


func build() -> void:
	var world := w()
	var c := p()
	if _key == "":
		_key = c.id if not MarketEngine.index_of(world, c.id).is_empty() else "WORLD"
	body.add_child(UiKit.muted(Loc.t("market.intro")))
	var keys: Array = [c.id, "WORLD"]
	for k in MarketEngine.fin(world).get("indices", {}).keys():
		if not k in keys:
			keys.append(k)
	keys = keys.filter(func(k: String) -> bool: return not MarketEngine.index_of(world, k).is_empty())
	if MarketEngine.index_of(world, c.id).is_empty():
		var a := AlertCard.new().setup("info", Loc.t("market.no_exchange"))
		a.line(Loc.t("market.fin_confidence", {"value": Loc.num(c.confidence_business * 100.0, 0)}))
		body.add_child(a)
	if keys.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("market.none")))
		return
	if not _key in keys:
		_key = str(keys[0])
	var opt := UiKit.option(keys.map(func(k: String) -> String: return BizUi.index_name(k)), keys.find(_key))
	opt.fit_to_longest_item = false
	opt.clip_text = true
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	opt.item_selected.connect(func(i: int) -> void:
		_key = str(keys[i])
		update())
	body.add_child(opt)
	var ix := MarketEngine.index_of(world, _key)
	var h: Array = ix["hist"]
	var v := float(ix["value"])
	var wk := v / maxf(float(h[maxi(h.size() - 2, 0)]), 1e-9) - 1.0
	var yr := v / maxf(float(h[maxi(h.size() - 53, 0)]), 1e-9) - 1.0
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(BizUi.index_name(_key), Loc.num(v, 0), wk, true, true, Loc.t("market.in_week"), true))
	g.add_child(MetricCard.new().setup(Loc.t("market.year_change"), Loc.signed_pct(yr), yr, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("market.total_return"), Loc.num(float(ix["tr"]), 0), 0.0, true, false, Loc.t("market.tr_note")))
	g.add_child(MetricCard.new().setup(Loc.t("market.valuation"), Loc.num(float(ix["fund_ratio"]), 2), 0.0, false, false, Loc.t("market.valuation_note")))
	body.add_child(StatusBadge.new().setup(Loc.t("market.state." + str(ix["state"])), "good" if ix["state"] == "normal" else "warn"))
	var mh := BizUi.monthly(h)
	if mh.size() >= 2:
		body.add_child(EconomicChart.new().setup(BizUi.index_name(_key), mh, UiKit.ACCENT, NAN, "num", true, world.day_index - (mh.size() - 1) * 30))
	if str(ix.get("ref", "")) != "":
		body.add_child(UiKit.paragraph(Loc.t("market.ref_note", {"ref": str(ix["ref"])}), UiTokens.MIN_TEXT, UiKit.MUTED))
	# Moves of the week.
	body.add_child(UiKit.section_header(Loc.t("market.movers")))
	var rk := MarketEngine.ranking(world, _key, "change_w", 200)
	if not rk.is_empty():
		for q in rk.slice(0, 3) + rk.slice(maxi(rk.size() - 3, 3), rk.size()):
			var co := BusinessEngine.company(world, q["id"])
			var n := NavigationCard.new().setup("chart", str(co["name"]), "%s · %s" % [Loc.num(float(q["price"]), 2), Loc.signed_pct(float(q["change_w"]))],
				Loc.signed_pct(float(q["change_w"])), "good" if float(q["change_w"]) >= 0.0 else "bad")
			n.pressed.connect(go.bind("company:" + str(q["id"])))
			body.add_child(n)
	# Financial events.
	body.add_child(UiKit.section_header(Loc.t("market.events")))
	var evs: Array = MarketEngine.fin(world)["events"].filter(func(e: Dictionary) -> bool: return e["index"] == _key)
	if evs.is_empty():
		body.add_child(UiKit.muted(Loc.t("market.no_events")))
	for i in range(evs.size() - 1, maxi(evs.size() - 8, 0) - 1, -1):
		var e: Dictionary = evs[i]
		var dt := SimCalendar.date_of(int(e["day"]))
		body.add_child(UiKit.label("%02d/%02d/%d · %s (%s)" % [int(dt["day"]), int(dt["month"]), int(dt["year"]), Loc.t("market.ev." + str(e["event"])),
			Loc.signed_pct(float(e["drawdown"]))], UiTokens.SECONDARY, UiKit.TEXT))
	# Listed companies.
	body.add_child(UiKit.section_header(Loc.t("market.listed")))
	var rows: Array = []
	for q in rk:
		var co2 := BusinessEngine.company(world, q["id"])
		rows.append({"id": q["id"], "name": co2["name"], "price": q["price"], "chg": q["change_w"], "mcap": q["mcap"], "pe": q["pe"]})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("biz.company")},
		{"key": "price", "title": Loc.t("market.price"), "right": true, "format": func(x: float) -> String: return Loc.num(x, 2)},
		{"key": "chg", "title": Loc.t("market.in_week"), "right": true, "format": func(x: float) -> String: return Loc.signed_pct(x)},
		{"key": "mcap", "title": Loc.t("market.mcap"), "right": true, "format": func(x: float) -> String: return Loc.usd_bn(x)},
		{"key": "pe", "title": Loc.t("market.pe"), "right": true, "format": func(x: float) -> String: return Loc.num(x, 1) if x > 0.0 else "—"},
	], rows, func(r: Dictionary) -> void: go("company:" + str(r["id"])), "mcap"))
	body.add_child(UiKit.paragraph(Loc.t("market.disclaimer"), UiTokens.MIN_TEXT, UiKit.MUTED))


