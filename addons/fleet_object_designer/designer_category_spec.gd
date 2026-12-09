@tool
class_name DesignerCategorySpec
extends RefCounted

## Reusable Data-Driven Category Template for the Fleet Object Designer Editor Plugin.
##
## HOW TO ADD A NEW DESIGNER TAB (e.g., Weapons, Wings, Traits):
##   1. Create your Resource script (e.g., res://data/WeaponData.gd) with ## Inspector tooltips.
##   2. Register a DesignerCategorySpec in build_default_categories() with:
##        - is_implemented = true
##        - default_paths, custom_dir, file_prefix, resource_class_label
##        - create_new_factory, reset_default_factory, item_label_getter
##   3. The ObjectDesignerDock automatically renders the full list + New/Duplicate/Save/Delete/Reset
##      toolbar and opens any selected Resource directly in Godot's native Inspector.

var category_id: String = ""
var display_name: String = ""
var is_implemented: bool = false
var planned_milestone: String = ""
var description: String = ""
var default_paths: Array[String] = []
var custom_dir: String = ""
var file_prefix: String = "custom_item"
var resource_class_label: String = "Resource"
var create_new_factory: Callable = Callable()
var reset_default_factory: Callable = Callable()
var item_label_getter: Callable = Callable()


func is_default_path(res_path: String) -> bool:
	return default_paths.has(res_path)


func list_items() -> Array[Dictionary]:
	var items: Array[Dictionary] = []
	if not is_implemented:
		return items

	var seen: Dictionary = {}
	for def_path: String in default_paths:
		seen[def_path] = true
		if ResourceLoader.exists(def_path):
			var res: Resource = ResourceLoader.load(def_path, "", ResourceLoader.CACHE_MODE_REUSE)
			if res != null:
				items.append({
					"path": def_path,
					"label": _resolve_label(res, def_path),
					"is_default": true,
					"resource": res,
				})

	var custom_items: Array[Dictionary] = []
	if not custom_dir.is_empty():
		var dir: DirAccess = DirAccess.open(custom_dir)
		if dir != null:
			dir.list_dir_begin()
			var entry: String = dir.get_next()
			while not entry.is_empty():
				if not dir.current_is_dir() and entry.ends_with(".tres"):
					var full_path: String = custom_dir.path_join(entry)
					if not seen.has(full_path):
						seen[full_path] = true
						var res: Resource = ResourceLoader.load(full_path, "", ResourceLoader.CACHE_MODE_REPLACE)
						if res != null:
							custom_items.append({
								"path": full_path,
								"label": _resolve_label(res, full_path),
								"is_default": false,
								"resource": res,
							})
				entry = dir.get_next()
			dir.list_dir_end()

	custom_items.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			return str(a["label"]).to_lower() < str(b["label"]).to_lower()
	)
	for c_item: Dictionary in custom_items:
		items.append(c_item)
	return items


func create_new_custom_resource() -> Dictionary:
	if not is_implemented or not create_new_factory.is_valid():
		return {"ok": false, "path": "", "resource": null, "message": "Category is not active yet."}

	_ensure_custom_dir_exists()
	var save_path: String = _allocate_unique_custom_path(file_prefix)
	var new_res: Resource = create_new_factory.call() as Resource
	if new_res == null:
		return {"ok": false, "path": "", "resource": null, "message": "Factory returned null resource."}

	var err: Error = ResourceSaver.save(new_res, save_path)
	if err != OK:
		return {"ok": false, "path": save_path, "resource": null, "message": "Save failed (err=%d)" % err}

	var loaded: Resource = ResourceLoader.load(save_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"path": save_path,
		"resource": loaded if loaded != null else new_res,
		"message": "Created %s" % save_path.get_file(),
	}


