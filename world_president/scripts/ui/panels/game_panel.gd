class_name GamePanel
extends ScrollContainer
## Base of the dashboard panels. Subclasses rebuild their content in refresh();
## they read state and call GameManager, never engine internals that mutate.
## Helpers keep every screen consistent: sections, stat cards, tables,
## formatted values and actions with visible feedback.

## Asks the shell to open another page (route id), e.g. a dedicated editor.
signal navigate_to(route: String)

var body: VBoxContainer
var _feedback: Label
## The shell's PageHeader already shows the title (Presidential Experience 2.0).
var show_title := true


func _init() -> void:
	# Layouts wrap and reflow instead of scrolling sideways (no involuntary
	# horizontal scroll on phones).
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	UiKit.touch_friendly(self)
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var margin := MarginContainer.new()
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for side in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, UiTokens.PAGE_MARGIN)
	margin.add_theme_constant_override("margin_top", 4)
	margin.add_theme_constant_override("margin_bottom", UiTokens.PAGE_MARGIN * 2)
	add_child(margin)
	body = UiKit.vbox(UiTokens.GAP + 2)
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(body)


func refresh() -> void:
	pass


## Rebuild after a simulation update without jumping back to the top.
func refresh_in_place() -> void:
	var v := scroll_vertical
	refresh()
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if is_inside_tree():
		scroll_vertical = v


## Called by the dashboard when the panel becomes visible.
func open() -> void:
	refresh()


func begin(title_key: String, intro_key: String = "") -> void:
	UiKit.clear(body)
	if show_title:
		body.add_child(UiKit.title(Loc.t(title_key)))
	if intro_key != "" and UiSettings.tips:
		body.add_child(UiKit.muted(Loc.t(intro_key), UiTokens.SECONDARY))
	_feedback = UiKit.label("", UiTokens.BODY, UiKit.INFO)
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(_feedback)
	_feedback.visible = false


func section(text: String) -> void:
	body.add_child(UiKit.section_header(text))


## Grid of label/value pairs. On phones it never exceeds 2 columns (one
## label/value pair per row when the caller asked for 2 pairs or more).
func grid(columns: int = 2) -> GridContainer:
	var g := GridContainer.new()
	g.columns = mini(columns, 2) if UiKit.is_compact() else columns
	g.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(g)
	return g


## Row of stat cards that wraps on narrow screens.
func cards() -> HFlowContainer:
	var f := HFlowContainer.new()
	f.add_theme_constant_override("h_separation", 8)
	f.add_theme_constant_override("v_separation", 8)
	f.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(f)
	return f


func p() -> CountryState:
	return GameManager.player()


func w() -> WorldState:
	return GameManager.world


static func fmt(v: float, unit: String) -> String:
	match unit:
		"pct":
			return Loc.pct(v)
		"usd_bn":
			return Loc.usd_bn(v)
		"usd":
			return "US$ " + Loc.grouped(v)
		"count":
			return Loc.grouped(v)
		"years":
			return Loc.num(v, 1) + " " + Loc.t("unit.years")
		"mt":
			return Loc.grouped(v) + " Mt"
		"celsius":
			return "+" + Loc.num(v, 2) + " °C"
		"twh":
			return Loc.grouped(v) + " TWh"
		"gw":
			return Loc.num(v, 1) + " GW"
	return Loc.num(v, 2)


## Large card that opens another page of the shell.
func nav_card(icon_name: String, route: String, title_text: String, desc: String = "") -> NavigationCard:
	var n := NavigationCard.new().setup(icon_name, title_text, desc)
	n.pressed.connect(func() -> void: navigate_to.emit(route))
	body.add_child(n)
	return n


## Asks before running cb (important decisions); time is held meanwhile.
func confirm(title_text: String, text: String, ok_text: String, cb: Callable) -> void:
	ConfirmSheet.ask(get_tree().current_scene, title_text, text, ok_text, cb)


## Performs a sector action and shows the outcome.
func act(action: String, params: Dictionary) -> Dictionary:
	var r := GameManager.act(action, params)
	show_result(r)
	return r


func show_result(r: Dictionary) -> void:
	if _feedback == null:
		return
	var txt := UiKit.result_text(r)
	if r.get("ok", false) and r.has("cost") and absf(float(r["cost"])) > 1e-6:
		txt += " · " + Loc.t("common.cost", {"value": Loc.usd_bn(float(r["cost"]))})
	if r.has("accepted"):
		txt += " · " + Loc.t("common.accepted" if r["accepted"] else "common.refused")
	_feedback.text = txt
	_feedback.add_theme_color_override("font_color", UiKit.GOOD if r.get("ok", false) else UiKit.BAD)
	_feedback.visible = true
	call_deferred("refresh_keep_feedback", txt, r.get("ok", false))


func refresh_keep_feedback(txt: String, ok: bool) -> void:
	refresh()
	if _feedback != null:
		_feedback.text = txt
		_feedback.add_theme_color_override("font_color", UiKit.GOOD if ok else UiKit.BAD)
		_feedback.visible = true


