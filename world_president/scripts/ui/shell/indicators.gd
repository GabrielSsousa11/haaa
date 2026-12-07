class_name Indicators
extends RefCounted
## Read-only access to the headline indicators shown on the cabinet and the
## indicator pages. Values come straight from CountryState / ReportService;
## the trend is the change since the previous monthly record. Rounding is for
## display only.


static func value(c: CountryState, id: String) -> float:
	match id:
		"approval":
			return c.approval
		"gdp":
			return c.gdp_usd_bn()
		"growth":
			return c.growth_yoy
		"inflation":
			return c.inflation
		"unemployment":
			return c.unemployment
		"debt":
			return c.debt_ratio()
		"policy_rate":
			return c.policy_rate
		"balance":
			return c.primary_balance_ratio()
	return 0.0


static func history(c: CountryState, id: String) -> Array:
	return c.history.get(str(Routes.METRICS.get(id, {}).get("hist", id)), [])


## Change since the previous monthly record (0 when there is no history).
static func delta(c: CountryState, id: String) -> float:
	var h := history(c, id)
	if h.size() < 2:
		return 0.0
	return value(c, id) - float(h[h.size() - 2])


static func fmt(id: String, v: float) -> String:
	if id == "gdp":
		return Loc.money(v, "USD")
	if id in ["growth", "balance"]:
		return Loc.signed_pct(v)
	if id == "approval":
		return Loc.pct(v, 0)
	return Loc.pct(v)


## Exact value (shown on tap): full number for money, two decimals otherwise.
static func fmt_full(id: String, v: float) -> String:
	if id == "gdp":
		return Loc.money_full(v, "USD")
	return Loc.pct(v, 2)


static func fmt_delta(id: String, d: float) -> String:
	if id == "gdp":
		return ("+" if d >= 0.0 else "−") + Loc.money(absf(d), "USD")
	return Loc.pp(d)


## True when the change is visible at the displayed precision.
static func significant(id: String, d: float) -> bool:
	return absf(d) >= (0.5 if id == "gdp" else 0.0005)


static func good_up(id: String) -> bool:
	return bool(Routes.METRICS.get(id, {}).get("good_up", true))


static func card(c: CountryState, id: String, large := false) -> MetricCard:
	var v := value(c, id)
	var d := delta(c, id)
	if not significant(id, d):
		d = 0.0
	return MetricCard.new().setup(Loc.t("metric." + id), fmt(id, v), d, good_up(id), true,
		Loc.t("metric.vs_last_month", {"value": fmt_delta(id, d)}) if d != 0.0 else Loc.t("metric.stable"), large)


static func update_card(card_v: MetricCard, c: CountryState, id: String) -> void:
	var d := delta(c, id)
	if not significant(id, d):
		d = 0.0
	card_v.set_value(fmt(id, value(c, id)), d, Loc.t("metric.vs_last_month", {"value": fmt_delta(id, d)}) if d != 0.0 else Loc.t("metric.stable"))
