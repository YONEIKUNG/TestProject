extends Node

## Milestone 1.7c Automated Headless Verification Suite:
## 1. 2-Second Auto-Expanding Interval Anti-Crowding (+ inter-squadron non-trigger + Interval reset)
## 2. Dummy Target & Target-Tracking Lock Facing (+ Red NO TARGET LOCKED warning + Dummy Patrol + aligned previews)
## 3. Composition-Aware Flagship Swap (CAPITAL_LEAD FRONT -> REAR -> FRONT, zero DD pollution, minimal displacement)
## 4. Strict Settle Gate (pos <= 12px, angle <= 3 deg, velocity settled continuously for >= 0.40s; Move clears immediately)
## 5. Auto-Hide Arrow Pad on Sub-Menus & Continuous 5.0s Hold Slide (+ >5.0s main-engine transition + normal RC reset to 2.0s)
## 6. Non-Regression (25/50/75/100% speed, Pass-Through waypoints, Spacebar overlay, NavBar 0.85/-56px, clean boot)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
static var DESTROYER_DATA: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_DATA: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_DATA: ShipData = preload("res://data/battleship.tres")

const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7c Headless Verification Start ===")
	await get_tree().process_frame

	await _test_1_auto_expanding_interval()
	await _test_2_dummy_target_and_lock_facing()
	await _test_3_composition_aware_flagship_swap()
	await _test_4_strict_settle_gate()
	await _test_5_auto_hide_arrow_pad_and_5s_slide()
	await _test_6_non_regression_and_clean_boot()

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7c TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7c VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for msg: String in _failures:
			push_error("FAIL: " + msg)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] " + msg)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_sector(sector: BattleSector, duration_sec: float) -> void:
	var steps: int = maxi(int(round(duration_sec / STEP_DT)), 1)
	for _i: int in range(steps):
		sector._physics_process(STEP_DT)
		for dt: DummyTarget in sector.get_dummy_targets():
			dt._physics_process(STEP_DT)
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(STEP_DT)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(STEP_DT)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(STEP_DT)


func _snap_squadron_to_slots(sq: SquadronAnchor) -> void:
	sq._broadcast_slots(Vector2.ZERO, 0.0, true)


## TEST 1: 2-Second Auto-Expanding Interval Anti-Crowding
func _test_1_auto_expanding_interval() -> void:
	print("--- Test 1: 2-Second Auto-Expanding Interval ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Move existing squadrons far away so they don't interfere.
	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2400.0 + float(existing.squadron_id) * 600.0, -1800.0)
		_snap_squadron_to_slots(existing)

	# 1a. Mixed Squadron (1 BB + 4 DD) at CLOSE interval -> DD starts inside BB avoidance_radius (102px > 95px).
	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(0.0, -900.0))
	_check(sq != null, "T1: failed to spawn mixed squadron")
	if sq == null:
		await _cleanup_sector(sector)
		return

	sq.slot_spacing = 90.0
	sq.rank_count = 1
	CommandBus.issue_interval_order(sq.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq)
	sector.rebuild_spatial_grid()

	# Step 0.6s (< 2.0s): Destroyer must be intra-squadron underpassing, bonus still 0.0.
	_step_sector(sector, 0.6)
	var any_intra: bool = false
	for ship: ShipUnit in sq.ships:
		if ship.is_intra_squadron_underpassing:
			any_intra = true
			break
	_check(any_intra, "T1a: expected at least one Destroyer in intra-squadron underpass at CLOSE interval")
	_check(is_zero_approx(sq.dynamic_spacing_bonus), "T1a: dynamic_spacing_bonus should stay 0.0 before 2.0s (got %.2f)" % sq.dynamic_spacing_bonus)

	# Step forward past 2.0s and allow expansion + 1.0s climb back to normal altitude.
	_step_sector(sector, 6.5)
	_check(sq.dynamic_spacing_bonus > 0.0, "T1a: expected dynamic_spacing_bonus > 0.0 after 2.0s crowding (got %.2f)" % sq.dynamic_spacing_bonus)

	var all_normal: bool = true
	for ship: ShipUnit in sq.ships:
		if ship.is_intra_squadron_underpassing:
			all_normal = false
		if ship.get_underpass_phase() != ShipUnit.UnderpassPhase.NORMAL:
			all_normal = false
		if absf(ship.get_altitude_scale_factor() - 1.0) > 0.02:
			all_normal = false
	_check(all_normal, "T1a: expected all ships cleared back to NORMAL altitude (scale == 1.0) after auto-expansion")

	# 1c. Changing Interval resets dynamic_spacing_bonus == 0.0.
	CommandBus.issue_interval_order(sq.squadron_id, CommandBus.IntervalType.STANDARD)
	_check(is_zero_approx(sq.dynamic_spacing_bonus), "T1c: changing Interval must reset dynamic_spacing_bonus == 0.0 (got %.2f)" % sq.dynamic_spacing_bonus)

	# 1b. Inter-squadron pass must NOT trigger dynamic_spacing_bonus.
	var sq_pass_a: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(-220.0, -1400.0))
	var sq_pass_b: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(0.0, -1400.0))
	_snap_squadron_to_slots(sq_pass_a)
	_snap_squadron_to_slots(sq_pass_b)
	sector.rebuild_spatial_grid()

	CommandBus.issue_move_order(sq_pass_a.squadron_id, Vector2(260.0, -1400.0), 0.0)
	_step_sector(sector, 3.2)
	_check(is_zero_approx(sq_pass_a.dynamic_spacing_bonus), "T1b: moving inter-squadron pass must NOT trigger dynamic_spacing_bonus")
	_check(is_zero_approx(sq_pass_b.dynamic_spacing_bonus), "T1b: stationary inter-squadron pass must NOT trigger dynamic_spacing_bonus")

	await _cleanup_sector(sector)


