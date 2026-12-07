class_name HelpPanel
extends GamePanel
## Interactive tutorial (13 chapters, skip/resume/repeat), economic glossary
## and encyclopedia (section 37). Every chapter links to the screen it
## explains.

signal open_screen(id: String)

const CHAPTERS := [
	{"id": "country", "screen": "map"},
	{"id": "dashboard", "screen": "cabinet"},
	{"id": "economy", "screen": "economy"},
	{"id": "budget", "screen": "budget"},
	{"id": "inflation", "screen": "central_bank"},
	{"id": "taxes", "screen": "budget"},
	{"id": "social", "screen": "society"},
	{"id": "industry", "screen": "industry"},
	{"id": "trade", "screen": "trade"},
	{"id": "diplomacy", "screen": "diplomacy"},
	{"id": "politics", "screen": "politics"},
	{"id": "defense", "screen": "defense"},
	{"id": "world_ai", "screen": "news"},
]
const GLOSSARY := ["gdp", "gdp_pc", "inflation", "interest", "unemployment", "debt", "deficit", "reserves", "fx",
	"hdi", "gini", "approval", "elasticity", "capacity", "utilization", "tariff", "sanction", "emissions"]
const ENCYCLOPEDIA := ["policy_lag", "monetary", "fiscal", "social_programs", "industry_chain", "energy_mix",
	"elections", "ai", "events", "data"]

var _chapter := -1
var _tab := "tutorial"


func refresh() -> void:
	begin("nav.help", "help.intro")
	var bar := UiKit.flow(8)
	body.add_child(bar)
	for t in ["tutorial", "glossary", "encyclopedia"]:
		var b := UiKit.button(Loc.t("help." + t), func() -> void:
			_tab = t
			_chapter = -1
			refresh())
		b.toggle_mode = true
		b.button_pressed = t == _tab
		bar.add_child(b)
	match _tab:
		"tutorial":
			_tutorial()
		"glossary":
			for k in GLOSSARY:
				_entry("glossary." + k)
		"encyclopedia":
			for k in ENCYCLOPEDIA:
				_entry("ency." + k)


func _entry(key: String) -> void:
	var card := UiKit.card()
	var v := UiKit.vbox(4)
	card.add_child(v)
	v.add_child(UiKit.label(Loc.t(key + ".title"), 17, UiKit.ACCENT))
	v.add_child(_para(Loc.t(key + ".text")))
	body.add_child(card)


func _tutorial() -> void:
	var done: Array = UiSettings.tutorial.get("done", [])
	if _chapter >= 0:
		var ch: Dictionary = CHAPTERS[_chapter]
		section(Loc.t("tut.chapter_n", {"n": _chapter + 1, "total": CHAPTERS.size()}) + " — " + Loc.t("tut." + str(ch["id"]) + ".title"))
		body.add_child(_para(Loc.t("tut." + str(ch["id"]) + ".text")))
		var row := UiKit.flow(8)
		body.add_child(row)
		row.add_child(UiKit.primary_button(Loc.t("tut.open_screen"), func() -> void:
			UiSettings.tutorial_mark(_chapter)
			open_screen.emit(str(ch["screen"]))))
		if _chapter > 0:
			row.add_child(UiKit.button(Loc.t("tut.previous"), func() -> void:
				_chapter -= 1
				refresh()))
		row.add_child(UiKit.button(Loc.t("tut.next") if _chapter < CHAPTERS.size() - 1 else Loc.t("common.done"), func() -> void:
			UiSettings.tutorial_mark(_chapter)
			_chapter = _chapter + 1 if _chapter < CHAPTERS.size() - 1 else -1
			refresh()))
		row.add_child(UiKit.button(Loc.t("tut.back_to_list"), func() -> void:
			_chapter = -1
			refresh()))
		return
	body.add_child(UiKit.muted(Loc.t("tut.progress", {"done": done.size(), "total": CHAPTERS.size()}), 15))
	var row2 := UiKit.flow(8)
	body.add_child(row2)
	row2.add_child(UiKit.primary_button(Loc.t("tut.resume"), func() -> void:
		_chapter = _next_unfinished()
		refresh()))
	row2.add_child(UiKit.button(Loc.t("tut.restart"), func() -> void:
		UiSettings.tutorial_reset()
		_chapter = 0
		refresh()))
	var skip := CheckBox.new()
	skip.text = Loc.t("tut.skip")
	skip.button_pressed = bool(UiSettings.tutorial.get("skipped", false))
	skip.toggled.connect(func(on: bool) -> void: UiSettings.tutorial_skip(on))
	row2.add_child(skip)
	for i in CHAPTERS.size():
		var ch2: Dictionary = CHAPTERS[i]
		var mark := "✓ " if i in done else "○ "
		var b := UiKit.button(mark + str(i + 1) + ". " + Loc.t("tut." + str(ch2["id"]) + ".title"), func() -> void:
			_chapter = i
			refresh())
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		body.add_child(b)


func _next_unfinished() -> int:
	var done: Array = UiSettings.tutorial.get("done", [])
	for i in CHAPTERS.size():
		if not i in done:
			return i
	return 0


func _para(text: String) -> Label:
	var l := UiKit.label(text, 16)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l
