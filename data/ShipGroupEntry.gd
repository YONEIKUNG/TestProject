@tool
class_name ShipGroupEntry
extends Resource

## Pre-F5 Inspector & Dev-Tool Squadron Ship Group Entry:
## Step 1: pick Ship Class Preset (or CUSTOM ShipData).
## Step 2: set Quantity (1..30).

enum ShipClassPreset {
	DESTROYER,
	CRUISER,
	BATTLESHIP,
	CUSTOM,
	CARRIER,
}

static var DESTROYER_RES: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_RES: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_RES: ShipData = preload("res://data/battleship.tres")
static var CARRIER_RES: ShipData = preload("res://data/carrier.tres")

@export var ship_class: ShipClassPreset = ShipClassPreset.DESTROYER:
	set(value):
		ship_class = value
		emit_changed()

@export var custom_ship_data: ShipData = null:
	set(value):
		custom_ship_data = value
		emit_changed()

@export_range(1, 30, 1) var quantity: int = 4:
	set(value):
		quantity = clampi(value, 1, 30)
		emit_changed()


func resolve_ship_data() -> ShipData:
	match ship_class:
		ShipClassPreset.DESTROYER:
			return DESTROYER_RES
		ShipClassPreset.CRUISER:
			return CRUISER_RES
		ShipClassPreset.BATTLESHIP:
			return BATTLESHIP_RES
		ShipClassPreset.CARRIER:
			return CARRIER_RES
		ShipClassPreset.CUSTOM:
			return custom_ship_data if custom_ship_data != null else DESTROYER_RES
	return DESTROYER_RES


func get_display_class_name() -> String:
	var data: ShipData = resolve_ship_data()
	if data != null and not data.ship_class_name.is_empty():
		return data.ship_class_name
	match ship_class:
		ShipClassPreset.DESTROYER:
			return "Destroyer"
		ShipClassPreset.CRUISER:
			return "Cruiser"
		ShipClassPreset.BATTLESHIP:
			return "Battleship"
		ShipClassPreset.CARRIER:
			return "Carrier"
	return "Custom"
