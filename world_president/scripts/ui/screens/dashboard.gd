extends Control
## Presidential Experience 2.0 shell (portrait-first, works in landscape).
## Top bar: flag, country, date, pause/continue, speed, settings. Under it the
## page header (back, title, favourite, search), the current page and the
## persistent bottom navigation (Início, Mapa, Notícias, Assessor, Mais).
## Pages are created on first use and cached, so scroll positions and filters
## are kept; a back stack makes "back" (button, Android back, Esc) consistent.
## Simulation updates only refresh the visible page, in place when possible.

## Kept for tools/tests: every existing screen, grouped as before.
const NAV := [
	{"cat": "government", "items": ["home", "cabinet", "politics", "ministries", "laws"]},
	{"cat": "economy", "items": ["economy", "budget", "central_bank", "trade", "industry", "resources", "energy", "infrastructure"]},
	{"cat": "society", "items": ["society", "health", "education", "technology", "environment"]},
	{"cat": "world", "items": ["map", "world", "diplomacy", "defense", "security", "intelligence", "news"]},
	{"cat": "analysis", "items": ["rankings", "reports", "diagnostics"]},
	{"cat": "system", "items": ["settings", "help"]},
]
const MAX_CACHED := 14

## Navigation survives a scene reload (theme, language or size change), so the
## player returns to the same page without restarting the match.
static var saved_stack: Array = []

var _top_flag: TextureRect
var _top_name: Label
var _date: Label
var _pause_btn: Button
var _speed_btn: Button
var _header: PageHeader
var _fav_btn: Button
var _host: MarginContainer
var _nav: BottomNavigation
var _toasts: VBoxContainer
var _pages := {}
var _lru: Array = []
var _stack: Array = []
var _current := ""
var _current_page: ShellPage
var _auto_paused_speed := -1
var _root: VBoxContainer
var _last_speed := 1


func _ready() -> void:
	UiSettings.ensure_loaded()
	UiSettings.apply_window_scale(get_tree())
	theme = UiKit.theme()
	if not GameManager.has_game():
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn")
		return
	var bg := ColorRect.new()
	bg.color = UiKit.BG
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var root := VBoxContainer.new()
	_root = root
	root.add_theme_constant_override("separation", 0)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(root)
	root.add_child(_build_top_bar())
	var hm := MarginContainer.new()
	hm.add_theme_constant_override("margin_left", 8)
	hm.add_theme_constant_override("margin_right", 8)
	hm.add_theme_constant_override("margin_top", 6)
	root.add_child(hm)
	_header = PageHeader.new().setup("", "", true)
	_header.back_pressed.connect(back)
	hm.add_child(_header)
	_fav_btn = UiKit.icon_button("star", Loc.t("shell.favorite"), _toggle_favorite)
	_header.actions.add_child(_fav_btn)
	_header.actions.add_child(UiKit.icon_button("search", Loc.t("shell.search"), _open_search))
	_host = MarginContainer.new()
	_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(_host)
	_nav = BottomNavigation.new()
	_nav.tab_selected.connect(_on_tab)
	root.add_child(_nav)
	_toasts = UiKit.vbox(6)
	_toasts.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_toasts.offset_top = UiTokens.HEADER_H + 64
	_toasts.offset_left = 12
	_toasts.offset_right = -12
	_toasts.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.z_index = 20
	add_child(_toasts)
	resized.connect(_on_resized)
	get_viewport().size_changed.connect(_on_resized)

	EventBus.day_passed.connect(_on_day)
	EventBus.state_changed.connect(_on_state)
	EventBus.notification_posted.connect(_on_notification)
	EventBus.speed_changed.connect(_on_speed)
	EventBus.game_over.connect(_on_game_over)
	EventBus.language_changed.connect(func(_c: String) -> void: reload_keep_navigation())
	EventBus.game_loaded.connect(func(_s: String) -> void: _on_state())
	_refresh_top()
	_on_speed(GameManager.speed_index)
	if not saved_stack.is_empty():
		var st := saved_stack.duplicate()
		saved_stack.clear()
		_stack = st.slice(0, st.size() - 1)
		open_screen(str(st[-1]))
	else:
		open_screen("home")
		var tut_new: bool = not bool(UiSettings.tutorial.get("skipped", false)) and UiSettings.tutorial.get("done", []).is_empty() \
			and GameManager.world.day_index == 0
		if tut_new:
			open_screen("help")
	_on_resized()
	# A save of a finished game: say so instead of a clock that never runs.
	if GameManager.is_game_over():
		call_deferred("_on_game_over", GameManager.world.game_over_reason)


