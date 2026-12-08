class_name InvestmentClimate
extends RefCounted
## Investment attractiveness of a country, 0..100 (section 5.9):
##   atratividade = 100 * soma(peso_i * indicador_normalizado_i)
## The weights depend on the sector profile (data/business/sectors.json):
## energy-intensive industry values cheap reliable energy, technology values
## skills and infrastructure, exporters value logistics and market access...
## Every indicator is read from the simulation state and normalised to 0..1.
## A tax cut is only one of twelve components: it never guarantees investment.

## While the monthly business step runs, the state does not change between
## calls, so components are computed once per country (begin/end_batch).
static var _batch: Dictionary = {}
static var _batching := false


static func begin_batch() -> void:
	_batch.clear()
	_batching = true


static func batch_get(key: String, default: Variant) -> Variant:
	return _batch.get(key, default) if _batching else default


static func batch_set(key: String, value: Variant) -> void:
	if _batching:
		_batch[key] = value


static func end_batch() -> void:
	_batch.clear()
	_batching = false


static func components(c: CountryState, g: Dictionary) -> Dictionary:
	if _batching and _batch.has(c.id):
		return _batch[c.id]
	var comp := _components(c, g)
	if _batching:
		_batch[c.id] = comp
	return comp


static func _components(c: CountryState, g: Dictionary) -> Dictionary:
	var meta: Dictionary = c.sectors.get("meta", {})
	var sec: Dictionary = c.sectors.get("security", {})
	var en: Dictionary = c.sectors.get("energy", {})
	var tech := float(meta.get("tech_level", 0.5))
	var admin := float(meta.get("admin_efficiency", 0.5))
	var corruption := float(sec.get("corruption", 0.5))
	var access := DiplomacyEngine.market_access(c, g) if not g.is_empty() else 1.0
	var infra := clampf(0.4 * c.electricity_access + 0.6 * tech * clampf(c.infrastructure, 0.5, 1.5), 0.0, 1.0)
	var skills := clampf((0.6 * clampf((c.schooling_years - 4.0) / 10.0, 0.0, 1.0) + 0.4 * tech) * clampf(c.human_capital, 0.5, 1.5), 0.0, 1.0)
	var energy_cost := float(en.get("cost", 75.0))
	var energy := clampf(1.0 - (energy_cost - 50.0) / 80.0 - 3.0 * float(en.get("shortage", c.energy_shortage)), 0.0, 1.0)
	var macro := 1.0 - clampf(absf(c.inflation - c.inflation_target) * 5.0 + maxf(0.0, c.debt_ratio() - 0.6) * 0.5
		+ c.risk_premium * 5.0 + (0.3 if c.in_default else 0.0), 0.0, 1.0)
	var real_rate := c.policy_rate - c.inflation_expected
	var credit := 1.0 - clampf(maxf(real_rate, 0.0) * 6.0 + c.risk_premium * 4.0, 0.0, 1.0)
	var gdp_pc := c.gdp_per_capita_usd()
	return {
		"macro": macro,
		"market": clampf(log(maxf(c.gdp_usd_bn(), 1.0)) / log(10.0) / 4.5, 0.0, 1.0),
		"legal": clampf(0.7 * (1.0 - corruption) + 0.3 * admin, 0.0, 1.0),
		"infra": infra,
		"skills": skills,
		"energy": energy,
		"logistics": clampf(0.5 * infra + 0.3 * admin + 0.2 * access, 0.0, 1.0),
		"tax": 1.0 - clampf(float(c.tax_rates.get("corporate", 0.25)) / 0.4, 0.0, 1.0),
		"credit": credit,
		"politics": clampf(c.stability, 0.0, 1.0),
		"access": clampf(access, 0.0, 1.0),
		"productivity": clampf(log(maxf(gdp_pc, 500.0) / 500.0) / log(200.0), 0.0, 1.0),
	}


static func score(c: CountryState, g: Dictionary, profile: String = "default") -> float:
	var key := c.id + "|" + profile
	if _batching and _batch.has(key):
		return _batch[key]
	var weights: Dictionary = BusinessCatalog.profiles().get(profile, BusinessCatalog.profiles().get("default", {}))
	var comp := components(c, g)
	var s := 0.0
	for k in weights:
		s += float(weights[k]) * float(comp.get(k, 0.0))
	var out := clampf(s * 100.0, 0.0, 100.0)
	if _batching:
		_batch[key] = out
	return out


static func score_for_sector(c: CountryState, g: Dictionary, sector_id: String) -> float:
	return score(c, g, str(BusinessCatalog.sector(sector_id).get("profile", "default")))


## Best destinations for a sector among the given candidates (sorted).
static func ranking(w: WorldState, sector_id: String, candidates: Array) -> Array:
	var out: Array = []
	for cid in candidates:
		var c := w.country(cid)
		if c != null:
			out.append([score_for_sector(c, w.globals, sector_id), cid])
	out.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] if a[0] != b[0] else str(a[1]) < str(b[1]))
	return out
