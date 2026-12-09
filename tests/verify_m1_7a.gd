extends Node

## Mandatory Milestone 1.7a Headless Verification Suite
## Tests:
## 1. Group Formation & Non-Crossing (3 Squadrons, shared Group path, preserved internal formations, 180 flip)
## 2. Underpass Rules (3.1 Inter-Squadron, 3.2 Intra-Squadron Size, 3.3 Same-Class Tie-Breaker) & Hull Separation
## 3. Pass-Through Obstacle Modifier (allow_pass_through = true speed cap vs false detour)
## 4. Flagship Position (6.1 -> 6.2 -> 6.3 -> 6.4 zero duplicate slots) & Flagship Straggler (3.0s)
## 5. 10-Squadron Scalability (100+ ships via SpatialHashGrid) & Sandbox Config API

var _errors: Array[String] = []


func _ready() -> void:
	var sector_scene: PackedScene = load("res://scenes/sector/BattleSector.tscn") as PackedScene
	if sector_scene == null:
		_errors.append("Failed to load res://scenes/sector/BattleSector.tscn")
		_finish()
		return

	var sector: BattleSector = sector_scene.instantiate() as BattleSector
	if sector == null:
		_errors.append("BattleSector root is not BattleSector")
		_finish()
		return

	add_child(sector)

	_test_group_formation_and_non_crossing(sector)
	_test_underpass_rules_and_hull_separation(sector)
	_test_pass_through_obstacle_modifier(sector)
	_test_flagship_position_and_straggler(sector)
	_test_10_squadron_scalability_and_sandbox_config(sector)

	sector.free()
	_finish()


func _step_world(sector: BattleSector, seconds: float, dt: float = 1.0 / 60.0) -> void:
	var steps: int = int(seconds / dt)
	for _s: int in range(steps):
		sector.rebuild_spatial_grid()
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(dt)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(dt)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(dt)


func _test_group_formation_and_non_crossing(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Assign distinct internal formations to each Squadron.
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE_ABREAST)
	CommandBus.issue_formation_order(2, CommandBus.FormationType.WEDGE)
	CommandBus.issue_formation_order(3, CommandBus.FormationType.LINE_AHEAD)

	# Position SQ-1 (North), SQ-2 (Center), SQ-3 (South) facing East (0 rad) in open space.
	var positions: Array[Vector2] = [
		Vector2(-1500.0, -500.0),
		Vector2(-1500.0, 0.0),
		Vector2(-1500.0, 500.0),
	]
	var sqs: Array[SquadronAnchor] = [sq1, sq2, sq3]
	for k: int in range(3):
		sqs[k].global_position = positions[k]
		sqs[k].rotation = 0.0
		sqs[k]._broadcast_slots(Vector2.ZERO, 0.0, true)

	# Issue Group move + 180-degree reversal order via CommandBus.
	var group_dest: Vector2 = Vector2(-2100.0, 0.0)
	var reverse_facing: float = PI
	CommandBus.issue_group_move_order([1, 2, 3], group_dest, reverse_facing)

	if sector.group_anchors.is_empty():
		_errors.append("[Group] CommandBus.group_move_ordered did not create a GroupAnchor")
		return

	# Verify optimal non-crossing assignment keeps North SQ-1 on North (y < 0) and South SQ-3 on South (y > 0).
	var layout: Dictionary = GroupAnchor.compute_optimal_group_layout(
		sqs,
		group_dest,
		reverse_facing,
		sector.multi_squadron_padding
	)
	var targets: Dictionary = layout["world_targets"]
	var sq1_dest: Vector2 = targets[1] as Vector2
	var sq3_dest: Vector2 = targets[3] as Vector2
	if not (sq1_dest.y < 0.0 and sq3_dest.y > 0.0):
		_errors.append(
			"[Group] 180-deg reversal crossed flanks! SQ-1 dest=%s, SQ-3 dest=%s"
			% [sq1_dest, sq3_dest]
		)

	_step_world(sector, 14.0)

	# Confirm each Squadron preserved its own internal formation throughout Group transit.
	if sq1.current_formation != CommandBus.FormationType.LINE_ABREAST:
		_errors.append("[Group] SQ-1 lost LINE_ABREAST formation during Group move")
	if sq2.current_formation != CommandBus.FormationType.WEDGE:
		_errors.append("[Group] SQ-2 lost WEDGE formation during Group move")
	if sq3.current_formation != CommandBus.FormationType.LINE_AHEAD:
		_errors.append("[Group] SQ-3 lost LINE_AHEAD formation during Group move")

	# Confirm Group cohesive arrival without flank crossing.
	if not (sq1.global_position.y < sq2.global_position.y and sq2.global_position.y < sq3.global_position.y):
		_errors.append(
			"[Group] Flank ordering broke after Group move: y=[%.1f, %.1f, %.1f]"
			% [sq1.global_position.y, sq2.global_position.y, sq3.global_position.y]
		)


