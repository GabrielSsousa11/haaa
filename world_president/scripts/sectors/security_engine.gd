class_name SecurityEngine
extends RefCounted
## Public security, corruption and institutions (section 24), plus the abstract
## strategic intelligence service (probabilities and incomplete information).

const ACTIONS := {
	"police_training": {"cost": 0.0008, "months": 12, "police": 0.05, "crime": -0.02},
	"modernization": {"cost": 0.0012, "months": 18, "police": 0.06, "judicial": 0.02},
	"social_prevention": {"cost": 0.001, "months": 24, "crime": -0.05, "organized_crime": -0.01},
	"prison_reform": {"cost": 0.0006, "months": 24, "crime": -0.02, "organized_crime": -0.03, "trust": 0.01},
	"anti_corruption": {"cost": 0.0004, "months": 24, "corruption": -0.06, "trust": 0.03},
	"audits": {"cost": 0.0002, "months": 12, "corruption": -0.03, "scandal": 0.5},
	"infrastructure_protection": {"cost": 0.0005, "months": 12, "institutional_security": 0.05},
	"international_cooperation": {"cost": 0.0002, "months": 24, "organized_crime": -0.04, "relations": 2.0},
}


static func step_month(c: CountryState) -> Dictionary:
	var s: Dictionary = c.sectors["security"]
	var spend := PopulationEngine._ratio(c, "security")
	var minister := MinistryEngine.efficiency(c, "justice")
	var acts: Dictionary = s["actions"]
	var boosts := {"police": 0.0, "crime": 0.0, "organized_crime": 0.0, "judicial": 0.0, "corruption": 0.0, "trust": 0.0, "institutional_security": 0.0}
	var cost := 0.0
	for k in acts.keys():
		var a: Dictionary = acts[k]
		var spec: Dictionary = ACTIONS[k]
		for f in boosts:
			boosts[f] += float(spec.get(f, 0.0))
		cost += float(spec["cost"])
		a["months_left"] = int(a["months_left"]) - 1
		if int(a["months_left"]) <= 0:
			acts.erase(k)
	s["police"] = clampf(float(s["police"]) + ((0.4 + 0.25 * clampf(spend, 0.3, 2.0)) * minister + boosts["police"] - float(s["police"])) * 0.03, 0.05, 1.0)
	s["judicial"] = clampf(float(s["judicial"]) + boosts["judicial"] * 0.03 - 0.002 * (float(s["corruption"]) - 0.4), 0.05, 1.0)
	var soc: Dictionary = c.sectors["society"].get("effects", {})
	var crime_target: float = float(s["base_crime"]) * (1.0 + 3.0 * (c.unemployment - c.reference_unemployment) + 1.5 * (c.gini - float(c.sectors["society"]["base_gini"]))
		- 0.6 * (float(s["police"]) - 0.5) - 0.3 * (float(s["judicial"]) - 0.5) + 0.5 * float(s["organized_crime"]) - 0.2 * float(soc.get("poverty", 0.0)) * -1.0) + boosts["crime"]
	s["crime"] = clampf(float(s["crime"]) + (clampf(crime_target, 0.01, 1.0) - float(s["crime"])) * 0.03, 0.01, 1.0)
	s["organized_crime"] = clampf(float(s["organized_crime"]) + (boosts["organized_crime"] - 0.002 * (float(s["police"]) - 0.5) + 0.001 * (float(s["corruption"]) - 0.4)) * 0.3, 0.01, 1.0)
	s["corruption"] = clampf(float(s["corruption"]) + boosts["corruption"] * 0.03 + 0.0005 * (float(s["organized_crime"]) - 0.3) - 0.0005 * (float(s["judicial"]) - 0.5), 0.02, 1.0)
	s["institutional_security"] = clampf(float(s["institutional_security"]) + boosts["institutional_security"] * 0.03 + 0.001 * (c.stability - 0.6), 0.05, 1.0)
	var trust_target := clampf(0.7 - 0.5 * float(s["corruption"]) - 0.3 * float(s["crime"]) + 0.3 * (c.approval - 0.45) + boosts["trust"], 0.02, 0.98)
	s["trust"] = float(s["trust"]) + (trust_target - float(s["trust"])) * 0.03
	# Corruption lowers tax compliance and administrative efficiency.
	c.compliance = clampf(1.0 - 0.25 * (float(s["corruption"]) - 0.4) * 0.5, 0.7, 1.1)
	var meta: Dictionary = c.sectors["meta"]
	meta["admin_efficiency"] = clampf(float(meta["admin_efficiency"]) + (0.002 * (0.4 - float(s["corruption"]))), 0.2, 0.95)
	c.stability = clampf(c.stability - 0.002 * (float(s["crime"]) - float(s["base_crime"])) + 0.001 * (float(s["institutional_security"]) - 0.5), 0.0, 1.0)
	return {"spending": cost}


