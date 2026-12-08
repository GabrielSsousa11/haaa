class_name MinisterProposalEngine
extends RefCounted
## Ministerial proposals (9.4). A minister detects a problem in the
## simulation state (with the evidence that triggered it), proposes measures
## of their own area, and waits for the player. Nothing is applied by the
## minister (9.7): approval sends the measure through the existing route —
## a bill (Congress or decree) for budget and social programmes, a project
## proposal for megaprojects, or a shortcut to the right screen for
## diplomatic actions.
##
## Proposal fields: id, area, minister, problem, evidence [[key, fmt, value]],
## impacts [[indicator, sign]], risks [keys], spec (what to build), scale,
## cost_usd (a year), months, legislative, route, priority, status, origin,
## created_day, until_day, revisions, notes.

const STATUSES := ["pending", "postponed", "revision", "submitted", "rejected", "expired"]
const OPEN := ["pending", "postponed", "revision"]
const MAX_OPEN := 8
const EXPIRY_DAYS := 180
const REJECT_COOLDOWN_DAYS := 180
const REVISION_DAYS := 30
const MAX_REVISIONS := 2

## Problems each ministry watches. "delay" months of planning lag apply to
## ministers with low planning capacity (9.8 "capacidade de planejamento").
const RULES := ["deficit", "debt_high", "infra_gap", "industry_weak", "energy_gap", "health_queue", "education_weak",
	"poverty", "research_low", "emissions_up", "crime_up", "readiness_low", "trade_access"]


static func _cab(c: CountryState) -> Dictionary:
	return CabinetEngine.cabinet(c)


static func proposals(c: CountryState, statuses: Array = []) -> Array:
	var cab := CabinetEngine.cabinet(c, false)
	var out: Array = []
	for id in cab.get("order", []):
		var p: Dictionary = cab["proposals"][id]
		if statuses.is_empty() or str(p["status"]) in statuses:
			out.append(p)
	return out


static func proposal(c: CountryState, id: String) -> Dictionary:
	return CabinetEngine.cabinet(c, false).get("proposals", {}).get(id, {})


static func of_area(c: CountryState, area: String, statuses: Array = OPEN) -> Array:
	return proposals(c, statuses).filter(func(p: Dictionary) -> bool: return str(p["area"]) == area)


