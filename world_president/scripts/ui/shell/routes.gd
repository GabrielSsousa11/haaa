class_name Routes
extends RefCounted
## Information architecture of Presidential Experience 2.0: the 8 departments,
## which existing screens live in each one, the indicator detail pages and the
## items of "Mais". Every route opens an existing feature: nothing was removed,
## only reorganised. Route ids:
##   home, map, news, advisor, more            bottom tabs
##   dept:<id>                                 department page
##   metric:<id>                               indicator detail page
##   <panel id> (budget, laws, ...)            an existing GamePanel
##   history, achievements, store, themes, save, search
##   business, business_*, market, company:<id>, proposal:<id>   (BP3)
##   projects, projects_*, ptemplate:<type>, mproject:<id>          (BP3 WORLD PROJECTS)
##   forecast, forecast_result, forecast_compare                    (BP3 WORLD FORECAST)
##   wcabinet, cabinet_*, minister:<area>, cproposal:<id>, meeting:<type> (BP3 WORLD CABINET)
##   agenda, agenda_* (BP3 WORLD AGENDA)
##   legacy, legacy_*, legacy_term:<ref> (BP3 WORLD LEGACY, in "Mais")
##   goal:<id>, goal_new:<owner>                                    (goals: CABINET and AGENDA)

const TABS := ["home", "map", "news", "advisor", "more"]
## Screen ids used by services that open a page of another name.
const ALIASES := {"elections": "politics", "monetary": "central_bank", "events": "cabinet"}
## Business sub-pages reached from the business hub (department of industry).
const BUSINESS_PAGES := ["business_companies", "business_proposals", "business_soe", "business_sectors", "business_history"]

const DEPARTMENTS := {
	"economy": {"icon": "economy", "items": ["economy", "budget", "central_bank", "market", "forecast", "metric:inflation", "metric:gdp", "metric:debt", "metric:balance", "reports"]},
	"government": {"icon": "government", "items": ["wcabinet", "agenda", "cabinet", "politics", "ministries", "laws", "metric:approval"]},
	"society": {"icon": "society", "items": ["society", "social_editor", "health", "education", "metric:unemployment"]},
	"industry": {"icon": "industry", "items": ["business", "industry", "trade", "resources"]},
	"diplomacy": {"icon": "diplomacy", "items": ["diplomacy", "world", "rankings"]},
	"defense": {"icon": "defense", "items": ["defense", "security", "intelligence"]},
	"infra": {"icon": "infra", "items": ["projects", "infrastructure", "energy"]},
	"tech": {"icon": "tech", "items": ["technology", "environment"]},
}
const DEPT_ORDER := ["economy", "government", "society", "industry", "diplomacy", "defense", "infra", "tech"]

## Indicator pages: unit, whether up is good, history key, owning screen.
const METRICS := {
	"approval": {"unit": "pct", "good_up": true, "hist": "approval", "screen": "politics"},
	"gdp": {"unit": "usd_bn", "good_up": true, "hist": "gdp_usd", "screen": "economy"},
	"growth": {"unit": "pct", "good_up": true, "hist": "growth", "screen": "economy"},
	"inflation": {"unit": "pct", "good_up": false, "hist": "inflation", "screen": "central_bank"},
	"unemployment": {"unit": "pct", "good_up": false, "hist": "unemployment", "screen": "economy"},
	"debt": {"unit": "pct", "good_up": false, "hist": "debt", "screen": "budget"},
	"policy_rate": {"unit": "pct", "good_up": false, "hist": "policy_rate", "screen": "central_bank"},
	"balance": {"unit": "pct", "good_up": true, "hist": "primary_balance", "screen": "budget"},
}

## "Mais" (more) menu, in order. Each opens a real page.
const MORE := ["legacy", "rankings", "reports", "history", "achievements", "help", "store", "themes", "settings", "save", "diagnostics", "main_menu"]
const MORE_ICONS := {"legacy": "trophy", "rankings": "ranking", "reports": "chart", "history": "history", "achievements": "trophy", "help": "help",
	"store": "store", "themes": "palette", "settings": "settings", "save": "save", "diagnostics": "info", "main_menu": "exit"}

## Screens whose editors change government decisions (optional auto-pause).
const EDITORS := ["budget", "laws", "social_editor", "central_bank", "infrastructure", "energy", "ministries"]

## Every panel id the old navigation offered (kept reachable).
const PANELS := ["cabinet", "politics", "ministries", "laws", "economy", "budget", "central_bank", "trade", "industry",
	"resources", "energy", "infrastructure", "society", "health", "education", "technology", "environment", "world",
	"diplomacy", "defense", "security", "intelligence", "news", "rankings", "reports", "diagnostics", "settings", "help", "country",
	"social_editor"]


