extends Node
## Global signal hub. UI listens here; simulation code never references UI.

signal day_passed(day_index: int)
signal month_passed(day_index: int)
signal year_passed(year: int)
signal speed_changed(speed_index: int)
signal game_started(country_id: String)
signal game_loaded(slot: String)
signal game_saved(slot: String, ok: bool)
signal game_over(reason: String)
signal notification_posted(item: Dictionary)
signal bill_resolved(bill: Dictionary)
signal country_selected(country_id: String)
signal map_layer_changed(layer_id: String)
signal language_changed(locale: String)
signal state_changed
## BEYOND POWER domain events (DomainEvents.NAMES), published once per simulated day.
signal domain_event(name: String, payload: Dictionary)
