extends Node
## Global game service (autoload "GameManager").
## Owns the current WorldState, drives the simulation clock and is the only
## entry point the UI uses to act on the simulation. No economic formula lives
## here or in UI scripts: they call the engines.

const SPEEDS := [0, 1, 2, 5, 10, 20]     # simulated days per real second
const MAX_DAYS_PER_FRAME := 6             # keeps frames smooth on slow phones
const AUTOSAVE_EVERY_MONTHS := 3
## Simulation time spent per frame before the rest waits for the next frame.
## Only the pace changes: every day is still simulated, in the same order.
const FRAME_BUDGET_MS := 8

var repo: CountryRepository
var runner: SimulationRunner
var saves: SaveService
var world: WorldState
var speed_index: int = 0
var selected_country: String = ""
var autosave_enabled: bool = true
var _accumulator: float = 0.0
var _months_since_autosave: int = 0
## While the player touches or scrolls the screen the clock waits, so heavy
## days (month end) never land in the middle of a gesture. Time catches up
## afterwards (within the accumulator cap).
var _held := false
var _hold_until_ms := 0
var _last_pointer_ms := 0
## A hold without any pointer event for this long is dropped: on Android a
## release can be swallowed (popup, keyboard, system gesture) and the clock
## must never stay frozen while the game shows that it is running.
const HOLD_TIMEOUT_MS := 1500
## Background autosave: the state is copied on the main thread and written
## to disk on a worker thread.
var _save_task := -1
var _save_task_slot := ""
var _save_task_result: Error = OK


func _ready() -> void:
	repo = CountryRepository.new()
	repo.load_data()
	runner = SimulationRunner.new()
	saves = SaveService.new()
	process_mode = Node.PROCESS_MODE_ALWAYS


func has_game() -> bool:
	return world != null


func player() -> CountryState:
	return world.player() if world != null else null


func new_game(country_id: String, seed_value: int = -1, mode: String = "realista", options: Dictionary = {}, challenge: String = "") -> void:
	if seed_value < 0:
		seed_value = int(Time.get_unix_time_from_system()) % 2147483647
	world = repo.build_world(seed_value)
	DomainEvents.live_world = world
	world.player_id = country_id
	var p := world.player()
	p.ai_controlled = false
	# The player starts a fresh mandate.
	if p.has_elections():
		p.months_to_election = maxi(p.term_years, 1) * 12
	p.honeymoon = 0.05
	SimulationRunner.initialize_world(world)
	GameModes.setup(world, mode, options, challenge)
	ReportService.mark_mandate_start(world)
	# BP3: companies and market start with the 2026 state of the world.
	BusinessEngine.ensure(world)
	selected_country = country_id
	speed_index = 0
	_months_since_autosave = 0
	world.add_news({"type": "politics", "key": "news.inauguration", "country": country_id, "severity": "good", "args": {}})
	EventBus.game_started.emit(country_id)
	EventBus.state_changed.emit()


func set_speed(index: int) -> void:
	speed_index = clampi(index, 0, SPEEDS.size() - 1)
	_accumulator = 0.0
	release_clock()
	EventBus.speed_changed.emit(speed_index)


func toggle_pause() -> void:
	set_speed(1 if speed_index == 0 else 0)


## The UI calls this on touch down (true) and touch up (false). After the
## finger lifts the clock still waits `linger_ms` (scroll inertia).
func hold_clock(held: bool, linger_ms: int = 450) -> void:
	_held = held
	_last_pointer_ms = Time.get_ticks_msec()
	if not held:
		_hold_until_ms = Time.get_ticks_msec() + linger_ms


## A drag keeps an existing hold alive (the finger is still on the screen).
func touch_moved() -> void:
	if _held:
		_last_pointer_ms = Time.get_ticks_msec()


func release_clock() -> void:
	_held = false
	_hold_until_ms = 0


func clock_held() -> bool:
	var now := Time.get_ticks_msec()
	if _held and now - _last_pointer_ms > HOLD_TIMEOUT_MS:
		_held = false
	return _held or now < _hold_until_ms


func is_game_over() -> bool:
	return world != null and world.game_over_reason != ""


