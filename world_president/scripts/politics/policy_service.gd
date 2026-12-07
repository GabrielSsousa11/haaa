class_name PolicyService
extends RefCounted
## Applies structured government measures to a CountryState.
## A "change package" is a Dictionary that may contain:
##   tax:            {key: new_rate}
##   spending:       {category: new_share_of_gdp}
##   cb_independence: float           (institutional reform of the central bank)
##   spending_cap:   float            (0 removes the cap)
##   program:        Dictionary       (new policy program, see make_program)
##   program_cancel: String           (program id)
## Effects always come from these structured parameters. The free text a player
## writes for a law is stored only as a description.

const CATEGORIES: Array[String] = [
	"economic", "tax", "social", "industrial", "environmental", "education",
	"labor", "security", "defense", "infrastructure", "health", "technology",
]
const FUNDING: Array[String] = ["debt", "taxes", "cuts"]
const TARGET_GROUPS: Array[String] = ["all", "poor", "children", "youth", "elderly", "workers", "unemployed", "rural", "urban", "companies"]

# Local keyword analyzer (pt / en / es). Suggests a category; the player confirms.
const KEYWORDS := {
	"education": ["escola", "educa", "ensino", "universidade", "professor", "school", "educat", "teacher", "university", "escuela", "maestro", "universidad"],
	"health": ["saúde", "saude", "hospital", "médic", "medic", "vacina", "vaccin", "health", "clinic", "salud", "sanidad"],
	"social": ["pobreza", "renda", "bolsa", "assistência", "transfer", "poverty", "welfare", "income support", "subsidio familiar", "pobres", "ayuda social"],
	"infrastructure": ["estrada", "rodovia", "ferrovia", "porto", "saneamento", "ponte", "road", "railway", "bridge", "port", "carretera", "puente", "ferrocarril"],
	"technology": ["tecnologia", "inovação", "inovacao", "pesquisa", "ciência", "ciencia", "technology", "innovation", "research", "science", "tecnología", "innovación", "investigación"],
	"industrial": ["indústria", "industria", "fábrica", "manufatura", "industry", "factory", "manufactur", "fábrica"],
	"environmental": ["ambiente", "clima", "floresta", "carbono", "renovável", "environment", "climate", "forest", "carbon", "renewable", "bosque", "renovable"],
	"security": ["polícia", "policia", "crime", "segurança", "violência", "police", "security", "violence", "seguridad", "violencia"],
	"defense": ["defesa", "exército", "militar", "forças armadas", "defense", "army", "military", "defensa", "ejército"],
	"labor": ["emprego", "trabalho", "qualificação", "salário", "job", "employment", "training", "wage", "empleo", "trabajo", "capacitación"],
	"tax": ["imposto", "tribut", "isenção", "tax", "exemption", "impuesto", "exención"],
	"economic": ["crédito", "credito", "empresa", "investimento", "credit", "business", "investment", "inversión", "empresas"],
}


static func suggest_category(text: String) -> Dictionary:
	var lower := text.to_lower()
	var best := ""
	var best_hits := 0
	for cat in KEYWORDS:
		var hits := 0
		for kw in KEYWORDS[cat]:
			if lower.contains(kw):
				hits += 1
		if hits > best_hits:
			best_hits = hits
			best = cat
	return {"category": best, "confidence": clampf(best_hits / 3.0, 0.0, 1.0)}


static func make_program(params: Dictionary, next_id: int) -> Dictionary:
	var category := str(params.get("category", "social"))
	if not category in CATEGORIES:
		category = "social"
	var funding := str(params.get("funding", "debt"))
	if not funding in FUNDING:
		funding = "debt"
	return {
		"id": "P%d" % next_id,
		"name": str(params.get("name", "")).substr(0, 80),
		"description": str(params.get("description", "")).substr(0, 1000),
		"category": category,
		"target_group": str(params.get("target_group", "all")),
		"cost_ratio": clampf(float(params.get("cost_ratio", 0.005)), 0.0005, 0.05),
		"months_left": clampi(int(params.get("duration_months", 24)), 3, 240),
		"funding": funding,
		"scope_factor": 1.0 if str(params.get("scope", "national")) == "national" else 0.4,
		"goal": str(params.get("goal", "")).substr(0, 200),
	}


static func apply_changes(c: CountryState, changes: Dictionary) -> void:
	var tax: Dictionary = changes.get("tax", {})
	for k in tax:
		if c.tax_rates.has(k):
			c.tax_rates[k] = FiscalEngine.clamp_tax(k, float(tax[k]))
	var sp: Dictionary = changes.get("spending", {})
	for k in sp:
		if c.spending.has(k):
			c.spending[k] = FiscalEngine.clamp_spending(float(sp[k]))
	if changes.has("cb_independence") and c.controls_own_rate():
		c.cb_independence = clampf(float(changes["cb_independence"]), 0.0, 1.0)
	if changes.has("spending_cap"):
		c.spending_cap_ratio = clampf(float(changes["spending_cap"]), 0.0, 0.8)
	if changes.has("program"):
		var p: Dictionary = changes["program"].duplicate(true)
		_apply_funding(c, p)
		c.programs.append(p)
	if changes.has("program_cancel"):
		var pid := str(changes["program_cancel"])
		c.programs = c.programs.filter(func(p: Dictionary) -> bool: return str(p.get("id")) != pid)
	# Detailed social programs (section 15). The request is re-validated at
	# enactment: the eligible population may have changed since submission.
	if changes.has("social_program") and c.sectors.has("society"):
		var r := SocietyEngine.make_program(c, changes["social_program"])
		if r["ok"]:
			SocietyEngine.add_program(c, r["program"])
	if changes.has("social_program_update") and c.sectors.has("society"):
		var u: Dictionary = changes["social_program_update"]
		SocietyEngine.update_program(c, str(u.get("id", "")), u.get("fields", {}))
	if changes.has("social_program_cancel") and c.sectors.has("society"):
		SocietyEngine.cancel_program(c, str(changes["social_program_cancel"]))


