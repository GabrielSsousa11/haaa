class_name ForecastSnapshot
extends RefCounted
## Isolated copy of the match taken when a forecast starts (8.2). Every run is
## built from these copies, never from the live objects, so a projection can
## not change resources, stocks, the date, approval, the world data, the AI,
## history, the main random seed or saves. The snapshot is reused by every run
## of the job and cached while the date and the country stay the same (8.10).

var day_index := 0
var player_id := ""
var seed_value := 0
var anchor := 0.0
var country_dict: Dictionary = {}
var world_dict: Dictionary = {}
var globals: Dictionary = {}
var fingerprint := 0


static func capture(w: WorldState, cid: String) -> ForecastSnapshot:
	var s := ForecastSnapshot.new()
	var c := w.country(cid)
	s.day_index = w.day_index
	s.player_id = cid
	s.seed_value = w.seed_value
	s.anchor = SimulationRunner.anchor_rate(w, c)
	s.country_dict = c.to_dict()
	s.world_dict = w.world.duplicate(true)
	# Sector steps read these global tables; the ones that could ever be
	# written are deep-copied, the rest (catalogues, companies) are read-only.
	s.globals = w.globals.duplicate(false)
	for k in ["market", "options", "coef_scale"]:
		if w.globals.has(k):
			var v: Variant = w.globals[k]
			s.globals[k] = v.duplicate(true) if (v is Dictionary or v is Array) else v
	s.fingerprint = hash([w.day_index, cid, s.country_dict.get("real_gdp", 0.0), s.country_dict.get("debt", 0.0),
		s.country_dict.get("tax_rates", {}), s.country_dict.get("spending", {}), c.programs.size()])
	return s


func make_country() -> CountryState:
	var c := CountryState.new()
	c.from_dict(country_dict.duplicate(true))
	return c


func make_world() -> Dictionary:
	return world_dict.duplicate(true)
