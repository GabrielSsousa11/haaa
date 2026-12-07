class_name LegislativeEngine
extends RefCounted
## Bills: submission, approval probability, votes and enactment.
## Autocratic systems enact by decree; legislatures vote at the next monthly
## session. Bicameral legislatures add a veto point.


static func uses_decree(c: CountryState) -> bool:
	return c.is_autocratic()


static func approval_probability(c: CountryState, changes: Dictionary) -> float:
	if uses_decree(c):
		return 1.0
	var x := 8.0 * (c.legislative_support - 0.5) + 3.0 * (c.approval - 0.45)
	x -= 2.5 * PolicyService.magnitude(c, changes)
	x += PolicyService.popularity(c, changes)
	x += 1.0  # governments usually control the legislative agenda
	var p := 1.0 / (1.0 + exp(-x))
	if c.legislature == "bicameral":
		p *= 0.92
	return clampf(p, 0.02, 0.98)


## Creates a bill. Decrees are applied immediately.
static func submit(w: WorldState, country_id: String, title: String, description: String, changes: Dictionary) -> Dictionary:
	var c := w.country(country_id)
	var bill := {
		"id": w.next_bill_id,
		"country": country_id,
		"title": title.substr(0, 120),
		"description": description.substr(0, 2000),
		"changes": changes.duplicate(true),
		"submitted_day": w.day_index,
		"probability": approval_probability(c, changes),
		"status": "pending",
	}
	w.next_bill_id += 1
	if uses_decree(c):
		PolicyService.apply_changes(c, changes)
		bill["status"] = "decreed"
	w.bills.append(bill)
	return bill


## Monthly legislative session: votes on every pending bill.
static func run_session(w: WorldState) -> Array:
	var resolved: Array = []
	for bill in w.bills:
		if bill["status"] != "pending":
			continue
		var c := w.country(str(bill["country"]))
		if c == null:
			bill["status"] = "rejected"
			continue
		# Odds are recomputed: politics may have changed since submission.
		var p := approval_probability(c, bill["changes"])
		bill["probability"] = p
		if w.rng.chance(p):
			PolicyService.apply_changes(c, bill["changes"])
			bill["status"] = "approved"
		else:
			bill["status"] = "rejected"
			c.approval_modifier -= 0.01
			c.legislative_support = maxf(0.05, c.legislative_support - 0.01)
		bill["resolved_day"] = w.day_index
		resolved.append(bill)
	# Keep the history bounded.
	if w.bills.size() > 150:
		w.bills = w.bills.slice(w.bills.size() - 150)
	return resolved