static func _apply_funding(c: CountryState, p: Dictionary) -> void:
	var cost := float(p.get("cost_ratio", 0.0))
	match str(p.get("funding", "debt")):
		"taxes":
			var base := maxf(float(c.tax_bases.get("income", 0.0)), 0.01)
			c.tax_rates["income"] = FiscalEngine.clamp_tax("income", float(c.tax_rates["income"]) + cost / base)
		"cuts":
			var avail := float(c.spending.get("administration", 0.0)) + float(c.spending.get("subsidies", 0.0))
			if avail > 0.0:
				var factor := maxf(0.0, 1.0 - cost / avail)
				c.spending["administration"] = float(c.spending["administration"]) * factor
				c.spending["subsidies"] = float(c.spending["subsidies"]) * factor


## Monthly effects of active programs that are not stock-based, and expiry.
## Returns the list of programs that ended this month.
static func step_programs(c: CountryState) -> Array:
	var ended: Array = []
	var eff := (0.6 + 0.4 * c.stability) / (0.6 + 0.4 * c.base_stability)
	for p in c.programs:
		var k := sqrt(float(p.get("cost_ratio", 0.0)) / 0.01) * float(p.get("scope_factor", 1.0)) * eff
		match str(p.get("category", "")):
			"social":
				c.approval_modifier += 0.002 * k
			"economic":
				c.confidence_business = minf(1.0, c.confidence_business + 0.002 * k)
			"industrial":
				c.export_volume *= 1.0 + 0.0004 * k
				c.exports *= 1.0 + 0.0004 * k
				c.industry_share = minf(0.7, c.industry_share + 0.0002 * k)
			"technology":
				c.base_potential_growth += 0.00003 * k
			"labor":
				c.natural_unemployment = maxf(0.015, c.natural_unemployment - 0.00008 * k)
			"security":
				c.stability = minf(1.0, c.stability + 0.0015 * k)
			"tax":
				c.base_investment_rate = minf(0.45, c.base_investment_rate + 0.0003 * k)
		p["months_left"] = int(p.get("months_left", 0)) - 1
		if int(p["months_left"]) <= 0:
			ended.append(p)
	if not ended.is_empty():
		c.programs = c.programs.filter(func(p: Dictionary) -> bool: return int(p.get("months_left", 0)) > 0)
	return ended


## Size of a package, used for approval odds (0 = trivial, 1+ = sweeping).
static func magnitude(c: CountryState, changes: Dictionary) -> float:
	var m := 0.0
	var tax: Dictionary = changes.get("tax", {})
	for k in tax:
		m += absf(float(tax[k]) - float(c.tax_rates.get(k, 0.0))) * 6.0
	var sp: Dictionary = changes.get("spending", {})
	for k in sp:
		m += absf(float(sp[k]) - float(c.spending.get(k, 0.0))) * 10.0
	if changes.has("cb_independence"):
		m += absf(float(changes["cb_independence"]) - c.cb_independence) * 1.5
	if changes.has("spending_cap"):
		m += 0.4
	if changes.has("program"):
		m += float(changes["program"].get("cost_ratio", 0.0)) * 15.0
	if changes.has("social_program") and c.sectors.has("society"):
		m += SocietyEngine.cost_ratio(c, changes["social_program"]) * 15.0
	if changes.has("social_program_cancel"):
		m += 0.3
	return m


## Public reaction to a package (+ popular, - unpopular).
static func popularity(c: CountryState, changes: Dictionary) -> float:
	var p := 0.0
	var tax: Dictionary = changes.get("tax", {})
	for k in tax:
		p -= (float(tax[k]) - float(c.tax_rates.get(k, 0.0))) * (8.0 if k in ["income", "consumption"] else 3.0)
	var sp: Dictionary = changes.get("spending", {})
	for k in sp:
		var d := float(sp[k]) - float(c.spending.get(k, 0.0))
		if k in ["health", "education", "social", "pensions", "security"]:
			p += d * 15.0
		elif k == "administration":
			p -= d * 5.0
	if changes.has("program"):
		var prog: Dictionary = changes["program"]
		if str(prog.get("category")) in ["social", "health", "education", "security"]:
			p += 0.3
		if str(prog.get("funding")) == "taxes":
			p -= 0.4
	if changes.has("social_program"):
		p += 0.3
		if str(changes["social_program"].get("funding", "debt")) == "taxes":
			p -= 0.4
	if changes.has("social_program_cancel"):
		p -= 0.4
	return clampf(p, -2.0, 2.0)
