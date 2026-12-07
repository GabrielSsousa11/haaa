class_name SocietyPanel
extends GamePanel
## Society (section 15): segments, social indicators and the social program
## editor. Programs are validated by SocietyEngine (cost formula and
## eligibility cap) and sent to the legislature like any other bill.

var _form := {}


func refresh() -> void:
	begin("nav.society", "society.intro")
	var c := p()
	var soc: Dictionary = c.sectors["society"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("ind.population"), Loc.population(c.population), c.pop_growth, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.poverty"), Loc.pct(c.poverty), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.gini"), Loc.num(c.gini, 2), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.food_security"), Loc.pct(float(soc["food_security"]), 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.housing_quality"), Loc.num(float(soc["housing_quality"]), 2), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.life_expectancy"), Loc.num(c.life_expectancy, 1), 0.0, true, "", false))
	var g := grid(4)
	UiKit.stat(g, Loc.t("society.births"), Loc.num(float(soc.get("birth_rate", 0.0)) * 1000.0, 1) + " ‰")
	UiKit.stat(g, Loc.t("society.deaths"), Loc.num(float(soc.get("death_rate", 0.0)) * 1000.0, 1) + " ‰")
	UiKit.stat(g, Loc.t("society.migration"), Loc.num(float(soc.get("migration_rate", 0.0)) * 1000.0, 2) + " ‰")
	UiKit.stat(g, Loc.t("society.schooling"), Loc.num(c.schooling_years, 1))
	section(Loc.t("society.segments"))
	var seg_app: Dictionary = c.sectors.get("campaign", {}).get("segment_approval", {})
	var rows: Array = []
	for k in soc["segments"]:
		var s: Dictionary = soc["segments"][k]
		rows.append({"name": Loc.t("segment." + k), "size": float(s.get("size", 0.0)), "sat": float(s.get("satisfaction", 0.0)),
			"app": float(seg_app.get(k, c.approval))})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("society.segment")},
		{"key": "size", "title": Loc.t("society.size"), "right": true, "format": func(v: float) -> String: return Loc.population(v)},
		{"key": "sat", "title": Loc.t("society.satisfaction"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)},
		{"key": "app", "title": Loc.t("ind.approval"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)},
	], rows, Callable(), "size"))
	_programs(c, soc)
	_editor(c)


func _programs(c: CountryState, soc: Dictionary) -> void:
	section(Loc.t("society.programs"))
	if soc["programs"].is_empty():
		body.add_child(UiKit.empty_state(Loc.t("society.no_programs")))
	for prog in soc["programs"]:
		var card := UiKit.card()
		body.add_child(card)
		var v := UiKit.vbox(4)
		card.add_child(v)
		var cost := SocietyEngine.annual_cost_lcu(c, prog)
		var name := str(prog.get("name", ""))
		v.add_child(UiKit.label((name if name != "" else Loc.t("social.type." + str(prog["type"]))) + " · " + str(prog["id"]), 18, UiKit.ACCENT))
		v.add_child(UiKit.muted(Loc.t("society.program_line", {
			"ben": Loc.grouped(float(cost["beneficiaries"])), "value": Loc.grouped(float(prog["monthly_value"]) * float(prog["value_index"])),
			"currency": c.currency, "cost": Loc.grouped(float(cost["total"]) / 1e9), "gdp": Loc.pct(SocietyEngine.cost_ratio(c, prog), 2),
			"months": int(prog["months_active"])}), 15))
		var row := UiKit.flow(8)
		v.add_child(row)
		row.add_child(UiKit.button(Loc.t("society.cancel_program"), func() -> void:
			GameManager.submit_package(Loc.t("society.cancel_title"), "", {"social_program_cancel": str(prog["id"])})
			show_result({"ok": true})))


