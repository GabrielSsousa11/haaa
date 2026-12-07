class_name PoliticsPanel
extends GamePanel
## Politics and elections (section 32): approval factors, segments, polls,
## campaign, promises, coalitions, last result and legislative record.


func refresh() -> void:
	begin("nav.politics", "pol.intro")
	var c := p()
	var k := ElectionEngine.campaign(c)
	var f := cards()
	f.add_child(UiKit.stat_card(Loc.t("ind.approval"), Loc.pct(c.approval, 0), PoliticalEngine.approval_target(c) - c.approval))
	f.add_child(UiKit.stat_card(Loc.t("pol.stability"), Loc.num(c.stability * 100.0, 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("pol.support"), Loc.pct(c.legislative_support, 0), 0.0, true, "", false))
	f.add_child(UiKit.stat_card(Loc.t("pol.protests"), Loc.num(c.protest_level * 100.0, 0), -c.protest_level))
	var g := grid()
	UiKit.stat(g, Loc.t("ind.government"), Loc.t("gov." + c.gov_system))
	UiKit.stat(g, Loc.t("ind.legislature"), Loc.t("leg." + c.legislature))
	UiKit.stat(g, Loc.t("pol.mode"), Loc.t("mode." + GameModes.mode(w())))
	if c.has_elections() and GameModes.rules(w())["player_elections"]:
		UiKit.stat(g, Loc.t("pol.next_election"), Loc.t("pol.months", {"n": c.months_to_election}))
		UiKit.stat(g, Loc.t("pol.terms"), "%d / %s" % [int(k.get("terms_served", 0)), str(k.get("term_limit", 0)) if int(k.get("term_limit", 0)) > 0 else "∞"])
	else:
		UiKit.stat(g, Loc.t("pol.next_election"), Loc.t("pol.no_elections"))
	body.add_child(UiKit.muted(Loc.t("pol.system_note." + c.gov_system), 15))
	section(Loc.t("pol.drivers"))
	body.add_child(UiKit.muted(Loc.t("pol.formula"), 14))
	var fac := ElectionEngine.factors(c)
	var d := grid(4)
	for key in fac:
		var v := float(fac[key])
		UiKit.stat(d, Loc.t("factor." + str(key)), Loc.pp(v, 1), UiKit.GOOD if v > 0.002 else (UiKit.BAD if v < -0.002 else UiKit.TEXT))
	_polls(k)
	_campaign(c, k)
	_coalition(k)
	_bills()


func _polls(k: Dictionary) -> void:
	var polls: Array = k.get("polls", [])
	if polls.is_empty():
		return
	section(Loc.t("pol.polls"))
	var vals: Array = polls.map(func(x: Dictionary) -> float: return float(x["incumbent"]))
	var chart := LineChart.new()
	chart.custom_minimum_size = Vector2(0, 140)
	chart.set_data(vals, Loc.t("pol.poll_chart"), UiKit.ACCENT, 0.5)
	body.add_child(chart)
	var last: Dictionary = polls[-1]
	body.add_child(UiKit.muted(Loc.t("pol.poll_line", {"share": Loc.pct(float(last["incumbent"]), 0), "margin": Loc.pp(float(last["margin"]), 1),
		"sample": Loc.grouped(float(last["sample"]))}), 15))
	var res: Dictionary = k.get("last_result", {})
	if not res.is_empty():
		var parts: Array = []
		for name in res["ranking"]:
			parts.append("%s %s" % [Loc.t("pol.you") if name == "incumbent" else str(name), Loc.pct(float(res["shares"][name]), 1)])
		body.add_child(UiKit.label(Loc.t("pol.last_result", {"round": int(res["round"]), "result": " · ".join(parts),
			"turnout": Loc.pct(float(res.get("turnout", 0.0)), 0)}), 16))


func _campaign(c: CountryState, k: Dictionary) -> void:
	if not c.has_elections() or c.months_to_election > 12:
		return
	section(Loc.t("pol.campaign", {"n": ElectionEngine.MAX_CAMPAIGN_ACTIONS - int(k.get("actions_used", 0))}))
	var segs: Array = c.sectors["society"]["segments"].keys()
	var seg_opt := UiKit.option(segs.map(func(x: String) -> String: return Loc.t("segment." + x)))
	body.add_child(seg_opt)
	var flow := HFlowContainer.new()
	body.add_child(flow)
	for kind in ElectionEngine.CAMPAIGN_ACTIONS:
		flow.add_child(UiKit.button(Loc.t("campaign." + kind), func() -> void:
			show_result(GameManager.campaign_action(kind, segs[seg_opt.selected]))))
	section(Loc.t("pol.promises"))
	var made: Array = k.get("promises", []).map(func(x: Dictionary) -> String: return str(x["id"]))
	var flow2 := HFlowContainer.new()
	body.add_child(flow2)
	for pid in ElectionEngine.PROMISES:
		var b := UiKit.button(Loc.t("promise." + pid), func() -> void: show_result(GameManager.make_promise(pid)))
		b.disabled = pid in made
		flow2.add_child(b)
	if not made.is_empty():
		body.add_child(UiKit.muted(Loc.t("pol.promise_balance", {"value": Loc.num(ElectionEngine.promise_balance(c), 1)}), 15))


func _coalition(k: Dictionary) -> void:
	var parties: Array = k.get("parties", [])
	if parties.is_empty():
		return
	section(Loc.t("pol.coalition"))
	for party in parties:
		if str(party["name"]) == "gov":
			body.add_child(UiKit.label(Loc.t("pol.gov_party", {"seats": Loc.pct(float(party["seats"]), 0)}), 16, UiKit.ACCENT))
			continue
		var row := UiKit.flow(8)
		body.add_child(row)
		var l := UiKit.label("%s — %s" % [party["name"], Loc.pct(float(party["seats"]), 0)], 16, UiKit.GOOD if party["in_coalition"] else UiKit.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		var b := UiKit.button(Loc.t("pol.invite"), func() -> void: show_result(GameManager.invite_party(str(party["id"]))))
		b.disabled = bool(party["in_coalition"])
		row.add_child(b)


func _bills() -> void:
	section(Loc.t("pol.bills"))
	var shown := 0
	for i in range(w().bills.size() - 1, -1, -1):
		var b: Dictionary = w().bills[i]
		if str(b["country"]) != w().player_id:
			continue
		var status := str(b["status"])
		var col := UiKit.GOOD if status in ["approved", "decreed"] else (UiKit.BAD if status == "rejected" else UiKit.WARN)
		body.add_child(UiKit.label("%s — %s (%s %s)" % [str(b["title"]), Loc.t("bill.status." + status), Loc.t("pol.odds"), Loc.pct(float(b["probability"]), 0)], 16, col))
		shown += 1
		if shown >= 12:
			break
	if shown == 0:
		body.add_child(UiKit.empty_state(Loc.t("pol.no_bills")))
