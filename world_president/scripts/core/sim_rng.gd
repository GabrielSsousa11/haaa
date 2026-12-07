class_name SimRng
extends RefCounted
## Reproducible pseudo-random source. All simulation randomness goes through
## one instance stored in WorldState, consumed in a fixed (sorted) order, so the
## same seed and the same player inputs always produce the same game.

var _rng := RandomNumberGenerator.new()


func _init(seed_value: int = 1) -> void:
	_rng.seed = seed_value


func randf() -> float:
	return _rng.randf()


func range_f(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


func chance(p: float) -> bool:
	return _rng.randf() < p


## Standard normal sample (Box-Muller) scaled by sigma, clamped to +-3 sigma
## so that rare tails never produce absurd values.
func normal(sigma: float = 1.0) -> float:
	var u1: float = maxf(_rng.randf(), 1e-9)
	var u2: float = _rng.randf()
	var z: float = sqrt(-2.0 * log(u1)) * cos(TAU * u2)
	return clampf(z, -3.0, 3.0) * sigma


func get_state() -> Dictionary:
	return {"seed": str(_rng.seed), "state": str(_rng.state)}


func set_state(d: Dictionary) -> void:
	_rng.seed = int(str(d.get("seed", "1")))
	_rng.state = int(str(d.get("state", "0")))


func int_range(a: int, b: int) -> int:
	return _rng.randi_range(a, b)


func pick_weighted(weights: Array) -> int:
	var total := 0.0
	for w in weights:
		total += float(w)
	if total <= 0.0:
		return -1
	var roll := _rng.randf() * total
	for i in weights.size():
		roll -= float(weights[i])
		if roll <= 0.0:
			return i
	return weights.size() - 1


## Weighted choice among dictionary keys (keys sorted: deterministic order).
func pick_key(weights: Dictionary) -> Variant:
	var keys := weights.keys()
	keys.sort()
	var ws: Array = []
	for k in keys:
		var v: Variant = weights[k]
		ws.append(float(v) if (v is float or v is int) else 1.0)
	var i := pick_weighted(ws)
	return keys[i] if i >= 0 else keys[0]
