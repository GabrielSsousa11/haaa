class_name BusinessCatalog
extends RefCounted
## WORLD BUSINESS static data: sector parameters, attractiveness profiles
## (data/business/sectors.json) and real companies (data/business/companies.json),
## plus the deterministic generator of fictional companies and the "drivers"
## that link each company operation to the existing simulation.
##
## A driver is what moves the revenue of one operation:
##   gdp                nominal demand of the country in USD
##   industry:<id>      output of that industry in IndustryEngine (USD at the country's prices)
##   resource:<id>      production of that resource times its world price
## Company revenue is therefore a micro view of the simulated economy: it is
## never added to GDP again (no double counting).

const SECTORS_PATH := "res://data/business/sectors.json"
const COMPANIES_PATH := "res://data/business/companies.json"

static var _sectors: Dictionary = {}
static var _profiles: Dictionary = {}
static var _components: Array = []
static var _real: Array = []


static func _load() -> void:
	if not _sectors.is_empty():
		return
	var f := FileAccess.open(SECTORS_PATH, FileAccess.READ)
	if f != null:
		var d: Variant = JSON.parse_string(f.get_as_text())
		if d is Dictionary:
			_sectors = d.get("sectors", {})
			_profiles = d.get("profiles", {})
			_components = d.get("components", [])
	var f2 := FileAccess.open(COMPANIES_PATH, FileAccess.READ)
	if f2 != null:
		var d2: Variant = JSON.parse_string(f2.get_as_text())
		if d2 is Dictionary:
			_real = d2.get("companies", [])


static func sectors() -> Dictionary:
	_load()
	return _sectors


static func sector(id: String) -> Dictionary:
	_load()
	return _sectors.get(id, _sectors.get("consumer_goods", {}))


static func profiles() -> Dictionary:
	_load()
	return _profiles


static func components() -> Array:
	_load()
	return _components


static func real_companies() -> Array:
	_load()
	return _real


# --- Drivers ---------------------------------------------------------------------------------
## USD price factor of a country (local prices and exchange rate).
static func usd_price(c: CountryState) -> float:
	return c.price_level / maxf(c.fx, 1e-9)


## Current value of a driver in a country (nominal USD bn per year, or an
## equivalent index for resources). Falls back to GDP when the country has
## no such industry or resource.
static func driver_value(w: WorldState, cid: String, driver: String) -> float:
	var c := w.country(cid)
	if c == null:
		return 0.0
	if driver.begins_with("industry:") and not c.sectors.is_empty():
		var s: Dictionary = c.sectors["industry"].get(driver.substr(9), {})
		if not s.is_empty() and float(s.get("base_output", 0.0)) > 1e-6:
			return float(s["output"]) * usd_price(c)
	elif driver.begins_with("resource:") and not c.sectors.is_empty():
		var rid := driver.substr(9)
		var r: Dictionary = c.sectors["resources"].get(rid, {})
		if not r.is_empty() and float(r.get("base_prod", 0.0)) > 1e-6:
			var m: Dictionary = w.globals.get("market", {}).get(rid, {})
			var rel := float(m.get("price", 1.0)) / maxf(float(m.get("ref", 1.0)), 1e-9) if not m.is_empty() else 1.0
			return float(r["prod"]) * rel
	return c.real_gdp * usd_price(c)


## Effective driver kind once the fallback is applied (for the base value).
static func driver_kind(w: WorldState, cid: String, driver: String) -> String:
	var c := w.country(cid)
	if c == null or c.sectors.is_empty():
		return "gdp"
	if driver.begins_with("industry:"):
		var s: Dictionary = c.sectors["industry"].get(driver.substr(9), {})
		if not s.is_empty() and float(s.get("base_output", 0.0)) > 1e-6:
			return driver
	elif driver.begins_with("resource:"):
		var r: Dictionary = c.sectors["resources"].get(driver.substr(9), {})
		if not r.is_empty() and float(r.get("base_prod", 0.0)) > 1e-6:
			return driver
	return "gdp"


## Size (USD bn/yr) of what a sector can sell in a country: used to size
## fictional companies and to find where a sector could invest.
static func sector_size(w: WorldState, cid: String, sector_id: String) -> Dictionary:
	var c := w.country(cid)
	var sp := sector(sector_id)
	var best := 0.0
	var best_driver := "gdp"
	for drv in sp.get("drivers", ["gdp"]):
		var d := str(drv)
		var v := 0.0
		if d == "gdp":
			v = c.gdp_usd_bn() * float(GDP_SHARE.get(sector_id, 0.02))
		elif d.begins_with("industry:"):
			var s: Dictionary = c.sectors.get("industry", {}).get(d.substr(9), {})
			v = float(s.get("output", 0.0)) * usd_price(c)
		elif d.begins_with("resource:"):
			var rid := d.substr(9)
			var r: Dictionary = c.sectors.get("resources", {}).get(rid, {})
			v = float(r.get("prod", 0.0)) * float(SectorCatalog.RESOURCES.get(rid, {}).get("price", 0.0)) / 1e9
		if v > best:
			best = v
			best_driver = d
	return {"size": best, "driver": best_driver}


## Share of GDP that sells through sectors driven by total demand (game
## calibration used only to size fictional companies).
const GDP_SHARE := {"energy": 0.025, "health": 0.03, "retail": 0.05, "ecommerce": 0.01, "financial_services": 0.015,
	"banks": 0.03, "insurance": 0.015, "consumer_goods": 0.02, "telecom": 0.02}


# --- Fictional companies -----------------------------------------------------------------------
const SYL_A := ["Var", "Mon", "Cal", "Del", "Tor", "Ner", "Lum", "Sol", "Ard", "Bel", "Cor", "Ves", "Ori", "Pal", "Rav",
	"Ten", "Ast", "Nov", "Kel", "Mar", "Zen", "Tal", "Lir", "Bor", "Cas", "Fen", "Gal", "Hel", "Ivo", "Jun"]
