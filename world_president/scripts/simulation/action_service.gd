class_name ActionService
extends RefCounted
## Single entry point for sector and world actions (sections 15–26).
## The player (through GameManager) and the WORLD AI call the same function,
## so both obey the same rules, limits and costs. No formula lives here: each
## action delegates to its engine and only charges one-off costs to the
## treasury (USD bn → model currency, financed with debt).
##
## perform(w, cid, action, params, rng) -> {ok, error?, cost?, ...}

const ACTIONS := [
	"infra.start", "infra.cancel",
	"energy.tariff", "energy.rationing", "energy.retire",
	"industry.modernize", "industry.incentive", "industry.decommission", "industry.state_share",
	"resource.stock", "resource.emergency", "resource.quota",
	"dip.act", "dip.tariff", "org.join", "org.leave", "org.create",
	"mil.recruit", "mil.exercise", "mil.modernize", "mil.acquire", "mil.mobilize", "mil.peace_mission", "mil.conflict",
	"sec.action", "tech.research", "tech.institution", "env.policy", "minister.appoint",
]

## Thresholds for one-off costs relative to GDP that a government can commit
## without a budget law (larger amounts are refused: same rule for AI and player).
const MAX_ONE_OFF_GDP := 0.03


static func perform(w: WorldState, cid: String, action: String, params: Dictionary, rng: SimRng) -> Dictionary:
	var c := w.country(cid)
	if c == null or c.sectors.is_empty():
		return {"ok": false, "error": "act.err_country"}
	var r := _dispatch(w, c, action, params, rng)
	if not r.get("ok", false):
		return r
	var cost := float(r.get("cost", 0.0))
	if cost != 0.0:
		r["cost"] = cost
		charge(c, cost)
	SimDiagnostics.count("action." + action.get_slice(".", 0))
	return r


## Checks affordability before committing (USD bn).
static func affordable(c: CountryState, cost_usd_bn: float) -> bool:
	return cost_usd_bn <= MAX_ONE_OFF_GDP * maxf(c.gdp_usd_bn(), 1e-6)


## One-off payment (USD bn, + spend / - proceeds) financed by debt.
static func charge(c: CountryState, cost_usd_bn: float) -> void:
	c.debt = maxf(0.0, c.debt + cost_usd_bn * c.fx)


