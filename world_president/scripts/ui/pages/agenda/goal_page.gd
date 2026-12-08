class_name GoalPage
extends ShellPage
## One goal (route goal:<id>): indicator, start, current value and target,
## progress (shown 0–100%, raw value kept), deadline, risk of missing it,
## owner, authorised budget, promise, justification, history and revisions
## (the original promise is never erased). Revision form (10.9).

var goal_id := ""


func setup(id: String) -> GoalPage:
	goal_id = id
	return self


# --- Shared helpers ---------------------------------------------------------------------------
static func goal_title(gl: Dictionary) -> String:
	var t := str(gl.get("title", ""))
	return t if t != "" else Loc.t("indic." + str(gl["indicator"]))


## A value of the goal's indicator in its unit ("level" as an index, start = 100).
static func val(gl: Dictionary, v: float) -> String:
	match str(gl["unit"]):
		"rate":
			return Loc.pct(v, 1)
		"level":
			return Loc.num(v / maxf(absf(float(gl["initial"])), 1e-12) * 100.0, 1)
		"index":
			return Loc.num(v, 2)
		"gini":
			return Loc.num(v, 3)
		"count":
			return Loc.grouped(v)
	return Loc.num(v, 2)


static func current(c: CountryState, gl: Dictionary) -> float:
	var h: Array = gl["history"]
	return float(h[-1][1]) if not h.is_empty() else float(gl["initial"])


static func status_sev(st: String) -> String:
	match st:
		"achieved", "on_track":
			return "good"
		"at_risk", "partial", "revised":
			return "warn"
		"late", "failed":
			return "bad"
	return "info"


static func owner_text(gl: Dictionary) -> String:
	var o := str(gl["owner"])
	return Loc.t("goal.owner_president") if o == "president" else Loc.t("ministry." + o)


static func months_left(gl: Dictionary, day: int) -> int:
	return int(gl["deadline_month"]) - GoalEngine.month_index(day)


## Card with a progress bar (10.11).
static func goal_card(page: ShellPage, c: CountryState, gl: Dictionary) -> Control:
	var card := TapCard.new()
	var v := UiKit.vbox(4)
	card.add_child(v)
	var top := UiKit.hbox(8)
	v.add_child(top)
	var t := UiKit.label(goal_title(gl), UiTokens.BODY, UiKit.TEXT, "semibold")
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	top.add_child(t)
	top.add_child(StatusBadge.new().setup(Loc.t("goal.st." + str(gl["status"])), status_sev(str(gl["status"]))))
	var now := current(c, gl)
	var shown := GoalEngine.progress_shown(gl, now)
	var cap := Loc.t("goal.card_line", {"owner": owner_text(gl), "now": val(gl, now), "target": val(gl, float(gl["target"])),
		"left": maxi(months_left(gl, page.w().day_index), 0)})
	if str(gl["kind"]) == "maintain":
		cap = Loc.t("goal.card_line_maintain", {"owner": owner_text(gl), "bound": val(gl, float(gl["target"])),
			"ok": int(gl["compliance"][0]), "total": int(gl["compliance"][1])})
	v.add_child(ProgressMeter.new().setup(cap + " · " + Loc.pct(shown, 0), shown, UiKit.severity_color(status_sev(str(gl["status"])))))
	if bool(gl["promise"]):
		v.add_child(UiKit.label(Loc.t("goal.public_promise"), UiTokens.MIN_TEXT, UiKit.ACCENT))
	card.pressed.connect(page.go.bind("goal:" + str(gl["id"])))
	return card


