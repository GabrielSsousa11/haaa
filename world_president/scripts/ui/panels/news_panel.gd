class_name NewsPanel
extends GamePanel
## News feed and reports (newest first).


static func text_for(n: Dictionary) -> String:
	var args: Dictionary = n.get("args", {}).duplicate()
	for k in ["growth", "inflation", "unemployment", "debt"]:
		if args.has(k):
			args[k] = Loc.pct(float(args[k]))
	if args.has("hdi"):
		args["hdi"] = Loc.num(float(args["hdi"]), 3)
	var country := str(n.get("country", ""))
	args["country"] = Loc.country_name(country) if country != "" else ""
	var key := str(n.get("key", ""))
	var type := str(n.get("type", ""))
	if type in ["event", "foreign_event"]:
		return Loc.t("event.%s.title" % key, args) + (" — " + args["country"] if type == "foreign_event" else "") + ": " + Loc.t("event.%s.desc" % key, args)
	if type == "world_event":
		return Loc.t("event.%s.title" % key, args) + ": " + Loc.t("event.%s.desc" % key, args)
	return Loc.t(key, args)


func refresh() -> void:
	UiKit.clear(body)
	var w := GameManager.world
	section(Loc.t("news.title"))
	if w.news.is_empty():
		body.add_child(UiKit.muted(Loc.t("news.empty")))
	for i in range(w.news.size() - 1, maxi(-1, w.news.size() - 61), -1):
		var n: Dictionary = w.news[i]
		var card := UiKit.card()
		var v := UiKit.vbox(2)
		card.add_child(v)
		v.add_child(UiKit.label(Loc.date_text(int(n.get("day", 0))), 13, UiKit.MUTED))
		var l := UiKit.label(text_for(n), 16, UiKit.severity_color(str(n.get("severity", "info"))))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		body.add_child(card)
