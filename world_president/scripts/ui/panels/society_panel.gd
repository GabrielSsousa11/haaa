class_name SocietyPanel
extends GamePanel
## Society (section 15): segments, social indicators and the social program
## editor. Programs are validated by SocietyEngine (cost formula and
## eligibility cap) and sent to the legislature like any other bill.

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
	nav_card("plus", "social_editor", Loc.t("nav.social_editor"), Loc.t("navdesc.social_editor"))
	_programs(c, soc)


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
			confirm(Loc.t("society.cancel_program"), Loc.t("society.cancel_title"), Loc.t("society.cancel_program"), func() -> void:
				GameManager.submit_package(Loc.t("society.cancel_title"), "", {"social_program_cancel": str(prog["id"])})
				show_result({"ok": true}))))
