class_name DiplomacyEngine
extends RefCounted
## Bilateral relations (-100..+100), diplomatic actions, treaties, sanctions,
## embargoes, bilateral tariffs, trade contracts and international
## organizations with simplified entry and voting rules (sections 21 and 22).
##
## relation = structural base (shared organizations, region, regime similarity)
##          + accumulated changes (actions, events, decaying)
##          + current modifiers (treaties, sanctions, embassies, conflicts)

const ACTIONS := {
	"improve_relations": {"delta": 5.0, "cooldown": 6, "cost": 0.0},
	"open_embassy": {"delta": 4.0, "cooldown": 24, "cost": 0.02},
	"official_visit": {"delta": 6.0, "cooldown": 12, "cost": 0.005},
	"humanitarian_aid": {"delta": 0.0, "cooldown": 3, "cost": 0.0},
	"propose_treaty": {"delta": 0.0, "cooldown": 6, "cost": 0.0},
	"negotiate_trade": {"delta": 3.0, "cooldown": 12, "cost": 0.0},
	"form_alliance": {"delta": 0.0, "cooldown": 12, "cost": 0.0},
	"request_support": {"delta": -1.0, "cooldown": 6, "cost": 0.0},
	"apply_sanctions": {"delta": -20.0, "cooldown": 3, "cost": 0.0},
	"lift_sanctions": {"delta": 8.0, "cooldown": 3, "cost": 0.0},
	"mediate_conflict": {"delta": 2.0, "cooldown": 6, "cost": 0.01},
	"propose_ceasefire": {"delta": 0.0, "cooldown": 3, "cost": 0.0},
	"break_relations": {"delta": -40.0, "cooldown": 12, "cost": 0.0},
	"science_cooperation": {"delta": 3.0, "cooldown": 12, "cost": 0.0},
}
const TREATIES := ["trade_agreement", "defense_pact", "non_aggression", "science", "climate"]
const TREATY_MOD := {"trade_agreement": 8.0, "defense_pact": 15.0, "non_aggression": 6.0, "science": 4.0, "climate": 3.0}
const PARTNERS := 10


static func key(a: String, b: String) -> String:
	return a + "|" + b if a < b else b + "|" + a


static func _dist(a: CountryState, b: CountryState) -> float:
	var la := deg_to_rad(a.lat)
	var lb := deg_to_rad(b.lat)
	var dl := deg_to_rad(a.lon - b.lon)
	var x := sin(la) * sin(lb) + cos(la) * cos(lb) * cos(dl)
	return maxf(acos(clampf(x, -1.0, 1.0)) * 6371.0, 300.0)


static func initial_state(w: WorldState) -> Dictionary:
	var orgs := {}
	for cid in w.country_order:
		var c := w.country(cid)
		for o in c.organizations:
			if not orgs.has(o):
				orgs[o] = []
			orgs[o].append(cid)
	# Global institutions: every playable country except observers.
	for o in ["UN", "IMF", "WB"]:
		orgs[o] = []
		for cid in w.country_order:
			if o == "UN" and cid in ["PSE", "VAT"]:
				continue  # observer states
			if o != "UN" and cid in ["PRK", "CUB", "VAT", "PSE", "LIE", "MCO", "AND"]:
				continue
			orgs[o].append(cid)
	orgs["UNSC"] = SectorCatalog.UNSC_PERMANENT.duplicate()
	orgs["WTO"] = []
	for cid in w.country_order:
		if not cid in ["PRK", "IRN", "VAT", "PSE", "ETH", "IRQ", "SYR", "TKM", "SRB", "BIH", "SSD", "SOM", "LBY", "LBN", "SDN", "BTN", "UZB", "AZE", "DZA", "AND", "MCO", "SMR", "TLS", "ERI"]:
			orgs["WTO"].append(cid)
	var state := {"orgs": orgs, "custom_orgs": {}, "treaties": [], "sanctions": {}, "embargoes": {}, "tariffs": {},
		"contracts": [], "broken": {}, "pair_mods": {}, "cooldowns": {}, "partners": {}, "access": {}, "next_treaty": 1,
		"influence": {}, "votes": []}
	_compute_partners(w, state)
	return state


