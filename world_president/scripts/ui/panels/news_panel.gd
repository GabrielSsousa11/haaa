class_name NewsPanel
extends GamePanel
## WORLD NEWS (section 31): news generated from match events, with
## categories, search by text, country filter and period. Fictional.

var _category := ""
var _query := ""
var _only_mine := false
var _period := -1


static func text_for(n: Dictionary) -> String:
	var args: Dictionary = n.get("args", {}).duplicate()
	for k in ["growth", "inflation", "unemployment", "debt", "approval", "share"]:
		if args.has(k):
			args[k] = Loc.pct(float(args[k]))
	if args.has("hdi"):
		args["hdi"] = Loc.num(float(args["hdi"]), 3)
	if args.has("resource"):
		args["resource"] = Loc.t("resource." + str(args["resource"]))
	if args.has("type"):
		args["type"] = Loc.t("infra." + str(args["type"]))
	if args.has("megaproject"):
		args["megaproject"] = Loc.t("mega.t." + str(args["megaproject"]))
	if args.has("why"):
		args["why"] = Loc.t("mega.risk." + str(args["why"]))
	if args.has("mstage"):
		args["mstage"] = Loc.t("mega.stage." + str(args["mstage"]))
	if args.has("tech"):
		args["tech"] = Loc.t("tech." + str(args["tech"]))
	if args.has("area"):
		args["area"] = Loc.t("ministry." + str(args["area"])) if str(args["area"]) != "" else ""
	if args.has("other"):
		args["other"] = Loc.country_name(str(args["other"]))
	if args.has("change_pct"):
		args["change_pct"] = Loc.num(float(args["change_pct"]), 1)
	var country := str(n.get("country", ""))
	args["country"] = Loc.country_name(country) if country != "" else ""
	var key := str(n.get("key", ""))
	var type := str(n.get("type", ""))
	if type in ["event", "foreign_event", "world_event"]:
		var id := key.substr(6) if key.begins_with("event.") else key
		var extra := ""
		if args.has("intensity_pct"):
			extra = " " + Loc.t("news.intensity", {"value": str(args["intensity_pct"]) + "%"})
		var where: String = (" — " + args["country"]) if (type == "foreign_event" or (type == "event" and country != "" and n.get("severity", "") == "info")) else ""
		return Loc.t("event.%s.title" % id, args) + where + ": " + Loc.t("event.%s.desc" % id, args) + extra
	if key.begins_with("event_end."):
		return Loc.t("news.event_ended", {"event": Loc.t("event.%s.title" % key.substr(10))})
	if key.begins_with("ai."):
		return Loc.t("news.ai_action", {"country": args["country"], "action": Loc.t("ai.action." + key.substr(3))})
	if type == "business" or type == "markets":
		return BizUi.news_text(key, args)
	if type in ["cabinet", "agenda", "legacy"]:
		# "area" was already translated above (translating twice showed the raw key).
		if str(args.get("cause", "")) != "":
			args["cause"] = Loc.t("cab.cause." + str(args["cause"]))
		if args.has("band"):
			args["band"] = Loc.t("legacy.band." + str(args["band"]))
		if type == "legacy" and args.has("id"):
			args["id"] = Loc.t("legacy.ach." + str(args["id"]))
		return Loc.t(key, args)
	return Loc.t(key, args)


func refresh() -> void:
	begin("nav.news", "news.disclaimer")
	var bar := UiKit.flow(8)
	body.add_child(bar)
	var search := LineEdit.new()
	search.placeholder_text = Loc.t("news.search")
	search.text = _query
	search.custom_minimum_size = Vector2(200, UiKit.TOUCH)
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.text_submitted.connect(func(t: String) -> void:
		_query = t
		refresh())
	bar.add_child(search)
	var cats: Array = [""] + NewsService.CATEGORIES
	var cat_opt := UiKit.option(cats.map(func(x: String) -> String: return Loc.t("news.cat.all") if x == "" else Loc.t("news.cat." + x)), cats.find(_category))
	cat_opt.item_selected.connect(func(i: int) -> void:
		_category = str(cats[i])
		refresh())
	bar.add_child(cat_opt)
	var periods := [-1, 30, 90, 365]
	var per_opt := UiKit.option(periods.map(func(x: int) -> String: return Loc.t("news.period.%d" % x)), periods.find(_period))
	per_opt.item_selected.connect(func(i: int) -> void:
		_period = int(periods[i])
		refresh())
	bar.add_child(per_opt)
	var mine := CheckBox.new()
	mine.text = Loc.t("news.only_mine")
	mine.button_pressed = _only_mine
	mine.toggled.connect(func(on: bool) -> void:
		_only_mine = on
		refresh())
	bar.add_child(mine)
	var q := _query.to_lower()
	var matcher := Callable()
	if q != "":
		matcher = func(n: Dictionary) -> bool: return text_for(n).to_lower().contains(q)
	var from := -1 if _period < 0 else w().day_index - _period
	var items := GameManager.search_news(_category, w().player_id if _only_mine else "", from, matcher)
	if items.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("news.empty")))
	for n in items.slice(0, 80):
		var card := UiKit.card()
		var v := UiKit.vbox(2)
		card.add_child(v)
		v.add_child(UiKit.label("%s · %s" % [Loc.date_text(int(n.get("day", 0))), Loc.t("news.cat." + str(n.get("category", "politics")))], 13, UiKit.MUTED))
		var l := UiKit.label(text_for(n), 16, UiKit.severity_color(str(n.get("severity", "info"))))
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		v.add_child(l)
		body.add_child(card)