static func _dispatch(w: WorldState, c: CountryState, action: String, p: Dictionary, rng: SimRng) -> Dictionary:
	var g := w.globals
	match action:
		# --- Infrastructure (section 20) ---
		"infra.start":
			var q := InfrastructureEngine.quote(c, str(p.get("type", "")), p, g)
			if not q.get("ok", false):
				return q
			if str(p.get("funding", "public")) == "public" and float(q["annual_cost_ratio"]) > 0.02:
				return {"ok": false, "error": "act.err_budget"}
			return InfrastructureEngine.start_project(c, str(p["type"]), p, g)
		"infra.cancel":
			InfrastructureEngine.cancel_project(c, str(p.get("id", "")))
			return {"ok": true}
		# --- Energy (section 19) ---
		"energy.tariff":
			EnergyEngine.set_tariff(c, float(p.get("index", 1.0)))
			return {"ok": true}
		"energy.rationing":
			EnergyEngine.set_rationing(c, float(p.get("share", 0.0)))
			return {"ok": true}
		"energy.retire":
			EnergyEngine.retire_capacity(c, str(p.get("source", "")), float(p.get("gw", 0.0)))
			return {"ok": true}
		# --- Industry (section 18) ---
		"industry.modernize":
			var iid := str(p.get("industry", ""))
			if not SectorCatalog.INDUSTRIES.has(iid):
				return {"ok": false, "error": "act.err_industry"}
			var est := float(c.sectors["industry"][iid]["cap"]) * clampf(float(p.get("level", 0.05)), 0.01, 0.2) * 1.5
			if not affordable(c, est):
				return {"ok": false, "error": "act.err_budget"}
			return {"ok": true, "cost": IndustryEngine.modernize(c, iid, float(p.get("level", 0.05)))}
		"industry.incentive":
			if not SectorCatalog.INDUSTRIES.has(str(p.get("industry", ""))):
				return {"ok": false, "error": "act.err_industry"}
			IndustryEngine.set_incentive(c, str(p["industry"]), float(p.get("rate", 0.0)))
			return {"ok": true}
		"industry.decommission":
			if not SectorCatalog.INDUSTRIES.has(str(p.get("industry", ""))):
				return {"ok": false, "error": "act.err_industry"}
			return {"ok": true, "jobs_lost": IndustryEngine.decommission(c, str(p["industry"]), float(p.get("share", 0.1)))}
		"industry.state_share":
			var iid2 := str(p.get("industry", ""))
			if not SectorCatalog.INDUSTRIES.has(iid2):
				return {"ok": false, "error": "act.err_industry"}
			var value := IndustryEngine.set_state_share(c, iid2, float(p.get("share", 0.0)))
			# Privatization proceeds reduce debt; nationalization costs raise it.
			return {"ok": true, "cost": -value}
		# --- Resources and trade (sections 17 and 21) ---
		"resource.stock":
			var rid := str(p.get("resource", ""))
			if not SectorCatalog.RESOURCES.has(rid):
				return {"ok": false, "error": "act.err_resource"}
			return {"ok": true, "cost": ResourceMarket.set_strategic_stock(c, g, rid, float(p.get("days", 0.0)))}
		"resource.emergency":
			var rid2 := str(p.get("resource", ""))
			if not SectorCatalog.RESOURCES.has(rid2):
				return {"ok": false, "error": "act.err_resource"}
			return {"ok": true, "cost": ResourceMarket.emergency_purchase(c, g, rid2)}
		"resource.quota":
			var rid3 := str(p.get("resource", ""))
			if not SectorCatalog.RESOURCES.has(rid3):
				return {"ok": false, "error": "act.err_resource"}
			c.sectors["resources"][rid3]["quota"] = float(p.get("quota", -1.0))
			return {"ok": true}
		# --- Diplomacy (section 22) ---
		"dip.act":
			var spec: Dictionary = DiplomacyEngine.ACTIONS.get(str(p.get("action", "")), {})
			if not spec.is_empty() and not affordable(c, float(spec["cost"])):
				return {"ok": false, "error": "act.err_budget"}
			return DiplomacyEngine.act(w, c.id, str(p.get("target", "")), str(p.get("action", "")), p, rng)
		"dip.tariff":
			if w.country(str(p.get("target", ""))) == null:
				return {"ok": false, "error": "dip.err_target"}
			DiplomacyEngine.set_tariff(w, c.id, str(p["target"]), float(p.get("rate", 0.0)))
			return {"ok": true}
		"org.join":
			return DiplomacyEngine.apply_membership(w, c.id, str(p.get("org", "")), rng)
		"org.leave":
			DiplomacyEngine.leave(w, c.id, str(p.get("org", "")))
			return {"ok": true}
		"org.create":
			return DiplomacyEngine.create_org(w, c.id, str(p.get("name", "")), str(p.get("type", "trade")), p.get("invited", []), rng)
		# --- Defense (section 23) ---
		"mil.recruit":
			var br := str(p.get("branch", "army"))
			if not br in SectorCatalog.BRANCHES:
				return {"ok": false, "error": "mil.err_branch"}
			MilitaryEngine.recruit(c, br, float(p.get("persons", 0.0)))
			return {"ok": true}
		"mil.exercise":
			return {"ok": true, "cost": MilitaryEngine.exercise(c)}
		"mil.modernize":
			var lvl := clampf(float(p.get("level", 0.05)), 0.01, 0.3)
			if not affordable(c, float(c.sectors["military"]["budget"]) * lvl * 0.5):
				return {"ok": false, "error": "act.err_budget"}
			return {"ok": true, "cost": MilitaryEngine.modernize(c, lvl)}
		"mil.acquire":
			var seller_id := str(p.get("seller", ""))
			var seller: CountryState = w.country(seller_id) if seller_id != "" else null
			var rel := w.relation(c.id, seller_id) if seller != null else 100.0
			var units := clampf(float(p.get("units", 1.0)), 0.0, 1e6)
			var cat := str(p.get("category", ""))
			if SectorCatalog.EQUIPMENT.has(cat) and not affordable(c, float(SectorCatalog.EQUIPMENT[cat]["cost"]) * units * 1.1):
				return {"ok": false, "error": "act.err_budget"}
			return MilitaryEngine.acquire(c, cat, units, seller, rel)
		"mil.mobilize":
			MilitaryEngine.set_mobilized(c, bool(p.get("on", true)))
			return {"ok": true}
		"mil.peace_mission":
			return {"ok": true, "cost": MilitaryEngine.peace_mission(c, clampi(int(p.get("months", 12)), 1, 60))}
		"mil.conflict":
			return ConflictEngine.start(w, c.id, str(p.get("target", "")))
		# --- Security (section 24) ---
		"sec.action":
			var r := SecurityEngine.start_action(c, str(p.get("key", "")))
			return r
		# --- Technology (section 25) ---
		"tech.research":
			return TechEngine.start(c, str(p.get("id", "")))
		"tech.institution":
			var kind := str(p.get("kind", ""))
			if not kind in ["research_center", "tech_park", "space_agency"]:
				return {"ok": false, "error": "tech.err_kind"}
			var t := "research_center" if kind == "research_center" else ("tech_park" if kind == "tech_park" else "space_agency")
			return InfrastructureEngine.start_project(c, t, {"units": float(p.get("units", 1.0)), "funding": "public"}, g)
		# --- Environment (section 26) ---
		"env.policy":
			EnvironmentEngine.set_policy(c, str(p.get("key", "")), float(p.get("value", 0.0)))
			return {"ok": true}
		# --- Cabinet ---
		"minister.appoint":
			var area := str(p.get("area", ""))
			if not area in MinistryEngine.MINISTRIES:
				return {"ok": false, "error": "min.err_area"}
			CabinetEngine.appoint(c, area, p.get("person", {}), w.day_index, "player" if not c.ai_controlled else "ai")
			if not c.ai_controlled:
				w.add_news({"type": "cabinet", "key": "news.cab_appointed", "country": c.id, "severity": "info",
					"args": {"area": area, "name": str(p.get("person", {}).get("name", ""))}})
			return {"ok": true}
	return {"ok": false, "error": "act.err_unknown"}
