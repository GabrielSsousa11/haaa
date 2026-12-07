class_name AchievementService
extends RefCounted
## Achievements (shown under "Mais"). Read-only checks of the match state;
## unlock dates are stored in w.globals["achievements"] (saved with the
## match; older saves simply start with none). They never affect the
## simulation.

const LIST := ["first_month", "first_year", "full_term", "approval_60", "inflation_on_target", "growth_3",
	"low_unemployment", "debt_down", "hdi_up", "active_government", "builder"]


static func unlocked(w: WorldState) -> Dictionary:
	return w.globals.get("achievements", {})


static func _met(w: WorldState, c: CountryState, id: String) -> bool:
	var start: Dictionary = w.globals.get("mandate_start", {})
	match id:
		"first_month":
			return w.day_index >= 30
		"first_year":
			return w.day_index >= 365
		"full_term":
			return w.day_index >= maxi(c.term_years, 1) * 365
		"approval_60":
			return c.approval >= 0.6
		"inflation_on_target":
			return w.day_index >= 180 and absf(c.inflation - c.inflation_target) <= 0.01
		"growth_3":
			return w.day_index >= 365 and c.growth_yoy >= 0.03
		"low_unemployment":
			return w.day_index >= 180 and c.unemployment <= c.natural_unemployment + 0.005
		"debt_down":
			return start.has("debt") and c.debt_ratio() <= float(start["debt"]) - 0.05
		"hdi_up":
			return start.has("hdi") and c.hdi >= float(start["hdi"]) + 0.01
		"active_government":
			return w.globals.get("action_log", []).size() >= 10
		"builder":
			return not c.sectors.get("infra", {}).get("projects", []).is_empty()
	return false


## Checks every achievement; returns the ids unlocked now.
static func evaluate(w: WorldState) -> Array:
	var c := w.player()
	if c == null:
		return []
	if not w.globals.has("achievements"):
		w.globals["achievements"] = {}
	var got: Dictionary = w.globals["achievements"]
	var fresh: Array = []
	for id in LIST:
		if not got.has(id) and _met(w, c, id):
			got[id] = w.day_index
			fresh.append(id)
	return fresh
