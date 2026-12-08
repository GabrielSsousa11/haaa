class_name BizHistoryPage
extends ShellPage
## History of business decisions of the government (state companies,
## proposals) and the latest business news of the country.


func build() -> void:
	var world := w()
	var biz := BusinessEngine.ensure(world)
	body.add_child(UiKit.section_header(Loc.t("biz.gov_actions")))
	var entries: Array = biz.get("log", [])
	var n := 0
	for i in range(entries.size() - 1, -1, -1):
		var e: Dictionary = entries[i]
		var co := BusinessEngine.company(world, e["company"])
		if co.is_empty() or co["country"] != world.player_id:
			continue
		var dt := SimCalendar.date_of(int(e["day"]))
		body.add_child(UiKit.label("%02d/%d · %s — %s %s" % [int(dt["month"]), int(dt["year"]), co["name"], Loc.t("biz.act." + str(e["action"])),
			Loc.usd_bn(float(e["value"])) if str(e["action"]) in ["inject", "nationalize", "privatize", "modernize", "expand"] else ""], UiTokens.SECONDARY, UiKit.TEXT))
		n += 1
		if n >= 40:
			break
	if n == 0:
		body.add_child(UiKit.muted(Loc.t("biz.no_actions")))
	body.add_child(UiKit.section_header(Loc.t("biz.recent_news")))
	var count := 0
	var news: Array = world.news
	for i in range(news.size() - 1, -1, -1):
		var it: Dictionary = news[i]
		if str(it.get("type", "")) != "business" or str(it.get("country", "")) != world.player_id:
			continue
		body.add_child(UiKit.label(NewsPanel.text_for(it), UiTokens.SECONDARY, UiKit.severity_color(str(it.get("severity", "info")))))
		count += 1
		if count >= 30:
			break
	if count == 0:
		body.add_child(UiKit.muted(Loc.t("biz.no_news")))