# --- Top bar -----------------------------------------------------------------------------------------
func _build_top_bar() -> Control:
	var bar := PanelContainer.new()
	var sb := UiKit._box(UiKit.PANEL, UiKit.BORDER, 0, 10)
	sb.border_width_top = 0
	sb.border_width_left = 0
	sb.border_width_right = 0
	bar.add_theme_stylebox_override("panel", sb)
	bar.custom_minimum_size.y = UiTokens.HEADER_H
	var h := UiKit.hbox(8)
	bar.add_child(h)
	var pid := GameManager.world.player_id
	_top_flag = TextureRect.new()
	_top_flag.texture = CountrySelector.flag_texture(pid)
	_top_flag.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_top_flag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_top_flag.custom_minimum_size = Vector2(40, 28)
	_top_flag.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(_top_flag)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(v)
	_top_name = UiKit.label(Loc.country_name(pid), UiTokens.BODY, UiKit.ACCENT, "semibold")
	_top_name.autowrap_mode = TextServer.AUTOWRAP_OFF
	_top_name.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_top_name.custom_minimum_size.x = 60
	v.add_child(_top_name)
	_date = UiKit.label("", UiTokens.MIN_TEXT, UiKit.MUTED)
	_date.autowrap_mode = TextServer.AUTOWRAP_OFF
	_date.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_date.custom_minimum_size.x = 60
	v.add_child(_date)
	_pause_btn = UiKit.icon_button("pause", Loc.t("shell.pause"), _toggle_pause, 52)
	h.add_child(_pause_btn)
	_speed_btn = UiKit.button("1×", _next_speed)
	_speed_btn.custom_minimum_size = Vector2(60, 52)
	_speed_btn.tooltip_text = Loc.t("dash.speed")
	h.add_child(_speed_btn)
	h.add_child(UiKit.icon_button("settings", Loc.t("nav.settings"), open_screen.bind("settings"), 52))
	return bar


func _toggle_pause() -> void:
	if GameManager.is_game_over():
		_on_game_over(GameManager.world.game_over_reason)
		return
	GameManager.toggle_pause()


func _next_speed() -> void:
	if GameManager.is_game_over():
		_on_game_over(GameManager.world.game_over_reason)
		return
	var i := maxi(GameManager.speed_index, _last_speed) if GameManager.speed_index == 0 else GameManager.speed_index
	GameManager.set_speed(1 if i >= GameManager.SPEEDS.size() - 1 else i + 1)


func _on_speed(i: int) -> void:
	var paused := i == 0
	UiKit.set_button_icon(_pause_btn, "play" if paused else "pause", UiKit.ACCENT if paused else UiKit.TEXT)
	_pause_btn.tooltip_text = Loc.t("shell.play" if paused else "shell.pause")
	if not paused:
		_last_speed = i
	# Shows the speed that runs when the game continues; muted while paused.
	_speed_btn.text = "%d×" % int(GameManager.SPEEDS[maxi(_last_speed, 1)])
	_speed_btn.add_theme_color_override("font_color", UiKit.MUTED if paused else UiKit.TEXT)


func _refresh_top() -> void:
	_date.text = Loc.date_text(GameManager.world.day_index)
	_nav.set_badge("advisor", AdvisorPresenter.alert_count())


func _on_day(day: int) -> void:
	_date.text = Loc.date_text(day)


# --- Navigation ------------------------------------------------------------------------------------
func _on_tab(id: String) -> void:
	if id == Routes.tab_of(_current) and id == _current and _current_page != null:
		_current_page.scroll.scroll_vertical = 0
		return
	_stack.clear()
	open_screen(id)


## Opens a route (also accepts every id of the old navigation).
func open_screen(id: String) -> void:
	id = str(Routes.ALIASES.get(id, id))
	if id == "main_menu":
		_confirm_main_menu()
		return
	if id == _current and _current_page != null:
		_current_page.show_page()
		return
	if id in Routes.TABS and id != "home" and not _stack.is_empty() and Routes.tab_of(_current) != id:
		_stack.clear()
	if id == "home":
		_stack.clear()
	if _current != "":
		_stack.append(_current)
	_show(id)