func duplicate_resource(source_path: String) -> Dictionary:
	if not is_implemented or source_path.is_empty() or not ResourceLoader.exists(source_path):
		return {"ok": false, "path": "", "resource": null, "message": "Select a valid item to duplicate."}

	var src: Resource = ResourceLoader.load(source_path, "", ResourceLoader.CACHE_MODE_REUSE)
	if src == null:
		return {"ok": false, "path": "", "resource": null, "message": "Failed to load source resource."}

	_ensure_custom_dir_exists()
	var base_slug: String = source_path.get_file().get_basename() + "_copy"
	var save_path: String = _allocate_unique_custom_path(base_slug)
	var copy_res: Resource = src.duplicate(true)
	if copy_res is ShipData:
		var sd: ShipData = copy_res as ShipData
		sd.is_default_ship = false
		sd.ship_class_name = "%s MkII" % sd.ship_class_name
		sd.refresh_speed_preview()
	elif copy_res is ObstacleData:
		var od: ObstacleData = copy_res as ObstacleData
		od.obstacle_name = "%s Copy" % od.obstacle_name

	var err: Error = ResourceSaver.save(copy_res, save_path)
	if err != OK:
		return {"ok": false, "path": save_path, "resource": null, "message": "Duplicate save failed (err=%d)" % err}

	var loaded: Resource = ResourceLoader.load(save_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"path": save_path,
		"resource": loaded if loaded != null else copy_res,
		"message": "Duplicated to %s" % save_path.get_file(),
	}


func save_resource(res: Resource, target_path: String) -> Dictionary:
	if res == null or target_path.is_empty():
		return {"ok": false, "message": "No resource selected to save."}
	if res is ShipData:
		(res as ShipData).refresh_speed_preview()
	var err: Error = ResourceSaver.save(res, target_path)
	if err != OK:
		return {"ok": false, "message": "Save failed (err=%d)" % err}
	return {"ok": true, "message": "Saved %s" % target_path.get_file()}


func delete_custom_resource(res_path: String) -> Dictionary:
	if res_path.is_empty():
		return {"ok": false, "message": "No item selected."}
	if is_default_path(res_path):
		return {"ok": false, "message": "Default resources cannot be deleted."}
	var abs_path: String = ProjectSettings.globalize_path(res_path)
	var err: Error = DirAccess.remove_absolute(abs_path)
	if err != OK:
		return {"ok": false, "message": "Delete failed (err=%d)" % err}
	return {"ok": true, "message": "Deleted %s" % res_path.get_file()}


func reset_default_resource(res_path: String) -> Dictionary:
	if not is_default_path(res_path) or not reset_default_factory.is_valid():
		return {"ok": false, "resource": null, "message": "Select a [DEFAULT] item to reset."}
	var fresh: Resource = reset_default_factory.call(res_path) as Resource
	if fresh == null:
		return {"ok": false, "resource": null, "message": "No canonical preset for %s" % res_path}
	var err: Error = ResourceSaver.save(fresh, res_path)
	if err != OK:
		return {"ok": false, "resource": null, "message": "Reset save failed (err=%d)" % err}
	var loaded: Resource = ResourceLoader.load(res_path, "", ResourceLoader.CACHE_MODE_REPLACE)
	return {
		"ok": true,
		"resource": loaded if loaded != null else fresh,
		"message": "Reset %s to factory defaults" % res_path.get_file(),
	}


func _resolve_label(res: Resource, path: String) -> String:
	if item_label_getter.is_valid():
		var txt: String = str(item_label_getter.call(res)).strip_edges()
		if not txt.is_empty():
			return txt
	return path.get_file().get_basename()


func _ensure_custom_dir_exists() -> void:
	if custom_dir.is_empty():
		return
	var abs_dir: String = ProjectSettings.globalize_path(custom_dir)
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)


func _allocate_unique_custom_path(prefix: String) -> String:
	var idx: int = 1
	while true:
		var candidate: String = custom_dir.path_join("%s_%02d.tres" % [prefix, idx])
		if not FileAccess.file_exists(candidate):
			return candidate
		idx += 1
	return custom_dir.path_join("%s.tres" % prefix)


