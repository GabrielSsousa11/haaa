class_name ProjectsPage
extends ShellPage
## WORLD PROJECTS (7.11), in the Infrastructure department:
##   projects             overview: numbers, alerts and shortcuts
##   projects_available   megaprojects that can be proposed, by category
##   projects_active      proposed, in study, awaiting approval and under way
##   projects_done        finished projects (still need maintenance)
##   projects_suspended   suspended and cancelled projects
##   projects_budget      multi-year commitments (not spending yet)
##   projects_timeline    schedule: start, stage and expected end
##   projects_benefits    current and future benefits
##   projects_energy      energy independence indicators (7.10)

const SUBPAGES := ["projects_available", "projects_active", "projects_done", "projects_suspended", "projects_budget",
	"projects_timeline", "projects_benefits", "projects_energy"]
const UNDER_WAY := ["proposed", "study", "awaiting", "approved", "planning", "construction", "partial"]

var mode := "projects"


func setup_mode(m: String) -> ProjectsPage:
	mode = m
	return self


static func status_sev(st: String) -> String:
	match st:
		"done", "partial":
			return "good"
		"suspended", "awaiting":
			return "warn"
		"cancelled":
			return "bad"
	return "info"


static func project_name(p: Dictionary) -> String:
	var n := str(p.get("name", ""))
	var base := Loc.t("mega.t." + str(p["template"]))
	if p.has("parent"):
		base += " — " + Loc.t("mega.expansion")
	return n if n != "" else base


func build() -> void:
	match mode:
		"projects":
			_overview()
		"projects_available":
			_available()
		"projects_active":
			_list(UNDER_WAY, "mega.none_active")
		"projects_done":
			_list(["done"], "mega.none_done")
		"projects_suspended":
			_list(["suspended", "cancelled"], "mega.none_suspended")
		"projects_budget":
			_budget()
		"projects_timeline":
			_timeline()
		"projects_benefits":
			_benefits()
		"projects_energy":
			_energy()


func _card(pr: Dictionary) -> NavigationCard:
	var desc := "%s · %s · %s" % [Loc.t("mega.status." + str(pr["status"])), Loc.pct(float(pr["progress"]), 0), Loc.usd_bn(float(pr["cost_base"]))]
	var n := NavigationCard.new().setup(_cat_icon(str(pr["cat"])), project_name(pr), desc)
	n.pressed.connect(go.bind("mproject:" + str(pr["id"])))
	return n


static func _cat_icon(cat: String) -> String:
	match cat:
		"energy":
			return "energy"
		"industry":
			return "industry"
		"science":
			return "tech"
		"social":
			return "society"
	return "infra"


