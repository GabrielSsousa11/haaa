extends Node
## Localization (autoload "Loc"). Strings live in data/translations/<locale>.json.
## Adding a language = adding a JSON file with the same keys and listing it in
## LOCALES. Placeholders use {name} syntax.

const LOCALES := {"pt_BR": "Português (Brasil)", "en": "English", "es": "Español"}
const DIR := "res://data/translations/"
const SETTINGS_PATH := "user://settings.cfg"

var locale: String = "pt_BR"
var _strings: Dictionary = {}
var _fallback: Dictionary = {}


## Keys asked for but absent in every language (diagnostics and tests).
var missing: Dictionary = {}


func _ready() -> void:
	_fallback = _load_file("en")
	var cfg := ConfigFile.new()
	var initial := ""
	if cfg.load(SETTINGS_PATH) == OK:
		initial = str(cfg.get_value("ui", "locale", ""))
	if initial == "" or not LOCALES.has(initial):
		initial = _system_locale()
	set_locale(initial, false)


func _system_locale() -> String:
	var sys := OS.get_locale()
	if sys.begins_with("pt"):
		return "pt_BR"
	if sys.begins_with("es"):
		return "es"
	return "en"


func _load_file(code: String) -> Dictionary:
	var path := DIR + code + ".json"
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


func set_locale(code: String, persist: bool = true) -> void:
	if not LOCALES.has(code):
		return
	locale = code
	_strings = _load_file(code)
	TranslationServer.set_locale(code)
	if persist:
		var cfg := ConfigFile.new()
		cfg.load(SETTINGS_PATH)
		cfg.set_value("ui", "locale", code)
		cfg.save(SETTINGS_PATH)
	EventBus.language_changed.emit(code)


func has_key(key: String) -> bool:
	return _strings.has(key) or _fallback.has(key)


## Translates a key; missing keys fall back to English, then to the key itself.
func t(key: String, args: Dictionary = {}) -> String:
	if not _strings.has(key) and not _fallback.has(key):
		missing[key] = true
	var s := str(_strings.get(key, _fallback.get(key, key)))
	for k in args:
		s = s.replace("{" + str(k) + "}", str(args[k]))
	return s


func country_name(id: String) -> String:
	if GameManager.repo != null and GameManager.repo.is_loaded():
		return GameManager.repo.display_name(id, locale)
	return id


# --- Number formatting (locale-aware decimal separator) -------------------------------
func decimal_sep() -> String:
	return "." if locale == "en" else ","


func num(v: float, decimals: int = 1) -> String:
	var s := ("%." + str(decimals) + "f") % v
	return s.replace(".", decimal_sep()) if decimals > 0 else s


func pct(v: float, decimals: int = 1) -> String:
	return num(v * 100.0, decimals) + "%"


func signed_pct(v: float, decimals: int = 1) -> String:
	return ("+" if v >= 0.0 else "") + pct(v, decimals)


func pp(v: float, decimals: int = 1) -> String:
	return ("+" if v >= 0.0 else "") + num(v * 100.0, decimals) + " " + t("unit.pp")


## Money given in billions of USD.
func usd_bn(v: float) -> String:
	var a := absf(v)
	if a >= 1000.0:
		return "US$ " + num(v / 1000.0, 2) + " " + t("unit.trillion")
	if a >= 1.0:
		return "US$ " + num(v, 1) + " " + t("unit.billion")
	return "US$ " + num(v * 1000.0, 0) + " " + t("unit.million")


const CURRENCY_SYMBOLS := {"BRL": "R$", "USD": "US$", "EUR": "€", "GBP": "£", "JPY": "¥", "CNY": "¥", "INR": "₹",
	"MXN": "MX$", "ARS": "AR$", "CLP": "CLP$", "COP": "COL$", "CAD": "C$", "AUD": "A$", "KRW": "₩", "RUB": "₽",
	"TRY": "₺", "CHF": "CHF", "ZAR": "R", "NGN": "₦", "PHP": "₱", "ILS": "₪", "UAH": "₴", "VND": "₫", "THB": "฿"}


func currency_symbol(code: String) -> String:
	return str(CURRENCY_SYMBOLS.get(code, code))


## Compact money for display only (e.g. "R$ 1,25 tri", "R$ 850 bi", "R$ 42,5 mi").
## `bn` is an amount in billions of the currency `code`. Use money_full() for the
## exact value (shown when the player taps a value).
func money(bn: float, code: String = "USD") -> String:
	var sym := currency_symbol(code)
	var a := absf(bn)
	if a >= 1000.0:
		return "%s %s %s" % [sym, num(bn / 1000.0, 2), t("unit.tri_short")]
	if a >= 100.0:
		return "%s %s %s" % [sym, num(bn, 0), t("unit.bi_short")]
	if a >= 1.0:
		return "%s %s %s" % [sym, num(bn, 1), t("unit.bi_short")]
	if a >= 0.001:
		return "%s %s %s" % [sym, num(bn * 1000.0, 1), t("unit.mi_short")]
	return "%s %s" % [sym, grouped(bn * 1e9)]


func money_full(bn: float, code: String = "USD") -> String:
	return "%s %s" % [currency_symbol(code), grouped(bn * 1e9)]


## Formats a raw dataset value with a localised unit (units as stored in countries.json).
func indicator_value(v: float, unit: String) -> String:
	match unit:
		"%":
			return num(v, 1) + "%"
		"% GDP":
			return num(v, 1) + "% " + t("unit.of_gdp")
		"% central gov. revenue":
			return num(v, 1) + "% " + t("unit.of_revenue")
		"% labour force":
			return num(v, 1) + "% " + t("unit.of_labour")
		"% population":
			return num(v, 1) + "% " + t("unit.of_population")
		"USD":
			return usd_bn(v / 1e9) if absf(v) >= 1e8 else "US$ " + grouped(v)
		"intl USD (PPP)":
			return t("unit.ppp") + " " + grouped(v)
		"index 0-1":
			return num(v, 3)
		"index 0-100":
			return num(v, 1) + " / 100"
		"km2":
			return grouped(v) + " km²"
		"persons":
			return population(v)
		"t CO2e":
			return num(v, 2) + " t CO₂e"
		"years":
			return num(v, 1) + " " + t("unit.years")
	return num(v, 2) + " " + unit


## Integer with locale thousands separators.
func grouped(v: float) -> String:
	var digits := str(int(roundf(absf(v))))
	var sep := "," if locale == "en" else "."
	var out := ""
	while digits.length() > 3:
		out = sep + digits.substr(digits.length() - 3) + out
		digits = digits.substr(0, digits.length() - 3)
	return ("-" if v < 0.0 else "") + digits + out


func population(v: float) -> String:
	if v >= 1e9:
		return num(v / 1e9, 2) + " " + t("unit.billion_people")
	if v >= 1e6:
		return num(v / 1e6, 1) + " " + t("unit.million_people")
	return num(v / 1e3, 1) + " " + t("unit.thousand_people")


func date_text(day_index: int) -> String:
	var d := SimCalendar.date_of(day_index)
	if locale == "en":
		return "%s %d, %d" % [t("month.%d" % d.month), d.day, d.year]
	return "%d %s %d" % [d.day, t("month.%d" % d.month).to_lower(), d.year]