static func build_default_categories() -> Array[DesignerCategorySpec]:
	var categories: Array[DesignerCategorySpec] = []

	# Tab 1: Ships (Fully Active)
	var ships_spec: DesignerCategorySpec = DesignerCategorySpec.new()
	ships_spec.category_id = "ships"
	ships_spec.display_name = "Ships"
	ships_spec.is_implemented = true
	ships_spec.planned_milestone = "Active"
	ships_spec.description = "Built-in Default Ships (Destroyer, Cruiser, Battleship, Carrier) & Custom ShipData (.tres) profiles."
	ships_spec.default_paths = [
		"res://data/destroyer.tres",
		"res://data/cruiser.tres",
		"res://data/battleship.tres",
		"res://data/carrier.tres",
	]
	ships_spec.custom_dir = "res://data/custom_ships"
	ships_spec.file_prefix = "custom_ship"
	ships_spec.resource_class_label = "Ship"
	ships_spec.create_new_factory = Callable(DesignerCategorySpec, "_create_new_custom_ship")
	ships_spec.reset_default_factory = Callable(DesignerCategorySpec, "_create_canonical_default_ship")
	ships_spec.item_label_getter = func(res: Resource) -> String:
		return (res as ShipData).ship_class_name if res is ShipData else ""
	categories.append(ships_spec)

	# Tab 2: Obstacles (Fully Active — proves reusable template)
	var obs_spec: DesignerCategorySpec = DesignerCategorySpec.new()
	obs_spec.category_id = "obstacles"
	obs_spec.display_name = "Obstacles"
	obs_spec.is_implemented = true
	obs_spec.planned_milestone = "Active"
	obs_spec.description = "SectorObstacle terrain modifiers (passability, speed cap, heat & sensor hooks)."
	obs_spec.default_paths = [
		"res://data/obstacle_square.tres",
		"res://data/obstacle_triangle.tres",
		"res://data/obstacle_circle.tres",
	]
	obs_spec.custom_dir = "res://data/custom_obstacles"
	obs_spec.file_prefix = "custom_obstacle"
	obs_spec.resource_class_label = "Obstacle"
	obs_spec.create_new_factory = Callable(DesignerCategorySpec, "_create_new_custom_obstacle")
	obs_spec.reset_default_factory = Callable(DesignerCategorySpec, "_create_canonical_default_obstacle")
	obs_spec.item_label_getter = func(res: Resource) -> String:
		return (res as ObstacleData).obstacle_name if res is ObstacleData else ""
	categories.append(obs_spec)

	# Tabs 3-5: Modular Template Placeholders
	categories.append(_make_placeholder_spec(
		"weapons",
		"Weapons",
		"Milestone 2.0",
		"Template Ready — Planned for Milestone 2.0 (Energy, Kinetic, Missile & Point-Defense WeaponData resources)."
	))
	categories.append(_make_placeholder_spec(
		"wings",
		"Wings",
		"Milestone 1.8",
		"Template Ready — Planned for Milestone 1.8 (Carrier Strike Craft: Fighter Wings & Bomber Wings)."
	))
	categories.append(_make_placeholder_spec(
		"traits",
		"Traits",
		"Milestone 3.0",
		"Template Ready — Planned for Milestone 3.0 (Admiral, Hull & Sector Traits feeding StatModifierPipeline)."
	))

	return categories


static func _make_placeholder_spec(
	id_str: String,
	title: String,
	milestone: String,
	desc: String
) -> DesignerCategorySpec:
	var spec: DesignerCategorySpec = DesignerCategorySpec.new()
	spec.category_id = id_str
	spec.display_name = title
	spec.is_implemented = false
	spec.planned_milestone = milestone
	spec.description = desc
	return spec


static func _create_new_custom_ship() -> ShipData:
	var sd: ShipData = ShipData.new()
	sd.ship_class_name = "Custom Frigate"
	sd.ship_size_tier = 1
	sd.is_default_ship = false
	sd.max_speed = 145.0
	sd.acceleration = 74.0
	sd.turn_rate_deg = 52.0
	sd.angular_accel_deg = 88.0
	sd.lateral_drag = 2.4
	sd.arrival_radius = 150.0
	sd.hull_radius = 22.0
	sd.avoidance_radius = 58.0
	sd.underpass_scale = 0.50
	sd.underpass_dive_duration = 1.0
	sd.underpass_transition_speed_ratio = 0.75
	sd.reverse_speed_ratio = 0.50
	sd.armor_rating = 85.0
	sd.base_traverse_speed = 350.0
	sd.base_evasion_chance = 0.70
	sd.evasion_max_charges = 2
	sd.visual_scale = 1.1
	sd.hull_color = Color(0.54, 0.88, 0.78, 1.0)
	sd.refresh_speed_preview()
	return sd


