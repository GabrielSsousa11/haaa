extends TestCase
## Every key used by the code exists in every language (no missing strings).

const LOCALES := ["pt_BR", "en", "es"]


func _load(code: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/translations/%s.json" % code))


func _scan_static_keys() -> Array:
	var keys := {}
	var re := RegEx.new()
	re.compile("Loc\\.t\\(\"([a-zA-Z0-9_.]+)\"[,)]")
	var stack := ["res://scripts"]
	while not stack.is_empty():
		var dir_path: String = stack.pop_back()
		var dir := DirAccess.open(dir_path)
		for d in dir.get_directories():
			stack.append(dir_path.path_join(d))
		for f in dir.get_files():
			if f.ends_with(".gd"):
				for m in re.search_all(FileAccess.get_file_as_string(dir_path.path_join(f))):
					keys[m.get_string(1)] = true
	return keys.keys()


func _dynamic_keys() -> Array:
	var keys: Array = []
	for s in ["presidential", "parliamentary", "semi_presidential", "constitutional_monarchy", "absolute_monarchy", "one_party", "theocracy", "transitional"]:
		keys.append_array(["gov." + s, "pol.system_note." + s])
	for l in MapLayers.LAYERS:
		keys.append("layer." + l)
		if not l in ["political", "alliances"]:
			keys.append_array(["legend.%s.low" % l, "legend.%s.high" % l])
	for k in CountryRepository.TAX_KEYS:
		keys.append("tax." + k)
	for k in CountryRepository.SPENDING_KEYS:
		keys.append("sp." + k)
	for k in PolicyService.CATEGORIES:
		keys.append("cat." + k)
	for k in PolicyService.TARGET_GROUPS:
		keys.append("group." + k)
	for k in PolicyService.FUNDING:
		keys.append("funding." + k)
	var ev := EventManager.new()
	ev.load_data()
	for d in ev.world_defs + ev.country_defs:
		keys.append_array(["event.%s.title" % d["id"], "event.%s.desc" % d["id"]])
	for k in ["election_won", "election_lost", "impeached", "regime_collapse"]:
		keys.append_array(["politics." + k, "politics.foreign_" + k])
	for k in ["election_lost", "impeached", "regime_collapse"]:
		keys.append("gameover." + k)
	for k in ["default", "default_cured", "currency_crisis", "restructuring"]:
		keys.append("crisis." + k)
	for k in ["pending", "approved", "rejected", "decreed"]:
		keys.append("bill.status." + k)
	for i in range(1, 13):
		keys.append("month.%d" % i)
	return keys


func test_all_keys_present_in_all_languages() -> void:
	var needed := _scan_static_keys() + _dynamic_keys()
	check(needed.size() > 250, "found keys: %d" % needed.size())
	for code in LOCALES:
		var d := _load(code)
		var missing := needed.filter(func(k: String) -> bool: return not d.has(k))
		check(missing.is_empty(), code + " missing: " + str(missing.slice(0, 15)))


func test_same_key_set_and_placeholders() -> void:
	var base := _load("en")
	var re := RegEx.new()
	re.compile("\\{[a-z_]+\\}")
	for code in LOCALES:
		var d := _load(code)
		check(d.size() == base.size(), code + " has the same number of keys")
		for k in base:
			if not d.has(k):
				continue
			var a := re.search_all(str(base[k])).map(func(m: RegExMatch) -> String: return m.get_string())
			var b := re.search_all(str(d[k])).map(func(m: RegExMatch) -> String: return m.get_string())
			a.sort()
			b.sort()
			check(a == b, "%s placeholders differ in %s" % [k, code])
