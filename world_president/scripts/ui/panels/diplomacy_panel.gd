class_name DiplomacyPanel
extends GamePanel
## Diplomacy (section 22): relations -100..100, actions with cooldowns and
## acceptance probabilities, treaties, sanctions and organizations (with
## entry rules and votes); the player may create fictional organizations.


func refresh() -> void:
	begin("nav.diplomacy", "dip.intro")
	var c := p()
	var d: Dictionary = w().globals["diplomacy"]
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("report.row.influence"), Loc.num(ReportService.metric(w(), c, "influence"), 1), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("dip.rank"), "#%d" % ReportService.rank_of(w(), "influence", c.id), 0.0, true, "", false))
	section(Loc.t("dip.bilateral"))
	target_picker()
	var t := target()
	var rel := w().relation(c.id, t)
	body.add_child(UiKit.label(Loc.t("dip.relation_with", {"country": Loc.country_name(t), "value": Loc.num(rel, 0)}), 18,
		UiKit.GOOD if rel > 20 else (UiKit.BAD if rel < -20 else UiKit.TEXT)))
	var flow := HFlowContainer.new()
	body.add_child(flow)
	for a in DiplomacyEngine.ACTIONS:
		var cd := DiplomacyEngine.cooldown_left(w(), c.id, t, a)
		var b := UiKit.button(Loc.t("dip.action." + a) + ("" if cd <= 0 else " (%d)" % cd), func() -> void:
			var params := {"action": a, "target": t}
			if a == "humanitarian_aid":
				params["amount"] = c.gdp_usd_bn() * 0.0005
			act("dip.act", params))
		b.disabled = cd > 0
		var kind := "trade_agreement" if a == "negotiate_trade" else ("defense_pact" if a == "form_alliance" else "")
		if kind != "":
			b.tooltip_text = Loc.t("dip.acceptance", {"value": Loc.pct(DiplomacyEngine.acceptance(w(), c.id, t, kind), 0)})
		flow.add_child(b)
	section(Loc.t("dip.treaties"))
	var shown := 0
	for tr in d["treaties"]:
		if c.id in tr["members"]:
			shown += 1
			var others: Array = tr["members"].filter(func(x: String) -> bool: return x != c.id)
			body.add_child(UiKit.label("%s — %s" % [Loc.t("treaty." + str(tr["type"])), ", ".join(others.map(func(x: String) -> String: return Loc.country_name(x)))], 16))
	if shown == 0:
		body.add_child(UiKit.empty_state(Loc.t("dip.no_treaties")))
	var sanc: Array = []
	for k in d["sanctions"]:
		var parts := str(k).split(">")
		if parts[0] == c.id or parts[1] == c.id:
			sanc.append(Loc.t("dip.sanction_line", {"from": Loc.country_name(parts[0]), "to": Loc.country_name(parts[1])}))
	if not sanc.is_empty():
		section(Loc.t("dip.sanctions"))
		body.add_child(UiKit.muted("\n".join(sanc), 15))
	section(Loc.t("dip.organizations"))
	var orgs: Array = SectorCatalog.ORGANIZATIONS.keys() + d["custom_orgs"].keys()
	var rows: Array = []
	for o in orgs:
		var mem := DiplomacyEngine.members(w(), str(o))
		rows.append({"id": o, "name": Loc.t("org." + str(o)) if Loc.has_key("org." + str(o)) else str(o), "members": float(mem.size()),
			"member": Loc.t("common.yes") if c.id in mem else Loc.t("common.no"),
			"_color": UiKit.ACCENT if c.id in mem else UiKit.TEXT})
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("dip.organization")},
		{"key": "members", "title": Loc.t("dip.members"), "right": true, "format": func(v: float) -> String: return str(int(v))},
		{"key": "member", "title": Loc.t("dip.is_member")},
	], rows, func(r: Dictionary) -> void:
		if str(r["member"]) == Loc.t("common.yes"):
			act("org.leave", {"org": r["id"]})
		else:
			act("org.join", {"org": r["id"]}), "members"))
	body.add_child(UiKit.muted(Loc.t("dip.org_hint"), 14))
	section(Loc.t("dip.create_org"))
	var name := LineEdit.new()
	name.placeholder_text = Loc.t("dip.org_name")
	name.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	body.add_child(name)
	var types := ["trade", "defense", "science", "climate"]
	var type_opt := UiKit.option(types.map(func(x: String) -> String: return Loc.t("dip.org_type." + x)))
	body.add_child(type_opt)
	body.add_child(UiKit.button(Loc.t("dip.create_invite"), func() -> void:
		var partners: Array = d["partners"].get(c.id, {}).keys()
		act("org.create", {"name": name.text, "type": types[type_opt.selected], "invited": partners.slice(0, 5)})))
