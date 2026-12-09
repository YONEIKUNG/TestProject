extends Node

## Automated Headless Verification Suite for Milestone 1.9 (Millennial Sin: Battlefleet):
## 1. Tactical Minimap & 1.5x Magnifier (220x220 <-> 330x330, zero Config [v] overlap, click camera pan)
## 2. Bound Group (GROUP) Unified Formation (Ctrl+1..0 unlocks Line/Column/Wedge/Dispersed (GROUP),
##    pooling all ships from SQ-1 & SQ-2 into one unified mega-formation)
## 3. Independent Group Move vs 3 Cohesive Exceptions (default non-unified Group moves independently
##    at each Squadron's own speed; Alt+Left-Drag+Ctrl rotation, Arrow Pad hold, and (GROUP) move cohesively)
## 4. Control Polish (R Lock Facing, F & double-tap 1 Focus, wings_must_detour around Asteroid Cluster,
##    Unit Profile MAX CAP, FrigateV1 440 km/s balance, >= 520px popup spawn spacing, Co-op hooks)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.9 Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_tactical_minimap_and_magnifier()
	await _test_2_bound_group_unified_formation()
	await _test_3_independent_group_move_vs_cohesive_exceptions()
	await _test_4_control_polish_wing_detour_and_frigate_balance()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.9 TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.9 VERIFICATION FAILED (%d failures) ===" % _failures.size())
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


func _step_physics_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().physics_frame