const SYL_B := ["en", "ar", "ia", "on", "ex", "ora", "ica", "ano", "eto", "ius", "ara", "ent", "ova", "ida", "ero"]
const SUFFIX := {
	"agriculture": "Agro", "livestock": "Proteínas", "mining": "Mining", "oil_gas": "Energy", "energy": "Power",
	"steel": "Steel", "construction": "Construções", "automotive": "Motors", "aerospace": "Aero", "technology": "Tech",
	"semiconductors": "Semicon", "telecom": "Telecom", "pharma": "Pharma", "health": "Saúde", "food": "Foods",
	"beverages": "Bebidas", "retail": "Varejo", "ecommerce": "Online", "logistics": "Logística", "transport": "Transportes",
	"financial_services": "Capital", "banks": "Bank", "insurance": "Seguros", "chemicals": "Química", "consumer_goods": "Industries",
}


static func _hash01(key: String) -> float:
	return float(absi(key.hash()) % 100000) / 100000.0


static func fictional_name(cid: String, sector_id: String, n: int) -> String:
	var h := absi((cid + sector_id + str(n)).hash())
	var root: String = SYL_A[h % SYL_A.size()] + SYL_B[(h / 7) % SYL_B.size()]
	return root + " " + str(SUFFIX.get(sector_id, "Group"))


## Number of fictional companies a country gets (more for larger economies).
static func fictional_count(c: CountryState) -> int:
	return clampi(int(round(log(maxf(c.gdp_usd_bn(), 1.0)) / log(10.0) * 1.5)), 1, 6)


## Builds the fictional companies of one country from its own sector sizes.
## Deterministic: depends only on the country's state at the start.
static func make_fictional(w: WorldState, cid: String) -> Array:
	var c := w.country(cid)
	var ranked: Array = []
	for sid in sectors():
		var sz := sector_size(w, cid, sid)
		if float(sz["size"]) > 0.05:
			ranked.append([float(sz["size"]) * (0.8 + 0.4 * _hash01(cid + sid)), sid, str(sz["driver"]), float(sz["size"])])
	ranked.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0] if a[0] != b[0] else str(a[1]) < str(b[1]))
	var out: Array = []
	var n := fictional_count(c)
	var listed_market := c.gdp_usd_bn() >= 150.0 and c.income_group != "LIC"
	for i in mini(n, ranked.size()):
		out.append(fictional_record(w, cid, str(ranked[i][1]), str(ranked[i][2]), float(ranked[i][3]), i, listed_market))
	return out


## One fictional company of a sector (used at the start and for new entrants).
static func fictional_record(w: WorldState, cid: String, sid: String, driver: String, size: float, i: int, listed_market: bool) -> Dictionary:
	var c := w.country(cid)
	var sp := sector(sid)
	var share := 0.12 + 0.2 * _hash01(cid + sid + "share")
	var rev := maxf(size * share, 0.05)
	var margin := float(sp.get("margin", 0.06)) * (0.6 + 0.8 * _hash01(cid + sid + "m"))
	var gdp_pw := c.gdp_usd_bn() * 1e9 / maxf(c.population * 0.45, 1.0)  # USD per worker
	var emp_k := rev * 1e9 / maxf(gdp_pw * float(sp.get("rpe", 1.0)) * 2.0, 1000.0) / 1000.0
	var ownership := "private"
	var state := 0.0
	if sid in ["oil_gas", "energy", "mining", "telecom", "banks"] and _hash01(cid + sid + "soe") < 0.45:
		ownership = "mixed" if _hash01(cid + sid + "mx") < 0.5 else "state"
		state = 1.0 if ownership == "state" else 0.4 + 0.3 * _hash01(cid + sid + "st")
	elif sid == "agriculture" and _hash01(cid + "coop") < 0.3:
		ownership = "cooperative"
	var rec := {
		"id": "f_%s_%s" % [cid.to_lower(), sid], "name": fictional_name(cid, sid, i), "country": cid, "sector": sid,
		"subsector": "", "ownership": ownership, "state_share": state,
		"listed": listed_market and ownership != "state" and ownership != "cooperative",
		"ticker": "", "exchange": "", "fy": "2026", "rev": rev, "ni": rev * margin,
		"equity": rev * (0.35 + 0.3 * _hash01(cid + sid + "e")), "cash": rev * 0.08, "debt": rev * (0.15 + 0.4 * _hash01(cid + sid + "d")),
		"emp_k": maxf(emp_k, 0.2), "rd": rev * float(sp.get("rd", 0.01)), "capex": rev * 0.06,
		"ops": [[cid, driver, 1.0]], "kind": "fictional", "note": "",
		"prov": {"src": "Empresa fictícia gerada pelo jogo", "cls": "simulada", "q": 0.0,
			"unit": "USD bilhões; dimensionada pelo tamanho simulado do setor no país"},
	}
	if sid == "banks":
		rec["assets"] = c.gdp_usd_bn() * (0.2 + 0.2 * _hash01(cid + "bank"))
		rec["loans"] = float(rec["assets"]) * 0.5
		rec["deposits"] = float(rec["assets"]) * 0.6
		rec["rev"] = float(rec["assets"]) * 0.07
		rec["ni"] = float(rec["assets"]) * 0.012
		rec["equity"] = float(rec["assets"]) * 0.09
	if bool(rec["listed"]):
		var pe := 9.0 + 8.0 * _hash01(cid + sid + "pe")
		rec["mcap"] = maxf(float(rec["ni"]) * pe, float(rec["rev"]) * 0.3)
	return rec