func back() -> void:
	if ActionSheet.close_top():
		return
	while not _stack.is_empty():
		var prev := str(_stack.pop_back())
		if prev != _current:
			_show(prev)
			return
	if _current != "home":
		_show("home")
		return
	_confirm_main_menu()


func _show(id: String) -> void:
	var page := _page(id)
	if _current_page != null and _current_page.get_parent() == _host:
		_host.remove_child(_current_page)
	_current = id
	_current_page = page
	_host.add_child(page)
	page.show_page()
	UiKit.animate_in(page)
	var is_map := id == "map"
	_header.get_parent().visible = not is_map
	_header.set_title(Routes.title(id), "")
	_header.set_back_visible(id != "home")
	_fav_btn.visible = not id in Routes.TABS
	_update_fav()
	_nav.set_selected(Routes.tab_of(id))
	if id != "home":
		UiSettings.push_recent(id)
	_auto_pause(id)
	_on_resized()


func _page(id: String) -> ShellPage:
	_lru.erase(id)
	_lru.append(id)
	if not _pages.has(id):
		var pg := _make_page(id)
		pg.route = id
		pg.navigate.connect(open_screen)
		_pages[id] = pg
	while _lru.size() > MAX_CACHED:
		var old := str(_lru.pop_front())
		if old in ["home", "map"] or old == id:
			continue
		var op: ShellPage = _pages.get(old)
		_pages.erase(old)
		if op != null and op != _current_page:
			op.queue_free()
	return _pages[id]


func _make_page(id: String) -> ShellPage:
	if id.begins_with("dept:"):
		return DepartmentPage.new().setup(id.substr(5))
	if id.begins_with("metric:"):
		return MetricPage.new().setup(id.substr(7))
	if id.begins_with("company:"):
		return CompanyPage.new().setup(id.substr(8))
	if id.begins_with("proposal:"):
		return ProposalPage.new().setup(id.substr(9))
	if id.begins_with("mproject:"):
		return MegaprojectPage.new().setup(id.substr(9))
	if id.begins_with("ptemplate:"):
		return ProjectTemplatePage.new().setup(id.substr(10))
	if id.begins_with("minister:"):
		return MinisterPage.new().setup(id.substr(9))
	if id.begins_with("cproposal:"):
		return CabinetProposalPage.new().setup(id.substr(10))
	if id.begins_with("meeting:"):
		return MeetingPage.new().setup(id.substr(8))
	if id.begins_with("goal:"):
		return GoalPage.new().setup(id.substr(5))
	if id.begins_with("goal_new:"):
		return GoalEditorPage.new().setup(id.substr(9))
	if id in LegacyPage.MODES or id.begins_with("legacy_term:"):
		return LegacyPage.new().setup_mode(id)
	if id in AgendaPage.MODES:
		return AgendaPage.new().setup_mode(id)
	if id == "wcabinet" or id in CabinetPage.SUBPAGES:
		return CabinetPage.new().setup_mode(id)
	if id in ForecastPage.MODES:
		return ForecastPage.new().setup_mode(id)
	if id == "projects" or id in ProjectsPage.SUBPAGES:
		return ProjectsPage.new().setup_mode(id)
	match id:
		"business":
			return BusinessPage.new()
		"business_companies":
			return CompaniesPage.new()
		"business_soe":
			return CompaniesPage.new().setup_soe()
		"business_proposals":
			return ProposalsPage.new()
		"business_sectors":
			return BizSectorsPage.new()
		"business_history":
			return BizHistoryPage.new()
		"market", "market_international", "market_listed", "market_sectors", "market_movers", "market_flows", "market_history":
			return MarketPage.new().setup_mode(id)
		"home":
			return HomePage.new()
		"map":
			return MapPage.new()
		"advisor":
			return AdvisorPage.new()
		"more":
			return MorePage.new()
		"history":
			return HistoryPage.new()
		"achievements":
			return AchievementsPage.new()
		"store":
			return StorePage.new()
		"themes":
			var tp := ThemesPage.new()
			tp.reload_requested.connect(reload_keep_navigation)
			return tp
		"save":
			var sp := SavePage.new()
			sp.loaded.connect(func() -> void:
				saved_stack = ["home"]
				get_tree().reload_current_scene())
			return sp
	return PanelPage.new().setup(id, _make_panel(id))


