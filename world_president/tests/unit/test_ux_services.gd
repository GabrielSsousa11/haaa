extends TestCase
## Read-only services added for Presidential Experience 2.0: the 12-month
## outlook used by indicator pages must not change the match, and
## achievements must work with saves that predate them.


func test_baseline_outlook_is_read_only() -> void:
	var w := new_world()
	w.player_id = "BRA"
	SimulationRunner.initialize_world(w)
	var c := w.country("BRA")
	var before := c.to_dict()
	var r := ProjectionService.baseline(w, "BRA", 12)
	check(r.has("inflation") and r.has("growth") and r.has("debt"), "outlook has the indicator values")
	for k in ["inflation", "unemployment", "debt", "approval", "policy_rate"]:
		check(is_finite(float(r[k])), k + " finite")
	check(c.to_dict() == before, "the player's country is unchanged")
	var r2 := ProjectionService.baseline(w, "BRA", 12)
	check(absf(float(r2["inflation"]) - float(r["inflation"])) < 1e-12, "deterministic")


func test_achievements_old_saves_and_unlocks() -> void:
	var w := new_world()
	w.player_id = "BRA"
	SimulationRunner.initialize_world(w)
	w.globals.erase("achievements")   # a save from before the overhaul
	check(AchievementService.unlocked(w).is_empty(), "no achievements in an old save")
	w.day_index = 400
	var fresh := AchievementService.evaluate(w)
	check("first_month" in fresh and "first_year" in fresh, "time achievements unlock")
	var again := AchievementService.evaluate(w)
	check(again.is_empty(), "unlocks only once")
	check(int(AchievementService.unlocked(w)["first_month"]) == 400, "unlock day stored")