## TEST 1: Tactical Minimap, 1.5x Magnifier, Zero Overlap & Camera Pan
func _test_1_tactical_minimap_and_magnifier() -> void:
	print("--- Test 1: Tactical Minimap, 1.5x Magnifier & Zero Config Overlap ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	_check(hud.tactical_minimap != null and hud.minimap_container != null, "T1: TacticalMinimap must exist in TacticalHUD")
	var w_1x: float = hud.minimap_container.offset_right - hud.minimap_container.offset_left
	var h_1x: float = hud.minimap_container.offset_bottom - hud.minimap_container.offset_top
	_check(is_equal_approx(w_1x, 220.0) and is_equal_approx(h_1x, 220.0), "T1: Default minimap must be 220x220 (got %.0fx%.0f)" % [w_1x, h_1x])
	_check(hud.sandbox_config_anchor.offset_right < hud.minimap_container.offset_left, "T1: Config [v] must NOT overlap Minimap at 1.0x")

	hud.toggle_minimap_magnify()
	await get_tree().process_frame
	var w_15x: float = hud.minimap_container.offset_right - hud.minimap_container.offset_left
	var h_15x: float = hud.minimap_container.offset_bottom - hud.minimap_container.offset_top
	_check(hud.is_minimap_magnified() and is_equal_approx(w_15x, 330.0) and is_equal_approx(h_15x, 330.0), "T1: Magnified minimap must be 330x330 (got %.0fx%.0f)" % [w_15x, h_15x])
	_check(hud.sandbox_config_anchor.offset_right < hud.minimap_container.offset_left, "T1: Config [v] must NOT overlap Minimap at 1.5x")

	# Click inside minimap -> CameraRig._target_position must pan toward clicked world position.
	var clicked_world: Vector2 = hud.tactical_minimap.click_minimap_left(Vector2(280.0, 60.0))
	_check(sector.camera_rig._target_position.distance_to(clicked_world) < 2.0, "T1: Left-clicking Minimap must update CameraRig._target_position")

	hud.toggle_minimap_magnify()
	_check(not hud.is_minimap_magnified(), "T1: Second toggle must restore 1.0x minimap")
	await _cleanup_sector(sector)


## TEST 2: Bound Custom Group (GROUP) Unified Mega-Formation
func _test_2_bound_group_unified_formation() -> void:
	print("--- Test 2: Bound Custom Group (GROUP) Unified Mega-Formation ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Select [1, 2] without binding -> must NOT be bound group yet.
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	_check(not sector.is_selection_bound_group(), "T2: Unbound Group must report is_selection_bound_group() == false")

	# Bind [1, 2] to Ctrl+1
	sector.handle_number_hotkey(1, true, false, false)
	_check(sector.is_selection_bound_group(), "T2: Ctrl+1 bound Group must report is_selection_bound_group() == true")

	# Open FORMATION Sub-Menu -> verify all 4 (GROUP) options exist!
	hud.toggle_submenu("formation", hud.formation_button)
	await get_tree().process_frame
	var labels: Array[String] = []
	for child: Node in hud.submenu_row.get_children():
		if child is Button:
			labels.append((child as Button).text)
	for req: String in ["Line (GROUP)", "Column (GROUP)", "Wedge (GROUP)", "Dispersed (GROUP)"]:
		_check(labels.has(req), "T2: Formation Sub-Menu missing '%s' (found: %s)" % [req, str(labels)])

	# Issue Line (GROUP) unified formation
	CommandBus.issue_group_unified_formation_order([1, 2], CommandBus.FormationType.LINE)
	await _step_physics_frames(10)

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var ugrp: GroupAnchor = sector.get_active_unified_group_for_selection([sq1, sq2])
	_check(ugrp != null and ugrp.is_unified_formation, "T2: Line (GROUP) must activate persistent unified GroupAnchor")
	_check(sq1.is_unified_group_slots_active() and sq2.is_unified_group_slots_active(), "T2: Both SQ-1 & SQ-2 must be in unified slot mode")
	var expected_pooled: int = sq1.get_alive_ship_count() + sq2.get_alive_ship_count()
	_check(ugrp != null and ugrp._unified_ship_offsets.size() == expected_pooled, "T2: Unified GroupAnchor must pool all %d ships (got %d)" % [expected_pooled, ugrp._unified_ship_offsets.size() if ugrp != null else 0])

	await _cleanup_sector(sector)


## TEST 3: Independent Group Move vs 3 Cohesive Exceptions
func _test_3_independent_group_move_vs_cohesive_exceptions() -> void:
	print("--- Test 3: Independent Group Move vs 3 Cohesive Exceptions ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Spawn SQ-1 (6 fast Destroyers: 320 km/s) and SQ-2 (2 slow Carriers: 144 km/s)
	var specs: Array[Dictionary] = [
		{
			"name": "Fast-DD",
			"spawn_pos": Vector2(-500.0, -100.0),
			"entries": [{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 6}],
		},
		{
			"name": "Slow-CV",
			"spawn_pos": Vector2(-500.0, 220.0),
			"entries": [{"ship_data": BattleSector.CARRIER_DATA, "quantity": 2}],
		},
	]
	sector.spawn_from_setup_specs(specs)
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)

	# 1. Default Non-Unified Group Right-Click Move -> MUST move independently (fast DD outpaces slow CV!)
	var start_x1: float = sq1.global_position.x
	var start_x2: float = sq2.global_position.x
	sector.handle_right_click_order(Vector2(1800.0, 60.0), Vector2(1900.0, 60.0), false)
	_check(sector.group_anchors.is_empty(), "T3: Default non-unified Group Right-Click must NOT bind a slow cohesive GroupAnchor")

	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	await _step_physics_frames(55)
	var dx1: float = sq1.global_position.x - start_x1
	var dx2: float = sq2.global_position.x - start_x2
	_check(dx1 > dx2 * 1.35, "T3: Fast Destroyer SQ-1 must outpace slow Carrier SQ-2 independently (dx1=%.1f, dx2=%.1f)" % [dx1, dx2])

	# 2. Exception 3: Alt + Left-Drag (+ Ctrl rotation) -> MUST move cohesively via GroupAnchor
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	sector.begin_formation_drag_at(Vector2(0.0, 0.0))
	sector.update_formation_drag_at(Vector2(260.0, 80.0), false)
	sector.update_formation_drag_at(Vector2(340.0, 80.0), true) # Ctrl rotation delta
	var committed_drag: bool = sector.commit_formation_drag(false)
	_check(committed_drag and not sector.group_anchors.is_empty(), "T3: Alt+Ctrl+Left-Drag must commit cohesive GroupAnchor move")

	# 3. Exception 2: Arrow Pad Hold moves both Squadrons cohesively by equal displacement
	var p1_before: Vector2 = sq1.global_position
	var p2_before: Vector2 = sq2.global_position
	sector.begin_arrow_pad_hold(Vector2(1.0, 0.0), 0.0)
	sector.step_arrow_pad_hold(0.5)
	sector.end_arrow_pad_hold(false)
	var step1: Vector2 = sq1.global_position - p1_before
	var step2: Vector2 = sq2.global_position - p2_before
	_check(step1.length() > 8.0 and step1.distance_to(step2) < 2.0, "T3: Arrow Pad hold must move Group cohesively by equal step")

	# 4. Exception 1: Bound Group with (GROUP) formation moves cohesively on Right-Click!
	sector.handle_number_hotkey(2, true, false, false)
	CommandBus.issue_group_unified_formation_order([1, 2], CommandBus.FormationType.WEDGE)
	await _step_physics_frames(4)
	sector.handle_right_click_order(Vector2(1200.0, 100.0), Vector2(1300.0, 100.0), false)
	var active_ugrp: GroupAnchor = sector.get_active_unified_group_for_selection([sq1, sq2])
	_check(active_ugrp != null and active_ugrp._is_moving, "T3: Bound Group with (GROUP) formation must move cohesively via GroupAnchor")

	await _cleanup_sector(sector)


## TEST 4: Control Polish (R, F/Double-Tap, wings_must_detour, MAX CAP, FrigateV1, >=520px spacing, Co-op Hooks)
func _test_4_control_polish_wing_detour_and_frigate_balance() -> void:
	print("--- Test 4: Control Polish, Wing Detour, MAX CAP, FrigateV1 & Co-op Hooks ---")
	_check(InputMap.has_action("focus_selected"), "T4: InputMap must define focus_selected (F)")
	_check(InputMap.has_action("toggle_lock_facing"), "T4: InputMap must define toggle_lock_facing (R)")

	# Verify FrigateV1.tres balanced stats (440 km/s, armor 40, visual_scale 0.80, avoid 40).
	var frig: ShipData = load("res://data/custom_ships/FrigateV1.tres") as ShipData
	_check(frig != null, "T4: FrigateV1.tres must load cleanly")
	if frig != null:
		_check(is_equal_approx(frig.max_speed, 220.0) and is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(frig.max_speed), 440.0), "T4: FrigateV1 must be 220 px/s = 440 km/s")
		_check(is_equal_approx(frig.armor_rating, 40.0) and is_equal_approx(frig.visual_scale, 0.80), "T4: FrigateV1 armor=40 and visual_scale=0.80")

	# Verify ObstacleData.wings_must_detour flags.
	var obs_circle_data: ObstacleData = load("res://data/obstacle_circle.tres") as ObstacleData
	var obs_square_data: ObstacleData = load("res://data/obstacle_square.tres") as ObstacleData
	var obs_tri_data: ObstacleData = load("res://data/obstacle_triangle.tres") as ObstacleData
	_check(obs_circle_data != null and obs_circle_data.wings_must_detour, "T4: Asteroid Cluster must have wings_must_detour == true")
	_check(obs_square_data != null and obs_square_data.wings_must_detour, "T4: Debris Reef must have wings_must_detour == true")
	_check(obs_tri_data != null and not obs_tri_data.wings_must_detour, "T4: Ion Shoal must have wings_must_detour == false")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Verify Unit Profile MAX CAP readout & Co-op hooks.
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	_check(hud.profile_max_cap_label.text.contains("MAX CAP:") and hud.profile_max_cap_label.text.contains("km/s"), "T4: Unit Profile must display MAX CAP in km/s (got '%s')" % hud.profile_max_cap_label.text)
	_check(CommandBus.active_battle_id == 0 and sq1.battle_id == 0 and sq1.owner_peer_id == 1 and sq1.controller_peer_id == 1, "T4: Co-op instance hooks must default cleanly")

	# Verify R hotkey toggle_lock_facing_on_selected()
	_check(not sq1.lock_facing, "T4: SQ-1 lock_facing starts false")
	sector.toggle_lock_facing_on_selected()
	_check(sq1.lock_facing, "T4: toggle_lock_facing_on_selected() must turn lock_facing ON")
	sector.toggle_lock_facing_on_selected()
	_check(not sq1.lock_facing, "T4: second toggle must turn lock_facing OFF")

	# Verify F focus_camera_on_selection() & double-tap 1
	sector.camera_rig.focus_world_position(Vector2(2000.0, 2000.0))
	sector.handle_number_hotkey(1, false, false, false)
	sector.handle_number_hotkey(1, false, false, false) # double-tap within 350ms
	var expected_fs: Vector2 = sq1.flagship.global_position
	_check(sector.camera_rig._target_position.distance_to(expected_fs) < 2.0, "T4: Double-tap 1 must focus CameraRig on SQ-1 Flagship")

	# Verify StrikeWingUnit detours around Asteroid Cluster (ObstacleCircle at 520, 380, r=115).
	var cv_specs: Array[Dictionary] = [
		{
			"name": "CV-Detour",
			"spawn_pos": Vector2(180.0, 380.0),
			"entries": [{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1}],
		}
	]
	sector.spawn_from_setup_specs(cv_specs)
	await get_tree().process_frame
	var cv_sq: SquadronAnchor = sector.get_squadron_by_id(1)
	var wing: StrikeWingUnit = cv_sq.get_air_wings()[0]
	var obs_circle: SectorObstacle = sector.get_node_or_null("ObstacleCircle") as SectorObstacle
	_check(obs_circle != null, "T4: ObstacleCircle must exist in BattleSector")

	CommandBus.issue_wing_order([wing.get_instance_id()], StrikeWingUnit.WingOrder.INTERCEPT, Vector2(920.0, 380.0), null)
	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	var penetrated_core: bool = false
	var deflected_laterally: bool = false
	for _t: int in range(60):
		await get_tree().physics_frame
		if obs_circle != null and obs_circle.is_point_inside(wing.global_position, 0.0):
			penetrated_core = true
		if absf(wing.global_position.y - 380.0) > 60.0:
			deflected_laterally = true
	_check(not penetrated_core and deflected_laterally, "T4: StrikeWingUnit must detour cleanly around Asteroid Cluster (penetrated=%s, deflected=%s)" % [str(penetrated_core), str(deflected_laterally)])

	# Verify >= 520 px default spacing when spawning 5 Squadrons via FleetSetupPopup specs.
	var five_specs: Array[Dictionary] = []
	for k: int in range(5):
		five_specs.append({"name": "SQ-%d" % (k + 1), "entries": [{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 4}]})
	sector.spawn_from_setup_specs(five_specs)
	await get_tree().process_frame
	var min_sq_dist: float = INF
	for i: int in range(sector.squadrons.size()):
		for j: int in range(i + 1, sector.squadrons.size()):
			min_sq_dist = minf(min_sq_dist, sector.squadrons[i].global_position.distance_to(sector.squadrons[j].global_position))
	_check(min_sq_dist >= 520.0, "T4: 5 spawned Squadrons must have >= 520 px spacing (min=%.1f)" % min_sq_dist)

	await _cleanup_sector(sector)
