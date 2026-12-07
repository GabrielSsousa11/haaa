class_name MapLayers
extends RefCounted
## Thematic map layers: value extraction and colour scales.
## Sequential scale: perceptually ordered and colour-blind safe (viridis-like).
## Diverging scale: blue - neutral - orange (avoids red/green pairs).

const LAYERS: Array[String] = [
	"political", "gdp_pc", "population", "growth", "inflation", "unemployment", "debt", "hdi",
	"stability", "diplomacy", "alliances", "resources", "industry", "energy", "trade",
	"influence", "environment",
]

const SEQ := [Color("440154"), Color("3b528b"), Color("21918c"), Color("5ec962"), Color("fde725")]
const DIV := [Color("2166ac"), Color("67a9cf"), Color("d9dde6"), Color("f4a259"), Color("c2410c")]
const NEUTRAL := Color("3a4258")
const DISPUTED := Color("4a4654")
const ALLIANCE_COLORS := {
	"NATO": Color("4c78a8"), "BRICS": Color("e45756"), "EU": Color("72b7b2"),
	"ASEAN": Color("eeca3b"), "AU": Color("54a24b"), "GCC": Color("b279a2"), "none": Color("5b6378"),
}
const REGION_COLORS := {
	"East Asia & Pacific": Color("5b8def"), "Europe & Central Asia": Color("7aa6c2"),
	"Latin America & Caribbean": Color("6cbf84"), "Middle East, North Africa, Afghanistan & Pakistan": Color("d9a35a"),
	"Middle East & North Africa": Color("d9a35a"), "North America": Color("8f7ad6"),
	"South Asia": Color("e07b6a"), "Sub-Saharan Africa": Color("c9b458"),
}


static func _lerp_scale(stops: Array, t: float) -> Color:
	t = clampf(t, 0.0, 1.0) * (stops.size() - 1)
	var i := mini(int(t), stops.size() - 2)
	return (stops[i] as Color).lerp(stops[i + 1], t - i)


## Value in [0,1] for scale layers; -1 means "use categorical colour".
## Returns {"t": float, "diverging": bool}.
static func value(layer: String, c: CountryState, w: WorldState) -> Dictionary:
	match layer:
		"gdp_pc":
			return {"t": inverse_lerp(log(500.0), log(100000.0), log(maxf(c.gdp_per_capita_usd(), 1.0))), "diverging": false}
		"population":
			return {"t": inverse_lerp(log(1e5), log(1.5e9), log(maxf(c.population, 1.0))), "diverging": false}
		"growth":
			return {"t": inverse_lerp(-0.04, 0.08, c.growth_yoy), "diverging": true}
		"inflation":
			return {"t": inverse_lerp(-0.02, 0.15, c.inflation - c.inflation_target) * 0.5 + 0.25 if c.inflation < 1.0 else 1.0, "diverging": true}
		"unemployment":
			return {"t": inverse_lerp(0.0, 0.25, c.unemployment), "diverging": false}
		"debt":
			return {"t": inverse_lerp(0.0, 1.5, c.debt_ratio()), "diverging": false}
		"hdi":
			return {"t": inverse_lerp(0.35, 0.97, c.hdi), "diverging": false}
		"stability":
			return {"t": c.stability, "diverging": false}
		"diplomacy":
			if w.player_id == "":
				return {"t": 0.5, "diverging": true}
			return {"t": inverse_lerp(-60.0, 60.0, w.relation(w.player_id, c.id)), "diverging": true}
		"resources":
			return {"t": inverse_lerp(0.0, 0.3, c.resource_rents_share), "diverging": false}
		"industry":
			return {"t": inverse_lerp(0.1, 0.5, c.industry_share), "diverging": false}
		"energy":
			return {"t": c.electricity_access, "diverging": false}
		"trade":
			var gdp := maxf(c.gdp_usd_bn(), 1e-6)
			return {"t": inverse_lerp(0.1, 1.5, (c.exports + c.imports) / gdp), "diverging": false}
		"influence":
			return {"t": inverse_lerp(log(1.0), log(30000.0), log(maxf(c.gdp_usd_bn() + c.military_strength * 5.0, 1.0))), "diverging": false}
		"environment":
			return {"t": 1.0 - inverse_lerp(0.0, 15.0, c.co2_per_capita), "diverging": false}
	return {"t": -1.0, "diverging": false}


static func color(layer: String, c: CountryState, w: WorldState) -> Color:
	if c == null:
		return NEUTRAL
	match layer:
		"political":
			var base: Color = REGION_COLORS.get(c.region, Color("7f8aa3"))
			# Deterministic per-country variation so neighbours are distinguishable.
			var h := float(hash(c.id) % 1000) / 1000.0
			return base.lightened(h * 0.25 - 0.08) if h > 0.3 else base.darkened(0.08 + h * 0.2)
		"alliances":
			for org in ["NATO", "BRICS", "EU", "ASEAN", "GCC", "AU"]:
				if org in c.organizations:
					return ALLIANCE_COLORS[org]
			return ALLIANCE_COLORS["none"]
	var v := value(layer, c, w)
	var t := float(v["t"])
	if t < 0.0:
		return NEUTRAL
	return _lerp_scale(DIV if v["diverging"] else SEQ, t)


## Legend entries: [{color, text_key or text}]
static func legend(layer: String) -> Array:
	match layer:
		"political":
			return [{"text": Loc.t("legend.political")}]
		"alliances":
			var out: Array = []
			for org in ["NATO", "BRICS", "EU", "ASEAN", "GCC", "AU"]:
				out.append({"color": ALLIANCE_COLORS[org], "text": org})
			out.append({"color": ALLIANCE_COLORS["none"], "text": Loc.t("legend.none")})
			return out
	var lo := Loc.t("legend.%s.low" % layer)
	var hi := Loc.t("legend.%s.high" % layer)
	var div: bool = layer in ["growth", "inflation", "diplomacy"]
	var stops: Array = DIV if div else SEQ
	return [{"gradient": stops, "low": lo, "high": hi}]
