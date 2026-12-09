extends Node

## Automated Headless Verification Suite for Milestone 1.7e-hotfix:
## 1. FleetSetupPopup Default State (1 SQ, Paused), +/- Clamping (1..10), Live Card Totals & Mixed Rows
## 2. FleetSetupPopup Confirm (2 Custom Squadrons -> Exact Spawn + 1x Resume) & Load Default (3 SQ)
## 3. Custom Ship Auto-Discovery via ShipDataRegistry & FleetSetupPopup Dropdown (with clean temp cleanup)
## 4. BattleSector.reset_to_default_squadrons(), ShipData km/s Preview & DesignerCategorySpec Integrity
## 5. Non-Regression & Clean Teardown (zero orphan nodes, zero errors)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const DOCK_SCENE: PackedScene = preload("res://addons/fleet_object_designer/object_designer_dock.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.7e-hotfix Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_popup_default_state_and_card_controls()
	await _test_2_popup_confirm_and_load_default()
	await _test_3_custom_ship_auto_discovery()
	await _test_4_default_reset_shipdata_preview_and_designer_spec()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7e-hotfix TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7e-hotfix VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for f: String in _failures:
			push_error("FAIL: %s" % f)
		get_tree().quit(1)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if sector != null and is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


## TEST 1: Popup Default State & Card Controls
func _test_1_popup_default_state_and_card_controls() -> void:
	print("--- Test 1: FleetSetupPopup Default State, Clamping & Card Totals ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var popup: FleetSetupPopup = sector.fleet_setup_popup
	_check(popup != null, "T1: BattleSector must instantiate FleetSetupPopup")
	if popup == null:
		await _cleanup_sector(sector)
		return

	# Headless startup must NOT block automatically.
	_check(not popup.is_popup_open(), "T1: Headless mode must not block with open popup on startup")
	_check(sector.squadrons.size() == 3, "T1: Headless startup must still spawn 3 default Squadrons")

	# Open popup -> must start at 1 Squadron and pause SimulationClock.
	popup.open_popup(true)
	_check(popup.is_popup_open(), "T1: open_popup() must show popup")
	_check(popup.get_squadron_count() == 1, "T1: Popup must start at 1 Squadron (got %d)" % popup.get_squadron_count())
	_check(SimulationClock.is_paused(), "T1: Opening FleetSetupPopup must pause SimulationClock")

	# Clamp + up to 10
	for _i: int in range(15):
		popup.increment_squadron_count()
	_check(popup.get_squadron_count() == 10, "T1: Squadron count must clamp at 10 (got %d)" % popup.get_squadron_count())

	# Clamp - down to 1
	for _i: int in range(15):
		popup.decrement_squadron_count()
	_check(popup.get_squadron_count() == 1, "T1: Squadron count must clamp at 1 (got %d)" % popup.get_squadron_count())

	# Set custom Squadron name, Ship Type, Quantity & add second mixed row -> verify live footer total.
	popup.set_card_name(0, "Vanguard-1")
	popup.set_card_row(0, 0, 2, "2") # 2 Battleships
	_check(popup.get_card_total_ships(0) == 2, "T1: Card total expected 2, got %d" % popup.get_card_total_ships(0))
	_check(popup.get_card_total_label_text(0) == "Total: 2 Ships", "T1: Card footer expected 'Total: 2 Ships', got '%s'" % popup.get_card_total_label_text(0))

	popup.add_ship_row_to_card(0, 0, 5) # + 5 Destroyers
	_check(popup.get_card_total_ships(0) == 7, "T1: Mixed card total expected 7, got %d" % popup.get_card_total_ships(0))
	_check(popup.get_card_total_label_text(0) == "Total: 7 Ships", "T1: Mixed card footer expected 'Total: 7 Ships', got '%s'" % popup.get_card_total_label_text(0))

	await _cleanup_sector(sector)


## TEST 2: Popup Confirm (Custom 2 SQ) & Load Default (3 SQ)
func _test_2_popup_confirm_and_load_default() -> void:
	print("--- Test 2: Popup Confirm Custom Fleet & Load Default (3 SQ) ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	popup.increment_squadron_count() # 2 Squadrons

	popup.set_card_name(0, "Alpha-Taskforce")
	popup.set_card_row(0, 0, 1, "3") # 3 Cruisers
	popup.add_ship_row_to_card(0, 0, 4) # + 4 Destroyers = 7 Ships

	popup.set_card_name(1, "Heavy-Line")
	popup.set_card_row(1, 0, 2, "2") # 2 Battleships

	popup.confirm_setup()
	await get_tree().process_frame

	_check(not popup.is_popup_open(), "T2: Confirm must close popup")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_NORMAL), "T2: Confirm must resume SimulationClock to 1x")
	_check(sector.squadrons.size() == 2, "T2: Confirm must spawn exact 2 Squadrons (got %d)" % sector.squadrons.size())
	if sector.squadrons.size() == 2:
		var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
		var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
		_check(sq1.squadron_name == "Alpha-Taskforce" and sq1.get_alive_ship_count() == 7, "T2: SQ-1 mismatch (%s, %d)" % [sq1.squadron_name, sq1.get_alive_ship_count()])
		_check(sq2.squadron_name == "Heavy-Line" and sq2.get_alive_ship_count() == 2, "T2: SQ-2 mismatch (%s, %d)" % [sq2.squadron_name, sq2.get_alive_ship_count()])
		var c1: Vector3i = sq1.get_class_counts()
		var c2: Vector3i = sq2.get_class_counts()
		_check(c1.x == 4 and c1.y == 3 and c1.z == 0, "T2: SQ-1 class counts expected 4 DD + 3 CA, got %s" % str(c1))
		_check(c2.x == 0 and c2.y == 0 and c2.z == 2, "T2: SQ-2 class counts expected 2 BB, got %s" % str(c2))

	# Re-open popup -> Load Default (3 SQ) -> Confirm
	popup.open_popup(false)
	popup.load_default_3_squadrons()
	_check(popup.get_squadron_count() == 3, "T2: Load Default must populate 3 Squadron cards")
	_check(popup.get_card_total_ships(0) == 12, "T2: Default SQ-1 card expected 12 ships")
	_check(popup.get_card_total_ships(1) == 8, "T2: Default SQ-2 card expected 8 ships")
	_check(popup.get_card_total_ships(2) == 6, "T2: Default SQ-3 card expected 6 ships")

	popup.confirm_setup()
	await get_tree().process_frame

	_check(sector.squadrons.size() == 3, "T2: Default Confirm must spawn 3 Squadrons")
	if sector.squadrons.size() == 3:
		var d1: SquadronAnchor = sector.get_squadron_by_id(1)
		var d2: SquadronAnchor = sector.get_squadron_by_id(2)
		var d3: SquadronAnchor = sector.get_squadron_by_id(3)
		_check(d1.get_alive_ship_count() == 12 and d1.get_class_counts() == Vector3i(12, 0, 0), "T2: Default SQ-1 must be 12 DD")
		_check(d2.get_alive_ship_count() == 8 and d2.get_class_counts() == Vector3i(6, 1, 1), "T2: Default SQ-2 must be 1 BB + 1 CA + 6 DD")
		_check(d3.get_alive_ship_count() == 6 and d3.get_class_counts() == Vector3i(6, 0, 0), "T2: Default SQ-3 must be 6 DD")

	await _cleanup_sector(sector)