func _test_underpass_rules_and_hull_separation(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Detach any active groups.
	for grp: GroupAnchor in sector.group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()

	# --- Rule 3.1: Moving Squadron (SQ-1) passes through Stationary Squadron (SQ-3) ---
	sq3.global_position = Vector2(1800.0, 1400.0)
	sq3.rotation = 0.0
	sq3._is_moving = false
	sq3._is_wheeling_in_place = false
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)

	sq1.global_position = Vector2(1400.0, 1400.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)

	CommandBus.issue_move_order(1, Vector2(2300.0, 1400.0), 0.0)

	var moving_underpassed: bool = false
	var min_moving_scale_ratio: float = 1.0
	var saw_lower_z: bool = false
	var exceeded_underpass_speed: bool = false
	var stationary_dove: bool = false

	for _s: int in range(600):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		sq3._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			if ship.is_underpassing():
				moving_underpassed = true
				var ratio: float = ship.get_current_visual_scale() / ship.ship_data.visual_scale
				min_moving_scale_ratio = minf(min_moving_scale_ratio, ratio)
				if ship.z_index < 0:
					saw_lower_z = true
				if ship.get_underpass_blend() > 0.8:
					if ship.velocity.length() > ship.ship_data.max_speed * ship.ship_data.underpass_speed_ratio + 2.0:
						exceeded_underpass_speed = true
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if ship.is_underpassing():
				stationary_dove = true

	if not moving_underpassed:
		_errors.append("[Underpass 3.1] Moving Squadron SQ-1 failed to underpass stationary SQ-3")
	if min_moving_scale_ratio > 0.60:
		_errors.append("[Underpass 3.1] Underpassing ship scale did not shrink toward 0.5 (min_ratio=%.2f)" % min_moving_scale_ratio)
	if not saw_lower_z:
		_errors.append("[Underpass 3.1] Underpassing ship z_index did not drop below 0")
	if exceeded_underpass_speed:
		_errors.append("[Underpass 3.1] Underpassing ship exceeded 75%% max_speed cap")
	if stationary_dove:
		_errors.append("[Underpass 3.1] Stationary Squadron SQ-3 should NOT dive when crossed by moving Squadron")

	# Verify moving ships rise cleanly back to normal scale == 1.0 after clearing SQ-3.
	_step_world(sector, 4.0)
	for ship: ShipUnit in sq1.ships:
		var back_ratio: float = ship.get_current_visual_scale() / ship.ship_data.visual_scale
		if ship.is_underpassing() or absf(back_ratio - 1.0) > 0.05 or ship.z_index != 0:
			_errors.append(
				"[Underpass 3.1] %s did not return to normal altitude after clearing (under=%s, scale=%.2f, z=%d)"
				% [ship.name, ship.is_underpassing(), back_ratio, ship.z_index]
			)
			break

	# --- Rule 3.2: Intra-Squadron Smaller Class underpasses Larger Class ---
	var sq2_bb: ShipUnit = null
	var sq2_dd: ShipUnit = null
	for ship: ShipUnit in sq2.ships:
		if ship.ship_data.ship_size_tier == 3:
			sq2_bb = ship
		elif ship.ship_data.ship_size_tier == 1:
			sq2_dd = ship
	if sq2_bb != null and sq2_dd != null:
		if not sq2_dd.should_yield_underpass_to(sq2_bb):
			_errors.append("[Underpass 3.2] Destroyer (T1) did not yield underpass to Battleship (T3)")
		if sq2_bb.should_yield_underpass_to(sq2_dd):
			_errors.append("[Underpass 3.2] Battleship (T3) should NOT yield underpass to Destroyer (T1)")

	# --- Rule 3.3: Same-Class Deterministic Antisymmetric Tie-Breaker & Same-Layer Hull Separation ---
	var ship_a: ShipUnit = sq1.ships[0]
	var ship_b: ShipUnit = sq1.ships[1]
	var a_yields: bool = ship_a.should_yield_underpass_to(ship_b)
	var b_yields: bool = ship_b.should_yield_underpass_to(ship_a)
	if a_yields and b_yields:
		_errors.append("[Underpass 3.3] Both same-class ships yielded underpass simultaneously!")
	if not a_yields and not b_yields:
		_errors.append("[Underpass 3.3] Deterministic tie-breaker failed to pick one ship")

	# Same-layer hull_radius separation check (with same-class underpass disabled).
	sector.set_global_same_class_underpass(false)
	var test_center: Vector2 = Vector2(-2800.0, 2200.0)
	ship_a.snap_to_slot(test_center + Vector2(-8.0, 0.0), 0.0)
	ship_b.snap_to_slot(test_center + Vector2(8.0, 0.0), 0.0)
	var init_sep: float = ship_a.global_position.distance_to(ship_b.global_position)
	for _s: int in range(45):
		sector.rebuild_spatial_grid()
		ship_a._physics_process(dt)
		ship_b._physics_process(dt)
	var after_sep: float = ship_a.global_position.distance_to(ship_b.global_position)
	if after_sep <= init_sep + 5.0:
		_errors.append("[Hull Separation] Same-layer overlapping ships did not separate at hull_radius (%.1f -> %.1f)" % [init_sep, after_sep])
	sector.set_global_same_class_underpass(true)


