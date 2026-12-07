class_name EnvironmentPanel
extends GamePanel
## Environment (section 26): emissions, pollution, forests, water, disasters
## and the aggregate world climate; carbon tax and protection policies.


func refresh() -> void:
	begin("nav.environment", "env.intro")
	var c := p()
	var env: Dictionary = c.sectors["environment"]
	var climate: Dictionary = w().globals.get("climate", {})
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.emissions"), fmt(float(env.get("emissions_mt", 0.0)), "mt"), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.pm25"), Loc.num(float(env.get("pm25", 0.0)), 1), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("report.row.forest"), Loc.pct(float(env.get("forest", 0.0)), 1), -float(env.get("deforestation", 0.0))))
	f.add_child(UiKit.stat_card(Loc.t("report.row.water_stress"), Loc.pct(float(env.get("water_stress", 0.0)), 0), 0.0, false, "", false))
	f.add_child(UiKit.stat_card(Loc.t("env.disaster"), Loc.pct(float(env.get("disaster_damage", 0.0)), 1), -float(env.get("disaster_damage", 0.0))))
	f.add_child(UiKit.stat_card(Loc.t("report.row.temp_anomaly"), fmt(float(climate.get("temp_anomaly", 0.0)), "celsius"), 0.0, false, "", false))
	body.add_child(UiKit.muted(Loc.t("env.climate_note", {"co2": Loc.grouped(float(climate.get("cum_emissions_gt", 0.0)))}), 14))
	section(Loc.t("env.policies"))
	var tax := UiKit.slider_row(body, Loc.t("env.carbon_tax"), 0, 200, 5, float(env.get("carbon_tax", 0.0)), func(x: float) -> String: return "US$ %d/t" % int(x))
	var prot := UiKit.slider_row(body, Loc.t("env.protection"), 0, 1, 0.05, float(env.get("protection", 0.0)), func(x: float) -> String: return Loc.pct(x, 0))
	var refo := UiKit.slider_row(body, Loc.t("env.reforestation"), 0, 1, 0.05, float(env.get("reforestation", 0.0)), func(x: float) -> String: return Loc.pct(x, 0))
	var prev := UiKit.slider_row(body, Loc.t("env.prevention"), 0, 1, 0.05, float(env.get("prevention", 0.0)), func(x: float) -> String: return Loc.pct(x, 0))
	var green := UiKit.slider_row(body, Loc.t("env.green_incentives"), 0, c.gdp_usd_bn() * 0.02, maxf(c.gdp_usd_bn() * 0.0005, 0.001),
		float(env.get("green_incentives", 0.0)), func(x: float) -> String: return Loc.usd_bn(x))
	body.add_child(UiKit.primary_button(Loc.t("env.apply"), func() -> void:
		for pair in [["carbon_tax", tax], ["protection", prot], ["reforestation", refo], ["prevention", prev], ["green_incentives", green]]:
			GameManager.act("env.policy", {"key": pair[0], "value": (pair[1] as HSlider).value})
		show_result({"ok": true})))
