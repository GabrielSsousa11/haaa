class_name NewsService
extends RefCounted
## WORLD NEWS (section 31). Every item comes from something that happened in
## the match: simulation notes are classified into news categories and
## enriched with the real numbers of the moment (headline + summary keys,
## translated by the UI). Periodic reports summarise markets and the world
## economy. All news is fictional and generated in-game (the UI shows the
## disclaimer). History is searchable by text, category, country and period.

const CATEGORIES := ["economy", "politics", "society", "health", "environment", "energy", "markets", "security",
	"international", "technology"]
const TYPE_CATEGORY := {
	"bill": "politics", "budget": "economy", "conflict": "international", "crisis": "economy", "energy": "energy",
	"event_end": "society", "foreign_ai": "international", "foreign_event": "international",
	"foreign_politics": "international", "infra": "economy", "politics": "politics", "program_end": "society",
	"report": "economy", "resources": "markets", "tech": "technology", "world_event": "international",
	"market": "markets", "action": "politics", "business": "economy", "markets": "markets",
	"cabinet": "politics", "agenda": "politics", "legacy": "politics",
}
const EVENT_CATEGORY := {
	"economic": "economy", "political": "politics", "social": "society", "health": "health", "climate": "environment",
	"energy": "energy", "security": "security", "technology": "technology", "international": "international",
}


## Classifies and enriches a note before it is stored (called by WorldState.add_news).
static func enrich(w: WorldState, n: Dictionary, event_defs: Dictionary = {}) -> Dictionary:
	if n.has("category"):
		return n
	var t := str(n.get("type", ""))
	var cat := str(TYPE_CATEGORY.get(t, "politics"))
	var key := str(n.get("key", ""))
	if t in ["event", "world_event"] and key.begins_with("event."):
		var d: Dictionary = event_defs.get(key.substr(6), {})
		cat = str(EVENT_CATEGORY.get(str(d.get("category", "")), "international" if t == "world_event" else "society"))
	if key.begins_with("crisis.") and (key.contains("blackout") or key.contains("energy")):
		cat = "energy"
	n["category"] = cat
	var args: Dictionary = n.get("args", {})
	var cid := str(n.get("country", ""))
	var c := w.country(cid) if cid != "" else null
	# Real numbers of the moment, so headlines quote the simulation.
	if c != null:
		args["inflation"] = c.inflation
		args["unemployment"] = c.unemployment
		args["growth"] = c.growth_yoy
		args["approval"] = c.approval
	if args.has("intensity"):
		args["intensity_pct"] = roundi(float(args["intensity"]) * 100.0)
	args["oil"] = float(w.world.get("oil_price_index", 1.0))
	n["args"] = args
	n["headline"] = "news.h." + key
	n["summary"] = "news.s." + key
	return n


## Monthly market bulletin (prices relative to 2026 reference, real values).
static func market_bulletin(w: WorldState) -> Dictionary:
	var g := w.globals
	if not g.has("market"):
		return {}
	var movers: Array = []
	for rid in g["market"]:
		var m: Dictionary = g["market"][rid]
		var hist: Array = m.get("history", [])
		if hist.size() < 2 or float(m["ref"]) <= 0.0:
			continue
		var change := float(hist[-1]) / maxf(float(hist[-2]), 1e-9) - 1.0
		movers.append([absf(change), rid, change, float(hist[-1])])
	if movers.is_empty():
		return {}
	movers.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	var top: Array = movers[0]
	if float(top[0]) < 0.03:
		return {}
	return {"type": "market", "key": "market.move_" + ("up" if float(top[2]) > 0.0 else "down"), "country": "",
		"severity": "info", "args": {"resource": top[1], "change_pct": snappedf(float(top[2]) * 100.0, 0.1),
		"index": snappedf(float(top[3]), 0.01)}}


## Search over the stored news. matcher(item) -> bool does the text match
## (the UI passes a function that compares translated headlines).
static func search(w: WorldState, category: String = "", country: String = "", from_day: int = -1,
		matcher: Callable = Callable(), limit: int = 200) -> Array:
	var out: Array = []
	for i in range(w.news.size() - 1, -1, -1):
		var n: Dictionary = w.news[i]
		if category != "" and str(n.get("category", "")) != category:
			continue
		if country != "" and str(n.get("country", "")) != country:
			continue
		if from_day >= 0 and int(n.get("day", 0)) < from_day:
			continue
		if matcher.is_valid() and not bool(matcher.call(n)):
			continue
		out.append(n)
		if out.size() >= limit:
			break
	return out
