class_name WorldPanel
extends GamePanel
## International rankings and world conditions.

const METRICS := ["gdp", "growth", "gdp_pc", "hdi", "inflation", "debt", "military"]
var _metric := 0


func refresh() -> void:
	UiKit.clear(body)
	var w := GameManager.world
	section(Loc.t("world.conditions"))
	var g := grid()
	UiKit.stat(g, Loc.t("world.growth"), Loc.pct(float(w.world.get("growth", 0.0))))
	UiKit.stat(g, Loc.t("world.inflation"), Loc.pct(float(w.world.get("inflation", 0.0))))
	UiKit.stat(g, Loc.t("world.rate"), Loc.pct(float(w.world.get("interest_rate", 0.0)), 2))
	UiKit.stat(g, Loc.t("world.oil"), Loc.num(float(w.world.get("oil_price_index", 1.0)) * 100.0, 0))
	UiKit.stat(g, Loc.t("world.stress"), Loc.num(float(w.world.get("risk_aversion", 0.0)) * 100.0, 0))
	var active: Array = w.active_world_events.map(func(e: Dictionary) -> String: return Loc.t("event.%s.title" % e["id"]))
	UiKit.stat(g, Loc.t("world.events"), ", ".join(active) if not active.is_empty() else "—")
	section(Loc.t("world.ranking"))
	var opt := UiKit.option(METRICS.map(func(m: String) -> String: return Loc.t("rank." + m)), _metric)
	opt.item_selected.connect(func(i: int) -> void:
		_metric = i
		refresh())
	body.add_child(opt)
	var m: String = METRICS[_metric]
	var ids: Array = w.country_order.duplicate()
	var val := func(id: String) -> float:
		var c := w.country(id)
		match m:
			"gdp": return c.gdp_usd_bn()
			"growth": return c.growth_yoy
			"gdp_pc": return c.gdp_per_capita_usd()
			"hdi": return c.hdi
			"inflation": return c.inflation
			"debt": return c.debt_ratio()
			"military": return c.military_strength
		return 0.0
	ids.sort_custom(func(a: String, b: String) -> bool: return val.call(a) > val.call(b))
	var rank := GridContainer.new()
	rank.columns = 3
	body.add_child(rank)
	var player_rank := ids.find(w.player_id) + 1
	for i in mini(20, ids.size()):
		var id: String = ids[i]
		var col := UiKit.ACCENT if id == w.player_id else UiKit.TEXT
		rank.add_child(UiKit.label(str(i + 1), 16, UiKit.MUTED))
		rank.add_child(UiKit.label(Loc.country_name(id), 16, col))
		rank.add_child(UiKit.label(_fmt(m, val.call(id)), 16, col))
	body.add_child(UiKit.label(Loc.t("world.your_rank", {"rank": player_rank, "total": ids.size()}), 17, UiKit.ACCENT))


func _fmt(m: String, v: float) -> String:
	match m:
		"gdp", "military":
			return Loc.usd_bn(v)
		"gdp_pc":
			return "US$ " + Loc.num(v, 0)
		"hdi":
			return Loc.num(v, 3)
	return Loc.pct(v)
