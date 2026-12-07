class_name IntelligencePanel
extends GamePanel
## Intelligence (section 24): estimates with uncertainty. The player never
## sees the true values of other countries, only ranges whose width depends
## on intelligence capacity.


func refresh() -> void:
	begin("nav.intelligence", "intel.intro")
	var c := p()
	var cap := float(c.sectors["security"].get("intel_capacity", 0.3))
	cards().add_child(UiKit.stat_card(Loc.t("intel.capacity"), Loc.pct(cap, 0), 0.0, true, "", false))
	section(Loc.t("intel.assessment"))
	var items := SecurityEngine.assessment(w(), c)
	if items.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("intel.no_threats")))
	for it in items:
		body.add_child(UiKit.label(Loc.t("intel." + str(it["type"]), {"country": Loc.country_name(str(it["country"])),
			"level": Loc.pct(float(it["level"]), 0), "confidence": Loc.pct(float(it["confidence"]), 0)}), 16,
			UiKit.BAD if str(it["type"]) == "threat" else UiKit.WARN))
	section(Loc.t("intel.estimates"))
	target_picker()
	var t := w().country(target())
	var g := grid(3)
	var month := int(w().day_index / 30)
	for key in ["military_power", "reserves", "debt", "stability", "approval"]:
		var e := SecurityEngine.estimate(c, t, key, month)
		var unit := "usd_bn" if key == "reserves" else ("index" if key == "military_power" else "pct")
		g.add_child(UiKit.label(Loc.t("intel.key." + key), 16, UiKit.MUTED))
		g.add_child(UiKit.label(fmt(float(e["value"]), unit), 17))
		g.add_child(UiKit.label(Loc.t("intel.range", {"low": fmt(float(e["low"]), unit), "high": fmt(float(e["high"]), unit),
			"confidence": Loc.pct(float(e["confidence"]), 0)}), 15, UiKit.MUTED))
