class_name ProjectionView
extends RefCounted
## Renders a ProjectionService result: central estimate, range, fiscal cost,
## approval odds and side effects.

const ROWS := [
	["gdp", "proj.gdp", true],
	["inflation", "proj.inflation", false],
	["unemployment", "proj.unemployment", false],
	["debt", "proj.debt", false],
	["primary_balance", "proj.primary_balance", true],
	["approval", "proj.approval", true],
]


static func _fmt(key: String, v: float) -> String:
	return Loc.signed_pct(v, 2) if key == "gdp" else Loc.pp(v, 2)


static func render(box: VBoxContainer, r: Dictionary) -> void:
	UiKit.clear(box)
	var card := UiKit.card()
	var v := UiKit.vbox(6)
	card.add_child(v)
	box.add_child(card)
	v.add_child(UiKit.label(Loc.t("proj.title", {"months": r["months"]}), 19, UiKit.ACCENT))
	v.add_child(UiKit.muted(Loc.t("proj.disclaimer"), 14))
	var g := GridContainer.new()
	g.columns = 3
	v.add_child(g)
	g.add_child(UiKit.label(Loc.t("proj.metric"), 15, UiKit.MUTED))
	g.add_child(UiKit.label(Loc.t("proj.central"), 15, UiKit.MUTED))
	g.add_child(UiKit.label(Loc.t("proj.range"), 15, UiKit.MUTED))
	var risks: Array[String] = []
	for row in ROWS:
		var key: String = row[0]
		var good_up: bool = row[2]
		var c := float(r["central"][key])
		var col := UiKit.TEXT
		if absf(c) > 0.0005:
			col = UiKit.GOOD if (c > 0.0) == good_up else UiKit.BAD
			if col == UiKit.BAD:
				risks.append(Loc.t(row[1]))
		g.add_child(UiKit.label(Loc.t(row[1]), 16))
		g.add_child(UiKit.label(_fmt(key, c), 16, col))
		g.add_child(UiKit.label("%s … %s" % [_fmt(key, float(r["low"][key])), _fmt(key, float(r["high"][key]))], 15, UiKit.MUTED))
	var cost := float(r["fiscal_cost_ratio"])
	v.add_child(UiKit.label(Loc.t("proj.fiscal_cost", {"value": Loc.pp(cost, 2)}), 16, UiKit.BAD if cost > 0.0005 else UiKit.GOOD))
	if r.get("decree", false):
		v.add_child(UiKit.label(Loc.t("proj.decree"), 16, UiKit.INFO))
	else:
		var prob := float(r["probability"])
		v.add_child(UiKit.label(Loc.t("proj.probability", {"value": Loc.pct(prob, 0)}), 16,
			UiKit.GOOD if prob > 0.6 else (UiKit.WARN if prob > 0.35 else UiKit.BAD)))
		v.add_child(UiKit.muted(Loc.t("proj.timing"), 14))
	if not risks.is_empty():
		v.add_child(UiKit.label(Loc.t("proj.side_effects", {"list": ", ".join(risks)}), 15, UiKit.WARN))
