extends SceneTree
## Long-duration run (section 27), outside the regular suite:
##   godot --headless --path . --script res://tests/long/long_run.gd -- <years> [player] [report.json]
## Simulates the whole world day by day and, at 1/5/10/25/50/100 years,
## checks for NaN/inf, exploding values, invalid company stocks, market
## indices, AI stability, save size, memory and time per simulated month.
## Countries are sampled by size and income (not only Brazil).

const CHECKPOINTS := [1, 5, 10, 25, 50, 100]
const SAMPLE := ["USA", "DEU", "JPN", "BRA", "IND", "CHN", "NGA", "ETH", "BGD", "ISL", "URY", "LUX"]


func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var years := int(args[0]) if args.size() > 0 else 10
	var player := str(args[1]) if args.size() > 1 else "BRA"
	var out_path := str(args[2]) if args.size() > 2 else ""
	LegacyEngine.gallery_path = "user://legacy_gallery_long.json"
	var w := TestCase.new_world(7, player)
	# Sandbox keeps the match going after an electoral defeat (realista ends
	# the game, which froze earlier runs at the first lost election).
	GameModes.setup(w, "sandbox")
	var r := SimulationRunner.new()
	var report: Array = []
	var t0 := Time.get_ticks_msec()
	var t_month := t0
	var month_ms: Array = []
	var last_month := -1
	var day_end := years * 365
	var ok := true
	for d in day_end:
		r.advance_day(w)
		var m := int(SimCalendar.date_of(w.day_index)["month"])
		if m != last_month:
			last_month = m
			var now := Time.get_ticks_msec()
			month_ms.append(now - t_month)
			t_month = now
		var y := float(d + 1) / 365.0
		for cp in CHECKPOINTS:
			if cp <= years and d + 1 == cp * 365:
				var row := check(w, cp, month_ms)
				row["elapsed_s"] = (Time.get_ticks_msec() - t0) / 1000.0
				report.append(row)
				print("LONG ", JSON.stringify(row))
				if not bool(row["ok"]):
					ok = false
	if out_path != "":
		var f := FileAccess.open(out_path, FileAccess.WRITE)
		f.store_string(JSON.stringify(report, "  "))
	print("LONG_DONE ok=%s" % str(ok))
	quit(0 if ok else 1)


static func bad(v: float) -> bool:
	return is_nan(v) or is_inf(v)


func check(w: WorldState, year: int, month_ms: Array) -> Dictionary:
	var issues: Array = []
	var max_infl := -INF
	var max_debt := -INF
	var max_unemp := -INF
	var defaults := 0
	var max_infl_id := ""
	var max_debt_id := ""
	for cid in w.country_order:
		var c := w.country(cid)
		for f in ["real_gdp", "inflation", "unemployment", "debt", "fx", "approval", "price_level", "policy_rate", "primary_balance"]:
			if bad(float(c.get(f))):
				issues.append("%s.%s not finite" % [cid, f])
		if c.inflation > max_infl:
			max_infl_id = cid
		if c.debt_ratio() > max_debt:
			max_debt_id = cid
		max_infl = maxf(max_infl, c.inflation)
		max_debt = maxf(max_debt, c.debt_ratio())
		max_unemp = maxf(max_unemp, c.unemployment)
		if c.unemployment < 0.0 or c.unemployment > 0.6:
			issues.append("%s unemployment %f" % [cid, c.unemployment])
		if c.inflation > 5.0:
			issues.append("%s inflation %f" % [cid, c.inflation])
		if c.in_default:
			defaults += 1
	# Companies: no negative cash/employees/capacity, finite values.
	var cos := BusinessEngine.companies(w)
	var n_active := 0
	for id in cos:
		var co: Dictionary = cos[id]
		for k in ["cash", "employees", "capacity", "revenue", "equity"]:
			if co.has(k) and bad(float(co[k])):
				issues.append("company %s.%s not finite" % [id, k])
		for k in ["cash", "employees", "capacity"]:
			if co.has(k) and float(co[k]) < -1e-9:
				issues.append("company %s.%s negative" % [id, k])
		if str(co.get("status", "active")) != "bankrupt":
			n_active += 1
	# Market indices.
	var idx: Dictionary = MarketEngine.fin(w).get("indices", {})
	var idx_min := INF
	var idx_max := -INF
	for k in idx:
		var v := float(idx[k].get("value", 0.0))
		if bad(v) or v <= 0.0:
			issues.append("index %s = %f" % [k, v])
		idx_min = minf(idx_min, v)
		idx_max = maxf(idx_max, v)
	var sample := {}
	for cid in SAMPLE:
		var c := w.country(cid)
		if c != null:
			sample[cid] = {"gdp_usd_bn": snappedf(c.gdp_usd_bn(), 0.1), "infl": snappedf(c.inflation, 0.0001), "unemp": snappedf(c.unemployment, 0.0001),
				"debt": snappedf(c.debt_ratio(), 0.001), "approval": snappedf(c.approval, 0.001)}
	var bytes := var_to_bytes(w.to_dict())
	var comp := bytes.compress(FileAccess.COMPRESSION_ZSTD)
	var recent: Array = month_ms.slice(maxi(month_ms.size() - 12, 0))
	var avg_ms := 0.0
	for x in recent:
		avg_ms += float(x) / float(maxi(recent.size(), 1))
	var p := w.player()
	return {"year": year, "ok": issues.is_empty(), "issues": issues.slice(0, 20), "n_issues": issues.size(),
		"max_inflation": max_infl, "max_inflation_id": max_infl_id, "max_debt": max_debt, "max_debt_id": max_debt_id, "max_unemployment": max_unemp, "defaults": defaults,
		"companies": cos.size(), "companies_active": n_active, "index_min": idx_min, "index_max": idx_max,
		"save_raw_kb": bytes.size() / 1024, "save_zstd_kb": comp.size() / 1024, "mem_mb": OS.get_static_memory_usage() / 1048576.0,
		"ms_per_month": avg_ms, "legacy_terms": (LegacyEngine.st(p, false).get("terms", []) as Array).size(),
		"diag_errors": SimDiagnostics.errors.size(), "sample": sample}
