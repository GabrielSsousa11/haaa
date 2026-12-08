class_name DomainEvents
extends RefCounted
## Domain events of BEYOND POWER (section 18). Simulation code records what
## happened; GameManager publishes the queue on EventBus.domain_event after
## each simulated day, so the UI (and any listener) reacts without the
## simulation knowing about it (no circular dependencies).
##
## Only events of the live match are recorded: WORLD FORECAST copies and test
## worlds are other objects and are ignored (a projection never "happens").
##
## Names: company_investment_approved, company_operations_changed,
## market_index_updated, megaproject_phase_completed, forecast_completed,
## minister_proposal_created, government_goal_updated, presidential_term_completed.

const NAMES := ["company_investment_approved", "company_operations_changed", "market_index_updated",
	"megaproject_phase_completed", "forecast_completed", "minister_proposal_created", "government_goal_updated",
	"presidential_term_completed"]
const QUEUE_MAX := 400

static var live_world: WorldState = null
static var queue: Array = []
static var counts: Dictionary = {}


static func is_live_world(w: WorldState) -> bool:
	return live_world != null and w == live_world


static func is_live_country(c: CountryState) -> bool:
	return live_world != null and c != null and live_world.countries.get(c.id) == c


static func _push(name: String, payload: Dictionary) -> void:
	counts[name] = int(counts.get(name, 0)) + 1
	if queue.size() < QUEUE_MAX:
		queue.append({"name": name, "payload": payload})


static func emit_w(w: WorldState, name: String, payload: Dictionary) -> void:
	if is_live_world(w):
		_push(name, payload)


static func emit_c(c: CountryState, name: String, payload: Dictionary) -> void:
	if is_live_country(c):
		payload["country"] = c.id
		_push(name, payload)


## Not tied to a world (e.g. a finished forecast job of the player).
static func emit_ui(name: String, payload: Dictionary) -> void:
	_push(name, payload)


static func drain() -> Array:
	var out := queue
	queue = []
	return out