# --- Detection ----------------------------------------------------------------------------
## Returns {area, problem, severity 0..1, evidence, impacts, risks, spec} or {}.
static func detect(c: CountryState, g: Dictionary, rule: String) -> Dictionary:
	var sec := func(s: String) -> Dictionary: return c.sectors.get(s, {})
	match rule:
		"deficit":
			var pb := c.primary_balance_ratio()
			if pb < -0.02:
				return _d("economy", rule, clampf(-pb / 0.06, 0.0, 1.0), [["ind.primary_balance", "signed_pct", pb], ["ind.debt", "pct", c.debt_ratio()]],
					[["primary", 1], ["debt", 1], ["growth", -1]], ["cab.risk.services", "cab.risk.growth"],
					{"type": "spending", "rel": {"administration": -0.08, "subsidies": -0.08}})
		"debt_high":
			var d := c.debt_ratio()
			if d > maxf(0.9 * c.debt_tolerance, 0.6) and c.spending_cap_ratio <= 0.0:
				return _d("economy", rule, clampf((d - 0.6) / 0.6, 0.0, 1.0), [["ind.debt", "pct", d], ["ind.risk_premium", "pct", c.risk_premium]],
					[["debt", 1], ["interest", 1]], ["cab.risk.rigidity"], {"type": "cap"})
		"infra_gap":
			var comps: Dictionary = sec.call("infra").get("components", {})
			var tr := float(comps.get("transport", 1.0))
			var pt := float(comps.get("trade", 1.0))
			if minf(tr, pt) < 0.92:
				var tid := "rail_network" if tr <= pt else "port_modernization"
				return _d("infrastructure", rule, clampf((0.92 - minf(tr, pt)) / 0.3, 0.1, 1.0), [["cab.ev.transport", "num2", tr], ["cab.ev.ports", "num2", pt]],
					[["transport", 1], ["growth", 1], ["debt", -1]], ["cab.risk.overrun", "cab.risk.delay"],
					_mega_or(c, tid, {"type": "spending", "rel": {"infrastructure": 0.1}}))
		"industry_weak":
			var out := 0.0
			var base := 0.0
			for iid in sec.call("industry"):
				var it = c.sectors["industry"][iid]
				if it is Dictionary:
					out += float(it.get("output", 0.0))
					base += float(it.get("base_output", 0.0))
			if base > 0.0 and out / base < 0.97:
				var tid2 := "semiconductor_hub" if MegaprojectEngine.availability(c, "semiconductor_hub")["ok"] and c.income_group in ["HIC", "UMC"] else "industrial_modernization"
				return _d("industry", rule, clampf((0.97 - out / base) / 0.15, 0.1, 1.0), [["cab.ev.industry_vs_start", "signed_pct", out / base - 1.0], ["ind.investment", "pct", c.investment_rate]],
					[["industry_output", 1], ["private_investment", 1], ["primary", -1]], ["cab.risk.competition", "cab.risk.overrun"],
					_mega_or(c, tid2, {"type": "spending", "rel": {"subsidies": 0.1}}))
		"energy_gap":
			var dep := float(ForecastEngine.metrics(c, g)["energy_dependency"]) if c.sectors.has("energy") and not g.is_empty() else 0.0
			if c.energy_shortage > 0.004 or dep > 0.45:
				return _d("energy", rule, clampf(c.energy_shortage * 40.0 + maxf(dep - 0.45, 0.0), 0.1, 1.0), [["cab.ev.shortage", "pct", c.energy_shortage], ["cab.ev.dependency", "pct", dep]],
					[["energy_capacity", 1], ["energy_dependency", -1], ["debt", -1]], ["cab.risk.overrun", "cab.risk.prices"],
					_mega_or(c, "solar_parks", {"type": "spending", "rel": {"infrastructure": 0.05}}))
		"health_queue":
			var h: Dictionary = sec.call("health")
			var q := float(h.get("queue", 1.0))
			var cov := float(h.get("coverage", 0.0))
			if q > 1.15 or cov < float(h.get("base_coverage", cov)) - 0.02:
				return _d("health", rule, clampf((q - 1.0) / 0.8, 0.1, 1.0), [["cab.ev.queue", "num2", q], ["cab.ev.coverage", "pct", cov]],
					[["health_queue", -1], ["health_coverage", 1], ["primary", -1]], ["cab.risk.cost"], {"type": "spending", "rel": {"health": 0.1}})
		"education_weak":
			var e: Dictionary = sec.call("education")
			var dr := float(e.get("dropout", 0.0))
			var ql := float(e.get("quality", 1.0))
			if dr > 0.12 or ql < 0.95:
				return _d("education", rule, clampf(maxf((dr - 0.1) / 0.2, (1.0 - ql) / 0.3), 0.1, 1.0), [["cab.ev.dropout", "pct", dr], ["cab.ev.edu_quality", "num2", ql]],
					[["dropout", -1], ["education_quality", 1], ["primary", -1]], ["cab.risk.slow"], {"type": "spending", "rel": {"education": 0.08}})
		"poverty":
			if c.poverty > 0.12 and c.sectors.has("society"):
				var params := {"type": "cash_transfer", "income_max": "poor", "beneficiaries": 1.0, "monthly_value": 1.0, "funding": "debt"}
				var elig := SocietyEngine.eligible(c, params)
				params["beneficiaries"] = floorf(elig * 0.25)
				params["monthly_value"] = snappedf(c.lcu_per_usd * c.gdp_per_capita_usd() / 12.0 * 0.04, 0.01)
				return _d("social", rule, clampf((c.poverty - 0.1) / 0.3, 0.1, 1.0), [["ind.poverty", "pct", c.poverty], ["cab.ev.eligible", "grouped", elig]],
					[["poverty", -1], ["debt", -1]], ["cab.risk.cost", "cab.risk.inflation"], {"type": "social", "params": params})
		"research_low":
			var rnd := float(sec.call("tech").get("rnd_share", 0.0))
			if rnd < 0.012 and c.income_group != "LIC":
				return _d("science", rule, clampf((0.012 - rnd) / 0.012, 0.1, 1.0), [["cab.ev.rnd", "pct2", rnd]],
					[["research", 1], ["tech_level", 1]], ["cab.risk.slow"], {"type": "spending", "rel": {"science": 0.12}})
		"emissions_up":
			var env: Dictionary = sec.call("environment")
			var em := float(env.get("emissions_mt", 0.0))
			var b := float(env.get("base_emissions", em))
			if b > 0.0 and em > b * 1.03:
				return _d("environment", rule, clampf((em / b - 1.0) / 0.15, 0.1, 1.0), [["cab.ev.emissions_vs_start", "signed_pct", em / b - 1.0]],
					[["emissions", -1], ["industry_output", -1]], ["cab.risk.growth"], {"type": "spending", "rel": {"environment": 0.1}})
		"crime_up":
			var s: Dictionary = sec.call("security")
			var cr := float(s.get("crime", 0.0))
			var bc := float(s.get("base_crime", cr))
			if bc > 0.0 and cr > bc * 1.08:
				return _d("justice", rule, clampf((cr / bc - 1.0) / 0.3, 0.1, 1.0), [["cab.ev.crime_vs_start", "signed_pct", cr / bc - 1.0]],
					[["crime", -1], ["approval", 1]], ["cab.risk.cost"], {"type": "spending", "rel": {"security": 0.08}})
		"readiness_low":
			var mil: Dictionary = sec.call("military")
			var pw := float(mil.get("power", 0.0))
			var bp := float(mil.get("base_power", pw))
			if bp > 0.0 and pw < bp * 0.92:
				return _d("defense", rule, clampf((1.0 - pw / bp) / 0.2, 0.1, 1.0), [["cab.ev.power_vs_start", "signed_pct", pw / bp - 1.0]],
					[["military_power", 1], ["primary", -1]], ["cab.risk.cost"], {"type": "spending", "rel": {"defense": 0.05}})
		"trade_access":
			if not g.is_empty():
				var acc := DiplomacyEngine.market_access(c, g)
				if acc < 0.98:
					return _d("foreign", rule, clampf((1.0 - acc) / 0.1, 0.1, 1.0), [["cab.ev.market_access", "num2", acc]],
						[["exports", 1], ["market_access", 1]], ["cab.risk.retaliation"], {"type": "advice", "route": "diplomacy"})
	return {}


