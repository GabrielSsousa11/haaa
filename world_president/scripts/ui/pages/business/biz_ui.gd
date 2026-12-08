class_name BizUi
extends RefCounted
## Shared formatting for the WORLD BUSINESS and WORLD MARKET pages and news.
## Real companies always carry the data notice (estimated values, no
## association with the company) and every hypothetical event about them is
## labelled as a simulated scenario.


static func ownership_text(co: Dictionary) -> String:
	var own := str(co["ownership"])
	if float(co["state_share"]) > 0.0 and own != "state":
		return Loc.t("biz.own.%s" % own) + " · " + Loc.t("biz.state_share", {"value": Loc.pct(float(co["state_share"]), 0)})
	return Loc.t("biz.own.%s" % own)


static func status_badge(co: Dictionary) -> StatusBadge:
	var st := str(co["status"])
	var sev := "good" if st == "active" else ("warn" if st == "restructuring" else "bad")
	return StatusBadge.new().setup(Loc.t("biz.status." + st), sev)


static func kind_text(co: Dictionary) -> String:
	return Loc.t("biz.kind_real") if str(co.get("kind", "")) == "real" else Loc.t("biz.kind_fictional")


static func sector_name(sid: String) -> String:
	return Loc.t("bizsector." + sid)


static func row(co: Dictionary) -> Dictionary:
	var r := {"id": co["id"], "name": str(co["name"]) + (" ★" if co["kind"] == "real" else ""),
		"country": Loc.country_name(co["country"]), "sector": sector_name(co["sector"]), "rev": float(co["rev"]),
		"ni": float(co["ni"]), "emp": float(co["employees"]) * 1000.0, "state": float(co["state_share"])}
	if co["status"] != "active":
		r["_color"] = UiKit.BAD if co["status"] == "bankrupt" else UiKit.WARN
	return r


static func columns(with_country: bool = true) -> Array:
	var cols: Array = [{"key": "name", "title": Loc.t("biz.company")}]
	if with_country:
		cols.append({"key": "country", "title": Loc.t("biz.country")})
	cols.append({"key": "sector", "title": Loc.t("biz.sector")})
	cols.append({"key": "rev", "title": Loc.t("biz.revenue"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)})
	cols.append({"key": "ni", "title": Loc.t("biz.net_income"), "right": true, "format": func(v: float) -> String: return Loc.usd_bn(v)})
	cols.append({"key": "emp", "title": Loc.t("biz.employees"), "right": true, "format": func(v: float) -> String: return Loc.grouped(v)})
	return cols


static func index_name(key: String) -> String:
	if key == "WORLD":
		return Loc.t("market.index_world")
	return Loc.t("market.index_country", {"country": Loc.country_name(key)})


static func data_notice(co: Dictionary) -> String:
	if co["kind"] != "real":
		return Loc.t("biz.notice_fictional")
	var prov: Dictionary = co.get("prov", {})
	return Loc.t("biz.notice_real", {"fy": str(co.get("fy", "")), "cls": Loc.t("biz.cls." + str(prov.get("cls", "estimada"))),
		"q": Loc.pct(float(prov.get("q", 0.0)), 0)})


## Text of a business / market news item (formats the numbers it carries).
static func news_text(key: String, args: Dictionary) -> String:
	var a := args.duplicate()
	for k in ["invest", "amount", "recovered"]:
		if a.has(k):
			a[k] = Loc.usd_bn(float(a[k]))
	if a.has("jobs"):
		a["jobs"] = Loc.grouped(float(a["jobs"]))
	if a.has("target"):
		a["target"] = Loc.country_name(str(a["target"]))
	if a.has("index"):
		a["index"] = index_name(str(a["index"]))
	if a.has("sector") and str(a["sector"]) != "":
		a["sector"] = sector_name(str(a["sector"]))
	for k in ["change", "drawdown"]:
		if a.has(k):
			a[k] = Loc.num(float(a[k]), 1)
	if a.has("value") and key.begins_with("market."):
		a["value"] = Loc.num(float(a["value"]), 0)
	var s := Loc.t(key, a)
	if bool(args.get("simulated", false)):
		s += " " + Loc.t("biz.simulated_tag")
	return s


static func pct_signed(v: float) -> String:
	return Loc.signed_pct(v, 1)


## Weekly series to the monthly spacing used by EconomicChart.
static func monthly(hist: Array) -> Array:
	var out: Array = []
	var i := hist.size() - 1
	while i >= 0:
		out.push_front(float(hist[i]))
		i -= 4
	return out