static func department_of(route: String) -> String:
	if route in BUSINESS_PAGES or route.begins_with("company:") or route.begins_with("proposal:"):
		return "industry"
	if route in MarketPage.SUBPAGES or route in ForecastPage.MODES:
		return "economy"
	if route in ProjectsPage.SUBPAGES or route.begins_with("mproject:") or route.begins_with("ptemplate:"):
		return "infra"
	if route in CabinetPage.SUBPAGES or route in AgendaPage.MODES or route.begins_with("minister:") or route.begins_with("cproposal:") or route.begins_with("meeting:") \
			or route.begins_with("goal:") or route.begins_with("goal_new:"):
		return "government"
	for d in DEPARTMENTS:
		if route in DEPARTMENTS[d]["items"]:
			return d
	return ""


## Bottom tab a route belongs to (for highlighting).
static func tab_of(route: String) -> String:
	if route in TABS:
		return route
	if route == "country":
		return "map"
	if route in MORE or route == "search" or route in LegacyPage.MODES or route.begins_with("legacy_term:"):
		return "more"
	return "home"


static func title(route: String) -> String:
	if route.begins_with("dept:"):
		return Loc.t("dept." + route.substr(5))
	if route.begins_with("metric:"):
		return Loc.t("metric." + route.substr(7))
	if route.begins_with("company:"):
		return str(BusinessEngine.company(GameManager.world, route.substr(8)).get("name", Loc.t("biz.company")))
	if route.begins_with("proposal:"):
		return Loc.t("biz.proposal_title")
	if route.begins_with("mproject:"):
		var mp := MegaprojectEngine.find(GameManager.world, route.substr(9))
		return ProjectsPage.project_name(mp) if not mp.is_empty() else Loc.t("nav.projects")
	if route.begins_with("ptemplate:"):
		return Loc.t("mega.t." + route.substr(10))
	if route.begins_with("minister:"):
		return Loc.t("ministry." + route.substr(9))
	if route.begins_with("cproposal:"):
		var cp := MinisterProposalEngine.proposal(GameManager.world.player(), route.substr(10))
		return Loc.t("cab.prob." + str(cp["problem"])) if not cp.is_empty() else Loc.t("cab.proposals")
	if route.begins_with("meeting:"):
		return Loc.t("cab.meet." + route.substr(8))
	if route.begins_with("goal:"):
		var gl := GoalEngine.goal(GameManager.world.player(), route.substr(5))
		return GoalPage.goal_title(gl) if not gl.is_empty() else Loc.t("goal.title")
	if route.begins_with("goal_new:"):
		return Loc.t("goal.new")
	if route.begins_with("legacy_term:"):
		return Loc.t("legacy.term_screen")
	match route:
		"home":
			return Loc.t("home.title")
		"advisor":
			return Loc.t("advisor.title")
		"more":
			return Loc.t("tab.more")
		"country":
			return Loc.t("map.country")
	return Loc.t("nav." + route)


static func icon(route: String) -> String:
	if route.begins_with("dept:"):
		return str(DEPARTMENTS.get(route.substr(5), {}).get("icon", "chevron"))
	if route.begins_with("metric:"):
		return "chart"
	if MORE_ICONS.has(route):
		return MORE_ICONS[route]
	var d := department_of(route)
	return str(DEPARTMENTS[d]["icon"]) if d != "" else ("news" if route == "news" else "chevron")


static func description(route: String) -> String:
	if route.begins_with("dept:"):
		return Loc.t("deptdesc." + route.substr(5))
	if route.begins_with("metric:"):
		return Loc.t("metricdesc." + route.substr(7))
	var k := "navdesc." + route
	return Loc.t(k) if Loc.has_key(k) else ""


## Global feature search over departments, screens, indicators and "Mais".
static func search(query: String) -> Array:
	var q := query.strip_edges().to_lower()
	var all: Array = []
	for d in DEPT_ORDER:
		all.append("dept:" + d)
		for it in DEPARTMENTS[d]["items"]:
			if not it in all:
				all.append(it)
	for m in METRICS:
		if not ("metric:" + m) in all:
			all.append("metric:" + m)
	for r in BUSINESS_PAGES + MarketPage.SUBPAGES + ProjectsPage.SUBPAGES + ["map", "news", "advisor"] + MORE:
		if not r in all:
			all.append(r)
	if q == "":
		return all
	return all.filter(func(r: String) -> bool:
		return title(r).to_lower().contains(q) or description(r).to_lower().contains(q))