func _overview() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("mega.intro")))
	var all := MegaprojectEngine.projects(c)
	var running := MegaprojectEngine.projects(c, ["planning", "construction", "partial", "study", "approved"])
	var spent := 0.0
	var benefit := 0.0
	for pr in all:
		spent += float(pr["spent_usd"])
		benefit += float(pr["benefit_now"])
	var cm := MegaprojectEngine.total_commitments(c)
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("mega.running"), str(running.size()), 0.0, true, false, Loc.t("mega.of_total", {"n": all.size()})))
	g.add_child(MetricCard.new().setup(Loc.t("mega.committed_year"), Loc.usd_bn(float(cm[0]) if not cm.is_empty() else 0.0), 0.0, false, false, Loc.t("mega.not_spent")))
	g.add_child(MetricCard.new().setup(Loc.t("mega.spent_total"), Loc.usd_bn(spent), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.benefit_now"), Loc.usd_bn(benefit), 0.0, true, false, Loc.t("biz.per_year")))
	var waiting := MegaprojectEngine.projects(c, ["awaiting"])
	if not waiting.is_empty():
		var a := AlertCard.new().setup("warn", Loc.t("mega.awaiting_n", {"n": waiting.size()}))
		a.action(Loc.t("mega.see"), go.bind("mproject:" + str(waiting[0]["id"])), true)
		body.add_child(a)
	for pr in running:
		if str(pr["blocked"]) != "":
			var b := AlertCard.new().setup("warn", project_name(pr), Loc.t("mega.blocked." + str(pr["blocked"])))
			b.action(Loc.t("mega.see"), go.bind("mproject:" + str(pr["id"])))
			body.add_child(b)
	if not all.is_empty():
		body.add_child(UiKit.section_header(Loc.t("mega.recent"), Loc.t("biz.see_all"), go.bind("projects_active")))
		var shown := 0
		for i in range(all.size() - 1, -1, -1):
			if shown >= 4:
				break
			body.add_child(_card(all[i]))
			shown += 1
	body.add_child(UiKit.section_header(Loc.t("dept.areas")))
	for r in SUBPAGES:
		var nc := NavigationCard.new().setup(Routes.icon(r), Routes.title(r), Routes.description(r))
		nc.pressed.connect(go.bind(r))
		body.add_child(nc)
	body.add_child(UiKit.paragraph(Loc.t("mega.note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _available() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("mega.available_intro")))
	for cat in MegaprojectEngine.CATEGORIES:
		body.add_child(UiKit.section_header(Loc.t("mega.cat." + cat)))
		for tid in MegaprojectEngine.templates_of(cat):
			var av := MegaprojectEngine.availability(c, tid)
			var cost := MegaprojectEngine.base_cost(c, tid, 1.0)
			var desc := "%s · %s" % [Loc.usd_bn(cost), Loc.t("biz.n_months", {"n": MegaprojectEngine.planned_months(tid, 1.0)})]
			if not av["ok"]:
				desc = Loc.t(str(av["reasons"][0]))
			var n := NavigationCard.new().setup(_cat_icon(cat), Loc.t("mega.t." + tid), desc,
				"" if av["ok"] else Loc.t("mega.unavailable"), "warn")
			n.pressed.connect(go.bind("ptemplate:" + tid))
			body.add_child(n)


func _list(statuses: Array, empty_key: String) -> void:
	var list := MegaprojectEngine.projects(p(), statuses)
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t(empty_key)))
		var b := UiKit.button(Loc.t("nav.projects_available"), go.bind("projects_available"))
		body.add_child(b)
		return
	for pr in list:
		body.add_child(_card(pr))


func _budget() -> void:
	var c := p()
	body.add_child(UiKit.muted(Loc.t("mega.budget_intro")))
	var tot := MegaprojectEngine.total_commitments(c)
	if tot.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.no_commitments")))
		return
	var year := int(SimCalendar.date_of(w().day_index)["year"])
	var rows: Array = []
	var gdp := maxf(c.gdp_usd_bn(), 1e-6)
	for i in tot.size():
		rows.append({"year": str(year + i), "value": float(tot[i]), "gdp": float(tot[i]) / gdp})
	var cols: Array = [{"key": "year", "title": Loc.t("mega.year")},
		{"key": "value", "title": Loc.t("mega.committed"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)},
		{"key": "gdp", "title": Loc.t("mega.pct_gdp"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 2)}]
	body.add_child(ResponsiveTable.new().setup(cols, rows, Callable(), "year", false))
	body.add_child(UiKit.section_header(Loc.t("mega.by_project")))
	for pr in MegaprojectEngine.projects(c):
		var cm := MegaprojectEngine.commitments(c, pr)
		if cm.is_empty():
			continue
		var s := 0.0
		for v in cm:
			s += float(v)
		var n := NavigationCard.new().setup(_cat_icon(str(pr["cat"])), project_name(pr), Loc.t("mega.committed_line",
			{"total": Loc.usd_bn(s), "years": cm.size(), "funding": Loc.t("mega.funding." + str(pr["funding"]))}))
		n.pressed.connect(go.bind("mproject:" + str(pr["id"])))
		body.add_child(n)
	body.add_child(UiKit.paragraph(Loc.t("mega.commit_note"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _timeline() -> void:
	var c := p()
	var list := MegaprojectEngine.projects(c, UNDER_WAY + ["suspended", "done"])
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.none_active")))
		return
	var today := w().day_index
	for pr in list:
		var box := UiKit.vbox(4)
		box.add_child(UiKit.label(project_name(pr), UiTokens.BODY, UiKit.TEXT, "semibold"))
		var start := int(pr["start_day"])
		var line := Loc.t("mega.timeline_line", {
			"start": Loc.date_text(start) if start >= 0 else "—",
			"end": Loc.date_text(MegaprojectEngine.expected_end_day(c, pr, today)) if pr["status"] != "done" else Loc.t("mega.status.done"),
			"stage": Loc.t("mega.stage." + MegaprojectEngine.next_stage(pr)) if MegaprojectEngine.next_stage(pr) != "" else "—"})
		box.add_child(UiKit.label(line, UiTokens.SECONDARY, UiKit.MUTED))
		box.add_child(ProgressMeter.new().setup(Loc.pct(float(pr["progress"]), 0), float(pr["progress"]),
			UiKit.WARN if int(pr["months_late"]) > 0 else UiKit.ACCENT, 10.0))
		var tc := TapCard.new()
		tc.add_child(box)
		tc.pressed.connect(go.bind("mproject:" + str(pr["id"])))
		body.add_child(tc)


func _benefits() -> void:
	var c := p()
	var list := MegaprojectEngine.projects(c)
	if list.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.none_active")))
		return
	body.add_child(UiKit.muted(Loc.t("mega.benefit_intro")))
	var rows: Array = []
	for pr in list:
		if pr["status"] in ["proposed", "cancelled"] and float(pr["op"]) <= 0.0:
			continue
		var ev: Dictionary = pr.get("eval", {})
		rows.append({"id": pr["id"], "name": project_name(pr), "now": float(pr["benefit_now"]),
			"future": float(ev.get("potential", 0.0)) * float(ev.get("utilisation", 0.0)) * float(ev.get("efficiency", 0.0)),
			"npv": float(ev.get("econ_npv", 0.0))})
	var cols: Array = [{"key": "name", "title": Loc.t("mega.project")},
		{"key": "now", "title": Loc.t("mega.benefit_now"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)},
		{"key": "future", "title": Loc.t("mega.benefit_full"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)},
		{"key": "npv", "title": Loc.t("mega.npv_econ"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)}]
	body.add_child(ResponsiveTable.new().setup(cols, rows, func(r: Dictionary) -> void: go("mproject:" + str(r["id"])), "now"))
	body.add_child(UiKit.paragraph(Loc.t("mega.benefit_formula"), UiTokens.MIN_TEXT, UiKit.MUTED))


func _energy() -> void:
	var c := p()
	var ind := MegaprojectEngine.energy_indicators(c, w().globals)
	if ind.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("mega.no_energy")))
		return
	body.add_child(UiKit.muted(Loc.t("mega.ei_intro")))
	var g := card_grid(150)
	body.add_child(g)
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.elec_import"), Loc.pct(float(ind["elec_import"]), 1), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.oil_dependency"), Loc.pct(float(ind["oil_dependency"]), 0), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.gas_dependency"), Loc.pct(float(ind["gas_dependency"]), 0), 0.0, false, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.capacity"), Loc.num(float(ind["capacity_gw"]), 1) + " GW", 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.refining"), Loc.usd_bn(float(ind["refining_cap"])), 0.0, true, false,
		Loc.t("mega.ei.util", {"value": Loc.pct(float(ind["refining_util"]), 0)})))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.demand"), Loc.num(float(ind["demand_twh"]), 0) + " TWh", 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.stocks"), Loc.t("mega.ei.days", {"n": int(ind["oil_stock_days"])}), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("mega.ei.cost"), Loc.num(float(ind["cost"]), 0) + " US$/MWh", 0.0, false, false,
		Loc.t("mega.ei.new_cost", {"value": Loc.num(float(ind["new_cost"]), 0)})))
	var a := AlertCard.new().setup("info", Loc.t("mega.ei.tradeoff_title"))
	a.line(Loc.t("mega.ei.tradeoff_oil", {"import": Loc.num(float(ind["oil_import_price"]), 0), "domestic": Loc.num(float(ind["oil_domestic_cost"]), 0)}))
	a.line(Loc.t("mega.ei.tradeoff_note"))
	body.add_child(a)
	var n := NavigationCard.new().setup("energy", Loc.t("mega.t.energy_independence"), Loc.t("mega.ei.configure"))
	n.pressed.connect(go.bind("ptemplate:energy_independence"))
	body.add_child(n)