## TEST 2: Dummy Target & Target-Tracking Lock Facing
func _test_2_dummy_target_and_lock_facing() -> void:
	print("--- Test 2: Dummy Target & Target-Tracking Lock Facing ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var dummies: Array[DummyTarget] = sector.get_dummy_targets()
	_check(dummies.size() >= 1, "T2: BattleSector.tscn must contain at least 1 DummyTarget")
	if dummies.is_empty():
		await _cleanup_sector(sector)
		return

	var dummy: DummyTarget = dummies[0]
	_check(dummy.is_in_group("lockable_targets"), "T2: DummyTarget must belong to group 'lockable_targets'")
	_check(not dummy.patrol_enabled, "T2: DummyTarget patrol_enabled should default to false")

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var hud: TacticalHUD = sector.tactical_hud
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame

	# Turn Lock Facing ON with no target -> red NO TARGET LOCKED warning.
	hud.click_lock_facing_toggle()
	await get_tree().process_frame
	_check(sq1.lock_facing, "T2: SQ-1 lock_facing should be ON")
	_check(hud.lock_status_label.visible, "T2: LockStatusLabel must be visible when Lock Facing is ON")
	_check(hud.lock_status_label.text == "NO TARGET LOCKED", "T2: expected 'NO TARGET LOCKED', got '%s'" % hud.lock_status_label.text)
	var warn_col: Color = hud.lock_status_label.get_theme_color("font_color")
	_check(warn_col.r > 0.85 and warn_col.g < 0.45, "T2: NO TARGET LOCKED warning label must be red")

	# Short Right-Click tap on DummyTarget locks onto it without moving.
	var prev_pos: Vector2 = sq1.global_position
	var tap_res: String = sector.handle_right_click_order(dummy.global_position, dummy.global_position + Vector2(3.0, -2.0))
	await get_tree().process_frame
	_check(tap_res == "lock_target", "T2: short Right-Click on DummyTarget must return 'lock_target'")
	_check(sq1.lock_target == dummy, "T2: SQ-1 lock_target must be set to DummyTarget")
	_check(not sq1.has_active_order(), "T2: locking onto target must NOT issue a move order")
	_check(sq1.global_position.distance_to(prev_pos) < 1.0, "T2: locking onto target must not move anchor")
	_check(hud.lock_status_label.text == "TARGET: DUMMY", "T2: expected 'TARGET: DUMMY', got '%s'" % hud.lock_status_label.text)

	# Self-targeting must be ignored.
	var self_res: String = sector.handle_right_click_order(sq1.flagship.global_position, sq1.flagship.global_position + Vector2(1.0, 0.0))
	_check(sq1.lock_target == dummy, "T2: self-targeting must be ignored (res=%s)" % self_res)

	# Right-Click + Drag preview & order must IGNORE mouse drag angle and face tracked DummyTarget.
	var dest: Vector2 = Vector2(-280.0, 360.0)
	var bogus_drag_end: Vector2 = dest + Vector2(-180.0, 40.0) # Dragging left/away from Dummy!
	var expected_dest_facing: float = (dummy.global_position - dest).angle()
	var sel_one: Array[SquadronAnchor] = [sq1]
	var preview_facing: float = sector._resolve_order_facing(sel_one, dest, bogus_drag_end)
	_check(absf(angle_difference(preview_facing, expected_dest_facing)) <= deg_to_rad(1.0), "T2: Right-Click+Drag preview must face tracked DummyTarget, ignoring drag angle")

	var move_res: String = sector.handle_right_click_order(dest, bogus_drag_end)
	_check(move_res == "move", "T2: Right-Click+Drag while Lock Facing ON must issue move order")
	_check(absf(angle_difference(sq1.get_final_order_facing(), expected_dest_facing)) <= deg_to_rad(1.0), "T2: destination ghost facing must match tracked DummyTarget")

	# Simulate transit and verify flagship tracks DummyTarget live.
	_step_sector(sector, 4.5)
	var live_expected: float = (dummy.global_position - sq1.global_position).angle()
	_check(absf(angle_difference(sq1.locked_facing_angle, live_expected)) <= deg_to_rad(2.0), "T2: anchor locked_facing_angle must track DummyTarget while moving")
	_check(absf(angle_difference(sq1.flagship.rotation, live_expected)) <= deg_to_rad(12.0), "T2: Flagship nose must track DummyTarget while moving")

	# Enable Dummy Patrol and verify continuous tracking as DummyTarget orbits.
	var dummy_start: Vector2 = dummy.global_position
	sector.set_dummy_patrol_enabled(true)
	_step_sector(sector, 2.5)
	_check(dummy.global_position.distance_to(dummy_start) > 30.0, "T2: DummyTarget must move when patrol_enabled == true")
	var patrol_expected: float = (dummy.global_position - sq1.global_position).angle()
	_check(absf(angle_difference(sq1.locked_facing_angle, patrol_expected)) <= deg_to_rad(2.0), "T2: Squadron must continuously track patrolling DummyTarget")

	await _cleanup_sector(sector)


## TEST 3: Composition-Aware Flagship Swap
func _test_3_composition_aware_flagship_swap() -> void:
	print("--- Test 3: Composition-Aware Flagship Swap ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	# Build CAPITAL_LEAD Squadron: 2 BB, 2 CA, 4 DD.
	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 2, 2, Vector2(-1200.0, -900.0))
	_check(sq != null, "T3: failed to spawn CAPITAL_LEAD test squadron")
	if sq == null:
		await _cleanup_sector(sector)
		return

	CommandBus.issue_rank_order(sq.squadron_id, 1)
	CommandBus.issue_composition_order(sq.squadron_id, CommandBus.CompositionType.CAPITAL_LEAD)
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	sq._is_swapping_flagship = false
	_snap_squadron_to_slots(sq)

	_check(sq.flagship != null and sq.flagship.ship_data.ship_size_tier == 3, "T3: Flagship must be a Battleship (tier 3)")

	var slots_before_rear: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		slots_before_rear[ship.get_instance_id()] = sq.get_assigned_slot_index(ship.ship_index)

	# FRONT -> REAR under CAPITAL_LEAD.
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.REAR)
	_check(_verify_unique_slots(sq), "T3: all ships must hold unique slots after FRONT -> REAR")

	var rear_slot_idx: int = sq._find_flagship_target_slot_index(CommandBus.FlagshipPosition.REAR)
	_check(sq.get_assigned_slot_index(sq.flagship.ship_index) == rear_slot_idx, "T3: Flagship must be pinned to REAR slot")

	# Verify zero Destroyers pollute Capital Lead slots (no DD ahead of any non-flagship BB or CA).
	var min_bb_x: float = INF
	var min_ca_x: float = INF
	var max_dd_x: float = -INF
	var unchanged_count: int = 0
	for ship: ShipUnit in sq.ships:
		var s_idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if int(slots_before_rear[ship.get_instance_id()]) == s_idx:
			unchanged_count += 1
		if ship == sq.flagship:
			continue
		var lx: float = sq._local_slot_offsets[s_idx].x
		match ship.ship_data.ship_size_tier:
			3:
				min_bb_x = minf(min_bb_x, lx)
			2:
				min_ca_x = minf(min_ca_x, lx)
			1:
				max_dd_x = maxf(max_dd_x, lx)

	_check(min_bb_x >= min_ca_x - 1.0, "T3: non-flagship BB must sit at or ahead of CAs after FRONT -> REAR")
	_check(max_dd_x <= min_ca_x + 1.0 and max_dd_x <= min_bb_x + 1.0, "T3: zero Destroyers may pollute Capital Lead BB/CA slots (max_dd_x=%.1f, min_ca_x=%.1f)" % [max_dd_x, min_ca_x])
	_check(unchanged_count >= 3, "T3: minimal displacement expected >= 3 stationary ships unchanged (got %d)" % unchanged_count)

	# REAR -> FRONT back under CAPITAL_LEAD.
	var slots_before_front: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		slots_before_front[ship.get_instance_id()] = sq.get_assigned_slot_index(ship.ship_index)

	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	_check(_verify_unique_slots(sq), "T3: all ships must hold unique slots after REAR -> FRONT")

	var front_slot_idx: int = sq._find_flagship_target_slot_index(CommandBus.FlagshipPosition.FRONT)
	_check(sq.get_assigned_slot_index(sq.flagship.ship_index) == front_slot_idx, "T3: Flagship must return to FRONT slot")

	var unchanged_back: int = 0
	var max_dd_x_back: float = -INF
	var min_cap_x_back: float = INF
	for ship: ShipUnit in sq.ships:
		var s_idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if int(slots_before_front[ship.get_instance_id()]) == s_idx:
			unchanged_back += 1
		var lx: float = sq._local_slot_offsets[s_idx].x
		if ship.ship_data.ship_size_tier >= 2:
			min_cap_x_back = minf(min_cap_x_back, lx)
		else:
			max_dd_x_back = maxf(max_dd_x_back, lx)
	_check(max_dd_x_back <= min_cap_x_back + 1.0, "T3: zero Destroyers ahead of BB/CA after REAR -> FRONT")
	_check(unchanged_back >= 3, "T3: minimal displacement on REAR -> FRONT expected >= 3 unchanged ships (got %d)" % unchanged_back)

	await _cleanup_sector(sector)


