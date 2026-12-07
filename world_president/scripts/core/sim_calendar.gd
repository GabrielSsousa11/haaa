class_name SimCalendar
extends RefCounted
## Deterministic Gregorian calendar. The simulation counts days from the
## scenario start; it never reads the device clock or the frame time.

const START_YEAR := 2026


static func is_leap(year: int) -> bool:
	return (year % 4 == 0 and year % 100 != 0) or year % 400 == 0


static func days_in_month(year: int, month: int) -> int:
	const DAYS := [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31]
	if month == 2 and is_leap(year):
		return 29
	return DAYS[month - 1]


## Converts a day index (0 = 1 Jan 2026) into {year, month, day, weekday}.
static func date_of(day_index: int) -> Dictionary:
	var year := START_YEAR
	var remaining := day_index
	while true:
		var ylen := 366 if is_leap(year) else 365
		if remaining < ylen:
			break
		remaining -= ylen
		year += 1
	var month := 1
	while remaining >= days_in_month(year, month):
		remaining -= days_in_month(year, month)
		month += 1
	# 1 Jan 2026 is a Thursday (weekday 3 when Monday = 0).
	return {"year": year, "month": month, "day": remaining + 1, "weekday": (day_index + 3) % 7}


static func format_date(day_index: int) -> String:
	var d := date_of(day_index)
	return "%02d/%02d/%04d" % [d.day, d.month, d.year]


## Which processing cycles start on this day.
static func cycles_for(day_index: int) -> Dictionary:
	var d := date_of(day_index)
	return {
		"week": d.weekday == 0,
		"month": d.day == 1 and day_index > 0,
		"quarter": d.day == 1 and day_index > 0 and (d.month - 1) % 3 == 0,
		"year": d.day == 1 and d.month == 1 and day_index > 0,
	}
