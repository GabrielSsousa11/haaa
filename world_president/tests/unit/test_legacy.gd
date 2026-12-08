extends TestCase
## WORLD LEGACY (section 11): snapshot kept, limited start for old saves,
## normalisation (no change = 50, bounded under extreme changes), weights and
## bands, context (shared luck is not competence), sustainability (end-of-term
## spree), achievements (sustained streak, minimum period, date), records that
## are never rewritten, gallery (realistic vs sandbox) and continuity (closing a
## term changes nothing else in the match).

static var _base: Dictionary = {}


static func world(seed_v: int = 42) -> WorldState:
	if not _base.has(seed_v):
		_base[seed_v] = new_world(seed_v).to_dict()
	return WorldState.from_dict(_base[seed_v].duplicate(true))


static func fresh_gallery() -> void:
	LegacyEngine.gallery_path = "user://legacy_gallery_test.json"
	if FileAccess.file_exists(LegacyEngine.gallery_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(LegacyEngine.gallery_path))


static func outside_legacy(w: WorldState) -> PackedByteArray:
	var d := w.to_dict()
	for cd in (d.get("countries", {}) as Dictionary).values():
		var sec: Dictionary = (cd as Dictionary).get("sectors", {})
		for k in ["legacy", "agenda"]:
			sec.erase(k)
	return canon(d)


func test_snapshot_is_kept_and_old_saves_are_flagged() -> void:
	var w := world()
	var c := w.player()
	LegacyEngine.step_month(w, c)
	var cur: Dictionary = LegacyEngine.st(c)["current"]
	check(not bool(cur["limited"]), "a new match starts a full record")
	var snap := (cur["snap"] as Dictionary).duplicate(true)
	c.inflation += 0.05
	c.real_gdp *= 1.1
	LegacyEngine.step_month(w, c)
	LegacyEngine.evaluate(w, c)
	check(var_to_bytes(LegacyEngine.st(c)["current"]["snap"]) == var_to_bytes(snap), "the start snapshot is never overwritten")
	for k in ["real_gdp", "gdp_pc", "inflation", "unemployment", "debt", "primary", "poverty", "inequality", "hdi", "industry_capacity",
			"energy_capacity", "transport", "crime", "market_access", "approval", "stability", "plan"]:
		check(snap.has(k), "snapshot has " + k)
	var w2 := world()
	w2.day_index += 400
	var c2 := w2.player()
	LegacyEngine.step_month(w2, c2)
	check(bool(LegacyEngine.st(c2)["current"]["limited"]), "an old save starts a limited record at the update")
	check((LegacyEngine.st(c2)["terms"] as Array).is_empty(), "no invented history")


func test_no_change_scores_fifty_and_scores_are_bounded() -> void:
	var w := world()
	var c := w.player()
	LegacyEngine.begin_term(w, c, false)
	var ev := LegacyEngine.evaluate(w, c)
	for d in ["social", "infrastructure", "industry_tech", "diplomacy", "security", "goals"]:
		check_near(float(ev["scores"][d]), 50.0, 1e-6, d + ": no change = 50")
	# Extreme changes cannot explode the score.
	c.debt = c.debt * 5.0
	c.real_gdp *= 3.0
	c.hdi = 1.0
	c.stability = 0.0
	var ev2 := LegacyEngine.evaluate(w, c)
	for d in LegacyEngine.DIMENSIONS:
		var s := float(ev2["scores"][d])
		check(s >= 0.0 and s <= 100.0, "%s bounded (%f)" % [d, s])
	check(float(ev2["total"]) >= 0.0 and float(ev2["total"]) <= 100.0, "total bounded")


func test_weights_and_bands() -> void:
	var w := world()
	var tot := 0.0
	for d in LegacyEngine.DEFAULT_WEIGHTS:
		tot += float(LegacyEngine.DEFAULT_WEIGHTS[d])
	check_near(tot, 1.0, 1e-9, "weights sum to 100%")
	w.globals["legacy_weights"] = {"economy": 0.6}
	var wt := LegacyEngine.weights(w)
	var t2 := 0.0
	for d in wt:
		t2 += float(wt[d])
	check_near(t2, 1.0, 1e-9, "configured weights are renormalised")
	check(float(wt["economy"]) > 0.4, "configuration takes effect")
	var cases := [[100.0, "exceptional"], [95.0, "exceptional"], [94.9, "high"], [85.0, "high"], [70.0, "successful"], [55.0, "moderate"],
		[40.0, "struggling"], [20.0, "low"], [19.9, "crisis"], [0.0, "crisis"]]
	for x in cases:
		check(LegacyEngine.band(float(x[0])) == str(x[1]), "band of %s" % str(x[0]))


func test_shared_luck_is_not_competence() -> void:
	var w := world()
	var c := w.player()
	LegacyEngine.begin_term(w, c, false)
	LegacyEngine.st(c)["current"]["months"] = 24
	# A boom for everyone: the player grows exactly like everyone else.
	for cid in w.country_order:
		w.country(cid).real_gdp *= 1.1
	var ctx := LegacyEngine.context(w, c, LegacyEngine.st(c)["current"])
	check_near(float(ctx["relative"]), 0.0, 1e-6, "same growth as peers: no credit")
	check(float(ctx["growth"]) > 0.04, "the country did grow")
	# Outperforming the peers earns credit.
	c.real_gdp *= 1.05
	ctx = LegacyEngine.context(w, c, LegacyEngine.st(c)["current"])
	check(float(ctx["relative"]) > 0.3, "growing more than comparable countries counts")


