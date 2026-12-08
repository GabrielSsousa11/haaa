class_name ElectionEngine
extends RefCounted
## Elections and approval by social segment (section 32).
##
## aprovacao_nova = aprovacao_anterior * persistencia + avaliacao_atual * (1 - persistencia)
##
## The current evaluation combines the macro factors of PoliticalEngine
## (inflation, employment, growth, taxes, social effort) with sector factors:
## income, health, education, security, corruption, promises kept or broken,
## crises and institutional freedoms. Each social segment weighs them with
## its own satisfaction (SocietyEngine). Parties and candidates are fictional.
##
## Electoral calendar: polls during the last 12 months, campaign actions,
## a simulated debate one month before the vote, first round, count, runoff
## where the system uses one, coalitions in parliamentary systems, transition
## and term limits. Whether the match continues after a defeat depends on the
## game mode (GameModes).

const PERSISTENCE_WEEKLY := 0.92
const PERSISTENCE_SEGMENT := 0.8
const RUNOFF_SYSTEMS := ["presidential", "semi_presidential"]
const POLL_SAMPLE := 1200
const MAX_CAMPAIGN_ACTIONS := 12
const CAMPAIGN_ACTIONS := {
	"rally": {"approval": 0.006, "segment": 0.04},
	"ads": {"approval": 0.004, "segment": 0.0},
	"door_to_door": {"approval": 0.003, "segment": 0.06},
	"debate_prep": {"approval": 0.0, "segment": 0.0, "debate": 0.15},
}
## Promise checks compare the indicator at the promise with its current value.
const PROMISES := {
	"lower_inflation": {"field": "inflation", "better": "lower", "margin": 0.005},
	"create_jobs": {"field": "unemployment", "better": "lower", "margin": 0.003},
	"no_tax_increase": {"field": "tax_burden", "better": "lower_or_equal", "margin": 0.005},
	"fight_corruption": {"field": "corruption", "better": "lower", "margin": 0.01},
	"reduce_poverty": {"field": "poverty", "better": "lower", "margin": 0.003},
	"grow_economy": {"field": "growth_yoy", "better": "higher_than", "value": 0.02},
}


static func smooth(previous: float, current: float, persistence: float) -> float:
	return previous * persistence + current * (1.0 - persistence)


static func campaign(c: CountryState) -> Dictionary:
	if not c.sectors.has("campaign"):
		c.sectors["campaign"] = {"promises": [], "spent": 0.0, "debate": 0.0, "coalition": [], "polls": [],
			"terms_served": 0, "term_limit": SectorSetup.term_limit_for(c)}
	var k: Dictionary = c.sectors["campaign"]
	for f in ["segment_approval", "candidates", "parties", "actions_used", "debate_done", "runoff", "last_result"]:
		if not k.has(f):
			k[f] = {} if f in ["segment_approval", "last_result", "runoff"] else ([] if f in ["candidates", "parties"] else 0)
	return k


# --- Approval -----------------------------------------------------------------------------------
## Sector contributions to the current evaluation (each in approval points).
static func sector_factors(c: CountryState) -> Dictionary:
	var f := {}
	if c.sectors.is_empty() or not c.sectors.has("health"):
		return f
	var h: Dictionary = c.sectors["health"]
	var ed: Dictionary = c.sectors["education"]
	var sec: Dictionary = c.sectors["security"]
	f["income"] = 0.15 * clampf(c.growth_yoy - c.pop_growth - 0.01, -0.1, 0.1)
	f["health"] = 0.08 * clampf(float(h.get("coverage", 0.0)) - float(h.get("base_coverage", h.get("coverage", 0.0))), -0.3, 0.3) \
		- 0.15 * float(h.get("epidemic", 0.0))
	f["education"] = 0.05 * clampf(float(ed.get("quality", 1.0)) - 1.0, -0.3, 0.3)
	f["security"] = -0.2 * clampf(float(sec.get("crime", 0.0)) - float(sec.get("base_crime", sec.get("crime", 0.0))), -0.3, 0.3)
	f["corruption"] = -0.1 * maxf(0.0, float(sec.get("corruption", 0.0)) - 0.3)
	f["promises"] = promise_balance(c) * 0.015
	# WORLD AGENDA 10.8: credibility and open promises (bounded ±0.03; 0 without an agenda).
	f["agenda"] = AgendaEngine.approval_factor(c)
	f["crises"] = -0.04 * float(c.sectors["energy"].get("shortage", 0.0)) * 10.0 - 0.05 * (1.0 - float(c.sectors["society"].get("food_security", 1.0)))
	f["freedoms"] = 0.03 * (float(sec.get("trust", 0.5)) - 0.5)
	return f


