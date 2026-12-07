class_name SecurityPanel
extends GamePanel
## Public security (section 24): crime, organized crime, corruption, police,
## justice, trust; programs with duration and yearly cost.


func refresh() -> void:
	begin("nav.security", "sec.intro")
	var s: Dictionary = p().sectors["security"]
	var f := cards()
	for k in ["crime", "organized_crime", "corruption", "police", "judicial", "trust", "institutional_security"]:
		var bad_up: bool = k in ["crime", "organized_crime", "corruption"]
		f.add_child(UiKit.stat_card(Loc.t("sec." + k), Loc.pct(float(s.get(k, 0.0)), 0), 0.0, not bad_up, "", false))
	section(Loc.t("sec.programs"))
	for k in SecurityEngine.ACTIONS:
		var spec: Dictionary = SecurityEngine.ACTIONS[k]
		var row := UiKit.flow(8)
		body.add_child(row)
		var running: bool = s["actions"].has(k)
		var l := UiKit.label(Loc.t("sec.action." + k), 16, UiKit.ACCENT if running else UiKit.TEXT)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		row.add_child(UiKit.label(Loc.t("sec.cost_line", {"cost": Loc.pct(float(spec["cost"]), 2), "months": int(spec["months"])}), 15, UiKit.MUTED))
		var b := UiKit.button(Loc.t("sec.running", {"n": int(s["actions"][k]["months_left"])}) if running else Loc.t("sec.start"),
			func() -> void: act("sec.action", {"key": k}))
		b.disabled = running
		row.add_child(b)