func _make_panel(id: String) -> GamePanel:
	match id:
		"cabinet":
			var cab := CabinetPanel.new()
			cab.open_screen.connect(open_screen)
			return cab
		"country": return OverviewPanel.new()
		"economy": return EconomyPanel.new()
		"budget": return BudgetPanel.new()
		"central_bank": return CentralBankPanel.new()
		"politics": return PoliticsPanel.new()
		"ministries": return MinistriesPanel.new()
		"laws": return LawsPanel.new()
		"society": return SocietyPanel.new()
		"social_editor": return SocialEditorPanel.new()
		"health": return HealthPanel.new()
		"education": return EducationPanel.new()
		"industry": return IndustryPanel.new()
		"resources": return ResourcesPanel.new()
		"energy": return EnergyPanel.new()
		"infrastructure": return InfrastructurePanel.new()
		"trade": return TradePanel.new()
		"diplomacy": return DiplomacyPanel.new()
		"defense": return DefensePanel.new()
		"security": return SecurityPanel.new()
		"intelligence": return IntelligencePanel.new()
		"technology": return TechnologyPanel.new()
		"environment": return EnvironmentPanel.new()
		"news": return NewsPanel.new()
		"world": return WorldPanel.new()
		"rankings": return RankingsPanel.new()
		"reports": return ReportsPanel.new()
		"diagnostics": return DiagnosticsPanel.new()
		"settings":
			var s := SettingsPanel.new()
			s.reload_requested.connect(reload_keep_navigation)
			return s
		"help":
			var hp := HelpPanel.new()
			hp.open_screen.connect(open_screen)
			return hp
	return CabinetPanel.new()


## Reloads the interface (theme, language, size) keeping the match and the page.
func reload_keep_navigation() -> void:
	if not is_inside_tree():
		return  # already replaced by a reload queued in this frame
	saved_stack = _stack.duplicate()
	saved_stack.append(_current)
	get_tree().reload_current_scene()


func _toggle_favorite() -> void:
	UiSettings.toggle_favorite(_current)
	_update_fav()
	_toast(Loc.t("shell.fav_added" if _current in UiSettings.favorites else "shell.fav_removed"), "info")


func _update_fav() -> void:
	var on := _current in UiSettings.favorites
	UiKit.set_button_icon(_fav_btn, "star", UiKit.ACCENT if on else UiKit.MUTED)
	_fav_btn.tooltip_text = Loc.t("shell.unfavorite" if on else "shell.favorite")


## Global search over departments, screens and indicators.
func _open_search() -> void:
	var sheet := ActionSheet.open_on(self, Loc.t("shell.search"))
	var q := LineEdit.new()
	q.placeholder_text = Loc.t("dash.search_features")
	q.custom_minimum_size.y = UiTokens.BUTTON_H
	q.clear_button_enabled = true
	sheet.content.add_child(q)
	var list := UiKit.vbox(6)
	sheet.content.add_child(list)
	var fill := func(text: String) -> void:
		UiKit.clear(list)
		var hits := Routes.search(text)
		for r in hits.slice(0, 25):
			sheet.add_action(Routes.icon(r), Routes.title(r), func() -> void: open_screen(r), Routes.description(r))
			var last := sheet.content.get_child(sheet.content.get_child_count() - 1)
			sheet.content.remove_child(last)
			list.add_child(last)
		if hits.is_empty():
			list.add_child(UiKit.empty_state(Loc.t("shell.no_results")))
	q.text_changed.connect(func(t: String) -> void: fill.call(t))
	fill.call("")
	FieldTouchGuard.focus.call_deferred(q)


## Optional auto-pause while a government decision editor is open.
func _auto_pause(id: String) -> void:
	if id in Routes.EDITORS and UiSettings.pause_on_editors:
		if GameManager.speed_index != 0:
			_auto_paused_speed = GameManager.speed_index
			GameManager.set_speed(0)
			_toast(Loc.t("shell.auto_paused"), "info")
	elif _auto_paused_speed > 0:
		if GameManager.speed_index == 0:
			GameManager.set_speed(_auto_paused_speed)
		_auto_paused_speed = -1


