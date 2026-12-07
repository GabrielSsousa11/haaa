class_name HealthPanel
extends GamePanel
## Health (section 16): capacity, staff, coverage and quality. Effects are
## gradual: new hospitals and staff take months to change outcomes.


func refresh() -> void:
	begin("nav.health", "health.intro")
	var c := p()
	var h: Dictionary = c.sectors["health"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.health_coverage"), Loc.pct(float(h["coverage"]), 0), float(h["coverage"]) - float(h.get("base_coverage", h["coverage"]))))
	f.add_child(UiKit.stat_card(Loc.t("health.quality"), Loc.num(float(h["quality"]), 2), float(h["quality"]) - 1.0))
	f.add_child(UiKit.stat_card(Loc.t("report.row.life_expectancy"), Loc.num(c.life_expectancy, 1), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("health.epidemic"), Loc.pct(float(h["epidemic"]), 0), -float(h["epidemic"]), true))
	var g := grid(4)
	UiKit.stat(g, Loc.t("health.doctors"), Loc.grouped(float(h["doctors"])))
	UiKit.stat(g, Loc.t("health.nurses"), Loc.grouped(float(h["nurses"])))
	UiKit.stat(g, Loc.t("health.beds"), Loc.grouped(float(h["beds"])))
	UiKit.stat(g, Loc.t("health.hospitals"), Loc.grouped(float(h["hospitals"])))
	UiKit.stat(g, Loc.t("health.clinics"), Loc.grouped(float(h["clinics"])))
	UiKit.stat(g, Loc.t("health.vaccination"), Loc.pct(float(h["vaccination"]), 0))
	UiKit.stat(g, Loc.t("health.medicines"), Loc.pct(float(h["medicines"]), 0))
	UiKit.stat(g, Loc.t("health.queue"), Loc.num(float(h["queue"]), 2))
	UiKit.stat(g, Loc.t("health.spending"), Loc.pct(float(c.spending.get("health", 0.0)), 1))
	body.add_child(UiKit.muted(Loc.t("health.budget_hint"), 15))
	section(Loc.t("health.build"))
	build_row(["hospital", "clinic", "sanitation"])
	section(Loc.t("infra.active"))
	project_list(["hospital", "clinic", "sanitation"])