## Complete breakdown (macro + sector) for explanations in the UI.
static func factors(c: CountryState) -> Dictionary:
	var ref := maxf(c.reference_inflation, maxf(0.04, c.inflation_target + 0.01))
	var f := {
		"base": c.approval_base, "honeymoon": c.honeymoon, "events": c.approval_modifier,
		"employment": -ModelParams.get_p("approval_unemployment") * (c.unemployment - c.reference_unemployment),
		"inflation": -ModelParams.get_p("approval_inflation") * maxf(0.0, c.inflation - ref) + 0.3 * clampf(c.reference_inflation - c.inflation, 0.0, 0.2),
		"growth": ModelParams.get_p("approval_growth") * clampf(c.growth_yoy - c.potential_growth, -0.05, 0.04),
		"taxes": -ModelParams.get_p("approval_tax") * (c.tax_burden() - c.reference_tax_burden),
		"social": ModelParams.get_p("approval_social") * PoliticalEngine.social_effort(c),
		"protests": -0.25 * c.protest_level,
		"default": -0.08 if c.in_default else 0.0,
	}
	f.merge(sector_factors(c))
	return f


## Monthly: approval of each segment, from its satisfaction and the national evaluation.
static func step_segments(c: CountryState) -> void:
	if not c.sectors.has("society"):
		return
	var k := campaign(c)
	var target := PoliticalEngine.approval_target(c)
	var seg: Dictionary = c.sectors["society"]["segments"]
	for s in seg:
		var sat := float(seg[s].get("satisfaction", 0.5))
		var cur := clampf(target + 0.6 * (sat - 0.5), 0.02, 0.98)
		k["segment_approval"][s] = smooth(float(k["segment_approval"].get(s, cur)), cur, PERSISTENCE_SEGMENT)


# --- Promises -----------------------------------------------------------------------------------
static func _promise_value(c: CountryState, field: String) -> float:
	match field:
		"tax_burden":
			return c.tax_burden()
		"corruption":
			return float(c.sectors["security"].get("corruption", 0.0))
	return float(c.get(field))


static func make_promise(c: CountryState, id: String, month: int) -> Dictionary:
	if not PROMISES.has(id):
		return {"ok": false, "error": "elec.err_promise"}
	var k := campaign(c)
	for p in k["promises"]:
		if str(p["id"]) == id:
			return {"ok": false, "error": "elec.err_promised"}
	k["promises"].append({"id": id, "start": _promise_value(c, str(PROMISES[id]["field"])), "month": month})
	c.approval_modifier = clampf(c.approval_modifier + 0.01, -0.3, 0.3)
	return {"ok": true}


## +1 per promise being kept, -1.5 per promise being broken (voters punish more).
static func promise_balance(c: CountryState) -> float:
	var b := 0.0
	for p in c.sectors.get("campaign", {}).get("promises", []):
		var spec: Dictionary = PROMISES.get(str(p["id"]), {})
		if spec.is_empty():
			continue
		var now := _promise_value(c, str(spec["field"]))
		var start := float(p["start"])
		match str(spec["better"]):
			"lower":
				b += 1.0 if now < start - float(spec["margin"]) else (-1.5 if now > start + float(spec["margin"]) else 0.0)
			"lower_or_equal":
				b += 0.5 if now <= start + float(spec["margin"]) else -1.5
			"higher_than":
				b += 1.0 if now > float(spec["value"]) else -1.0
	return b


# --- Campaign, polls, debate ---------------------------------------------------------------------
static func campaign_action(c: CountryState, kind: String, segment: String) -> Dictionary:
	var k := campaign(c)
	if not CAMPAIGN_ACTIONS.has(kind):
		return {"ok": false, "error": "elec.err_action"}
	if not c.has_elections() or c.months_to_election > 12:
		return {"ok": false, "error": "elec.err_not_campaign"}
	if int(k["actions_used"]) >= MAX_CAMPAIGN_ACTIONS:
		return {"ok": false, "error": "elec.err_no_funds"}
	var spec: Dictionary = CAMPAIGN_ACTIONS[kind]
	var used := int(k["actions_used"])
	var dim := 1.0 / (1.0 + 0.15 * used)  # diminishing returns
	k["actions_used"] = used + 1
	c.approval_modifier = clampf(c.approval_modifier + float(spec["approval"]) * dim, -0.3, 0.3)
	var seg: Dictionary = c.sectors["society"]["segments"]
	if segment != "" and seg.has(segment) and float(spec["segment"]) > 0.0:
		seg[segment]["satisfaction"] = clampf(float(seg[segment]["satisfaction"]) + float(spec["segment"]) * dim, 0.0, 1.0)
	k["debate"] = float(k["debate"]) + float(spec.get("debate", 0.0))
	return {"ok": true, "left": MAX_CAMPAIGN_ACTIONS - int(k["actions_used"])}


