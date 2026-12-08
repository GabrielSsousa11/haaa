class_name AdvisorPresenter
extends RefCounted
## Adapter between AdvisorService (unchanged) and the new WORLD ADVISOR page.
## It only groups and words what the advisor and the simulation already
## report: Críticas (severity bad), Importantes (warn), Oportunidades and
## Informativas (plain facts read from the state: fiscal room, inflation under
## target, approval, elections, projects, challenge). No new rules are added
## to the advisor and nothing here changes the match.

const GROUPS := ["critical", "important", "opportunity", "info"]
const RELATED := {
	"advisor.inflation_high": ["inflation", "policy_rate"],
	"advisor.unemployment_high": ["unemployment", "growth"],
	"advisor.debt_pressure": ["debt", "balance"],
	"advisor.approval_low": ["approval"],
	"advisor.import_price": ["inflation"],
	"advisor.energy_tight": ["growth"],
	"advisor.industry_inputs": ["growth"],
}


static func title_of(i: Dictionary) -> String:
	var item := str(i.get("item", ""))
	var item_name := ""
	if item != "":
		for prefix in ["industry.", "resource.", "segment."]:
			if Loc.has_key(prefix + item):
				item_name = Loc.t(prefix + item)
	var args := {"value": Loc.pct(float(i.get("value", 0.0)), 1), "item": item_name}
	var extra: Dictionary = i.get("args", {})
	if extra.has("indicator"):
		args["goal"] = str(extra.get("goal", "")) if str(extra.get("goal", "")) != "" else Loc.t("indic." + str(extra["indicator"]))
	if extra.has("area"):
		args["area"] = Loc.t("ministry." + str(extra["area"]))
	if extra.has("company"):
		args["company"] = str(extra["company"])
	if extra.has("project"):
		var mp := MegaprojectEngine.find(GameManager.world, str(extra["project"])) if GameManager.world != null else {}
		args["project"] = ProjectsPage.project_name(mp) if not mp.is_empty() else ""
	if extra.has("value"):
		args["value"] = str(extra["value"])  # counts, not percentages
	return Loc.t(str(i["key"]), args)


static func causes_of(i: Dictionary) -> Array:
	var out: Array = []
	for cause in i.get("causes", []):
		var cname := ""
		if cause.has("item"):
			var it := str(cause["item"])
			cname = Loc.t(("resource." if SectorCatalog.RESOURCES.has(it) else "industry.") + it)
		out.append(Loc.t(str(cause["key"]), {"value": Loc.pct(float(cause["value"]), 1), "item": cname}))
	if out.is_empty() and Loc.has_key(str(i["key"]) + ".hint"):
		out.append(Loc.t(str(i["key"]) + ".hint"))
	return out


static func text_or_empty(key: String) -> String:
	return Loc.t(key) if Loc.has_key(key) else ""


## All items grouped: {group: [ {group, title, causes, consequence, action, screen, related} ]}.
static func grouped(w: WorldState) -> Dictionary:
	var out := {}
	for g in GROUPS:
		out[g] = []
	var c := w.player()
	if c == null:
		return out
	for i in GameManager.advisor():
		var g := "critical" if str(i["severity"]) == "bad" else "important"
		var key := str(i["key"])
		out[g].append({"group": g, "title": title_of(i), "causes": causes_of(i),
			"consequence": text_or_empty(key + ".consequence"), "action": text_or_empty(key + ".action"),
			"screen": str(i["screen"]), "related": RELATED.get(key, [])})
	_facts(w, c, out)
	return out


static func _fact(out: Dictionary, g: String, key: String, args: Dictionary, screen: String, related: Array = []) -> void:
	out[g].append({"group": g, "title": Loc.t("advfact." + key, args), "causes": [], "consequence": "",
		"action": text_or_empty("advfact." + key + ".action"), "screen": screen, "related": related})


static func _facts(w: WorldState, c: CountryState, out: Dictionary) -> void:
	var room := ReportService.available_balance(c)
	if room > 0.0:
		_fact(out, "opportunity", "fiscal_room", {"value": Loc.money(room, "USD")}, "budget", ["balance", "debt"])
	if MonetaryEngine.player_controls_rate(c) and c.inflation < c.inflation_target - 0.005 and c.unemployment > c.natural_unemployment:
		_fact(out, "opportunity", "rate_room", {"value": Loc.pct(c.inflation), "target": Loc.pct(c.inflation_target)}, "central_bank", ["inflation", "policy_rate"])
	if c.approval >= 0.55:
		_fact(out, "opportunity", "political_capital", {"value": Loc.pct(c.approval, 0)}, "laws", ["approval"])
	if c.has_elections():
		_fact(out, "info", "election", {"months": c.months_to_election}, "politics", ["approval"])
	var projects: Array = c.sectors.get("infra", {}).get("projects", [])
	if not projects.is_empty():
		_fact(out, "info", "projects", {"n": projects.size()}, "infrastructure")
	var ch: Dictionary = w.globals.get("challenge", {})
	if not ch.is_empty():
		_fact(out, "info", "challenge", {"name": Loc.t("challenge." + str(ch["id"])), "date": Loc.date_text(int(ch["deadline"]) * 30)}, "cabinet")


## Number of critical + important items (badge of the Assessor tab).
static func alert_count() -> int:
	var n := GameManager.pending_events().size()
	for i in GameManager.advisor():
		if str(i["severity"]) in ["bad", "warn"]:
			n += 1
	return n


## Alerts per department (for the department cards).
static func alerts_by_department() -> Dictionary:
	var out := {}
	for i in GameManager.advisor():
		var d := Routes.department_of(str(i["screen"]))
		if d != "":
			out[d] = int(out.get(d, 0)) + 1
	var ev := GameManager.pending_events().size()
	if ev > 0:
		out["government"] = int(out.get("government", 0)) + ev
	return out