## Main trade partners by a gravity rule: GDP products over distance, with a
## bonus for shared trade blocs.
static func _compute_partners(w: WorldState, state: Dictionary) -> void:
	var partners := {}
	for a in w.country_order:
		var ca := w.country(a)
		var scores: Array = []
		for b in w.country_order:
			if a == b:
				continue
			var cb := w.country(b)
			var s := ca.gdp_usd_bn() * cb.gdp_usd_bn() / pow(_dist(ca, cb), 1.1)
			for o in ca.organizations:
				if o in cb.organizations and o in ["EU", "MERCOSUR", "USMCA", "ASEAN", "GCC"]:
					s *= 2.5
			scores.append([s, b])
		scores.sort_custom(func(x: Array, y: Array) -> bool: return float(x[0]) > float(y[0]))
		var top := scores.slice(0, PARTNERS)
		var tot := 0.0
		for t in top:
			tot += float(t[0])
		var m := {}
		for t in top:
			m[t[1]] = float(t[0]) / maxf(tot, 1e-12)
		partners[a] = m
	state["partners"] = partners


static func trade_share(w: WorldState, a: String, b: String) -> float:
	var d: Dictionary = w.globals.get("diplomacy", {})
	return float(d.get("partners", {}).get(a, {}).get(b, 0.0))


static func market_access(c: CountryState, g: Dictionary) -> float:
	var d: Dictionary = g.get("diplomacy", {})
	return float(d.get("access", {}).get(c.id, 1.0))


static func _recompute_pair_mods(w: WorldState) -> void:
	var d: Dictionary = w.globals["diplomacy"]
	var mods := {}
	for t in d["treaties"]:
		var m: Array = t["members"]
		for i in m.size():
			for j in range(i + 1, m.size()):
				var k := key(m[i], m[j])
				mods[k] = float(mods.get(k, 0.0)) + float(TREATY_MOD.get(t["type"], 3.0))
	for sk in d["sanctions"]:
		var parts: PackedStringArray = sk.split(">")
		var k2 := key(parts[0], parts[1])
		mods[k2] = float(mods.get(k2, 0.0)) - 25.0 * float(d["sanctions"][sk]["severity"])
	for bk in d["broken"]:
		mods[bk] = float(mods.get(bk, 0.0)) - 30.0
	for cf in w.globals.get("conflicts", []):
		var k3 := key(cf["a"], cf["b"])
		mods[k3] = float(mods.get(k3, 0.0)) - 60.0
	d["pair_mods"] = mods


## Monthly: market access under sanctions, decay of accumulated changes,
## treaty expiry, influence.
static func step_world(w: WorldState) -> void:
	var d: Dictionary = w.globals["diplomacy"]
	var month := int(w.day_index / 30)
	# Access to world markets: share of trade with countries that sanction you.
	var access := {}
	for sk in d["sanctions"]:
		var parts: PackedStringArray = sk.split(">")
		var sanctioner := w.country(parts[0])
		var target := parts[1]
		if sanctioner == null:
			continue
		var weight := clampf(sanctioner.gdp_usd_bn() / 25000.0, 0.01, 0.5) + trade_share(w, target, parts[0])
		access[target] = float(access.get(target, 0.0)) + weight * float(d["sanctions"][sk]["severity"])
	for ek in d["embargoes"]:
		var parts2: PackedStringArray = ek.split(">")
		access[parts2[1]] = float(access.get(parts2[1], 0.0)) + 0.5 * trade_share(w, parts2[1], parts2[0])
	var acc := {}
	for cid in access:
		acc[cid] = clampf(1.0 - float(access[cid]), 0.3, 1.0)
	d["access"] = acc
	# Accumulated relation changes slowly fade (memory), 2% per month.
	for k in w.relation_deltas.keys():
		var v := float(w.relation_deltas[k]) * 0.98
		if absf(v) < 0.05:
			w.relation_deltas.erase(k)
		else:
			w.relation_deltas[k] = v
	var keep: Array = []
	for t in d["treaties"]:
		if int(t.get("months_left", -1)) > 0:
			t["months_left"] = int(t["months_left"]) - 1
			if int(t["months_left"]) == 0:
				continue
		keep.append(t)
	d["treaties"] = keep
	for sk2 in d["sanctions"].keys():
		var s: Dictionary = d["sanctions"][sk2]
		if int(s.get("months_left", -1)) > 0:
			s["months_left"] = int(s["months_left"]) - 1
			if int(s["months_left"]) == 0:
				d["sanctions"].erase(sk2)
	_recompute_pair_mods(w)
	# Regional influence: economic weight, military capability and partners' goodwill.
	if month % 3 == 0:
		var infl := {}
		for cid in w.country_order:
			var c := w.country(cid)
			var good := 0.0
			for p in d["partners"].get(cid, {}):
				good += w.relation(cid, p) * float(d["partners"][cid][p])
			infl[cid] = c.gdp_usd_bn() / 1000.0 + float(c.sectors["military"]["power"]) * 0.02 + good * 0.05 + 0.5 * float(c.organizations.size())
		d["influence"] = infl


