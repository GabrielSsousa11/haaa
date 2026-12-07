class_name InfrastructurePanel
extends GamePanel
## Infrastructure (section 20): quotes with cost, duration, jobs and
## maintenance; delays and overruns depend on administrative efficiency.


func refresh() -> void:
	begin("nav.infrastructure", "infra.intro")
	var c := p()
	var st: Dictionary = c.sectors["infra"]
	var f := cards()
	for comp in SectorCatalog.INFRA_COMPONENTS:
		f.add_child(UiKit.stat_card(Loc.t("infra.component." + comp), Loc.num(float(st["components"].get(comp, 1.0)), 2),
			float(st["components"].get(comp, 1.0)) - 1.0))
	var g := grid(4)
	UiKit.stat(g, Loc.t("infra.completed"), str(int(st.get("completed", 0))))
	UiKit.stat(g, Loc.t("infra.maintenance"), Loc.usd_bn(float(st.get("maintenance", 0.0))))
	UiKit.stat(g, Loc.t("infra.admin_eff"), Loc.pct(float(c.sectors["meta"].get("admin_efficiency", 0.6)), 0))
	UiKit.stat(g, Loc.t("infra.max_active"), "%d / %d" % [st["projects"].size(), InfrastructureEngine.MAX_ACTIVE])
	section(Loc.t("infra.new"))
	var types: Array = SectorCatalog.INFRASTRUCTURE.keys().filter(func(t: String) -> bool: return not t in ["power_plant", "factory"])
	build_row(types)
	section(Loc.t("infra.active"))
	project_list()
