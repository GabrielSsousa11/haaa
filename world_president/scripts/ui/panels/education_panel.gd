class_name EducationPanel
extends GamePanel
## Education (section 16): schools, teachers, enrolment and quality. Effects
## on productivity appear over years (human capital).


func refresh() -> void:
	begin("nav.education", "education.intro")
	var c := p()
	var e: Dictionary = c.sectors["education"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.education_quality"), Loc.num(float(e["quality"]), 2), float(e["quality"]) - 1.0))
	f.add_child(UiKit.stat_card(Loc.t("report.row.literacy"), Loc.pct(float(e["literacy"]), 1), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("education.dropout"), Loc.pct(float(e["dropout"]), 1), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("education.tertiary"), Loc.pct(float(e["tertiary"]), 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("ind.human_capital"), Loc.num(c.human_capital, 2), 0.0, true, "", false))
	var g := grid(4)
	UiKit.stat(g, Loc.t("education.schools"), Loc.grouped(float(e["schools"])))
	UiKit.stat(g, Loc.t("education.teachers"), Loc.grouped(float(e["teachers"])))
	UiKit.stat(g, Loc.t("education.universities"), Loc.grouped(float(e["universities"])))
	UiKit.stat(g, Loc.t("education.technical"), Loc.grouped(float(e["technical"])))
	UiKit.stat(g, Loc.t("education.daycare"), Loc.grouped(float(e["daycare"])))
	UiKit.stat(g, Loc.t("education.research"), Loc.pct(float(e["research"]), 2))
	UiKit.stat(g, Loc.t("education.spending"), Loc.pct(float(c.spending.get("education", 0.0)), 1))
	body.add_child(UiKit.muted(Loc.t("education.budget_hint"), 15))
	section(Loc.t("education.build"))
	build_row(["school", "daycare", "technical_institute", "university"])
	section(Loc.t("infra.active"))
	project_list(["school", "daycare", "technical_institute", "university"])
