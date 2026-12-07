class_name MinistriesPanel
extends GamePanel
## Ministries: fictional ministers with competence, loyalty and scandal
## risk. Competence changes the efficiency of each area (0.7..1.3).

var _area := "economy"


func refresh() -> void:
	begin("nav.ministries", "min.intro")
	var c := p()
	var cab: Dictionary = c.sectors["ministers"]
	var rows: Array = []
	for area in MinistryEngine.MINISTRIES:
		var m: Dictionary = cab.get(area, {})
		rows.append({"area": area, "name": Loc.t("ministry." + area), "minister": str(m.get("name", "—")),
			"competence": float(m.get("competence", 0.0)), "loyalty": float(m.get("loyalty", 0.0)), "risk": float(m.get("scandal_risk", 0.0)),
			"months": float(m.get("months", 0))})
	var pct := func(v: float) -> String: return Loc.pct(v, 0)
	body.add_child(UiKit.table([
		{"key": "name", "title": Loc.t("min.area")}, {"key": "minister", "title": Loc.t("min.minister")},
		{"key": "competence", "title": Loc.t("min.competence"), "right": true, "format": pct},
		{"key": "loyalty", "title": Loc.t("min.loyalty"), "right": true, "format": pct},
		{"key": "risk", "title": Loc.t("min.risk"), "right": true, "format": pct},
		{"key": "months", "title": Loc.t("min.months"), "right": true, "format": func(v: float) -> String: return str(int(v))},
	], rows, func(r: Dictionary) -> void:
		_area = str(r["area"])
		refresh(), "", true))
	section(Loc.t("min.candidates", {"area": Loc.t("ministry." + _area)}))
	body.add_child(UiKit.muted(Loc.t("min.fictional"), 14))
	for cand in MinistryEngine.candidates(c, int(w().day_index / 30) * 31 + MinistryEngine.MINISTRIES.find(_area)):
		var row := UiKit.hbox(8)
		body.add_child(row)
		var l := UiKit.label("%s — %s %s · %s %s · %s %s" % [cand["name"], Loc.t("min.competence"), Loc.pct(float(cand["competence"]), 0),
			Loc.t("min.loyalty"), Loc.pct(float(cand["loyalty"]), 0), Loc.t("min.risk"), Loc.pct(float(cand["scandal_risk"]), 0)], 16)
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(l)
		row.add_child(UiKit.button(Loc.t("min.appoint"), func() -> void: act("minister.appoint", {"area": _area, "person": cand})))
