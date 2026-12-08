class_name TermService
extends RefCounted
## One place where a presidential term ends (11.10): WORLD AGENDA grades the
## plan, WORLD LEGACY registers the term and the gallery, and both start a new
## record. Nothing else is reset: projects, companies, markets, the economy and
## history continue. Called by the election outcome (SimulationRunner) and by
## the 4-year review of countries without elections (CabinetEngine).


static func end_term(w: WorldState, c: CountryState, reason: String) -> Dictionary:
	var ag := AgendaEngine.close_term(w, c, reason)
	var lg := LegacyEngine.close_term(w, c, reason, ag)
	DomainEvents.emit_w(w, "presidential_term_completed", {"country": c.id, "index": int(lg["index"]), "reason": reason,
		"score": float(lg["score"]), "band": str(lg["band"])})
	return {"agenda": ag, "legacy": lg}


## Player only: legacy averages, crises and achievements.
static func step_month(w: WorldState) -> Array:
	var c := w.player()
	if c == null or c.sectors.is_empty():
		return []
	var out: Array = []
	for ev in LegacyEngine.step_month(w, c):
		out.append(SimulationRunner.note("legacy", "news.legacy_achievement", c.id, "good", {"id": str(ev["id"])}))
	return out