static func cooldown_left(w: WorldState, a: String, b: String, action: String) -> int:
	var d: Dictionary = w.globals["diplomacy"]
	var until := int(d["cooldowns"].get(a + ">" + b + ":" + action, -1))
	return maxi(0, until - int(w.day_index / 30))


## Probability that `target` accepts a proposal from `from` (WORLD AI rule).
static func acceptance(w: WorldState, from: String, target: String, kind: String) -> float:
	var rel := w.relation(from, target)
	var t := w.country(target)
	var f := w.country(from)
	var p := 0.5 + rel / 150.0
	match kind:
		"trade_agreement":
			p += 0.15 if t.personality in ["liberal", "pragmatic", "technocrat"] else (-0.15 if t.personality in ["isolationist", "nationalist"] else 0.0)
			p += 0.2 * trade_share(w, target, from) * 5.0
		"defense_pact":
			p -= 0.25
			p += 0.2 if t.personality in ["conservative", "nationalist"] and rel > 40.0 else 0.0
		"climate":
			p += 0.25 if t.personality == "environmentalist" else 0.0
		"science":
			p += 0.1
	if f.is_autocratic() != t.is_autocratic():
		p -= 0.1
	return clampf(p, 0.02, 0.97)


## Executes a diplomatic action. params may include treaty type, amount, severity...
## Returns {ok, error?, accepted?, cost (USD bn)}.
static func act(w: WorldState, from: String, target: String, action: String, params: Dictionary, rng: SimRng) -> Dictionary:
	if not ACTIONS.has(action):
		return {"ok": false, "error": "dip.err_action"}
	if from == target or w.country(target) == null:
		return {"ok": false, "error": "dip.err_target"}
	if cooldown_left(w, from, target, action) > 0:
		return {"ok": false, "error": "dip.err_cooldown", "months": cooldown_left(w, from, target, action)}
	var d: Dictionary = w.globals["diplomacy"]
	var spec: Dictionary = ACTIONS[action]
	var k := key(from, target)
	var res := {"ok": true, "cost": float(spec["cost"])}
	match action:
		"open_embassy":
			d["broken"].erase(k)
		"humanitarian_aid":
			var amount := clampf(float(params.get("amount", 0.1)), 0.001, 50.0)
			var tc := w.country(target)
			w.change_relation(from, target, clampf(amount / maxf(tc.gdp_usd_bn(), 0.1) * 400.0, 1.0, 20.0))
			tc.approval_modifier += 0.003
			res["cost"] = amount
		"propose_treaty", "negotiate_trade", "form_alliance", "science_cooperation":
			var kind := str(params.get("type", "trade_agreement"))
			if action == "negotiate_trade":
				kind = "trade_agreement"
			elif action == "form_alliance":
				kind = "defense_pact"
				if w.relation(from, target) < 40.0:
					return {"ok": false, "error": "dip.err_relation"}
			elif action == "science_cooperation":
				kind = "science"
			if not kind in TREATIES:
				return {"ok": false, "error": "dip.err_treaty"}
			var p := acceptance(w, from, target, kind)
			var accepted := rng.chance(p) if rng != null else p > 0.5
			res["accepted"] = accepted
			res["probability"] = p
			if accepted:
				d["treaties"].append({"id": "T%d" % int(d["next_treaty"]), "type": kind, "members": [from, target],
					"months_left": int(params.get("months", -1)), "since": int(w.day_index / 30)})
				d["next_treaty"] = int(d["next_treaty"]) + 1
				if kind == "trade_agreement":
					for cid in [from, target]:
						var c := w.country(cid)
						c.export_volume *= 1.0 + 0.01 * trade_share(w, cid, target if cid == from else from) * 5.0
				if kind == "science":
					TechEngine.add_cooperation(w.country(from), 0.5)
					TechEngine.add_cooperation(w.country(target), 0.5)
			else:
				w.change_relation(from, target, -1.0)
		"request_support":
			var p2 := clampf(0.3 + w.relation(from, target) / 120.0, 0.02, 0.95)
			res["accepted"] = rng.chance(p2) if rng != null else p2 > 0.5
			res["probability"] = p2
		"apply_sanctions":
			var sev := clampf(float(params.get("severity", 0.5)), 0.1, 1.0)
			d["sanctions"][from + ">" + target] = {"severity": sev, "months_left": int(params.get("months", -1))}
			var cf := w.country(from)
			cf.export_volume *= 1.0 - 0.02 * sev * trade_share(w, from, target) * 5.0
			if str(params.get("embargo", "")) != "":
				d["embargoes"][from + ">" + target] = {"resource": str(params["embargo"])}
		"lift_sanctions":
			d["sanctions"].erase(from + ">" + target)
			d["embargoes"].erase(from + ">" + target)
		"break_relations":
			d["broken"][k] = true
			for t in d["treaties"]:
				if from in t["members"] and target in t["members"]:
					t["months_left"] = 1
		"mediate_conflict", "propose_ceasefire":
			var found := false
			for c2 in w.globals.get("conflicts", []):
				if target in [c2["a"], c2["b"]]:
					c2["mediation"] = float(c2.get("mediation", 0.0)) + (0.3 if action == "mediate_conflict" else 0.15)
					found = true
			if not found:
				return {"ok": false, "error": "dip.err_no_conflict"}
	w.change_relation(from, target, float(spec["delta"]))
	d["cooldowns"][from + ">" + target + ":" + action] = int(w.day_index / 30) + int(spec["cooldown"])
	_recompute_pair_mods(w)
	return res


