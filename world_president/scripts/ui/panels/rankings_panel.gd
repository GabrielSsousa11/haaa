class_name RankingsPanel
extends GamePanel
## World rankings (12) and comparison of up to five countries (section 36).

var _ranking := "gdp"
var _compare: Array = []


func refresh() -> void:
	begin("nav.rankings", "rank.intro")
	if _compare.is_empty():
		_compare = [w().player_id]
	var ids: Array = ReportService.RANKINGS
	var opt := UiKit.option(ids.map(func(x: String) -> String: return Loc.t("rank." + x)), ids.find(_ranking))
	opt.item_selected.connect(func(i: int) -> void:
		_ranking = str(ids[i])
		refresh())
	body.add_child(opt)
	var unit := ReportService.metric_unit(_ranking)
	var rows: Array = []
	for r in ReportService.ranking(w(), _ranking).slice(0, 40):
		var row := {"id": r["id"], "rank": float(r["rank"]), "name": Loc.country_name(str(r["id"])), "value": float(r["value"])}
		if str(r["id"]) == w().player_id:
			row["_color"] = UiKit.ACCENT
		rows.append(row)
	var mine := ReportService.rank_of(w(), _ranking, w().player_id)
	body.add_child(UiKit.label(Loc.t("rank.your_position", {"rank": mine, "total": w().country_order.size()}), 17, UiKit.ACCENT))
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("rank.country")},
		{"key": "rank", "title": "#", "right": true, "format": func(v: float) -> String: return str(int(v))},
		{"key": "value", "title": Loc.t("rank." + _ranking), "right": true, "format": func(v: float) -> String: return fmt(v, unit)},
	], rows, func(r: Dictionary) -> void:
		if not str(r["id"]) in _compare and _compare.size() < ReportService.MAX_COMPARE:
			_compare.append(str(r["id"]))
			refresh(), "rank", false))
	body.add_child(UiKit.muted(Loc.t("rank.click_to_compare"), 14))
	section(Loc.t("rank.compare", {"n": _compare.size(), "max": ReportService.MAX_COMPARE}))
	var chips := HFlowContainer.new()
	body.add_child(chips)
	for cid in _compare:
		chips.add_child(UiKit.button(Loc.country_name(cid) + " ✕", func() -> void:
			if cid != w().player_id:
				_compare.erase(cid)
				refresh()))
	var cmp := ReportService.compare(w(), _compare)
	var g := GridContainer.new()
	g.columns = _compare.size() + 1
	body.add_child(g)
	g.add_child(UiKit.label("", 15))
	for cid in _compare:
		g.add_child(UiKit.label(Loc.country_name(cid), 15, UiKit.ACCENT))
	for row in cmp:
		g.add_child(UiKit.label(Loc.t("rank." + str(row["key"])), 15, UiKit.MUTED))
		var best := -INF
		for cid in _compare:
			best = maxf(best, float(row.get(cid, 0.0)))
		for cid in _compare:
			var v := float(row.get(cid, 0.0))
			g.add_child(UiKit.label(fmt(v, str(row["unit"])) + (" ★" if v == best and _compare.size() > 1 else ""), 15, UiKit.GOOD if v == best and _compare.size() > 1 else UiKit.TEXT))
