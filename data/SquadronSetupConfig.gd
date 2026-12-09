@tool
class_name SquadronSetupConfig
extends Resource

## Pre-F5 Godot Inspector & Future Dev-Tool Squadron Setup Resource.
## Replaces repetitive per-ship Array[ShipData] clicking with ShipGroupEntry (Class + Quantity)
## and computes a live read-only roster_summary directly inside the Inspector.

const CommandBusScript := preload("res://scripts/core/CommandBus.gd")

@export var squadron_name: String = "SQ-1":
	set(value):
		squadron_name = value
		emit_changed()

@export var spawn_position: Vector2 = Vector2.ZERO:
	set(value):
		spawn_position = value
		emit_changed()

@export var default_formation: CommandBusScript.FormationType = CommandBusScript.FormationType.LINE:
	set(value):
		default_formation = value
		emit_changed()

@export var default_interval: CommandBusScript.IntervalType = CommandBusScript.IntervalType.STANDARD:
	set(value):
		default_interval = value
		emit_changed()

@export var ship_groups: Array[ShipGroupEntry] = []:
	set(value):
		for old_entry: ShipGroupEntry in ship_groups:
			if old_entry != null and old_entry.changed.is_connected(_on_entry_changed):
				old_entry.changed.disconnect(_on_entry_changed)
		ship_groups = value
		for entry: ShipGroupEntry in ship_groups:
			if entry != null and not entry.changed.is_connected(_on_entry_changed):
				entry.changed.connect(_on_entry_changed)
		refresh_summary()
		emit_changed()

@export var roster_summary: String = ""


func _on_entry_changed() -> void:
	refresh_summary()
	emit_changed()


func get_total_ship_count() -> int:
	var total: int = 0
	for entry: ShipGroupEntry in ship_groups:
		if entry != null:
			total += maxi(entry.quantity, 0)
	return total


func build_ship_roster() -> Array[ShipData]:
	var roster: Array[ShipData] = []
	for entry: ShipGroupEntry in ship_groups:
		if entry == null:
			continue
		var data: ShipData = entry.resolve_ship_data()
		if data == null:
			continue
		for _i: int in range(maxi(entry.quantity, 0)):
			roster.append(data)
	if roster.is_empty():
		roster.append(ShipGroupEntry.DESTROYER_RES)
	return roster


func refresh_summary() -> void:
	var counts: Dictionary = {}
	var total: int = 0
	for entry: ShipGroupEntry in ship_groups:
		if entry == null:
			continue
		var qty: int = maxi(entry.quantity, 0)
		if qty <= 0:
			continue
		total += qty
		var cls_name: String = entry.get_display_class_name()
		counts[cls_name] = int(counts.get(cls_name, 0)) + qty

	if total <= 0:
		roster_summary = "Total: 0 Ships (Empty - defaults to 1 Destroyer)"
		return

	var ordered_keys: Array[String] = ["Carrier", "Battleship", "Cruiser", "Destroyer"]
	var parts: Array[String] = []
	for k: String in ordered_keys:
		if counts.has(k):
			parts.append("%d %s" % [int(counts[k]), k])
	for k_var: Variant in counts.keys():
		var k_str: String = str(k_var)
		if not ordered_keys.has(k_str):
			parts.append("%d %s" % [int(counts[k_var]), k_str])

	roster_summary = "Total: %d Ships (%s)" % [total, ", ".join(parts)]