static func _d(area: String, problem: String, sev: float, evidence: Array, impacts: Array, risks: Array, spec: Dictionary) -> Dictionary:
	return {"area": area, "problem": problem, "severity": sev, "evidence": evidence, "impacts": impacts, "risks": risks, "spec": spec}


static func _mega_or(c: CountryState, tid: String, fallback: Dictionary) -> Dictionary:
	if MegaprojectEngine.availability(c, tid)["ok"] and MegaprojectEngine.projects(c, MegaprojectEngine.ACTIVE + ["proposed", "awaiting"]).filter(
			func(p: Dictionary) -> bool: return str(p["template"]) == tid).is_empty():
		return {"type": "mega", "template": tid}
	return fallback


# --- Building the measure -------------------------------------------------------------------
## The decision in the format of WORLD FORECAST and of the approval route.
static func decision(c: CountryState, p: Dictionary) -> Dictionary:
	var spec: Dictionary = p["spec"]
	var sc := float(p.get("scale", 1.0))
	match str(spec["type"]):
		"spending":
			var sp := {}
			for k in spec["rel"]:
				sp[k] = maxf(float(c.spending.get(k, 0.0)) * (1.0 + float(spec["rel"][k]) * sc), 0.0)
			return {"kind": "changes", "changes": {"spending": sp}}
		"cap":
			return {"kind": "changes", "changes": {"spending_cap": snappedf(c.expenditure_ratio() * (1.0 + 0.01 * (sc - 1.0)), 0.001)}}
		"social":
			var params: Dictionary = (spec["params"] as Dictionary).duplicate()
			params["beneficiaries"] = floorf(float(params["beneficiaries"]) * sc)
			return {"kind": "changes", "changes": {"social_program": params}}
		"mega":
			var cfg := MegaprojectEngine.default_cfg(c, str(spec["template"]))
			cfg["scale"] = clampf(sc, 0.5, 1.5)
			return {"kind": "megaproject", "template": str(spec["template"]), "cfg": cfg}
	return {}