# --- Page -------------------------------------------------------------------------------------
func build() -> void:
	var c := p()
	var gl := GoalEngine.goal(c, goal_id)
	if gl.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("goal.none")))
		return
	var day := w().day_index
	var month := GoalEngine.month_index(day)
	body.add_child(UiKit.label(goal_title(gl), UiTokens.CARD_TITLE, UiKit.TEXT, "semibold"))
	var row := UiKit.flow(8)
	body.add_child(row)
	row.add_child(StatusBadge.new().setup(Loc.t("goal.st." + str(gl["status"])), status_sev(str(gl["status"]))))
	row.add_child(StatusBadge.new().setup(Loc.t("goal.diff." + str(gl["difficulty"])), "info"))
	row.add_child(StatusBadge.new().setup(Loc.t("goal.prio." + str(gl["priority"])), "info"))
	if bool(gl["promise"]):
		row.add_child(StatusBadge.new().setup(Loc.t("goal.public_promise"), "warn"))
	if bool(gl.get("revision_requested", false)):
		body.add_child(AlertCard.new().setup("warn", Loc.t("goal.revision_requested"), Loc.t("goal.revision_requested_desc")))
	var now := current(c, gl)
	var raw := GoalEngine.progress_raw(gl, now)
	var g := card_grid(140)
	body.add_child(g)
	if str(gl["kind"]) == "maintain":
		g.add_child(MetricCard.new().setup(Loc.t("goal.bound_" + str(gl["bound"])), val(gl, float(gl["target"])), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("goal.compliance"), Loc.pct(raw, 0), 0.0, true, false,
			Loc.t("goal.months_ok", {"ok": int(gl["compliance"][0]), "total": int(gl["compliance"][1])})))
	else:
		g.add_child(MetricCard.new().setup(Loc.t("goal.initial"), val(gl, float(gl["initial"])), 0.0, true, false))
		g.add_child(MetricCard.new().setup(Loc.t("goal.target"), val(gl, float(gl["target"])), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("goal.current"), val(gl, now), 0.0, true, false))
	g.add_child(MetricCard.new().setup(Loc.t("goal.risk"), Loc.pct(GoalEngine.risk(gl, month), 0), 0.0, false, false))
	body.add_child(ProgressMeter.new().setup(Loc.t("goal.progress", {"value": Loc.pct(clampf(raw, 0.0, 1.0), 0)}), clampf(raw, 0.0, 1.0),
		UiKit.severity_color(status_sev(str(gl["status"])))))
	if raw > 1.0 and str(gl["kind"]) == "change":
		body.add_child(UiKit.muted(Loc.t("goal.exceeded", {"value": Loc.pct(raw, 0)})))
	elif raw < 0.0:
		body.add_child(UiKit.muted(Loc.t("goal.worse")))
	if str(gl["unit"]) == "level":
		body.add_child(UiKit.paragraph(Loc.t("goal.level_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
	var dl := GoalEngine.month_index(day)
	body.add_child(UiKit.label(Loc.t("goal.deadline", {"left": maxi(int(gl["deadline_month"]) - dl, 0), "date": _month_text(int(gl["deadline_month"]))}),
		UiTokens.SECONDARY, UiKit.TEXT))
	# Owner and budget.
	var o := str(gl["owner"])
	if o != "president":
		var m := CabinetEngine.minister(c, o)
		var n := NavigationCard.new().setup("government", Loc.t("goal.responsible", {"name": str(m.get("name", "")), "area": Loc.t("ministry." + o)}), Loc.t("cab.open_minister"))
		n.pressed.connect(go.bind("minister:" + o))
		body.add_child(n)
	else:
		body.add_child(UiKit.label(Loc.t("goal.responsible_president"), UiTokens.SECONDARY, UiKit.MUTED))
	if float(gl["budget"]) > 0.0:
		body.add_child(UiKit.label(Loc.t("goal.budget", {"value": Loc.pct(float(gl["budget"]), 2), "usd": Loc.usd_bn(float(gl["budget"]) * c.gdp_usd_bn())}),
			UiTokens.SECONDARY, UiKit.TEXT))
	if str(gl["justification"]) != "":
		body.add_child(UiKit.paragraph(Loc.t("goal.justification") + ": " + str(gl["justification"]), UiTokens.SECONDARY, UiKit.MUTED))
	# History chart (value vs target).
	var h: Array = gl["history"]
	if h.size() >= 2:
		var vals: Array = h.map(func(x: Array) -> float: return float(x[1]))
		var tgt: Array = h.map(func(_x: Array) -> float: return float(gl["target"]))
		var unit := "pct" if str(gl["unit"]) == "rate" else "num"
		body.add_child(CompareChart.new().setup(Loc.t("indic." + str(gl["indicator"])), tgt, vals, unit, Loc.t("goal.target"), Loc.t("goal.current")))
	# Revisions: original kept.
	var revs: Array = gl["revisions"]
	if not revs.is_empty():
		body.add_child(UiKit.section_header(Loc.t("goal.revisions")))
		body.add_child(UiKit.label(Loc.t("goal.original", {"target": val(gl, float(gl["original"]["target"])), "date": _month_text(int(gl["original"]["deadline_month"]))}),
			UiTokens.SECONDARY, UiKit.ACCENT))
		for r in revs:
			body.add_child(UiKit.paragraph(Loc.t("goal.revision_line", {"date": Loc.date_text(int(r["day"])), "from": val(gl, float(r["from_target"])),
				"to": val(gl, float(r["to_target"])), "deadline": _month_text(int(r["to_deadline"])),
				"why": str(r["justification"]) if str(r["justification"]) != "" else Loc.t("goal.no_reason")}), UiTokens.SECONDARY, UiKit.TEXT))
	if str(gl["status"]) in GoalEngine.OPEN:
		var b := UiKit.button(Loc.t("goal.revise"), _revise_sheet)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		body.add_child(b)


static func _month_text(mi: int) -> String:
	return "%s %d" % [Loc.t("month.%d" % (mi % 12 + 1)).to_lower(), int(mi / 12)]


func _revise_sheet() -> void:
	var c := p()
	var gl := GoalEngine.goal(c, goal_id)
	var s := ActionSheet.open_on(get_tree().current_scene, Loc.t("goal.revise"))
	s.content.add_child(UiKit.paragraph(Loc.t("goal.revise_note"), UiTokens.SECONDARY, UiKit.MUTED))
	var state := {"target": float(gl["target"]), "months": 0, "budget": float(gl["budget"])}
	var stp := GoalEditorPage.target_stepper(gl["indicator"], float(gl["initial"]), float(gl["target"]), func(v: float) -> void: state["target"] = v)
	s.content.add_child(stp)
	var ms := PolicyStepper.new().setup(Loc.t("goal.extra_months"), -12, 24, 3, 0, func(v: float) -> String: return Loc.t("forecast.h", {"n": int(v)}))
	ms.value_changed.connect(func(v: float) -> void: state["months"] = int(v))
	s.content.add_child(ms)
	if str(gl["owner"]) != "president":
		var bs := PolicyStepper.new().setup(Loc.t("goal.budget_title"), 0.0, 0.01, 0.0005, float(gl["budget"]), func(v: float) -> String: return Loc.pct(v, 2))
		bs.value_changed.connect(func(v: float) -> void: state["budget"] = v)
		s.content.add_child(bs)
	var why := LineEdit.new()
	why.placeholder_text = Loc.t("goal.justification_ph")
	why.custom_minimum_size = Vector2(0, UiKit.TOUCH)
	s.content.add_child(why)
	var ok := UiKit.primary_button(Loc.t("goal.revise"), func() -> void:
		var r := GoalEngine.revise(p(), goal_id, float(state["target"]), int(state["months"]), float(state["budget"]), why.text, w().day_index)
		s.dismiss()
		EventBus.notification_posted.emit({"type": "agenda", "key": "goal.revised" if r.get("ok", false) else str(r.get("error", "")),
			"country": w().player_id, "severity": "info" if r.get("ok", false) else "bad", "args": {"cost": Loc.pct(float(r.get("credibility_cost", 0.0)), 0)}})
		update())
	ok.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(ok)