## Option button + button that runs cb(selected_key).
func choice_action(keys: Array, label_fn: Callable, button_key: String, cb: Callable, parent: Control = null) -> OptionButton:
	var row := UiKit.hbox(8)
	(parent if parent != null else body).add_child(row)
	var opt := UiKit.option(keys.map(label_fn))
	opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(opt)
	row.add_child(UiKit.button(Loc.t(button_key), func() -> void:
		if keys.size() > 0:
			cb.call(keys[opt.selected])))
	return opt


## Infrastructure builder: type, units, funding, live quote (cost, months,
## jobs, maintenance) and start button. extra(type) adds params (source...).
func build_row(types: Array, extra: Callable = Callable()) -> void:
	var box := UiKit.card()
	body.add_child(box)
	var v := UiKit.vbox(6)
	box.add_child(v)
	var type_opt := UiKit.option(types.map(func(t: String) -> String: return Loc.t("infra." + t)))
	v.add_child(type_opt)
	var units := UiKit.slider_row(v, Loc.t("infra.units"), 1, 200, 1, 5, func(x: float) -> String: return str(int(x)))
	var fund_keys := ["public", "ppp", "foreign"]
	var fund := UiKit.option(fund_keys.map(func(x: String) -> String: return Loc.t("infra.funding." + x)))
	v.add_child(fund)
	var quote := UiKit.label("", 15, UiKit.MUTED)
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(quote)
	var params := func() -> Dictionary:
		var d := {"type": types[type_opt.selected], "units": units.value, "funding": fund_keys[fund.selected]}
		if extra.is_valid():
			d.merge(extra.call(types[type_opt.selected]), true)
		return d
	var update := func() -> void:
		var d: Dictionary = params.call()
		var q := InfrastructureEngine.quote(p(), str(d["type"]), d, w().globals)
		if q.get("ok", false):
			quote.text = Loc.t("infra.quote", {"cost": Loc.usd_bn(float(q["cost"])), "months": int(q["months"]),
				"expected": int(q["expected_months"]), "overrun": Loc.pct(float(q["expected_overrun"]), 0),
				"jobs": Loc.grouped(float(q["jobs"]) * 1000.0), "maint": Loc.usd_bn(float(q["maintenance"]))})
		else:
			quote.text = Loc.t(str(q.get("error", "common.error")))
	units.value_changed.connect(func(_x: float) -> void: update.call())
	type_opt.item_selected.connect(func(_i: int) -> void: update.call())
	fund.item_selected.connect(func(_i: int) -> void: update.call())
	update.call()
	v.add_child(UiKit.primary_button(Loc.t("infra.start"), func() -> void: act("infra.start", params.call())))


## Active projects of the given types (all when empty).
func project_list(types: Array = []) -> void:
	var projects: Array = p().sectors["infra"]["projects"]
	var shown := 0
	for pr in projects:
		if not types.is_empty() and not str(pr["type"]) in types:
			continue
		shown += 1
		var row := UiKit.flow(8)
		body.add_child(row)
		var bar := ProgressBar.new()
		bar.min_value = 0.0
		bar.max_value = 1.0
		bar.value = float(pr["progress"])
		bar.custom_minimum_size = Vector2(140, 22)
		bar.show_percentage = false
		row.add_child(UiKit.label("%s ×%s" % [Loc.t("infra." + str(pr["type"])), Loc.num(float(pr["units"]), 0)], 16))
		row.add_child(bar)
		var extra := ""
		if int(pr["delays"]) > 0:
			extra += " · " + Loc.t("infra.delays", {"n": int(pr["delays"])})
		if float(pr["overrun"]) > 0.0:
			extra += " · " + Loc.t("infra.overrun", {"value": Loc.pct(float(pr["overrun"]), 0)})
		row.add_child(UiKit.label(Loc.pct(float(pr["progress"]), 0) + extra, 15, UiKit.MUTED))
		row.add_child(UiKit.button(Loc.t("infra.cancel"), func() -> void: act("infra.cancel", {"id": pr["id"]})))
	if shown == 0:
		body.add_child(UiKit.empty_state(Loc.t("infra.no_projects")))


## Country picker: a large flag + name button that opens a searchable list
## (CountrySelector); keeps GameManager.selected_country.
func target_picker(parent: Control = null) -> CountrySelector:
	var ids: Array = w().country_order.filter(func(x: String) -> bool: return x != w().player_id)
	var cur := GameManager.selected_country
	if cur == "" or cur == w().player_id or not cur in ids:
		var partners: Dictionary = w().globals["diplomacy"]["partners"].get(w().player_id, {})
		cur = str(partners.keys()[0]) if not partners.is_empty() else str(ids[0])
		GameManager.selected_country = cur
	var sel := CountrySelector.new().setup(ids, cur)
	sel.country_chosen.connect(func(id: String) -> void:
		GameManager.selected_country = id
		refresh())
	(parent if parent != null else body).add_child(sel)
	return sel


func target() -> String:
	return GameManager.selected_country