func _process(delta: float) -> void:
	_poll_save_task()
	if world == null or speed_index == 0 or world.game_over_reason != "":
		return
	_accumulator += delta * float(SPEEDS[speed_index])
	if clock_held():
		_accumulator = minf(_accumulator, 3.0)
		return
	var steps := 0
	var start := Time.get_ticks_msec()
	while _accumulator >= 1.0 and steps < MAX_DAYS_PER_FRAME:
		_accumulator -= 1.0
		steps += 1
		_advance_one_day()
		if world.game_over_reason != "":
			break
		if Time.get_ticks_msec() - start >= FRAME_BUDGET_MS:
			break
	if _accumulator > 3.0:
		_accumulator = 3.0  # device too slow: slow down instead of spiralling


## One simulated day. Public so tests and the "next day" button can call it.
func _advance_one_day() -> void:
	DomainEvents.live_world = world
	var notes := runner.advance_day(world)
	EventBus.day_passed.emit(world.day_index)
	for e in DomainEvents.drain():
		EventBus.domain_event.emit(str(e["name"]), e["payload"])
	for n in notes:
		EventBus.notification_posted.emit(n)
		if n.get("type") == "bill":
			EventBus.bill_resolved.emit(n)
	var cycles := SimCalendar.cycles_for(world.day_index)
	if cycles["month"]:
		EventBus.month_passed.emit(world.day_index)
		EventBus.state_changed.emit()
		_months_since_autosave += 1
		if autosave_enabled and _months_since_autosave >= AUTOSAVE_EVERY_MONTHS:
			_months_since_autosave = 0
			save_game_async(SaveService.AUTOSAVE_SLOT)
	if cycles["year"]:
		EventBus.year_passed.emit(SimCalendar.date_of(world.day_index).year)
	if world.game_over_reason != "":
		set_speed(0)
		EventBus.game_over.emit(world.game_over_reason)


# --- Player actions ---------------------------------------------------------------------
func submit_package(title: String, description: String, changes: Dictionary) -> Dictionary:
	var bill := LegislativeEngine.submit(world, world.player_id, title, description, changes)
	var key := "bill.decreed" if bill["status"] == "decreed" else "bill.submitted"
	var n := {"type": "bill", "key": key, "country": world.player_id, "severity": "info", "args": {"title": title}}
	world.add_news(n.duplicate(true))
	EventBus.notification_posted.emit(n)
	EventBus.state_changed.emit()
	return bill


func new_program(params: Dictionary) -> Dictionary:
	return PolicyService.make_program(params, world.next_bill_id * 100 + player().programs.size())


func project(changes: Dictionary, months: int = 24) -> Dictionary:
	return ProjectionService.project(world, world.player_id, changes, months)


func set_rate_request(rate: float) -> void:
	var p := player()
	if MonetaryEngine.player_controls_rate(p):
		p.player_rate_request = clampf(rate, 0.0, 2.0)
		EventBus.state_changed.emit()


func restructure_debt() -> void:
	var p := player()
	if p.in_default or p.risk_premium > 0.15:
		FiscalEngine.restructure_debt(p, 0.3)
		var n := {"type": "crisis", "key": "crisis.restructuring", "country": p.id, "severity": "warn", "args": {}}
		world.add_news(n.duplicate(true))
		EventBus.notification_posted.emit(n)
		EventBus.state_changed.emit()


## Sector and world actions (infrastructure, energy, industry, resources,
## diplomacy, defense, security, technology, environment, cabinet). Same
## rules as the WORLD AI: see ActionService.
func act(action: String, params: Dictionary) -> Dictionary:
	if world == null:
		return {"ok": false, "error": "act.err_country"}
	var r := ActionService.perform(world, world.player_id, action, params, world.rng)
	if r.get("ok", false):
		var n := {"type": "action", "key": "act.done." + action, "country": world.player_id, "severity": "info",
			"args": {"cost": float(r.get("cost", 0.0))}}
		world.add_action_log(n)
		EventBus.state_changed.emit()
	return r


# --- Elections (section 32) ---
func campaign_action(kind: String, segment: String = "") -> Dictionary:
	var r := ElectionEngine.campaign_action(player(), kind, segment)
	EventBus.state_changed.emit()
	return r


func make_promise(id: String) -> Dictionary:
	return ElectionEngine.make_promise(player(), id, int(world.day_index / 30))


