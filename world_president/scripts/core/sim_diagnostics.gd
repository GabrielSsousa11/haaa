class_name SimDiagnostics
extends RefCounted
## Lightweight diagnostics for the simulation (section 28): time per cycle,
## time per agent, number of decisions, simulation errors, memory and the
## slowest phase. Static, in memory only (never saved).

static var phases: Dictionary = {}     # name -> {calls, total_us, max_us, items}
static var counters: Dictionary = {}   # name -> int
static var errors: Array = []          # last errors (strings)
const MAX_ERRORS := 50


static func record(phase: String, usec: int, items: int = 1) -> void:
	var p: Dictionary = phases.get(phase, {"calls": 0, "total_us": 0, "max_us": 0, "items": 0, "last_us": 0})
	p["calls"] = int(p["calls"]) + 1
	p["total_us"] = int(p["total_us"]) + usec
	p["max_us"] = maxi(int(p["max_us"]), usec)
	p["items"] = int(p["items"]) + items
	p["last_us"] = usec
	phases[phase] = p


static func count(name: String, n: int = 1) -> void:
	counters[name] = int(counters.get(name, 0)) + n


static func error(msg: String) -> void:
	errors.append(msg)
	if errors.size() > MAX_ERRORS:
		errors.pop_front()
	count("errors")


static func reset() -> void:
	phases.clear()
	counters.clear()
	errors.clear()


## Checks a country for invalid numbers and repairs them (counted as errors).
static func check_country(c: CountryState) -> void:
	for f in ["real_gdp", "inflation", "unemployment", "debt", "fx", "approval", "price_level"]:
		var v := float(c.get(f))
		if is_nan(v) or is_inf(v):
			error("%s.%s invalid" % [c.id, f])
			c.set(f, 1.0 if f in ["fx", "price_level"] else 0.0)


static func report() -> Dictionary:
	var slowest := ""
	var slowest_avg := 0.0
	var rows: Array = []
	for k in phases:
		var p: Dictionary = phases[k]
		var avg := float(p["total_us"]) / maxf(float(p["calls"]), 1.0)
		var per_item := float(p["total_us"]) / maxf(float(p["items"]), 1.0)
		rows.append({"phase": k, "calls": p["calls"], "avg_ms": avg / 1000.0, "max_ms": float(p["max_us"]) / 1000.0,
			"per_item_ms": per_item / 1000.0, "last_ms": float(p["last_us"]) / 1000.0})
		if avg > slowest_avg:
			slowest_avg = avg
			slowest = k
	rows.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return str(a["phase"]) < str(b["phase"]))
	return {"phases": rows, "counters": counters.duplicate(), "errors": errors.duplicate(),
		"memory_mb": OS.get_static_memory_usage() / 1048576.0, "bottleneck": slowest}