func _test_pass_through_obstacle_modifier(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var circle_obs: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	if circle_obs == null:
		_errors.append("[Obstacle] ObstacleCircle missing")
		return

	var obs_cap_ratio: float = circle_obs.get_pass_speed_cap_ratio() # 0.55

	# Case A: allow_pass_through = true -> transits through obstacle at <= obs_cap_ratio * max_speed.
	CommandBus.issue_pass_through_order(3, true)
	var start_p: Vector2 = circle_obs.global_position + Vector2(-340.0, 0.0)
	var end_p: Vector2 = circle_obs.global_position + Vector2(340.0, 0.0)
	sq3.global_position = start_p
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_p, 0.0)

	var entered_obstacle: bool = false
	var exceeded_obs_cap: bool = false
	for _s: int in range(600):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, 0.0):
				entered_obstacle = true
				var allowed_spd: float = ship.ship_data.max_speed * obs_cap_ratio
				if ship.velocity.length() > allowed_spd + 3.0:
					exceeded_obs_cap = true

	if not entered_obstacle:
		_errors.append("[Obstacle Pass-Through] With allow_pass_through=true, ships did not pass through ObstacleCircle")
	if exceeded_obs_cap:
		_errors.append("[Obstacle Pass-Through] Ship exceeded ObstacleCircle speed cap (ratio=%.2f)" % obs_cap_ratio)

	# Case B: allow_pass_through = false -> detours around obstacle with zero interior penetration.
	CommandBus.issue_pass_through_order(3, false)
	sq3.global_position = start_p
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_p, 0.0)

	var penetrated_when_off: bool = false
	for _s: int in range(650):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, ship.ship_data.hull_radius * 0.85):
				penetrated_when_off = true

	if penetrated_when_off:
		_errors.append("[Obstacle Detour] With allow_pass_through=false, ship penetrated ObstacleCircle")


func _test_flagship_position_and_straggler(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	# --- Flagship Position Replacement 6.1 (Same class: SQ-1 all Destroyers) ---
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE_AHEAD)
	CommandBus.issue_flagship_pos_order(1, CommandBus.FlagshipPosition.FRONT)
	CommandBus.issue_flagship_pos_order(1, CommandBus.FlagshipPosition.REAR)
	if sq1.last_replacement_rule_used != 61:
		_errors.append("[Flagship Pos] Expected Rule 6.1 for same-class SQ-1, got %d" % sq1.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq1, "SQ-1 FRONT->REAR")

	# --- Flagship Position Replacement 6.2 (Mixed class: SQ-2 Battleship -> smaller fitting class) ---
	CommandBus.issue_formation_order(2, CommandBus.FormationType.LINE_AHEAD)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	if sq2.last_replacement_rule_used != 62:
		_errors.append("[Flagship Pos] Expected Rule 6.2 for mixed SQ-2, got %d" % sq2.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq2, "SQ-2 FRONT->REAR")

	# --- Flagship Position Replacement 6.3 (Tight slot spacing fallback to any smaller class) ---
	var saved_spacing: float = sq2.slot_spacing
	sq2.slot_spacing = 30.0
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.CENTER)
	if sq2.last_replacement_rule_used != 63:
		_errors.append("[Flagship Pos] Expected Rule 6.3 fallback when slot_spacing tight, got %d" % sq2.last_replacement_rule_used)
	_assert_no_duplicate_slots(sq2, "SQ-2 REAR->CENTER (6.3)")
	sq2.slot_spacing = saved_spacing

	# --- Flagship Straggler State ("รั้งท้าย", 3.0s timeout) ---
	CommandBus.issue_wait_toggle_order(2, true)
	sq2.flagship_straggler_timeout = 3.0
	sq2.global_position = Vector2(-2400.0, -1800.0)
	sq2.rotation = 0.0
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)

	# Keep Battleship Flagship far behind its slot for 3.3 seconds.
	for _s: int in range(200):
		sq2.flagship.global_position = sq2.get_ship_world_slot(sq2.flagship) + Vector2(-400.0, 0.0)
		sq2._physics_process(dt)

	if not sq2.is_flagship_straggler or not sq2.flagship.is_flagship_straggler:
		_errors.append("[Straggler] Flagship did not enter Straggler State after >3.0s lag")

	# Verify Squadron slows down specifically to wait for Straggler Flagship.
	var regulated: float = sq2.get_straggler_regulated_speed()
	if regulated > sq2.get_min_fleet_speed() + 1.0:
		_errors.append("[Straggler] Squadron did not slow down to wait for Straggler Flagship (%.1f)" % regulated)

	# Verify Straggler Flagship can underpass ANY friendly ship regardless of size tier.
	if not sq2.flagship.should_yield_underpass_to(sq1.ships[0]):
		_errors.append("[Straggler] Straggler Flagship failed universal underpass priority over friendly ship")

	# Straggler Flagship vs Straggler Flagship: higher max-speed Squadron (SQ-1: 160 vs SQ-2: 88) underpasses!
	sq1.is_flagship_straggler = true
	sq1.flagship.set_flagship_straggler(true)
	if not sq1.flagship.should_yield_underpass_to(sq2.flagship):
		_errors.append("[Straggler vs Straggler] Higher max-speed SQ-1 Flagship did not underpass SQ-2 Flagship")
	if sq2.flagship.should_yield_underpass_to(sq1.flagship):
		_errors.append("[Straggler vs Straggler] Slower SQ-2 Flagship should NOT underpass faster SQ-1 Flagship")
	sq1.is_flagship_straggler = false
	sq1.flagship.set_flagship_straggler(false)

	# Move Flagship back to its slot and verify Straggler State clears cleanly.
	sq2.flagship.global_position = sq2.get_ship_world_slot(sq2.flagship)
	sq2._physics_process(dt)
	if sq2.is_flagship_straggler or sq2.flagship.is_flagship_straggler:
		_errors.append("[Straggler] Flagship Straggler State did not clear after returning to slot")