## Vote intention of the incumbent (first-round share before noise).
static func incumbent_share(c: CountryState) -> float:
	var x := (c.approval - ModelParams.get_p("election_threshold")) * ModelParams.get_p("election_slope")
	var p := 1.0 / (1.0 + exp(-x))   # head-to-head probability proxy
	return clampf(0.22 + 0.5 * p + float(campaign(c).get("debate_effect", 0.0)), 0.05, 0.85)


static func poll(c: CountryState, rng: SimRng, month: int) -> Dictionary:
	var k := campaign(c)
	var share := incumbent_share(c)
	var sd := sqrt(share * (1.0 - share) / float(POLL_SAMPLE))
	var p := {"month": month, "incumbent": clampf(share + rng.normal(sd) + rng.normal(0.01), 0.01, 0.99),
		"margin": 1.96 * sd, "sample": POLL_SAMPLE}
	k["polls"].append(p)
	while k["polls"].size() > 24:
		k["polls"].pop_front()
	return p


static func debate(c: CountryState, rng: SimRng) -> float:
	var k := campaign(c)
	var perf := rng.normal(0.5) + float(k["debate"]) + 0.8 * (c.approval - 0.45)
	var effect := clampf(perf * 0.02, -0.03, 0.03)
	k["debate_effect"] = effect
	k["debate_done"] = 1
	return effect


static func prepare_candidates(c: CountryState, rng: SimRng) -> void:
	var k := campaign(c)
	var n := 2 if not c.gov_system in RUNOFF_SYSTEMS else rng.int_range(3, 5)
	var list: Array = [{"name": "incumbent", "incumbent": true}]
	for i in n - 1:
		list.append({"name": MinistryEngine.generate_name(c, rng), "incumbent": false,
			"ideology": str(rng.pick_key(SectorCatalog.PERSONALITIES)), "strength": rng.range_f(0.5, 1.5)})
	k["candidates"] = list
	if k["parties"].is_empty():
		_make_parties(c, rng)


static func _make_parties(c: CountryState, rng: SimRng) -> void:
	var k := campaign(c)
	var parties: Array = []
	var gov_seats := clampf(c.base_legislative_support * 0.7, 0.15, 0.6)
	parties.append({"id": "P0", "name": "gov", "seats": gov_seats, "in_coalition": true})
	var rest := 1.0 - gov_seats
	var n := rng.int_range(3, 5)
	var w: Array = []
	var tot := 0.0
	for i in n:
		var x := rng.range_f(0.5, 2.0)
		w.append(x)
		tot += x
	for i in n:
		parties.append({"id": "P%d" % (i + 1), "name": MinistryEngine.generate_name(c, rng).split(" ")[1] + " " + str(i + 1),
			"seats": rest * float(w[i]) / tot, "in_coalition": false, "ideology": str(rng.pick_key(SectorCatalog.PERSONALITIES))})
	k["parties"] = parties


## Invites a party into the governing coalition (parliamentary support).
static func join_coalition(c: CountryState, party_id: String, rng: SimRng) -> Dictionary:
	var k := campaign(c)
	if k["parties"].is_empty():
		_make_parties(c, rng)
	for p in k["parties"]:
		if str(p["id"]) == party_id and not p["in_coalition"]:
			var accept := clampf(0.35 + c.approval - 0.45 + 0.3 * float(p["seats"]), 0.05, 0.95)
			if not rng.chance(accept):
				return {"ok": true, "accepted": false, "probability": accept}
			p["in_coalition"] = true
			c.base_legislative_support = clampf(c.base_legislative_support + float(p["seats"]), 0.05, 0.95)
			c.approval_modifier = clampf(c.approval_modifier - 0.005, -0.3, 0.3)  # concessions
			return {"ok": true, "accepted": true, "probability": accept}
	return {"ok": false, "error": "elec.err_party"}