func _confirm_main_menu() -> void:
	ConfirmSheet.ask(self, Loc.t("menu.main_menu"), Loc.t("shell.leave_text"), Loc.t("shell.leave"), func() -> void:
		GameManager.set_speed(0)
		saved_stack.clear()
		GameManager.quit_to_menu()
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn"))


func _on_resized() -> void:
	if _host == null:
		return
	# An anchored control grows when a child is briefly wider while a page is
	# being built, and never shrinks back: pin the root to the screen again.
	UiSettings.pin_to_safe_area(_root)
	call_deferred("_pin_root")
	# Landscape / tablets: centre the content column instead of stretching it.
	var wv := get_viewport_rect().size.x
	var side := 0.0
	if _current != "map" and wv > UiTokens.CONTENT_MAX_W + 40.0:
		side = (wv - UiTokens.CONTENT_MAX_W) * 0.5
	_host.add_theme_constant_override("margin_left", int(side))
	_host.add_theme_constant_override("margin_right", int(side))


func _pin_root() -> void:
	UiSettings.pin_to_safe_area(_root)


# --- Simulation updates --------------------------------------------------------------------------------
## True while a finger or mouse button is down. Pages are not rebuilt during a
## tap: rebuilding would free the button between press and release and the
## tap would be lost (the "tap twice" problem at higher speeds).
var _pointer_down := false
var _refresh_pending := false


func _input(event: InputEvent) -> void:
	var pressed := false
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		GameManager.touch_moved()
		return
	if event is InputEventScreenTouch:
		pressed = (event as InputEventScreenTouch).pressed
	elif event is InputEventMouseButton and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		pressed = (event as InputEventMouseButton).pressed
	else:
		return
	_pointer_down = pressed
	GameManager.hold_clock(pressed)
	if not pressed and _refresh_pending:
		_retry_refresh()


var _retry_armed := false


## Rebuilds wait until the scroll inertia has settled (one timer at a time).
func _retry_refresh() -> void:
	if _retry_armed or not is_inside_tree():
		return
	_retry_armed = true
	get_tree().create_timer(0.5).timeout.connect(func() -> void:
		_retry_armed = false
		if _refresh_pending:
			_on_state())


func _on_state() -> void:
	if GameManager.world == null:
		return
	if _pointer_down or GameManager.clock_held():
		_refresh_pending = true
		if not _pointer_down:
			_retry_refresh()
		return
	_refresh_pending = false
	_refresh_top()
	if _current_page != null and _current_page.is_inside_tree():
		_current_page.update()


func _on_notification(n: Dictionary) -> void:
	var c := str(n.get("country", ""))
	if c != GameManager.world.player_id and str(n.get("type")) != "world_event":
		return
	_toast(NewsPanel.text_for(n), str(n.get("severity", "info")))
	# WORLD LEGACY 11.11: the end-of-term screen opens by itself (the game pauses).
	if str(n.get("key", "")) == "legacy.term_closed" and c == GameManager.world.player_id:
		GameManager.set_speed(0)
		call_deferred("open_screen", "legacy_term:%d" % int(n.get("args", {}).get("index", 0)))


func _toast(text: String, sev: String) -> void:
	var card := AlertCard.new().setup(sev if sev in ["good", "bad", "warn", "info"] else "info", text)
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toasts.add_child(card)
	UiKit.animate_in(card, 0.0)
	while _toasts.get_child_count() > 2:
		var old := _toasts.get_child(0)
		_toasts.remove_child(old)
		old.queue_free()
	get_tree().create_timer(4.5).timeout.connect(card.queue_free)


func _on_game_over(reason: String) -> void:
	GameManager.set_speed(0)
	var s := ActionSheet.open_on(self, Loc.t("gameover.title"))
	s.content.add_child(UiKit.paragraph(Loc.t("gameover." + reason) + "\n\n" + Loc.t("gameover.summary", {
		"date": Loc.date_text(GameManager.world.day_index),
		"hdi": Loc.num(GameManager.player().hdi, 3),
		"gdp": Loc.usd_bn(GameManager.player().gdp_usd_bn())})))
	var b := UiKit.primary_button(Loc.t("menu.main_menu"), func() -> void:
		saved_stack.clear()
		GameManager.quit_to_menu()
		get_tree().change_scene_to_file("res://scenes/menu/main_menu.tscn"))
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.content.add_child(b)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		back()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match (event as InputEventKey).keycode:
			KEY_ESCAPE, KEY_BACKSPACE:
				back()
			KEY_SPACE:
				_toggle_pause()
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5:
				GameManager.set_speed((event as InputEventKey).keycode - KEY_0)
