class_name DiagnosticsPanel
extends GamePanel
## Simulation diagnostics (section 28): time per phase, counters, errors,
## memory and the current bottleneck.


func refresh() -> void:
	begin("nav.diagnostics", "diag.intro")
	var r := SimDiagnostics.report()
	var g := grid(2)
	UiKit.stat(g, Loc.t("diag.memory"), Loc.num(float(r["memory_mb"]), 1) + " MB")
	UiKit.stat(g, Loc.t("diag.bottleneck"), str(r["bottleneck"]))
	UiKit.stat(g, Loc.t("diag.fps"), str(Engine.get_frames_per_second()))
	var rows: Array = []
	for ph in r["phases"]:
		rows.append({"phase": str(ph["phase"]), "calls": float(ph["calls"]), "avg": float(ph["avg_ms"]), "max": float(ph["max_ms"])})
	var f := func(v: float) -> String: return Loc.num(v, 2)
	body.add_child(UiKit.table([
		{"key": "phase", "title": Loc.t("diag.phase")},
		{"key": "calls", "title": Loc.t("diag.calls"), "right": true, "format": func(v: float) -> String: return str(int(v))},
		{"key": "avg", "title": Loc.t("diag.avg_ms"), "right": true, "format": f},
		{"key": "max", "title": Loc.t("diag.max_ms"), "right": true, "format": f},
	], rows, Callable(), "avg", true))
	section(Loc.t("diag.counters"))
	var counters: Dictionary = r["counters"]
	var g2 := grid(2)
	for k in counters:
		UiKit.stat(g2, str(k), str(counters[k]))
	var errors: Array = r["errors"]
	section(Loc.t("diag.errors") + " (%d)" % errors.size())
	if errors.is_empty():
		body.add_child(UiKit.empty_state(Loc.t("diag.no_errors")))
	for e in errors.slice(-20):
		body.add_child(UiKit.label(str(e), 14, UiKit.BAD))
