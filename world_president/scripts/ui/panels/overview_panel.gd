class_name OverviewPanel
extends GamePanel
## Selected country: summary, institutions and provenance of starting data.

const PROVENANCE_KEYS := ["population", "gdp_nominal_usd", "gdp_growth_pct", "inflation_pct", "unemployment_pct",
	"debt_pct_gdp", "revenue_pct_gdp", "hdi", "gini", "life_expectancy", "policy_rate_pct"]


func refresh() -> void:
	UiKit.clear(body)
	var w := GameManager.world
	var id := GameManager.selected_country if GameManager.selected_country != "" else w.player_id
	var c := w.country(id)
	if c == null:
		return
	var is_player := id == w.player_id
	body.add_child(UiKit.label(Loc.country_name(id), 28, UiKit.ACCENT))
	if not is_player:
		body.add_child(UiKit.muted(Loc.t("overview.relation", {"value": Loc.num(w.relation(w.player_id, id), 0)}), 16))
	var g := grid()
	UiKit.stat(g, Loc.t("ind.government"), Loc.t("gov." + c.gov_system))
	UiKit.stat(g, Loc.t("ind.legislature"), Loc.t("leg." + c.legislature))
	UiKit.stat(g, Loc.t("ind.currency"), "%s (%s)" % [c.currency, Loc.t("regime." + c.monetary_regime)])
	UiKit.stat(g, Loc.t("ind.capital"), str(GameManager.repo.record(id).get("capital", {}).get("name", "")))
	UiKit.stat(g, Loc.t("ind.population"), Loc.population(c.population))
	UiKit.stat(g, Loc.t("ind.gdp"), Loc.usd_bn(c.gdp_usd_bn()))
	UiKit.stat(g, Loc.t("ind.gdp_pc"), "US$ " + Loc.grouped(c.gdp_per_capita_usd()))
	UiKit.stat(g, Loc.t("ind.growth"), Loc.signed_pct(c.growth_yoy), UiKit.GOOD if c.growth_yoy > 0 else UiKit.BAD)
	UiKit.stat(g, Loc.t("ind.inflation"), Loc.pct(c.inflation))
	UiKit.stat(g, Loc.t("ind.unemployment"), Loc.pct(c.unemployment))
	UiKit.stat(g, Loc.t("ind.debt"), Loc.pct(c.debt_ratio(), 0))
	UiKit.stat(g, Loc.t("ind.hdi"), Loc.num(c.hdi, 3))
	UiKit.stat(g, Loc.t("ind.approval"), Loc.pct(c.approval, 0))
	UiKit.stat(g, Loc.t("ind.organizations"), ", ".join(c.organizations) if not c.organizations.is_empty() else "—")
	section(Loc.t("overview.provenance"))
	body.add_child(UiKit.muted(Loc.t("overview.provenance_note"), 15))
	var pg := GridContainer.new()
	pg.columns = 3
	body.add_child(pg)
	var repo := GameManager.repo
	for key in PROVENANCE_KEYS:
		var r := repo.indicator(id, key)
		if r.is_empty():
			continue
		pg.add_child(UiKit.label(Loc.t("data." + key), 15, UiKit.MUTED))
		pg.add_child(UiKit.label(Loc.indicator_value(float(r["v"]), str(r.get("u", ""))), 15))
		var cls := str(r["cls"])
		var col := UiKit.GOOD if cls == "observed" else (UiKit.WARN if cls == "estimated" else UiKit.INFO)
		pg.add_child(UiKit.label("%s · %s %s" % [Loc.t("cls." + cls), str(r["src"]), str(r["ref"])], 14, col))