func _verify_unique_slots(sq: SquadronAnchor) -> bool:
	var seen: Dictionary = {}
	for ship: ShipUnit in sq.ships:
		var idx: int = sq.get_assigned_slot_index(ship.ship_index)
		if idx < 0 or seen.has(idx):
			return false
		seen[idx] = true
	return seen.size() == sq.ships.size()


## TEST 4: Strict Settle Gate Before Unlocking Flagship Swap Facing
func _test_4_strict_settle_gate() -> void:
	print("--- Test 4: Strict Settle Gate ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq: SquadronAnchor = sector.add_sandbox_squadron(4, 2, 0, Vector2(-1200.0, -1400.0))
	CommandBus.issue_rank_order(sq.squadron_id, 1)
	_snap_squadron_to_slots(sq)

	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.REAR)
	_check(sq._is_swapping_flagship, "T4: _is_swapping_flagship must be true after swap order")

	var fs: ShipUnit = sq.flagship
	var fs_slot: Vector2 = sq.get_ship_world_slot(fs)
	var ref_rot: float = sq.formation_reference_facing

	# 4a. Position > 12px fails gate.
	fs.global_position = fs_slot + Vector2(20.0, 0.0)
	fs.rotation = ref_rot
	fs.velocity = Vector2.ZERO
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4a: must NOT unlock when Flagship dist > 12px")

	# 4b. Angle > 3 deg fails gate.
	fs.global_position = fs_slot
	fs.rotation = wrapf(ref_rot + deg_to_rad(8.0), -PI, PI)
	fs.velocity = Vector2.ZERO
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4b: must NOT unlock when Flagship angle error > 3 deg")

	# 4c. Velocity > 8 px/s (stationary) fails gate.
	fs.global_position = fs_slot
	fs.rotation = ref_rot
	fs.velocity = Vector2(18.0, 0.0)
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4c: must NOT unlock when stationary Flagship speed > 8 px/s")

	# 4d. All 3 met, but duration < 0.40s must stay locked; >= 0.40s continuously unlocks!
	fs.global_position = fs_slot + Vector2(4.0, 0.0)
	fs.rotation = wrapf(ref_rot + deg_to_rad(1.5), -PI, PI)
	fs.velocity = Vector2(3.0, 0.0)
	sq._update_flagship_swap_completion(0.25)
	_check(sq._is_swapping_flagship, "T4d: must NOT unlock before continuous 0.40s settle delay (at 0.25s)")
	sq._update_flagship_swap_completion(0.20)
	_check(not sq._is_swapping_flagship, "T4d: MUST unlock once all 3 conditions hold continuously for >= 0.40s (at 0.45s)")

	# 4e. Explicit Move order clears _is_swapping_flagship immediately.
	CommandBus.issue_flagship_pos_order(sq.squadron_id, CommandBus.FlagshipPosition.FRONT)
	_check(sq._is_swapping_flagship, "T4e: second swap should set _is_swapping_flagship = true")
	CommandBus.issue_move_order(sq.squadron_id, Vector2(-900.0, -1400.0), 0.0)
	_check(not sq._is_swapping_flagship, "T4e: explicit Move order must clear _is_swapping_flagship immediately")

	await _cleanup_sector(sector)