## Bilateral tariff applied by `from` on goods of `target` (0..1).
static func set_tariff(w: WorldState, from: String, target: String, rate: float) -> void:
	var d: Dictionary = w.globals["diplomacy"]
	var r := clampf(rate, 0.0, 1.0)
	var prev := float(d["tariffs"].get(from + ">" + target, 0.0))
	if r <= 0.0:
		d["tariffs"].erase(from + ">" + target)
	else:
		d["tariffs"][from + ">" + target] = r
	w.change_relation(from, target, -(r - prev) * 40.0)
	var share := trade_share(w, target, from)
	var tc := w.country(target)
	tc.export_volume *= 1.0 - (r - prev) * share * 0.8
	tc.exports *= 1.0 - (r - prev) * share * 0.8
	w.world["trade_tension"] = clampf(float(w.world.get("trade_tension", 0.0)) + (r - prev) * share, 0.0, 1.0)


# --- Organizations -------------------------------------------------------------------------
static func members(w: WorldState, org: String) -> Array:
	var d: Dictionary = w.globals["diplomacy"]
	if d["orgs"].has(org):
		return d["orgs"][org]
	return d["custom_orgs"].get(org, {}).get("members", [])


static func _rule_ok(w: WorldState, cid: String, rule: String) -> bool:
	var c := w.country(cid)
	match rule:
		"permanent_only":
			return false
		"europe_or_north_america":
			return "Europe" in c.region or "North America" in c.region
		"europe_democracy":
			return "Europe" in c.region and not c.is_autocratic()
		"south_america":
			return "Latin" in c.region and c.lat < 13.0
		"africa":
			return "Africa" in c.region
		"southeast_asia":
			return "East Asia" in c.region and c.lat < 25.0 and c.lon > 90.0
		"oil_exporter":
			return float(c.sectors["resources"]["oil"]["net_trade"]) > 300.0
		"large_economy":
			return c.gdp_usd_bn() > 1000.0
		"large_advanced_economy":
			return c.gdp_usd_bn() > 1500.0 and c.income_group == "HIC"
		"gulf":
			return cid in ["SAU", "ARE", "KWT", "QAT", "BHR", "OMN", "IRQ", "YEM"]
		"north_america":
			return "North America" in c.region or cid == "MEX"
		"tariff_below_15":
			return float(c.tax_rates.get("tariff", 0.0)) < 0.15
	return true