static func _create_canonical_default_ship(res_path: String) -> ShipData:
	var sd: ShipData = ShipData.new()
	sd.is_default_ship = true
	match res_path:
		"res://data/destroyer.tres":
			sd.ship_class_name = "Destroyer"
			sd.ship_size_tier = 1
			sd.max_speed = 160.0
			sd.acceleration = 82.0
			sd.turn_rate_deg = 60.0
			sd.angular_accel_deg = 100.0
			sd.lateral_drag = 2.6
			sd.arrival_radius = 140.0
			sd.hull_radius = 20.0
			sd.avoidance_radius = 54.0
			sd.armor_rating = 60.0
			sd.base_traverse_speed = 380.0
			sd.base_evasion_chance = 0.85
			sd.evasion_max_charges = 2
			sd.visual_scale = 1.0
			sd.hull_color = Color(0.72, 0.82, 0.92, 1.0)
		"res://data/cruiser.tres":
			sd.ship_class_name = "Cruiser"
			sd.ship_size_tier = 2
			sd.max_speed = 120.0
			sd.acceleration = 52.0
			sd.turn_rate_deg = 38.0
			sd.angular_accel_deg = 62.0
			sd.lateral_drag = 2.1
			sd.arrival_radius = 175.0
			sd.hull_radius = 28.0
			sd.avoidance_radius = 74.0
			sd.armor_rating = 140.0
			sd.base_traverse_speed = 300.0
			sd.base_evasion_chance = 0.45
			sd.evasion_max_charges = 1
			sd.visual_scale = 1.4
			sd.hull_color = Color(0.56, 0.72, 0.90, 1.0)
		"res://data/battleship.tres":
			sd.ship_class_name = "Battleship"
			sd.ship_size_tier = 3
			sd.max_speed = 88.0
			sd.acceleration = 32.0
			sd.turn_rate_deg = 22.0
			sd.angular_accel_deg = 36.0
			sd.lateral_drag = 1.6
			sd.arrival_radius = 220.0
			sd.hull_radius = 38.0
			sd.avoidance_radius = 102.0
			sd.armor_rating = 300.0
			sd.base_traverse_speed = 220.0
			sd.base_evasion_chance = 0.15
			sd.evasion_max_charges = 1
			sd.visual_scale = 1.9
			sd.hull_color = Color(0.46, 0.58, 0.74, 1.0)
		"res://data/carrier.tres":
			sd.ship_class_name = "Carrier"
			sd.ship_size_tier = 4
			sd.is_combat_ship = false
			sd.max_speed = 72.0
			sd.acceleration = 26.0
			sd.turn_rate_deg = 18.0
			sd.angular_accel_deg = 30.0
			sd.lateral_drag = 1.4
			sd.arrival_radius = 240.0
			sd.hull_radius = 46.0
			sd.avoidance_radius = 120.0
			sd.armor_rating = 220.0
			sd.base_traverse_speed = 200.0
			sd.base_evasion_chance = 0.10
			sd.evasion_max_charges = 1
			sd.evasion_cooldown_sec = 6.0
			sd.is_carrier = true
			sd.fighter_wing_capacity = 2
			sd.bomber_wing_capacity = 1
			sd.craft_per_wing = 4
			sd.visual_scale = 2.2
			sd.hull_color = Color(0.42, 0.66, 0.64, 1.0)
		_:
			return null
	sd.refresh_speed_preview()
	return sd


static func _create_new_custom_obstacle() -> ObstacleData:
	var od: ObstacleData = ObstacleData.new()
	od.obstacle_name = "Custom Nebula"
	od.is_passable = true
	od.pass_speed_cap_ratio = 0.35
	od.underpass_bypasses_penalty = false
	od.heat_modifier = 0.0
	od.sensor_modifier = -0.40
	return od


static func _create_canonical_default_obstacle(res_path: String) -> ObstacleData:
	var od: ObstacleData = ObstacleData.new()
	od.is_passable = true
	od.pass_speed_cap_ratio = 0.20
	od.underpass_bypasses_penalty = false
	match res_path:
		"res://data/obstacle_square.tres":
			od.obstacle_name = "Debris Reef"
			od.wings_must_detour = true
			od.heat_modifier = 0.10
			od.sensor_modifier = 0.0
		"res://data/obstacle_triangle.tres":
			od.obstacle_name = "Ion Shoal"
			od.wings_must_detour = false
			od.heat_modifier = 0.0
			od.sensor_modifier = -0.35
		"res://data/obstacle_circle.tres":
			od.obstacle_name = "Asteroid Cluster"
			od.wings_must_detour = true
			od.heat_modifier = 0.15
			od.sensor_modifier = -0.15
		_:
			return null
	return od