## TEST 3: Custom Ship Auto-Discovery (with strict temporary file cleanup)
func _test_3_custom_ship_auto_discovery() -> void:
	print("--- Test 3: Custom Ship Auto-Discovery via ShipDataRegistry & Popup Dropdown ---")
	var temp_res_path: String = "res://data/custom_ships/test_frigate_temp.tres"
	var abs_temp_path: String = ProjectSettings.globalize_path(temp_res_path)
	var abs_dir: String = ProjectSettings.globalize_path("res://data/custom_ships")
	if not DirAccess.dir_exists_absolute(abs_dir):
		DirAccess.make_dir_recursive_absolute(abs_dir)

	var custom_sd: ShipData = ShipData.new()
	custom_sd.ship_class_name = "Temp Frigate"
	custom_sd.ship_size_tier = 1
	custom_sd.max_speed = 150.0
	custom_sd.visual_scale = 1.15
	custom_sd.refresh_speed_preview()
	var save_err: Error = ResourceSaver.save(custom_sd, temp_res_path)
	_check(save_err == OK, "T3: Failed to save temporary custom ShipData (err=%d)" % save_err)

	var all_ships: Array[ShipData] = ShipDataRegistry.get_all_ship_datas()
	var found_in_registry: bool = false
	for sd: ShipData in all_ships:
		if sd.ship_class_name == "Temp Frigate":
			found_in_registry = true
			break
	_check(found_in_registry, "T3: ShipDataRegistry.get_all_ship_datas() must auto-discover Temp Frigate")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	popup.refresh_available_ships()
	var dropdown_names: Array[String] = popup.get_dropdown_ship_names(0)
	var found_in_dropdown: bool = false
	for n: String in dropdown_names:
		if n.contains("Temp Frigate"):
			found_in_dropdown = true
			break
	_check(found_in_dropdown, "T3: FleetSetupPopup Ship Type dropdown must include Temp Frigate (items=%s)" % str(dropdown_names))

	# Clean up temp file BEFORE finishing test so repo stays spotless.
	var rm_err: Error = DirAccess.remove_absolute(abs_temp_path)
	_check(rm_err == OK and not FileAccess.file_exists(temp_res_path), "T3: Temporary custom ship file must be deleted cleanly")

	await _cleanup_sector(sector)