static func start_action(c: CountryState, key: String) -> Dictionary:
	if not ACTIONS.has(key):
		return {"ok": false, "error": "sec.err_action"}
	var s: Dictionary = c.sectors["security"]
	if s["actions"].has(key):
		return {"ok": false, "error": "sec.err_running"}
	s["actions"][key] = {"months_left": int(ACTIONS[key]["months"])}
	return {"ok": true, "cost_ratio": float(ACTIONS[key]["cost"])}


# --- Intelligence --------------------------------------------------------------------------
## Estimate of another country's indicator with noise that shrinks with
## intelligence capacity. Returns {value, low, high, confidence}.
static func estimate(observer: CountryState, target: CountryState, key: String, rng_seed: int) -> Dictionary:
	var cap := float(observer.sectors["security"].get("intel_capacity", 0.3)) * (1.0 + float(observer.sectors["tech"]["mods"].get("intel", 0.0)))
	var true_v := 0.0
	match key:
		"military_power":
			true_v = float(target.sectors["military"]["power"])
		"reserves":
			true_v = target.reserves_usd
		"debt":
			true_v = target.debt_ratio()
		"stability":
			true_v = target.stability
		"approval":
			true_v = target.approval
	var sigma := clampf(0.35 * (1.0 - cap), 0.03, 0.35)
	var r := RandomNumberGenerator.new()
	r.seed = hash(str(rng_seed) + target.id + key)  # stable within a month
	var noise := r.randfn(0.0, sigma)
	var v := true_v * (1.0 + noise)
	return {"value": v, "low": v * (1.0 - 1.64 * sigma), "high": v * (1.0 + 1.64 * sigma), "confidence": 1.0 - sigma}


## Threat and risk assessment for the observer: neighbours/rivals with low
## relations and growing capability, partners at risk of crisis.
static func assessment(w: WorldState, observer: CountryState) -> Array:
	var out: Array = []
	var month := int(w.day_index / 30)
	for cid in w.country_order:
		if cid == observer.id:
			continue
		var t := w.country(cid)
		var rel := w.relation(observer.id, cid)
		var power := estimate(observer, t, "military_power", month)
		var ratio := float(power["value"]) / maxf(float(observer.sectors["military"]["power"]), 1e-6)
		if rel < -20.0 and ratio > 0.5:
			out.append({"type": "threat", "country": cid, "level": clampf((-rel / 100.0) * ratio, 0.0, 1.0), "confidence": power["confidence"]})
		elif DiplomacyEngine.trade_share(w, observer.id, cid) > 0.05:
			var debt := estimate(observer, t, "debt", month)
			if t.risk_premium > 0.06 or t.in_default:
				out.append({"type": "partner_risk", "country": cid, "level": clampf(t.risk_premium * 5.0, 0.0, 1.0), "confidence": debt["confidence"]})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["level"]) > float(b["level"]))
	return out.slice(0, 8)
