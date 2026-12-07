class_name ReportsPanel
extends GamePanel
## Reports (9) with history charts for 30 days, 3 and 6 months, 1 and 5
## years or the whole match (section 36).

var _report := "economic"
var _range := "1y"


func refresh() -> void:
	begin("nav.reports", "report.intro")
	var ids: Array = ReportService.REPORTS
	var bar := UiKit.flow(8)
	body.add_child(bar)
	var opt := UiKit.option(ids.map(func(x: String) -> String: return Loc.t("report." + x)), ids.find(_report))
	opt.item_selected.connect(func(i: int) -> void:
		_report = str(ids[i])
		refresh())
	bar.add_child(opt)
	for r in ReportService.RANGES:
		var b := UiKit.button(Loc.t("range." + r), func() -> void:
			_range = r
			refresh())
		b.toggle_mode = true
		b.button_pressed = r == _range
		bar.add_child(b)
	var rep := ReportService.report(w(), w().player_id, _report)
	var g := grid(2)
	for row in rep["rows"]:
		var key := str(row["key"])
		var label := Loc.t(key)
		if row.has("name") and str(row["name"]) != "":
			label += " — " + str(row["name"])
		UiKit.stat(g, label, fmt(float(row["value"]), str(row["unit"])))
	for key in rep["series"]:
		var chart := LineChart.new()
		chart.custom_minimum_size = Vector2(0, 160)
		var unit := "num" if key == "fx" else "pct"
		chart.set_data(ReportService.series(w(), w().player_id, str(key), _range), Loc.t("series." + str(key)), UiKit.ACCENT, NAN, unit)
		body.add_child(chart)
	if rep["series"].is_empty():
		body.add_child(UiKit.muted(Loc.t("report.no_series"), 14))
