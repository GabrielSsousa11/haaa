extends TestCase
## Reports and rankings (section 36): ordering, comparison limit, history
## ranges, mandate snapshot and the dashboard's available fiscal room.


func test_rankings_are_ordered_and_complete() -> void:
	var w := new_world()
	for id in ReportService.RANKINGS:
		var rows := ReportService.ranking(w, id)
		check(rows.size() >= 190, "%s covers the world (%d)" % [id, rows.size()])
		for i in range(1, rows.size()):
			if float(rows[i - 1]["value"]) < float(rows[i]["value"]):
				check(false, id + " sorted descending")
				break
		check(int(rows[0]["rank"]) == 1, id + " starts at rank 1")
	var r := ReportService.rank_of(w, "gdp", "USA")
	check(r >= 1 and r <= 3, "USA in the GDP top 3 (got %d)" % r)


func test_compare_is_capped_at_five() -> void:
	var w := new_world()
	var rows := ReportService.compare(w, ["BRA", "USA", "CHN", "IND", "DEU", "FRA", "JPN"])
	check(rows.size() == ReportService.RANKINGS.size(), "one row per metric")
	var cols := 0
	for k in rows[0]:
		if k != "key" and k != "unit":
			cols += 1
	check(cols == ReportService.MAX_COMPARE, "at most five countries (%d)" % cols)


func test_reports_and_series() -> void:
	var w := new_world()
	for id in ReportService.REPORTS:
		var rep := ReportService.report(w, "BRA", id)
		check(not (rep["rows"] as Array).is_empty(), id + " has rows")
		for row in rep["rows"]:
			check(is_finite(float(row["value"])), "%s.%s finite" % [id, row["key"]])
	var c := w.country("BRA")
	for i in 80:
		c.push_history("inflation", 0.01 * i)
	check(ReportService.series(w, "BRA", "inflation", "1y").size() == 12, "1y = 12 months")
	check(ReportService.series(w, "BRA", "inflation", "6m").size() == 6, "6m = 6 months")
	check(ReportService.series(w, "BRA", "inflation", "all").size() == c.history["inflation"].size(), "all = whole history")


func test_available_balance_sign() -> void:
	var w := new_world()
	var c := w.country("BRA")
	var gdp := c.nominal_gdp()
	c.nominal_balance = -c.deficit_tolerance * gdp - 0.01 * gdp
	check(ReportService.available_balance(c) < 0.0, "above tolerated deficit -> negative room")
	c.nominal_balance = 0.0
	check(ReportService.available_balance(c) > 0.0, "balanced budget -> positive room")


func test_mandate_comparison() -> void:
	var w := new_world()
	ReportService.mark_mandate_start(w)
	w.player().inflation += 0.02
	var rows := ReportService.mandate_comparison(w)
	check(not rows.is_empty(), "rows present")
	for r in rows:
		if str(r["key"]).ends_with("inflation"):
			check(float(r["now"]) > float(r["start"]), "inflation change visible")