## Membership request: rule check, then each member votes (relation-based).
static func apply_membership(w: WorldState, cid: String, org: String, rng: SimRng) -> Dictionary:
	var d: Dictionary = w.globals["diplomacy"]
	var custom: bool = d["custom_orgs"].has(org)
	if not custom and not SectorCatalog.ORGANIZATIONS.has(org):
		return {"ok": false, "error": "org.err_unknown"}
	var mem := members(w, org)
	if cid in mem:
		return {"ok": false, "error": "org.err_member"}
	var spec: Dictionary = d["custom_orgs"][org] if custom else SectorCatalog.ORGANIZATIONS[org]
	if not custom and not _rule_ok(w, cid, str(spec["rule"])):
		return {"ok": false, "error": "org.err_rule"}
	var avg := 0.0
	for m in mem:
		avg += w.relation(cid, m)
	avg /= maxf(float(mem.size()), 1.0)
	if avg < float(spec.get("entry", 0.0)):
		return {"ok": false, "error": "org.err_relations", "average": avg}
	var yes := 0
	for m in mem:
		var p := clampf(0.5 + w.relation(cid, m) / 100.0, 0.05, 0.98)
		if rng == null or rng.chance(p):
			yes += 1
	var needed := float(spec.get("vote", 0.67))
	var share := float(yes) / maxf(float(mem.size()), 1.0)
	var approved := mem.is_empty() or share >= needed
	if approved:
		mem.append(cid)
		w.country(cid).organizations.append(org)
	d["votes"].append({"org": org, "country": cid, "share": share, "approved": approved, "month": int(w.day_index / 30)})
	return {"ok": true, "approved": approved, "share": share, "needed": needed}


static func leave(w: WorldState, cid: String, org: String) -> void:
	var mem := members(w, org)
	mem.erase(cid)
	w.country(cid).organizations.erase(org)
	for m in mem:
		w.change_relation(cid, m, -6.0)


## Fictional organization created during the match.
static func create_org(w: WorldState, founder: String, name: String, type: String, invited: Array, rng: SimRng) -> Dictionary:
	var d: Dictionary = w.globals["diplomacy"]
	var code := name.strip_edges().substr(0, 24)
	if code == "" or d["custom_orgs"].has(code) or SectorCatalog.ORGANIZATIONS.has(code):
		return {"ok": false, "error": "org.err_name"}
	var org := {"name": code, "type": type, "members": [founder], "entry": 10.0, "vote": 0.67, "founder": founder,
		"since": int(w.day_index / 30)}
	d["custom_orgs"][code] = org
	w.country(founder).organizations.append(code)
	var joined: Array = []
	for cid in invited:
		if w.country(str(cid)) == null or str(cid) == founder:
			continue
		var p := acceptance(w, founder, str(cid), "trade_agreement" if type != "defense" else "defense_pact")
		if rng == null or rng.chance(p):
			org["members"].append(str(cid))
			w.country(str(cid)).organizations.append(code)
			joined.append(cid)
	return {"ok": true, "joined": joined}