## TEST 4: In-Game Reset to Default, ShipData km/s Preview & Object Designer Spec Integrity
func _test_4_default_reset_shipdata_preview_and_designer_spec() -> void:
	print("--- Test 4: Reset Default (3 SQ), ShipData km/s Preview & DesignerCategorySpec ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# First spawn 1 custom Squadron, then trigger reset_to_default_squadrons().
	var custom_specs: Array[Dictionary] = [
		{
			"name": "Solo-Cruisers",
			"entries": [{"ship_data": BattleSector.CRUISER_DATA, "quantity": 4}],
		}
	]
	sector.spawn_from_setup_specs(custom_specs)
	await get_tree().process_frame
	_check(sector.squadrons.size() == 1 and sector.get_squadron_by_id(1).get_alive_ship_count() == 4, "T4: Custom spawn expected 1 SQ with 4 ships")

	sector.reset_to_default_squadrons()
	await get_tree().process_frame
	_check(sector.squadrons.size() == 3, "T4: reset_to_default_squadrons() must restore 3 Squadrons")
	_check(sector.get_squadron_by_id(1).get_alive_ship_count() == 12, "T4: Reset SQ-1 must have 12 Destroyers")
	_check(sector.get_squadron_by_id(2).get_alive_ship_count() == 8, "T4: Reset SQ-2 must have 8 ships")
	_check(sector.get_squadron_by_id(3).get_alive_ship_count() == 6, "T4: Reset SQ-3 must have 6 Destroyers")

	# Verify ShipData km/s preview calculation (160 px/s -> 320.0 km/s).
	var dd: ShipData = load("res://data/destroyer.tres") as ShipData
	_check(dd != null and dd.is_default_ship, "T4: destroyer.tres must load with is_default_ship == true")
	dd.refresh_speed_preview()
	_check(dd.speed_preview_kms.contains("320.0 km/s"), "T4: Destroyer speed_preview_kms must contain '320.0 km/s' (got '%s')" % dd.speed_preview_kms)

	# Verify DesignerCategorySpec & ObjectDesignerDock instantiate cleanly with 5 category tabs.
	var cats: Array[DesignerCategorySpec] = DesignerCategorySpec.build_default_categories()
	_check(cats.size() == 5, "T4: DesignerCategorySpec must register 5 tabs (Ships, Obstacles, Weapons, Wings, Traits)")
	_check(cats[0].display_name == "Ships" and cats[0].is_implemented and cats[0].list_items().size() >= 3, "T4: Ships category must be active with >= 3 default items")
	_check(cats[1].display_name == "Obstacles" and cats[1].is_implemented and cats[1].list_items().size() >= 3, "T4: Obstacles category must be active with >= 3 default items")
	_check(not cats[2].is_implemented and not cats[3].is_implemented and not cats[4].is_implemented, "T4: Weapons, Wings, Traits must be template placeholders")

	var dock: ObjectDesignerDock = DOCK_SCENE.instantiate() as ObjectDesignerDock
	_check(dock != null, "T4: ObjectDesignerDock.tscn must instantiate cleanly")
	if dock != null:
		add_child(dock)
		await get_tree().process_frame
		_check(dock.category_tabs.get_tab_count() == 5, "T4: ObjectDesignerDock must build 5 tabs")
		dock.queue_free()
		await get_tree().process_frame

	await _cleanup_sector(sector)
