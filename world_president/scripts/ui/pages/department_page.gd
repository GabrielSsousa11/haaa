class_name DepartmentPage
extends ShellPage
## One of the 8 departments: key indicators, a short status (the advisor's
## alerts for this department) and large navigation cards to every screen of
## the department. All screens are the existing ones.

var dept := ""


func setup(d: String) -> DepartmentPage:
	dept = d
	route = "dept:" + d
	return self


## Department indicators: [title, value text, rank text]. Read-only values.
static func indicators(d: String) -> Array:
	var w := GameManager.world
	var c := w.player()
	var out: Array = []
	var rank := func(id: String) -> String:
		return Loc.t("dept.rank", {"rank": ReportService.rank_of(w, id, c.id), "total": w.country_order.size()})
	match d:
		"economy":
			out.append([Loc.t("metric.gdp"), Indicators.fmt("gdp", c.gdp_usd_bn()), rank.call("gdp"), "metric:gdp"])
			out.append([Loc.t("metric.growth"), Loc.signed_pct(c.growth_yoy), "", "metric:growth"])
			out.append([Loc.t("metric.inflation"), Loc.pct(c.inflation), Loc.t("dept.target", {"value": Loc.pct(c.inflation_target)}), "metric:inflation"])
			out.append([Loc.t("dash.balance"), Loc.money(ReportService.available_balance(c), "USD"), Loc.t("dept.fiscal_room"), "budget"])
		"government":
			out.append([Loc.t("metric.approval"), Loc.pct(c.approval, 0), "", "metric:approval"])
			out.append([Loc.t("dept.legislative_support"), Loc.pct(c.legislative_support, 0), "", "politics"])
			if c.has_elections():
				out.append([Loc.t("dept.next_election"), Loc.t("dept.months", {"n": c.months_to_election}), "", "politics"])
			out.append([Loc.t("dept.pending_decisions"), str(GameManager.pending_events().size()), "", "cabinet"])
		"society":
			out.append([Loc.t("ind.hdi"), Loc.num(c.hdi, 3), rank.call("hdi"), "society"])
			out.append([Loc.t("dept.poverty"), Loc.pct(c.poverty), "", "society"])
			out.append([Loc.t("metric.unemployment"), Loc.pct(c.unemployment), "", "metric:unemployment"])
			out.append([Loc.t("dept.life_expectancy"), Loc.num(c.life_expectancy, 1) + " " + Loc.t("unit.years"), "", "health"])
		"industry":
			out.append([Loc.t("dept.industry_index"), Loc.num(float(c.sectors.get("meta", {}).get("industry_index", 1.0)) * 100.0, 1), rank.call("industry"), "industry"])
			out.append([Loc.t("dept.exports"), Loc.money(ReportService.metric(w, c, "exports"), "USD"), rank.call("exports"), "trade"])
			out.append([Loc.t("dept.reserves"), Loc.money(c.reserves_usd, "USD"), rank.call("reserves"), "trade"])
		"diplomacy":
			out.append([Loc.t("dept.influence"), Loc.num(ReportService.metric(w, c, "influence"), 2), rank.call("influence"), "diplomacy"])
			out.append([Loc.t("dept.partners"), str(w.globals.get("diplomacy", {}).get("partners", {}).get(c.id, {}).size()), "", "diplomacy"])
		"defense":
			out.append([Loc.t("dept.military"), Loc.num(ReportService.metric(w, c, "military"), 2), rank.call("military"), "defense"])
			out.append([Loc.t("dept.crime"), Loc.pct(float(c.sectors.get("security", {}).get("crime", 0.0)), 0), "", "security"])
		"infra":
			var e: Dictionary = c.sectors.get("energy", {})
			out.append([Loc.t("dept.reserve_margin"), Loc.pct(float(e.get("reserve_margin", 0.0)), 0), "", "energy"])
			out.append([Loc.t("dept.renewables"), Loc.pct(float(e.get("renewable_share", 0.0)), 0), "", "energy"])
			out.append([Loc.t("dept.projects"), str(c.sectors.get("infra", {}).get("projects", []).size()), "", "infrastructure"])
		"tech":
			out.append([Loc.t("dept.tech_level"), Loc.num(ReportService.metric(w, c, "technology"), 2), rank.call("technology"), "technology"])
			out.append([Loc.t("dept.sustainability"), Loc.num(ReportService.metric(w, c, "sustainability"), 2), rank.call("sustainability"), "environment"])
	return out


## One-line status for the cabinet's department card.
static func status_line(d: String) -> String:
	var ind := indicators(d)
	if ind.is_empty():
		return ""
	return "%s: %s" % [ind[0][0], ind[0][1]]


func build() -> void:
	body.add_child(UiKit.muted(Loc.t("deptdesc." + dept)))
	var g := card_grid(150)
	body.add_child(g)
	for row in indicators(dept):
		var mc := MetricCard.new().setup(str(row[0]), str(row[1]), 0.0, true, false, str(row[2]))
		mc.on_tap(go.bind(str(row[3])))
		g.add_child(mc)
	var mine: Array = []
	for i in GameManager.advisor():
		if Routes.department_of(str(i["screen"])) == dept:
			mine.append(i)
	if dept == "government" and not GameManager.pending_events().is_empty():
		var a := AlertCard.new().setup("bad", Loc.t("home.decisions_pending", {"n": GameManager.pending_events().size()}))
		a.action(Loc.t("home.decide_now"), go.bind("cabinet"), true)
		body.add_child(a)
	if mine.is_empty():
		body.add_child(StatusBadge.new().setup(Loc.t("dept.no_alerts"), "good"))
	for i in mine:
		var sev := "bad" if str(i["severity"]) == "bad" else "warn"
		var ac := AlertCard.new().setup(sev, AdvisorPresenter.title_of(i))
		for line in AdvisorPresenter.causes_of(i).slice(0, 3):
			ac.line(line)
		var scr := str(i["screen"])
		ac.action(Loc.t("advisor.open", {"screen": Routes.title(scr)}), go.bind(scr))
		body.add_child(ac)
	body.add_child(UiKit.section_header(Loc.t("dept.areas")))
	for r in Routes.DEPARTMENTS[dept]["items"]:
		var n := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		n.pressed.connect(go.bind(r))
		body.add_child(n)