## Yearly fiscal cost (US$ bn; negative = saving) and months to show effects.
static func estimate(c: CountryState, g: Dictionary, p: Dictionary) -> Dictionary:
	var spec: Dictionary = p["spec"]
	var sc := float(p.get("scale", 1.0))
	var gdp := c.gdp_usd_bn()
	match str(spec["type"]):
		"spending":
			var d := 0.0
			for k in spec["rel"]:
				d += float(c.spending.get(k, 0.0)) * float(spec["rel"][k]) * sc
			return {"cost_usd": d * gdp, "months": 12}
		"cap":
			return {"cost_usd": 0.0, "months": 12}
		"social":
			var dec := decision(c, p)
			var r := SocietyEngine.make_program(c, dec["changes"]["social_program"])
			if r["ok"]:
				return {"cost_usd": float(r["cost"]["total"]) / maxf(c.lcu_per_usd, 1e-9) / 1e9, "months": 6}
			return {"cost_usd": 0.0, "months": 6}
		"mega":
			if g.is_empty():
				return {"cost_usd": 0.0, "months": 48}
			var dm := decision(c, p)
			var q := MegaprojectEngine.quote(c, g, str(dm["template"]), dm["cfg"])
			return {"cost_usd": float(q.get("annual_public", 0.0)), "months": int(q.get("months_expected", 48)), "total_usd": float(q.get("cost", 0.0))}
	return {"cost_usd": 0.0, "months": 0}


## Route through the institutions (9.7).
static func route(c: CountryState, p: Dictionary) -> String:
	match str(p["spec"]["type"]):
		"spending", "cap", "social":
			return "decree" if LegislativeEngine.uses_decree(c) else "congress"
		"mega":
			return "project"
	return "screen"


# --- Monthly generation ------------------------------------------------------------------
## Ministers present new proposals for problems they have seen long enough
## (planning capacity sets the lag). Only the player's cabinet presents them.
static func step_month(c: CountryState, g: Dictionary, day: int) -> Array:
	var cab := _cab(c)
	var month := GoalEngine.month_index(day)
	var out: Array = []
	# Expiry, postponement and revisions due.
	for p in proposals(c, OPEN):
		match str(p["status"]):
			"pending":
				if day - int(p["created_day"]) > EXPIRY_DAYS:
					# Unanswered: the minister waits before raising the problem again.
					p["status"] = "expired"
					cab["cooldowns"]["problem:" + str(p["problem"])] = day
			"postponed":
				if day >= int(p["until_day"]):
					p["status"] = "pending"
					p["created_day"] = day
			"revision":
				if day >= int(p["until_day"]):
					p["scale"] = float(p["scale"]) * 0.75
					p["revisions"] = int(p["revisions"]) + 1
					p["status"] = "pending"
					p["created_day"] = day
					_refresh(c, g, p)
					out.append({"kind": "proposal_revised", "area": str(p["area"]), "id": str(p["id"])})
	var open_n := proposals(c, OPEN).size()
	for rule in RULES:
		var d := detect(c, g, str(rule))
		var key := "seen:" + str(rule)
		if d.is_empty():
			cab["detected"].erase(key)
			continue
		if not cab["detected"].has(key):
			cab["detected"][key] = month
		var m := CabinetEngine.minister(c, str(d["area"]))
		if m.is_empty():
			continue
		var planning := float(m.get("planning", 0.5))
		var lag := 0 if planning >= 0.7 else (1 if planning >= 0.45 else 2)
		if month - int(cab["detected"][key]) < lag:
			continue
		if not of_area(c, str(d["area"])).filter(func(p: Dictionary) -> bool: return str(p["problem"]) == rule).is_empty():
			continue
		if day - int(cab["cooldowns"].get("problem:" + rule, -99999)) < REJECT_COOLDOWN_DAYS:
			continue
		if open_n >= MAX_OPEN:
			break
		var p := create(c, g, d, day, "minister")
		open_n += 1
		out.append({"kind": "proposal_created", "area": str(p["area"]), "id": str(p["id"])})
	return out


static func create(c: CountryState, g: Dictionary, d: Dictionary, day: int, origin: String) -> Dictionary:
	var cab := _cab(c)
	var m := CabinetEngine.minister(c, str(d["area"]))
	var p := {"id": "C%d" % int(cab["next"]), "area": str(d["area"]), "minister": str(m.get("name", "")), "problem": str(d["problem"]),
		"evidence": d["evidence"], "impacts": d["impacts"], "risks": d["risks"], "spec": d["spec"], "scale": 1.0,
		"priority": 3 if float(d["severity"]) > 0.66 else (2 if float(d["severity"]) > 0.33 else 1), "status": "pending",
		"origin": origin, "created_day": day, "until_day": 0, "revisions": 0, "notes": []}
	cab["next"] = int(cab["next"]) + 1
	_refresh(c, g, p)
	cab["proposals"][p["id"]] = p
	cab["order"].append(p["id"])
	DomainEvents.emit_c(c, "minister_proposal_created", {"id": str(p["id"]), "area": str(p["area"]), "problem": str(p["problem"]), "origin": origin})
	# Keep only the 60 most recent closed proposals.
	if cab["order"].size() > 80:
		for id in cab["order"].duplicate():
			if cab["order"].size() <= 80:
				break
			if not str(cab["proposals"][id]["status"]) in OPEN:
				cab["order"].erase(id)
				cab["proposals"].erase(id)
	return p


