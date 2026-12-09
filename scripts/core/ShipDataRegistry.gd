@tool
class_name ShipDataRegistry
extends RefCounted

## Central catalog discovering all available ShipData (.tres) resources for the
## F5 Pre-Battle Fleet Setup Popup, BattleSector Default Reset, and Object Designer.
##
## Order guarantee:
##   1. Built-in Default 3 Ships (always first, fixed order): Destroyer, Cruiser, Battleship.
##   2. Any Custom Ships auto-discovered from res://data/custom_ships/ and res://data/.

static var DEFAULT_SHIP_PATHS: Array[String] = [
	"res://data/destroyer.tres",
	"res://data/cruiser.tres",
	"res://data/battleship.tres",
	"res://data/carrier.tres",
]

static var DEFAULT_OBSTACLE_PATHS: Array[String] = [
	"res://data/obstacle_square.tres",
	"res://data/obstacle_triangle.tres",
	"res://data/obstacle_circle.tres",
]

const CUSTOM_SHIPS_DIR: String = "res://data/custom_ships"
const CUSTOM_OBSTACLES_DIR: String = "res://data/custom_obstacles"
const DATA_ROOT_DIR: String = "res://data"


static func is_default_ship_path(res_path: String) -> bool:
	return DEFAULT_SHIP_PATHS.has(res_path)


static func get_default_ship_datas() -> Array[ShipData]:
	var result: Array[ShipData] = []
	for path: String in DEFAULT_SHIP_PATHS:
		if ResourceLoader.exists(path):
			var res: Resource = ResourceLoader.load(path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res is ShipData:
				result.append(res as ShipData)
	return result


static func get_custom_ship_datas() -> Array[ShipData]:
	var seen_paths: Dictionary = {}
	for def_path: String in DEFAULT_SHIP_PATHS:
		seen_paths[def_path] = true

	var found: Array[ShipData] = []
	_scan_dir_for_ships(CUSTOM_SHIPS_DIR, seen_paths, found, true)
	_scan_dir_for_ships(DATA_ROOT_DIR, seen_paths, found, false)

	found.sort_custom(
		func(a: ShipData, b: ShipData) -> bool:
			var name_a: String = a.ship_class_name.to_lower() if not a.ship_class_name.is_empty() else a.resource_path.to_lower()
			var name_b: String = b.ship_class_name.to_lower() if not b.ship_class_name.is_empty() else b.resource_path.to_lower()
			if name_a != name_b:
				return name_a < name_b
			return a.resource_path < b.resource_path
	)
	return found


static func get_all_ship_datas() -> Array[ShipData]:
	var all_ships: Array[ShipData] = get_default_ship_datas()
	for custom_ship: ShipData in get_custom_ship_datas():
		all_ships.append(custom_ship)
	return all_ships


static func get_all_obstacle_datas() -> Array[ObstacleData]:
	var result: Array[ObstacleData] = []
	var seen: Dictionary = {}
	for def_path: String in DEFAULT_OBSTACLE_PATHS:
		seen[def_path] = true
		if ResourceLoader.exists(def_path):
			var res: Resource = ResourceLoader.load(def_path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res is ObstacleData:
				result.append(res as ObstacleData)
	_scan_dir_for_obstacles(CUSTOM_OBSTACLES_DIR, seen, result, true)
	_scan_dir_for_obstacles(DATA_ROOT_DIR, seen, result, false)
	return result


static func get_ship_display_label(ship_data: ShipData) -> String:
	if ship_data == null:
		return "Unknown"
	var base_name: String = (
		ship_data.ship_class_name
		if not ship_data.ship_class_name.is_empty()
		else ship_data.resource_path.get_file().get_basename()
	)
	if is_default_ship_path(ship_data.resource_path):
		return base_name
	return "%s [Custom]" % base_name


static func find_ship_index_by_data(all_ships: Array[ShipData], target: ShipData) -> int:
	if target == null:
		return 0
	for i: int in range(all_ships.size()):
		if all_ships[i] == target:
			return i
		if not target.resource_path.is_empty() and all_ships[i].resource_path == target.resource_path:
			return i
	for i: int in range(all_ships.size()):
		if all_ships[i].ship_class_name == target.ship_class_name:
			return i
	return 0


## Canonical 3 Default Test Squadrons:
##   SQ-1: 12 Destroyers
##   SQ-2: 1 Battleship + 1 Cruiser + 6 Destroyers
##   SQ-3: 6 Destroyers
static func build_default_3_squadron_specs() -> Array[Dictionary]:
	var defaults: Array[ShipData] = get_default_ship_datas()
	var dd: ShipData = defaults[0] if defaults.size() > 0 else null
	var ca: ShipData = defaults[1] if defaults.size() > 1 else dd
	var bb: ShipData = defaults[2] if defaults.size() > 2 else dd

	var specs: Array[Dictionary] = [
		{
			"name": "SQ-1",
			"spawn_pos": Vector2(-360.0, 40.0),
			"entries": [
				{"ship_data": dd, "quantity": 12},
			],
		},
		{
			"name": "SQ-2",
			"spawn_pos": Vector2(-90.0, 40.0),
			"entries": [
				{"ship_data": bb, "quantity": 1},
				{"ship_data": ca, "quantity": 1},
				{"ship_data": dd, "quantity": 6},
			],
		},
		{
			"name": "SQ-3",
			"spawn_pos": Vector2(200.0, 40.0),
			"entries": [
				{"ship_data": dd, "quantity": 6},
			],
		},
	]
	return specs


static func _scan_dir_for_ships(
	dir_path: String,
	seen_paths: Dictionary,
	out_ships: Array[ShipData],
	recursive: bool
) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if entry == "." or entry == ".." or entry.begins_with("."):
			entry = dir.get_next()
			continue

		var full_path: String = dir_path.path_join(entry)
		if dir.current_is_dir():
			if recursive:
				_scan_dir_for_ships(full_path, seen_paths, out_ships, true)
		elif entry.ends_with(".tres"):
			if not seen_paths.has(full_path):
				seen_paths[full_path] = true
				var loaded: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
				if loaded is ShipData:
					out_ships.append(loaded as ShipData)
		entry = dir.get_next()
	dir.list_dir_end()


static func _scan_dir_for_obstacles(
	dir_path: String,
	seen_paths: Dictionary,
	out_obs: Array[ObstacleData],
	recursive: bool
) -> void:
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return

	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if entry == "." or entry == ".." or entry.begins_with("."):
			entry = dir.get_next()
			continue

		var full_path: String = dir_path.path_join(entry)
		if dir.current_is_dir():
			if recursive:
				_scan_dir_for_obstacles(full_path, seen_paths, out_obs, true)
		elif entry.ends_with(".tres"):
			if not seen_paths.has(full_path):
				seen_paths[full_path] = true
				var loaded: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
				if loaded is ObstacleData:
					out_obs.append(loaded as ObstacleData)
		entry = dir.get_next()
	dir.list_dir_end()