func test_end_of_term_spree_lowers_the_fiscal_score() -> void:
	var w := world()
	var c := w.player()
	LegacyEngine.begin_term(w, c, false)
	for i in 24:
		LegacyEngine.step_month(w, c)
	var before := float(LegacyEngine.evaluate(w, c)["scores"]["fiscal"])
	# The last month's primary balance falls 4 p.p. of GDP below the term average.
	c.primary_balance -= 0.04 * c.nominal_gdp()
	var after := float(LegacyEngine.evaluate(w, c)["scores"]["fiscal"])
	check(after < before - 3.0, "spending more in the last month costs fiscal score (%.1f → %.1f)" % [before, after])


func test_achievements_need_a_sustained_streak() -> void:
	var w := world()
	var c := w.player()
	LegacyEngine.begin_term(w, c, false)
	var s := LegacyEngine.st(c)
	s["current"]["snap"]["poverty"] = IndicatorCatalog.value(c, w.globals, "poverty") * 2.0  # poverty halved since the start
	s["current"]["months"] = 30
	for i in 11:
		LegacyAchievements.step(w, c, s)
	check(not s["achievements"].has("poverty_reduction"), "11 months are not enough")
	# A month without the condition resets the streak.
	var keep: float = s["current"]["snap"]["poverty"]
	s["current"]["snap"]["poverty"] = 0.0
	LegacyAchievements.step(w, c, s)
	check(int(s["streaks"]["poverty_reduction"]) == 0, "streak resets")
	s["current"]["snap"]["poverty"] = keep
	for i in 12:
		LegacyAchievements.step(w, c, s)
	check(s["achievements"].has("poverty_reduction"), "12 months in a row unlock it")
	check(int(s["achievements"]["poverty_reduction"]["day"]) == w.day_index, "date recorded")
	# Minimum time in office.
	var w2 := world()
	var c2 := w2.player()
	LegacyEngine.begin_term(w2, c2, false)
	var s2 := LegacyEngine.st(c2)
	s2["current"]["snap"]["poverty"] = IndicatorCatalog.value(c2, w2.globals, "poverty") * 2.0
	s2["current"]["months"] = 5
	for i in 12:
		LegacyAchievements.step(w2, c2, s2)
	check(not s2["achievements"].has("poverty_reduction"), "minimum term length respected")


func test_closing_records_and_continuity() -> void:
	fresh_gallery()
	var w := world()
	var c := w.player()
	LegacyEngine.step_month(w, c)
	for i in 6:
		w.day_index += 30
		LegacyEngine.step_month(w, c)
	var before := outside_legacy(w)
	var r := TermService.end_term(w, c, "election_won")
	check(outside_legacy(w) == before, "closing a term changes nothing else in the match")
	var rec: Dictionary = r["legacy"]
	check(int(rec["index"]) == 1 and str(rec["reason"]) == "election_won", "term 1 recorded")
	check(float(rec["score"]) >= 0.0 and float(rec["score"]) <= 100.0 and LegacyEngine.band(float(rec["score"])) == str(rec["band"]), "score and band")
	for k in ["country", "start_day", "end_day", "months", "scores", "start", "end", "achievements", "projects", "promises", "crises", "mode"]:
		check(rec.has(k), "record has " + k)
	check(int(LegacyEngine.st(c)["current"]["start_day"]) == w.day_index and int(LegacyEngine.st(c)["current"]["months"]) == 0, "re-election starts a new record")
	var copy := var_to_bytes(rec)
	w.day_index += 60
	LegacyEngine.step_month(w, c)
	TermService.end_term(w, c, "election_lost")
	var terms: Array = LegacyEngine.st(c)["terms"]
	check(terms.size() == 2 and var_to_bytes(terms[0]) == copy, "earlier records are never rewritten")
	var gal := LegacyEngine.gallery()
	check(gal.size() == 2, "both terms in the local gallery")
	check(LegacyEngine.gallery_of(true).size() == 2 and LegacyEngine.gallery_of(false).is_empty(), "realistic matches kept apart from sandbox")
	TermService.end_term(w, c, "election_won")
	check(LegacyEngine.gallery().size() == 3, "gallery grows by term, no duplicates")
	fresh_gallery()


func test_sandbox_terms_are_flagged() -> void:
	fresh_gallery()
	var w := world()
	w.globals["mode"] = "sandbox"
	GameModes.options(w)["instant_construction"] = true
	var c := w.player()
	LegacyEngine.step_month(w, c)
	var rec: Dictionary = TermService.end_term(w, c, "election_won")["legacy"]
	if GameModes.mode(w) == "sandbox":
		check("instant_construction" in rec["advantages"], "mode advantages recorded")
		check(LegacyEngine.gallery_of(false).size() == 1, "sandbox goes to the sandbox gallery")
	fresh_gallery()
