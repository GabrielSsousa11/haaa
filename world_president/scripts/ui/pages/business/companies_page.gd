class_name CompaniesPage
extends ShellPage
## Company list with search and filters (scope, kind, ownership, sector).
## Also used for the state-company list (`soe_only`).

var soe_only := false
var _query := ""
var _scope := "mine"     # mine | operating | world
var _kind := "all"       # all | real | fictional | listed | state
var _sector := ""
var _table_box: VBoxContainer


func setup_soe() -> CompaniesPage:
	soe_only = true
	return self


func build() -> void:
	body.add_child(UiKit.muted(Loc.t("biz.soe_intro" if soe_only else "biz.list_intro")))
	if not soe_only:
		var bar := UiKit.flow(8)
		body.add_child(bar)
		var search := LineEdit.new()
		search.placeholder_text = Loc.t("biz.search")
		search.text = _query
		search.custom_minimum_size = Vector2(200, UiKit.TOUCH)
		search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		search.text_submitted.connect(func(t: String) -> void:
			_query = t
			_fill())
		search.text_changed.connect(func(t: String) -> void:
			if t == "":
				_query = ""
				_fill())
		bar.add_child(search)
		var scopes := ["mine", "operating", "world"]
		var so := UiKit.option(scopes.map(func(x: String) -> String: return Loc.t("biz.scope." + x)), scopes.find(_scope))
		so.item_selected.connect(func(i: int) -> void:
			_scope = str(scopes[i])
			_fill())
		bar.add_child(so)
		var kinds := ["all", "real", "fictional", "listed", "state"]
		var ko := UiKit.option(kinds.map(func(x: String) -> String: return Loc.t("biz.filter." + x)), kinds.find(_kind))
		ko.item_selected.connect(func(i: int) -> void:
			_kind = str(kinds[i])
			_fill())
		bar.add_child(ko)
		var sids: Array = [""] + BusinessCatalog.sectors().keys()
		var sec := UiKit.option(sids.map(func(x: String) -> String: return Loc.t("biz.all_sectors") if x == "" else BizUi.sector_name(x)), sids.find(_sector))
		sec.item_selected.connect(func(i: int) -> void:
			_sector = str(sids[i])
			_fill())
		bar.add_child(sec)
	_table_box = UiKit.vbox(8)
	body.add_child(_table_box)
	_fill()


func _fill() -> void:
	UiKit.clear(_table_box)
	var world := w()
	var pid := world.player_id
	var list: Array = []
	var src: Array
	if soe_only or _scope == "mine":
		src = BusinessEngine.of_country(world, pid)
	elif _scope == "operating":
		src = BusinessEngine.of_country(world, pid, true)
	else:
		src = BusinessEngine.companies(world).values()
	var q := _query.strip_edges().to_lower()
	for co in src:
		if soe_only and float(co["state_share"]) <= 0.0:
			continue
		if _sector != "" and co["sector"] != _sector:
			continue
		match _kind:
			"real":
				if co["kind"] != "real":
					continue
			"fictional":
				if co["kind"] == "real":
					continue
			"listed":
				if not bool(co["listed"]):
					continue
			"state":
				if float(co["state_share"]) <= 0.0:
					continue
		if q != "" and not str(co["name"]).to_lower().contains(q) and not BizUi.sector_name(co["sector"]).to_lower().contains(q) \
				and not Loc.country_name(co["country"]).to_lower().contains(q):
			continue
		list.append(BizUi.row(co))
	_table_box.add_child(UiKit.muted(Loc.t("biz.count", {"n": list.size()})))
	if list.is_empty():
		_table_box.add_child(UiKit.empty_state(Loc.t("biz.none")))
		return
	var cols := BizUi.columns(not soe_only and _scope != "mine")
	if soe_only:
		cols.append({"key": "state", "title": Loc.t("biz.state_col"), "right": true, "format": func(v: float) -> String: return Loc.pct(v, 0)})
	_table_box.add_child(UiKit.table(cols, list, func(r: Dictionary) -> void: go("company:" + str(r["id"])), "rev"))
	_table_box.add_child(UiKit.paragraph(Loc.t("biz.star_note"), UiTokens.MIN_TEXT, UiKit.MUTED))