func _test_10_squadron_scalability_and_sandbox_config(sector: BattleSector) -> void:
	# Spawn up to 10 Squadrons via Sandbox Config API (100+ total ships).
	while sector.squadrons.size() < BattleSector.MAX_SQUADRONS:
		var added: SquadronAnchor = sector.add_sandbox_squadron(10, 2, 1)
		if added == null:
			_errors.append("[Sandbox] Failed to add Squadron up to 10")
			break

	# Attempting to add an 11th must be rejected cleanly.
	if sector.add_sandbox_squadron(6, 0, 0) != null:
		_errors.append("[Sandbox] Allowed exceeding MAX_SQUADRONS (10)")

	if sector.squadrons.size() != 10:
		_errors.append("[Sandbox] Expected 10 Squadrons, got %d" % sector.squadrons.size())

	# Test live roster editing on SQ-1.
	sector.apply_squadron_roster(1, 8, 2, 1)
	var sq1_counts: Vector3i = sector.get_squadron_by_id(1).get_class_counts()
	if sq1_counts != Vector3i(8, 2, 1):
		_errors.append("[Sandbox] apply_squadron_roster failed, got %s" % sq1_counts)

	var total_ships: int = sector.get_total_ship_count()
	if total_ships < 100:
		_errors.append("[Scalability] Expected >= 100 total ships across 10 Squadrons, got %d" % total_ships)

	# Step 100+ ship simulation via SpatialHashGrid and confirm clean execution.
	sector.rebuild_spatial_grid()
	if sector.spatial_grid.get_ship_count() != total_ships:
		_errors.append(
			"[SpatialHashGrid] Ship count mismatch (%d != %d)"
			% [sector.spatial_grid.get_ship_count(), total_ships]
		)

	_step_world(sector, 1.0)

	# Verify removing a Squadron works cleanly down to 9.
	if not sector.remove_sandbox_squadron():
		_errors.append("[Sandbox] remove_sandbox_squadron failed")
	if sector.squadrons.size() != 9:
		_errors.append("[Sandbox] Expected 9 Squadrons after removal, got %d" % sector.squadrons.size())


func _assert_no_duplicate_slots(sq: SquadronAnchor, label: String) -> void:
	var seen: Dictionary = {}
	for i: int in range(sq.ships.size()):
		var slot_idx: int = sq.get_assigned_slot_index(i)
		if slot_idx < 0 or seen.has(slot_idx):
			_errors.append("[Slot Integrity] Duplicate or invalid slot %d in %s" % [slot_idx, label])
			return
		seen[slot_idx] = true


func _finish() -> void:
	if _errors.is_empty():
		print("VERIFICATION_M1_7A_PASSED: All Group, Underpass (3.1-3.3), Obstacle, Flagship (6.1-6.4/Straggler), and 10-Squadron SpatialHashGrid tests succeeded!")
		get_tree().quit(0)
	else:
		for err: String in _errors:
			printerr("VERIFICATION_M1_7A_FAILED: ", err)
		get_tree().quit(1)
