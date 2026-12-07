class_name TestCase
extends RefCounted
## Minimal assertion base for the headless test runner (tests/run_tests.gd).

var failures: Array[String] = []
var current_test := ""


func check(cond: bool, msg: String) -> void:
	if not cond:
		failures.append("%s: %s" % [current_test, msg])


func check_near(actual: float, expected: float, tol: float, msg: String) -> void:
	check(absf(actual - expected) <= tol, "%s (expected %.6f got %.6f)" % [msg, expected, actual])


func check_finite(v: float, msg: String) -> void:
	check(not is_nan(v) and not is_inf(v), msg + " is not finite")


## Shared fixture: the real country database (loaded once per process).
static var _repo: CountryRepository


static func repo() -> CountryRepository:
	if _repo == null:
		_repo = CountryRepository.new()
		_repo.load_data()
	return _repo


static func new_world(seed_v: int = 42, player: String = "BRA") -> WorldState:
	var w := repo().build_world(seed_v)
	w.player_id = player
	w.player().ai_controlled = false
	SimulationRunner.initialize_world(w)
	return w


## Canonical bytes of a state (exact types and doubles).
static func canon(d: Dictionary) -> PackedByteArray:
	return var_to_bytes(d)