## TEST 5: Auto-Hide Arrow Pad & Continuous 5.0s Hold Slide
func _test_5_auto_hide_arrow_pad_and_5s_slide() -> void:
	print("--- Test 5: Auto-Hide Arrow Pad & Continuous 5.0s Hold Slide ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(hud.arrow_pad_panel.visible, "T5: Arrow Pad should start visible")

	# 5a. Opening each Navigation Bar Sub-Menu hides Arrow Pad; closing restores it.
	hud.toggle_submenu("formation", hud.formation_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening FORMATION submenu must hide Arrow Pad")
	hud.toggle_submenu("interval", hud.interval_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening INTERVAL submenu must hide Arrow Pad")
	hud.toggle_submenu("composition", hud.composition_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening COMPOSITION submenu must hide Arrow Pad")
	hud.toggle_submenu("flagship", hud.flagship_button)
	_check(not hud.arrow_pad_panel.visible, "T5a: opening FLAGSHIP submenu must hide Arrow Pad")
	hud.close_all_submenus()
	_check(hud.arrow_pad_panel.visible, "T5a: closing all submenus must restore Arrow Pad visibility")

	# 5b. Continuous Arrow Pad hold advances smoothly within 5.0s slide window.
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3) # Pure Destroyers (max_speed=160, rcs=40, 5s=200px)
	sq3.global_position = Vector2(-1200.0, 900.0)
	sq3.rotation = 0.0
	_snap_squadron_to_slots(sq3)
	sector.select_squadron_by_click(3, false)
	await get_tree().process_frame

	var start_x: float = sq3.global_position.x
	hud.begin_arrow_hold(Vector2(1.0, 0.0), 0.0)
	_step_sector(sector, 2.0)
	hud.end_arrow_hold(false)

	var moved_x: float = sq3.global_position.x - start_x
	_check(sq3.use_extended_slide_window, "T5b: Arrow Pad hold must enable use_extended_slide_window")
	_check(moved_x > 80.0, "T5b: holding Arrow Pad for 2.0s must advance Ghost Anchor continuously (moved=%.1f)" % moved_x)
	_check(sq3.flagship.is_in_rcs_mode(), "T5b: ship must stay in RCS slide mode within 5.0s Arrow Pad window")

	# 5c. Slide distance 150px (= 3.75s, > 2.0s normal but <= 5.0s extended) stays in RCS mode;
	#     exceeding 5.0s (> 200px, e.g., 250px = 6.25s) transitions to main-engine transit!
	_snap_squadron_to_slots(sq3)
	CommandBus.issue_nudge_order(sq3.squadron_id, Vector2(0.0, 150.0))
	_step_sector(sector, 0.1)
	_check(sq3.flagship.is_in_rcs_mode(), "T5c: 150px (3.75s) Arrow Pad slide must stay in RCS mode (<= 5.0s)")

	CommandBus.issue_nudge_order(sq3.squadron_id, Vector2(0.0, 120.0))
	_step_sector(sector, 0.1)
	_check(not sq3.flagship.is_in_rcs_mode(), "T5c: >200px (>5.0s) Arrow Pad displacement must transition to main-engine mode")

	# 5d. Normal Right-Click move order resets back to 2.0s threshold.
	CommandBus.issue_move_order(sq3.squadron_id, sq3.global_position, 0.0)
	_check(not sq3.use_extended_slide_window, "T5d: normal move order must reset use_extended_slide_window to false")
	_snap_squadron_to_slots(sq3)
	sq3.flagship.global_position -= Vector2(0.0, 110.0) # 110 / 40 = 2.75s > 2.0s standard limit
	_step_sector(sector, 0.1)
	_check(not sq3.flagship.is_in_rcs_mode(), "T5d: after normal move reset, 2.75s (> 2.0s) must use main-engine mode")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame

	# 6a. NavBar scale 0.85 & elevated bottom margin -56.0.
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6a: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6a: NavBarPanel offset_bottom must remain -56.0")

	# 6b. 25/50/75/100% Speed controls.
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.75), "T6b: speed step down -> 75%")
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.50), "T6b: speed step down -> 50%")
	hud.click_speed_dec()
	_check(is_equal_approx(sq1.speed_limit_ratio, 0.25), "T6b: speed step down -> 25%")
	hud.click_speed_inc()
	hud.click_speed_inc()
	hud.click_speed_inc()
	_check(is_equal_approx(sq1.speed_limit_ratio, 1.00), "T6b: speed step up -> 100%")

	# 6c. Pass-Through waypoint switching (OFF detours around ObstacleSquare; ON cuts straight through).
	sq1.global_position = Vector2(260.0, -320.0)
	sq1.rotation = 0.0
	_snap_squadron_to_slots(sq1)
	var obs_sq: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle
	CommandBus.issue_pass_through_order(sq1.squadron_id, false)
	var detour_pts: PackedVector2Array = sq1.sample_predicted_path(Vector2(860.0, -320.0), 0.0, 32)
	var detour_max_y_dev: float = 0.0
	for pt: Vector2 in detour_pts:
		detour_max_y_dev = maxf(detour_max_y_dev, absf(pt.y - obs_sq.global_position.y))

	CommandBus.issue_pass_through_order(sq1.squadron_id, true)
	var straight_pts: PackedVector2Array = sq1.sample_predicted_path(Vector2(860.0, -320.0), 0.0, 32)
	var straight_max_y_dev: float = 0.0
	for pt: Vector2 in straight_pts:
		straight_max_y_dev = maxf(straight_max_y_dev, absf(pt.y - obs_sq.global_position.y))
	_check(detour_max_y_dev > straight_max_y_dev + 45.0, "T6c: Pass-Through OFF must detour around obstacle while ON cuts straight (detour=%.1f vs straight=%.1f)" % [detour_max_y_dev, straight_max_y_dev])

	# 6d. Spacebar Tactical Overlay snapshot.
	sector.set_tactical_overlay_forced(true)
	var snap: Dictionary = sector.get_tactical_overlay_snapshot()
	_check(bool(snap["active"]), "T6d: Spacebar Tactical Overlay must report active")
	_check((snap["entries"] as Array).size() == sector.squadrons.size(), "T6d: overlay must include all Squadrons")
	sector.set_tactical_overlay_forced(false)

	# 6e. Clean simulation boot for 10 frames.
	_step_sector(sector, 10.0 * STEP_DT)
	await _cleanup_sector(sector)