# --- Vote and count -------------------------------------------------------------------------------
## First round (or single round). Returns {shares {name: share}, winner, runoff: bool, turnout}.
static func vote(c: CountryState, rng: SimRng) -> Dictionary:
	var k := campaign(c)
	if k["candidates"].is_empty():
		prepare_candidates(c, rng)
	var inc := clampf(incumbent_share(c) + rng.normal(0.02), 0.03, 0.95)
	var others: Array = k["candidates"].filter(func(x: Dictionary) -> bool: return not x["incumbent"])
	var tot := 0.0
	for o in others:
		tot += float(o["strength"]) * rng.range_f(0.8, 1.2)
	var shares := {"incumbent": inc}
	for o in others:
		shares[o["name"]] = (1.0 - inc) * float(o["strength"]) / maxf(tot, 1e-6)
	var ranking: Array = shares.keys()
	ranking.sort_custom(func(a: String, b: String) -> bool: return float(shares[a]) > float(shares[b]))
	var turnout := clampf(0.55 + 0.25 * c.stability + rng.normal(0.03), 0.3, 0.92)
	var res := {"round": 1, "shares": shares, "ranking": ranking, "turnout": turnout}
	if c.gov_system in RUNOFF_SYSTEMS and float(shares[ranking[0]]) < 0.5 and ranking.size() > 1:
		res["runoff"] = true
		res["finalists"] = [ranking[0], ranking[1]]
		res["winner"] = ""
	else:
		res["runoff"] = false
		res["winner"] = ranking[0]
	k["last_result"] = res
	return res


static func runoff(c: CountryState, rng: SimRng, finalists: Array) -> Dictionary:
	var k := campaign(c)
	var a := str(finalists[0])
	var b := str(finalists[1])
	var sa := float(k["last_result"]["shares"].get(a, 0.5))
	var sb := float(k["last_result"]["shares"].get(b, 0.5))
	var share_a := clampf(sa / maxf(sa + sb, 1e-6) + rng.normal(0.025), 0.02, 0.98)
	var res := {"round": 2, "shares": {a: share_a, b: 1.0 - share_a}, "ranking": [a, b] if share_a >= 0.5 else [b, a],
		"turnout": float(k["last_result"].get("turnout", 0.6)) * 0.97, "runoff": false}
	res["winner"] = res["ranking"][0]
	k["last_result"] = res
	return res


## Monthly electoral calendar for countries with elections.
## Returns "", "campaign_started", "debate", "runoff", "election_won", "election_lost", "term_limit".
static func step_month(w: WorldState, c: CountryState, rng: SimRng, month: int, mode_rules: Dictionary) -> String:
	if not c.has_elections():
		return ""
	var k := campaign(c)
	# Pending runoff (one month after the first round).
	if not k["runoff"].is_empty():
		var fin: Array = k["runoff"]["finalists"]
		k["runoff"] = {}
		var r := runoff(c, rng, fin)
		return _conclude(c, str(r["winner"]) == "incumbent", rng)
	c.months_to_election -= 1
	if c.months_to_election == 12:
		prepare_candidates(c, rng)
		k["actions_used"] = 0
		k["debate"] = 0.0
		k["debate_effect"] = 0.0
		k["debate_done"] = 0
		return "campaign_started"
	if c.months_to_election < 12 and c.months_to_election > 0:
		if c.id == w.player_id or c.months_to_election % 3 == 0:
			poll(c, rng, month)
		if c.months_to_election == 1 and int(k["debate_done"]) == 0:
			debate(c, rng)
			return "debate"
		return ""
	if c.months_to_election > 0:
		return ""
	c.months_to_election = c.term_years * 12
	# Term limit: the incumbent cannot run again (unless the mode removes limits).
	var limit := int(k.get("term_limit", 0))
	if limit > 0 and int(k["terms_served"]) + 1 >= limit and not bool(mode_rules.get("unlimited_terms", false)):
		k["terms_served"] = 0
		_new_government(c, rng)
		return "term_limit"
	var res := vote(c, rng)
	if res["runoff"]:
		k["runoff"] = {"finalists": res["finalists"]}
		c.months_to_election = 0  # resolved next month
		return "runoff"
	return _conclude(c, str(res["winner"]) == "incumbent", rng)


static func _conclude(c: CountryState, won: bool, rng: SimRng) -> String:
	var k := campaign(c)
	if c.months_to_election <= 0:
		c.months_to_election = c.term_years * 12
	k["promises"] = []
	if won:
		k["terms_served"] = int(k["terms_served"]) + 1
		c.honeymoon = 0.04
		c.base_legislative_support = clampf(0.35 + 0.4 * c.approval, 0.3, 0.7)
		return "election_won"
	k["terms_served"] = 0
	_new_government(c, rng)
	return "election_lost"


## Transition: a new government takes office with a fresh mandate.
static func _new_government(c: CountryState, rng: SimRng) -> void:
	c.approval = 0.5
	c.approval_base = 0.47
	c.honeymoon = 0.06
	c.base_legislative_support = rng.range_f(0.48, 0.6)
	c.legislative_support = c.base_legislative_support
	campaign(c)["parties"] = []