## Planning capacity makes the estimate more or less reliable.
static func _refresh(c: CountryState, g: Dictionary, p: Dictionary) -> void:
	var est := estimate(c, g, p)
	p["cost_usd"] = float(est["cost_usd"])
	p["months"] = int(est["months"])
	p["total_usd"] = float(est.get("total_usd", 0.0))
	p["legislative"] = route(c, p) == "congress"
	p["route"] = route(c, p)
	var m := CabinetEngine.minister(c, str(p["area"]))
	p["uncertainty"] = clampf(0.35 - 0.3 * float(m.get("planning", 0.5)), 0.05, 0.35)


# --- Player responses (9.4) ---------------------------------------------------------------
## Approve: sends it to the institution that decides it. `title` is the bill title.
static func approve(w: WorldState, c: CountryState, id: String, title: String) -> Dictionary:
	var p := proposal(c, id)
	if p.is_empty() or not str(p["status"]) in ["pending", "postponed"]:
		return {"ok": false, "error": "cab.err_state"}
	var dec := decision(c, p)
	var r := {"ok": true, "route": str(p["route"])}
	match str(p["spec"]["type"]):
		"spending", "cap", "social":
			var bill := LegislativeEngine.submit(w, c.id, title, "", dec["changes"])
			r["bill"] = bill
		"mega":
			var pr := MegaprojectEngine.propose(w, c, str(dec["template"]), dec["cfg"])
			if not pr["ok"]:
				return pr
			r["project"] = str(pr["id"])
		"advice":
			r["screen"] = str(p["spec"].get("route", "diplomacy"))
	p["status"] = "submitted"
	p["decided_day"] = w.day_index
	var m := CabinetEngine.minister(c, str(p["area"]))
	if not m.is_empty():
		m["satisfaction"] = clampf(float(m["satisfaction"]) + 0.06, 0.0, 1.0)
		m["trust"] = clampf(float(m["trust"]) + 0.02, 0.0, 1.0)
	return r


static func reject(c: CountryState, id: String, day: int) -> Dictionary:
	var p := proposal(c, id)
	if p.is_empty() or not str(p["status"]) in OPEN:
		return {"ok": false, "error": "cab.err_state"}
	p["status"] = "rejected"
	p["decided_day"] = day
	_cab(c)["cooldowns"]["problem:" + str(p["problem"])] = day
	return {"ok": true, "event": CabinetEngine.disagree(c, str(p["area"]), "proposal_rejected", day)}


static func request_revision(c: CountryState, id: String, day: int) -> Dictionary:
	var p := proposal(c, id)
	if p.is_empty() or str(p["status"]) != "pending":
		return {"ok": false, "error": "cab.err_state"}
	if int(p["revisions"]) >= MAX_REVISIONS:
		return {"ok": false, "error": "cab.err_revisions"}
	p["status"] = "revision"
	p["until_day"] = day + REVISION_DAYS
	return {"ok": true}


static func postpone(c: CountryState, id: String, day: int, months: int = 3) -> Dictionary:
	var p := proposal(c, id)
	if p.is_empty() or str(p["status"]) != "pending":
		return {"ok": false, "error": "cab.err_state"}
	p["status"] = "postponed"
	p["until_day"] = day + months * 30
	return {"ok": true}


## Adjust the budget of the measure (50%–150% of what the minister asked).
static func adjust(c: CountryState, g: Dictionary, id: String, scale: float) -> Dictionary:
	var p := proposal(c, id)
	if p.is_empty() or str(p["status"]) != "pending":
		return {"ok": false, "error": "cab.err_state"}
	if str(p["spec"]["type"]) in ["advice", "cap"]:
		return {"ok": false, "error": "cab.err_fixed"}
	p["scale"] = clampf(scale, 0.5, 1.5)
	_refresh(c, g, p)
	if scale < 0.75:
		var m := CabinetEngine.minister(c, str(p["area"]))
		if not m.is_empty():
			m["satisfaction"] = clampf(float(m["satisfaction"]) - 0.03, 0.0, 1.0)
	return {"ok": true}
