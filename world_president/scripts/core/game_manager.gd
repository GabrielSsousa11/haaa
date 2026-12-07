extends Node
## Global game service (autoload "GameManager").
## Owns the current WorldState, drives the simulation clock and is the only
## entry point the UI uses to act on the simulation. No economic formula lives
## here or in UI scripts: they call the engines.

const SPEEDS := [0, 1, 2, 5, 10, 20]     # simulated days per real second
const MAX_DAYS_PER_FRAME := 6             # keeps frames smooth on slow phones
const AUTOSAVE_EVERY_MONTHS := 3

var repo: CountryRepository
var runner: SimulationRunner
var saves: SaveService
var world: WorldState
var speed_index: int = 0
var selected_country: String = ""
var autosave_enabled: bool = true
var _accumulator: float = 0.0
var _months_since_autosave: int = 0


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
	selected_country = country_id
	speed_index = 0
	_months_since_autosave = 0
	world.add_news({"type": "politics", "key": "news.inauguration", "country": country_id, "severity": "good", "args": {}})
	EventBus.game_started.emit(country_id)
	EventBus.state_changed.emit()


func set_speed(index: int) -> void:
	speed_index = clampi(index, 0, SPEEDS.size() - 1)
	_accumulator = 0.0
	EventBus.speed_changed.emit(speed_index)


func toggle_pause() -> void:
	set_speed(1 if speed_index == 0 else 0)


func _process(delta: float) -> void:
	if world == null or speed_index == 0 or world.game_over_reason != "":
		return
	_accumulator += delta * float(SPEEDS[speed_index])
	var steps := 0
	while _accumulator >= 1.0 and steps < MAX_DAYS_PER_FRAME:
		_accumulator -= 1.0
		steps += 1
		_advance_one_day()
		if world.game_over_reason != "":
			break
	if _accumulator > 3.0:
		_accumulator = 3.0  # device too slow: slow down instead of spiralling


## One simulated day. Public so tests and the "next day" button can call it.
func _advance_one_day() -> void:
	var notes := runner.advance_day(world)
	EventBus.day_passed.emit(world.day_index)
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
			save_game(SaveService.AUTOSAVE_SLOT)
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
	var meta := {
		"country": world.player_id,
		"day_index": world.day_index,
		"version": ProjectSettings.get_setting("application/config/version", "0"),
		"saved_unix": int(Time.get_unix_time_from_system()),
	}
	var ok := saves.save(slot, world.to_dict(), meta) == OK
	EventBus.game_saved.emit(slot, ok)
	return ok


func load_game(slot: String) -> Dictionary:
	var r := saves.load_slot(slot)
	if not r.get("ok", false):
		return r
	world = WorldState.from_dict(r["data"])
	repo.ensure_sectors(world)
	if not world.globals.has("mandate_start"):
		ReportService.mark_mandate_start(world)
	selected_country = world.player_id
	speed_index = 0
	EventBus.game_loaded.emit(slot)
	EventBus.state_changed.emit()
	return r


func quit_to_menu() -> void:
	world = null
	speed_index = 0