func invite_party(party_id: String) -> Dictionary:
	var r := ElectionEngine.join_coalition(player(), party_id, world.rng)
	EventBus.state_changed.emit()
	return r


## WORLD ADVISOR insights for the player's country (section 29).
func advisor() -> Array:
	return AdvisorService.analyse(world, world.player_id) if world != null else []


## WORLD NEWS search (section 31).
func search_news(category: String = "", country: String = "", from_day: int = -1, matcher: Callable = Callable()) -> Array:
	return NewsService.search(world, category, country, from_day, matcher) if world != null else []


## Events waiting for the player's decision (section 30).
func pending_events() -> Array:
	return ProceduralEvents.pending_for(world, world.player_id) if world != null else []


func respond_event(uid: int, response_id: String) -> Dictionary:
	for a in ProceduralEvents.pending_for(world, world.player_id):
		if int(a["uid"]) == uid:
			var d: Dictionary = runner.events_v2.by_id.get(str(a["id"]), {})
			var r := ProceduralEvents.respond(world, a, d, response_id)
			EventBus.state_changed.emit()
			return r
	return {"ok": false, "error": "event.err_missing"}


## Social program request (section 15): validated preview, then sent to the
## legislature (or decreed) as part of a package.
func preview_social_program(params: Dictionary) -> Dictionary:
	return SocietyEngine.make_program(player(), params)


func submit_social_program(title: String, params: Dictionary) -> Dictionary:
	var r := SocietyEngine.make_program(player(), params)
	if not r["ok"]:
		return r
	return {"ok": true, "bill": submit_package(title, "", {"social_program": params})}


func select_country(id: String) -> void:
	selected_country = id
	EventBus.country_selected.emit(id)


# --- Persistence -------------------------------------------------------------------------
func save_game(slot: String) -> bool:
	if world == null:
		return false
	wait_for_save()
	var ok := saves.save(slot, world.to_dict(), _save_meta()) == OK
	EventBus.game_saved.emit(slot, ok)
	return ok


## Same as save_game, but the slow part (encoding, compression, writing and
## verifying the file) runs on a worker thread so the game does not freeze.
## to_dict() is a deep copy, so the simulation can keep running meanwhile.
func save_game_async(slot: String) -> void:
	if world == null:
		return
	wait_for_save()
	var data := world.to_dict()
	var meta := _save_meta()
	_save_task_slot = slot
	_save_task = WorkerThreadPool.add_task(func() -> void:
		_save_task_result = saves.save(slot, data, meta))


## Blocks until a background save has finished (before another save, a load
## or leaving the game).
func wait_for_save() -> void:
	if _save_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_save_task)
		_finish_save_task()


func _poll_save_task() -> void:
	if _save_task >= 0 and WorkerThreadPool.is_task_completed(_save_task):
		WorkerThreadPool.wait_for_task_completion(_save_task)
		_finish_save_task()


func _finish_save_task() -> void:
	_save_task = -1
	EventBus.game_saved.emit(_save_task_slot, _save_task_result == OK)


func _save_meta() -> Dictionary:
	return {
		"country": world.player_id,
		"day_index": world.day_index,
		"version": ProjectSettings.get_setting("application/config/version", "0"),
		"saved_unix": int(Time.get_unix_time_from_system()),
	}


func load_game(slot: String) -> Dictionary:
	wait_for_save()
	var r := saves.load_slot(slot)
	if not r.get("ok", false):
		return r
	world = WorldState.from_dict(r["data"])
	DomainEvents.live_world = world
	repo.ensure_sectors(world)
	if not world.globals.has("mandate_start"):
		ReportService.mark_mandate_start(world)
	selected_country = world.player_id
	speed_index = 0
	EventBus.game_loaded.emit(slot)
	EventBus.state_changed.emit()
	return r


func quit_to_menu() -> void:
	wait_for_save()
	world = null
	speed_index = 0


func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_FOCUS_IN]:
		release_clock()  # a touch interrupted by the system never sends its release
	# Never leave a background save half-done when the app closes or goes to
	# the background (Android may kill it there).
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_PREDELETE:
		if _save_task >= 0:
			WorkerThreadPool.wait_for_task_completion(_save_task)
			_save_task = -1