func _editor(c: CountryState) -> void:
	section(Loc.t("society.new_program"))
	var box := UiKit.card()
	body.add_child(box)
	var v := UiKit.vbox(6)
	box.add_child(v)
	var types: Array = SectorCatalog.SOCIAL_POLICIES.keys()
	var type_opt := UiKit.option(types.map(func(t: String) -> String: return Loc.t("social.type." + t)), types.find(str(_form.get("type", "cash_transfer"))))
	v.add_child(UiKit.label(Loc.t("society.type"), 15, UiKit.MUTED))
	v.add_child(type_opt)
	var name := LineEdit.new()
	name.placeholder_text = Loc.t("society.name")
	name.text = str(_form.get("name", ""))
	name.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	v.add_child(name)
	var probe := {"type": types[type_opt.selected], "income_max": str(_form.get("income_max", "poor")), "beneficiaries": 1.0, "monthly_value": 1.0}
	var elig := SocietyEngine.eligible(c, probe)
	var ben := UiKit.slider_row(v, Loc.t("society.beneficiaries"), 0.0, maxf(elig, 1.0), maxf(elig / 200.0, 1.0),
		minf(float(_form.get("beneficiaries", elig * 0.3)), elig), func(x: float) -> String: return Loc.grouped(x))
	var per_capita_month := c.lcu_per_usd * c.gdp_per_capita_usd() / 12.0
	var val := UiKit.slider_row(v, Loc.t("society.monthly_value", {"currency": c.currency}), 0.0, maxf(per_capita_month * 0.5, 1.0),
		maxf(per_capita_month / 500.0, 0.01), float(_form.get("monthly_value", per_capita_month * 0.05)), func(x: float) -> String: return Loc.grouped(x))
	var months := UiKit.slider_row(v, Loc.t("society.months"), 1, 13, 1, float(_form.get("months_per_year", 12)), func(x: float) -> String: return str(int(x)))
	var dur := UiKit.slider_row(v, Loc.t("society.duration"), 0, 120, 6, float(_form.get("duration_months", 0)),
		func(x: float) -> String: return Loc.t("society.permanent") if x <= 0 else Loc.t("society.n_months", {"n": int(x)}))
	var age_min := UiKit.slider_row(v, Loc.t("society.age_min"), 0, 100, 1, float(_form.get("age_min", 0)), func(x: float) -> String: return str(int(x)))
	var age_max := UiKit.slider_row(v, Loc.t("society.age_max"), 0, 100, 1, float(_form.get("age_max", 100)), func(x: float) -> String: return str(int(x)))
	var grid2 := GridContainer.new()
	grid2.columns = 2
	v.add_child(grid2)
	var opts := {}
	for spec in [["income_max", SocietyEngine.INCOME_LEVELS, "income."], ["region", SectorCatalog.REGIONS, "region."],
			["conditionality", SectorCatalog.CONDITIONALITIES, "cond."], ["indexation", SectorCatalog.INDEXATION, "index."],
			["funding", ["debt", "taxes", "cuts"], "funding."]]:
		grid2.add_child(UiKit.label(Loc.t("society." + spec[0]), 15, UiKit.MUTED))
		var arr: Array = spec[1]
		var o := UiKit.option(arr.map(func(x: String) -> String: return Loc.t(str(spec[2]) + x)), maxi(0, arr.find(str(_form.get(spec[0], arr[0])))))
		grid2.add_child(o)
		opts[spec[0]] = [o, arr]
	var preview := UiKit.label("", 16)
	preview.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(preview)
	var collect := func() -> Dictionary:
		var d := {"type": types[type_opt.selected], "name": name.text, "beneficiaries": floorf(ben.value), "monthly_value": val.value,
			"months_per_year": int(months.value), "duration_months": int(dur.value), "age_min": int(age_min.value), "age_max": int(age_max.value)}
		for k in opts:
			d[k] = opts[k][1][opts[k][0].selected]
		return d
	var update := func() -> void:
		var d: Dictionary = collect.call()
		_form = d
		var r := GameManager.preview_social_program(d)
		if r["ok"]:
			var cost: Dictionary = r["cost"]
			preview.text = Loc.t("society.preview", {"eligible": Loc.grouped(float(r["eligible"])), "direct": Loc.grouped(float(cost["direct"]) / 1e9),
				"admin": Loc.grouped(float(cost["admin"]) / 1e9), "total": Loc.grouped(float(cost["total"]) / 1e9), "currency": c.currency,
				"gdp": Loc.pct(float(r["cost_ratio"]), 2)})
			preview.add_theme_color_override("font_color", UiKit.TEXT)
		else:
			preview.text = Loc.t(str(r["error"]), {"eligible": Loc.grouped(float(r.get("eligible", 0.0)))})
			preview.add_theme_color_override("font_color", UiKit.BAD)
	for s in [ben, val, months, dur, age_min, age_max]:
		s.value_changed.connect(func(_x: float) -> void: update.call())
	for k in opts:
		opts[k][0].item_selected.connect(func(_i: int) -> void:
			update.call()
			if k == "income_max":
				call_deferred("refresh"))
	type_opt.item_selected.connect(func(_i: int) -> void:
		_form = collect.call()
		call_deferred("refresh"))
	update.call()
	v.add_child(UiKit.primary_button(Loc.t("society.submit"), func() -> void:
		var d: Dictionary = collect.call()
		var title: String = d["name"] if str(d["name"]) != "" else Loc.t("social.type." + str(d["type"]))
		var r := GameManager.submit_social_program(title, d)
		show_result(r)))
