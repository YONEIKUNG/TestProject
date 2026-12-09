extends Node

## Mandatory Milestone 1.7b Headless Verification Suite
## Tests:
## 1. REGRESSION TEST: Zero Upward (-Y) Jump on Group Orders (+X, -X, and 5 repeated orders)
## 2. Spacebar Tactical Overlay & Zero UI Focus Conflict (ALL HUD buttons FOCUS_NONE)
## 3. 3-Phase Underpass (1.0s Dive <=75%, Lookahead, 100% Submerged ships, 20% Test Obstacles, 1.0s Climb <=75%) & Pass-Through non-regression
## 4. Group Port/Starboard Ordering (Option A: highest squadron_id on Port flank, centered at 0.0)
## 5. Flagship Locked Facing & Moving Front<->Rear Swap
## 6. Doctrines: Dispersed (>=1.35x avoidance_radius), Standard Interval (1.6x default), Composition + Stationary Partial Move
## 7. 2-Row Navigation Bar (scale 0.85, Sub-Menus), Hotkeys (1-0, Ctrl+1..0, Alt+1..0), STOP, Arrow Pad & Lock Facing/Reverse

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

	_test_1_group_zero_upward_jump_regression(sector)
	_test_2_spacebar_overlay_and_focus_guard(sector)
	_test_3_three_phase_underpass_and_20pct_obstacle_cap(sector)
	_test_4_group_port_starboard_ordering(sector)
	_test_5_flagship_locked_facing_and_moving_swap(sector)
	_test_6_doctrines_dispersed_interval_composition(sector)
	_test_7_hud_hotkeys_stop_arrow_pad_and_reverse(sector)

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


func _test_1_group_zero_upward_jump_regression(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var sqs: Array[SquadronAnchor] = [sq1, sq2, sq3]

	# Place SQ-1, SQ-2, SQ-3 in open space far from obstacles.
	var init_positions: Array[Vector2] = [
		Vector2(-1800.0, 1200.0),
		Vector2(-1500.0, 1200.0),
		Vector2(-1200.0, 1200.0),
	]
	for i: int in range(3):
		sqs[i].global_position = init_positions[i]
		sqs[i].rotation = 0.0
		sqs[i]._broadcast_slots(Vector2.ZERO, 0.0, true)

	# 1a. Group move facing +X: check frame-0 displacement < 1.0 px on every Squadron & GroupAnchor.
	var pre_pos: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
	var pre_centroid: Vector2 = (pre_pos[0] + pre_pos[1] + pre_pos[2]) / 3.0
	CommandBus.issue_group_move_order([1, 2, 3], Vector2(-1000.0, 1200.0), 0.0)

	if sector.group_anchors.is_empty():
		_errors.append("[Group Jump] No GroupAnchor created on group_move_ordered")
		return

	var grp: GroupAnchor = sector.group_anchors[sector.group_anchors.size() - 1]
	if grp.global_position.distance_to(pre_centroid) >= 1.0:
		_errors.append(
			"[Group Jump] GroupAnchor jumped on frame 0 (+X): dist=%.2f"
			% grp.global_position.distance_to(pre_centroid)
		)
	for i: int in range(3):
		var frame0_disp: float = sqs[i].global_position.distance_to(pre_pos[i])
		if frame0_disp >= 1.0:
			_errors.append("[Group Jump] %s jumped %.2f px on frame 0 (+X)" % [sqs[i].squadron_name, frame0_disp])

	# Step 10 ticks and confirm centroid did not drift upward (-Y) toward y < 1190.
	_step_world(sector, 0.20)
	var mid_centroid_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	if mid_centroid_y < pre_centroid.y - 5.0:
		_errors.append("[Group Jump] Group centroid shifted upward (-Y) during +X move: %.2f -> %.2f" % [pre_centroid.y, mid_centroid_y])

	# 1b. Group move facing -X: check frame-0 displacement < 1.0 px.
	var pre_neg_x: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
	CommandBus.issue_group_move_order([1, 2, 3], Vector2(-2200.0, 1200.0), PI)
	for i: int in range(3):
		var d_neg: float = sqs[i].global_position.distance_to(pre_neg_x[i])
		if d_neg >= 1.0:
			_errors.append("[Group Jump] %s jumped %.2f px on frame 0 (-X)" % [sqs[i].squadron_name, d_neg])

	# 1c. 5 repeated Group move orders to the same nearby destination -> zero cumulative -Y drift!
	var repeat_target: Vector2 = Vector2(-1500.0, 1200.0)
	var initial_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	for _rep: int in range(5):
		var before_rep: Array[Vector2] = [sq1.global_position, sq2.global_position, sq3.global_position]
		CommandBus.issue_group_move_order([1, 2, 3], repeat_target, 0.0)
		for i: int in range(3):
			if sqs[i].global_position.distance_to(before_rep[i]) >= 1.0:
				_errors.append("[Group Jump] Repeated order caused frame-0 jump on %s" % sqs[i].squadron_name)
		_step_world(sector, 0.15)

	var after_5_y: float = (sq1.global_position.y + sq2.global_position.y + sq3.global_position.y) / 3.0
	if after_5_y < initial_y - 10.0:
		_errors.append("[Group Jump] 5 repeated orders drifted upward (-Y): %.2f -> %.2f" % [initial_y, after_5_y])


func _test_2_spacebar_overlay_and_focus_guard(sector: BattleSector) -> void:
	# Check InputMap tactical_overlay_hold bound to KEY_SPACE (32).
	if not InputMap.has_action("tactical_overlay_hold"):
		_errors.append("[Overlay] Missing InputMap action tactical_overlay_hold")
	else:
		var has_space: bool = false
		for ev: InputEvent in InputMap.action_get_events("tactical_overlay_hold"):
			if ev is InputEventKey:
				var kev: InputEventKey = ev as InputEventKey
				if kev.physical_keycode == KEY_SPACE or kev.keycode == KEY_SPACE:
					has_space = true
		if not has_space:
			_errors.append("[Overlay] tactical_overlay_hold is not bound to KEY_SPACE")

	# Issue active orders to selected SQ-1 and unselected SQ-3, then enable Tactical Overlay.
	sector.select_squadron_by_click(1, false)
	CommandBus.issue_move_order(1, Vector2(-1200.0, 1600.0), 0.0)
	CommandBus.issue_move_order(3, Vector2(-1200.0, 2100.0), 0.0)
	sector.set_tactical_overlay_forced(true)

	var snap: Dictionary = sector.get_tactical_overlay_snapshot()
	if not bool(snap["active"]):
		_errors.append("[Overlay] Tactical overlay did not activate")
	var entries: Array = snap["entries"]
	var saw_selected_active: bool = false
	var saw_unselected_active: bool = false
	for e: Variant in entries:
		var d: Dictionary = e as Dictionary
		var ghosts: Array = d["ghosts"]
		var pts: PackedVector2Array = d["path_points"]
		if bool(d["selected"]) and bool(d["has_active_order"]) and not ghosts.is_empty() and pts.size() >= 2:
			saw_selected_active = true
		if (not bool(d["selected"])) and bool(d["has_active_order"]) and not ghosts.is_empty() and pts.size() >= 2:
			saw_unselected_active = true
	if not saw_selected_active or not saw_unselected_active:
		_errors.append("[Overlay] Overlay did not expose active paths/ghosts for both selected and unselected Squadrons")

	sector.set_tactical_overlay_forced(false)

	# Assert ALL HUD BaseButtons have focus_mode == Control.FOCUS_NONE!
	var bad_focus_buttons: Array[String] = []
	_collect_bad_focus_buttons(sector.tactical_hud.root_control, bad_focus_buttons)
	if not bad_focus_buttons.is_empty():
		_errors.append("[HUD Focus Guard] Buttons with non-NONE focus_mode: %s" % ", ".join(bad_focus_buttons))


func _collect_bad_focus_buttons(node: Node, out_bad: Array[String]) -> void:
	if node is BaseButton:
		var btn: BaseButton = node as BaseButton
		if btn.focus_mode != Control.FOCUS_NONE:
			out_bad.append(btn.name)
	for child: Node in node.get_children():
		_collect_bad_focus_buttons(child, out_bad)


func _test_3_three_phase_underpass_and_20pct_obstacle_cap(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	for grp: GroupAnchor in sector.group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()

	# 3a. Verify all 3 test ObstacleData resources enforce 20% speed cap and underpass_bypasses_penalty == false.
	for obs_name: String in ["ObstacleSquare", "ObstacleTriangle", "ObstacleCircle"]:
		var obs: SectorObstacle = sector.get_node(obs_name) as SectorObstacle
		if obs == null:
			_errors.append("[Underpass] Missing obstacle %s" % obs_name)
			continue
		if obs.underpass_bypasses_penalty():
			_errors.append("[Underpass] %s should have underpass_bypasses_penalty == false" % obs_name)
		if not is_equal_approx(obs.get_pass_speed_cap_ratio(), 0.20):
			_errors.append("[Underpass] %s pass_speed_cap_ratio expected 0.20, got %.2f" % [obs_name, obs.get_pass_speed_cap_ratio()])

	# 3b. 3-Phase Underpass under friendly stationary Squadron (1.0s Dive <=75%, Submerged 100%, 1.0s Climb <=75%).
	sq3.global_position = Vector2(2100.0, 2200.0)
	sq3.rotation = 0.0
	sq3._is_moving = false
	sq3._is_wheeling_in_place = false
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)

	sq1.global_position = Vector2(1500.0, 2200.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(1, Vector2(2800.0, 2200.0), 0.0)

	var saw_diving: bool = false
	var saw_lookahead_dive_before_hull: bool = false
	var saw_submerged: bool = false
	var saw_submerged_above_75pct: bool = false
	var saw_climbing: bool = false
	var exceeded_transition_cap: bool = false

	for _s: int in range(900):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		sq3._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			var phase: ShipUnit.UnderpassPhase = ship.get_underpass_phase()
			var max_spd: float = ship.ship_data.max_speed
			if phase == ShipUnit.UnderpassPhase.DIVING:
				saw_diving = true
				# Check if diving started before reaching hull_radius of any SQ-3 ship.
				var min_sq3_dist: float = INF
				for other: ShipUnit in sq3.ships:
					min_sq3_dist = minf(min_sq3_dist, ship.global_position.distance_to(other.global_position))
				if min_sq3_dist > ship.ship_data.hull_radius * 2.1:
					saw_lookahead_dive_before_hull = true
				if ship.get_underpass_blend() > 0.25 and ship.velocity.length() > max_spd * 0.75 + 2.5:
					exceeded_transition_cap = true
			elif phase == ShipUnit.UnderpassPhase.SUBMERGED:
				saw_submerged = true
				if ship.velocity.length() > max_spd * 0.76:
					saw_submerged_above_75pct = true
			elif phase == ShipUnit.UnderpassPhase.CLIMBING:
				saw_climbing = true
				if ship.get_underpass_blend() < 0.75 and ship.velocity.length() > max_spd * 0.75 + 2.5:
					exceeded_transition_cap = true
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)

	if not saw_diving or not saw_submerged or not saw_climbing:
		_errors.append("[3-Phase Underpass] Did not observe all 3 phases (dive=%s, sub=%s, climb=%s)" % [saw_diving, saw_submerged, saw_climbing])
	if not saw_lookahead_dive_before_hull:
		_errors.append("[3-Phase Underpass] Lookahead did not initiate DIVING before hull_radius")
	if exceeded_transition_cap:
		_errors.append("[3-Phase Underpass] Ship exceeded 75%% speed cap during DIVING/CLIMBING")
	if not saw_submerged_above_75pct:
		# Note: Squadron cruise is 80% max_speed (128 > 120 = 75%), so submerged ships cruising at 80% prove >75% (100% unlocked)!
		_errors.append("[3-Phase Underpass] Submerged ship did not unlock speed above 75%% under friendly ships")

	# 3c. Pass-Through ON -> 20% speed cap inside ObstacleCircle; Pass-Through OFF -> detour non-regression!
	var circle_obs: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	var start_obs: Vector2 = circle_obs.global_position + Vector2(-340.0, 0.0)
	var end_obs: Vector2 = circle_obs.global_position + Vector2(340.0, 0.0)

	CommandBus.issue_pass_through_order(3, true)
	sq3.global_position = start_obs
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	CommandBus.issue_move_order(3, end_obs, 0.0)

	var entered_circle: bool = false
	var exceeded_20pct: bool = false
	for _s: int in range(900):
		sector.rebuild_spatial_grid()
		sq3._physics_process(dt)
		for ship: ShipUnit in sq3.ships:
			ship._physics_process(dt)
			if circle_obs.is_point_inside(ship.global_position, -10.0):
				entered_circle = true
				if ship.velocity.length() > ship.ship_data.max_speed * 0.20 + 3.0:
					exceeded_20pct = true

	if not entered_circle:
		_errors.append("[Pass-Through ON] SQ-3 did not cut straight through passable ObstacleCircle")
	if exceeded_20pct:
		_errors.append("[Pass-Through ON] Ship exceeded 20%% speed cap inside non-bypass ObstacleCircle")

	# Pass-Through OFF -> path must detour cleanly around ObstacleCircle.
	CommandBus.issue_pass_through_order(3, false)
	sq3.global_position = start_obs
	sq3.rotation = 0.0
	sq3._broadcast_slots(Vector2.ZERO, 0.0, true)
	var detour_path: PackedVector2Array = sq3.sample_predicted_path(end_obs, 0.0, 36)
	var detour_cleared_center: bool = true
	for pt: Vector2 in detour_path:
		if circle_obs.is_point_inside(pt, 0.0):
			detour_cleared_center = false
	if not detour_cleared_center:
		_errors.append("[Pass-Through OFF Regression] Predicted path cut inside ObstacleCircle instead of detouring!")


func _test_4_group_port_starboard_ordering(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	var group_list: Array[SquadronAnchor] = [sq1, sq2, sq3]

	# Facing +X (0 rad): Port is -Y, Starboard is +Y -> SQ-3 (highest ID) must have smallest Y, SQ-1 largest Y, mean == 0.0!
	var lay_pos_x: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		group_list,
		Vector2(0.0, 0.0),
		0.0,
		120.0
	)
	var off_pos: Dictionary = lay_pos_x["local_offsets"]
	var y1: float = (off_pos[1] as Vector2).y
	var y2: float = (off_pos[2] as Vector2).y
	var y3: float = (off_pos[3] as Vector2).y
	if not (y3 < y2 and y2 < y1):
		_errors.append("[Port/Starboard +X] Expected SQ-3 < SQ-2 < SQ-1 along Y, got [%.1f, %.1f, %.1f]" % [y3, y2, y1])
	if absf((y1 + y2 + y3) / 3.0) > 0.05:
		_errors.append("[Port/Starboard +X] Offsets not symmetrically centered around 0.0 (mean=%.2f)" % ((y1 + y2 + y3) / 3.0))

	# Facing -X (PI rad): Port is +Y world, Starboard is -Y world -> SQ-3 world Y > SQ-2 world Y > SQ-1 world Y!
	var lay_neg_x: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		group_list,
		Vector2(-2500.0, -2500.0),
		PI,
		120.0
	)
	var world_neg: Dictionary = lay_neg_x["world_targets"]
	var wy1: float = (world_neg[1] as Vector2).y
	var wy2: float = (world_neg[2] as Vector2).y
	var wy3: float = (world_neg[3] as Vector2).y
	if not (wy3 > wy2 and wy2 > wy1):
		_errors.append("[Port/Starboard -X] Expected SQ-3 on Port (+Y world) when facing -X, got [%.1f, %.1f, %.1f]" % [wy3, wy2, wy1])


func _test_5_flagship_locked_facing_and_moving_swap(sector: BattleSector) -> void:
	var dt: float = 1.0 / 60.0
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	sq2.global_position = Vector2(-2400.0, -1400.0)
	sq2.rotation = 0.0
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	sq2.is_swapping_flagship = false
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)

	# 5a. Stationary FRONT -> REAR: verify formation_reference_facing lock activates & non-flagships hold heading.
	var ref_angle: float = sq2.flagship.rotation
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	if not sq2.is_swapping_flagship:
		_errors.append("[Flagship Swap] is_swapping_flagship did not activate on FRONT->REAR")

	# Tilt Flagship temporarily to ensure non-flagships do NOT follow its nose during swap!
	sq2.flagship.rotation = deg_to_rad(80.0)
	for _s: int in range(30):
		sq2._physics_process(dt)
		for ship: ShipUnit in sq2.ships:
			ship._physics_process(dt)
	for ship: ShipUnit in sq2.ships:
		if ship == sq2.flagship:
			continue
		if absf(angle_difference(ship.rotation, ref_angle)) > deg_to_rad(25.0):
			# Only ships far enough to burn engines might turn to travel, stationary non-swapped ships MUST hold ref_angle.
			if ship.global_position.distance_to(ship.target_slot_pos) < 30.0:
				_errors.append("[Flagship Swap] Stationary non-flagship rotated instead of holding formation_reference_facing")
				break

	# 5b. Issuing a new Move order immediately releases the facing lock.
	CommandBus.issue_move_order(2, Vector2(-1200.0, -1400.0), 0.0)
	if sq2.is_swapping_flagship:
		_errors.append("[Flagship Swap] New Move order did not immediately release is_swapping_flagship lock")

	# 5c. Moving REAR -> FRONT slows Squadron temporarily (~38%) while Flagship advances without spinning.
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.FRONT)
	if not sq2.is_swapping_flagship or sq2.flagship_swap_direction != 1:
		_errors.append("[Flagship Swap] Moving REAR->FRONT did not set flagship_swap_direction = +1")
	var slow_ceiling: float = sq2.get_squadron_cruise_speed_ceiling()
	if slow_ceiling > sq2.get_squadron_current_max_speed() * 0.42:
		_errors.append("[Flagship Swap] Moving REAR->FRONT did not temporarily slow Squadron cruise (%.1f)" % slow_ceiling)


func _test_6_doctrines_dispersed_interval_composition(sector: BattleSector) -> void:
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)

	# 6a. Default Interval is STANDARD (1.6x).
	if sq1.current_interval != CommandBus.IntervalType.STANDARD:
		_errors.append("[Doctrine] Default interval expected STANDARD, got %d" % sq1.current_interval)
	if not is_equal_approx(sq1.get_interval_multiplier(CommandBus.IntervalType.STANDARD), 1.6):
		_errors.append("[Doctrine] STANDARD interval multiplier expected 1.6")

	# 6b. DISPERSED keeps pairwise spacing >= avoidance_radius * 1.35 even with CLOSE interval.
	CommandBus.issue_interval_order(1, CommandBus.IntervalType.CLOSE)
	CommandBus.issue_formation_order(1, CommandBus.FormationType.DISPERSED)
	var disp_offsets: Array[Vector2] = sq1.compute_formation_offsets(
		sq1.ships.size(),
		CommandBus.FormationType.DISPERSED,
		sq1.rank_count,
		CommandBus.IntervalType.CLOSE
	)
	var min_required: float = sq1._get_max_avoidance_radius() * 1.35
	for i: int in range(disp_offsets.size()):
		for j: int in range(i + 1, disp_offsets.size()):
			var d: float = disp_offsets[i].distance_to(disp_offsets[j])
			if d < min_required - 0.5:
				_errors.append("[Doctrine] DISPERSED spacing %.1f < 1.35 * avoidance_radius (%.1f)" % [d, min_required])
				break

	# RANKS disabled when DISPERSED.
	var rank_before: int = sq1.rank_count
	CommandBus.issue_rank_order(1, 1)
	if sq1.rank_count != rank_before:
		_errors.append("[Doctrine] RANKS changed while DISPERSED was active")

	# Restore LINE + STANDARD on SQ-1.
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE)
	CommandBus.issue_interval_order(1, CommandBus.IntervalType.STANDARD)

	# 6c. FlagshipPosition = REAR overrides CAPITAL_LEAD for Battleship Flagship in SQ-2.
	CommandBus.issue_stop_order(2)
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CAPITAL_LEAD)
	var fs_slot_idx: int = sq2.get_assigned_slot_index(sq2.ships.find(sq2.flagship))
	var rear_slot_idx: int = sq2._find_flagship_target_slot_index(CommandBus.FlagshipPosition.REAR)
	if fs_slot_idx != rear_slot_idx:
		_errors.append("[Composition] FlagshipPosition=REAR did not override CAPITAL_LEAD for Battleship Flagship")

	# 6d. CRUISER_LEAD places Cruisers ahead of Destroyers, and Destroyers ahead of any non-flagship Battleships.
	sector.apply_squadron_roster(2, 3, 2, 2) # 2 Battleships (1 Flagship), 2 Cruisers, 3 Destroyers
	CommandBus.issue_formation_order(2, CommandBus.FormationType.COLUMN)
	CommandBus.issue_flagship_pos_order(2, CommandBus.FlagshipPosition.REAR)
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CRUISER_LEAD)
	var max_cruiser_x: float = -INF
	var min_cruiser_x: float = INF
	var max_dd_x: float = -INF
	var non_fs_bb_x: float = INF
	for i: int in range(sq2.ships.size()):
		var sh: ShipUnit = sq2.ships[i]
		if sh == sq2.flagship:
			continue
		var slot_x: float = sq2._local_slot_offsets[sq2.get_assigned_slot_index(i)].x
		if sh.ship_data.ship_size_tier == 2:
			max_cruiser_x = maxf(max_cruiser_x, slot_x)
			min_cruiser_x = minf(min_cruiser_x, slot_x)
		elif sh.ship_data.ship_size_tier == 1:
			max_dd_x = maxf(max_dd_x, slot_x)
		elif sh.ship_data.ship_size_tier == 3:
			non_fs_bb_x = minf(non_fs_bb_x, slot_x)
	if not (min_cruiser_x >= max_dd_x - 1.0 and max_dd_x >= non_fs_bb_x - 1.0):
		_errors.append("[Composition] CRUISER_LEAD ordering failed (cruiser_min_x=%.1f, dd_max_x=%.1f, bb_x=%.1f)" % [min_cruiser_x, max_dd_x, non_fs_bb_x])

	# 6e. Stationary Partial Movement Rule: re-issuing CRUISER_LEAD when stationary keeps ships in place.
	sq2._broadcast_slots(Vector2.ZERO, 0.0, true)
	var before_slots: Array[int] = []
	for i: int in range(sq2.ships.size()):
		before_slots.append(sq2.get_assigned_slot_index(i))
	CommandBus.issue_composition_order(2, CommandBus.CompositionType.CRUISER_LEAD)
	for i: int in range(sq2.ships.size()):
		if sq2.get_assigned_slot_index(i) != before_slots[i]:
			_errors.append("[Composition] Stationary ship changed valid slot unexpectedly")
			break


func _test_7_hud_hotkeys_stop_arrow_pad_and_reverse(sector: BattleSector) -> void:
	var hud: TacticalHUD = sector.tactical_hud
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var dt: float = 1.0 / 60.0

	# 7a. Navigation Bar scale is 0.85 and Sub-Menus open/close cleanly.
	if not is_equal_approx(hud.nav_bar_panel.scale.x, 0.85) or not is_equal_approx(hud.nav_bar_panel.scale.y, 0.85):
		_errors.append("[HUD] NavBarPanel scale expected 0.85, got %s" % hud.nav_bar_panel.scale)

	hud.toggle_submenu("formation", hud.formation_button)
	if hud.get_open_submenu_id() != "formation" or not hud.submenu_panel.visible:
		_errors.append("[HUD] Formation Sub-Menu failed to open")
	hud.toggle_submenu("interval", hud.interval_button)
	if hud.get_open_submenu_id() != "interval":
		_errors.append("[HUD] Opening Interval Sub-Menu did not switch from Formation")
	hud.close_all_submenus()
	if hud.submenu_panel.visible or hud.get_open_submenu_id() != "":
		_errors.append("[HUD] close_all_submenus did not dismiss active Sub-Menu")

	# 7b. Hotkeys 1-0, Ctrl+1 custom Group override, Alt+1 restore default SQ-1.
	sector.select_squadron_by_click(2, false)
	sector.select_squadron_by_click(3, true) # Selected [2, 3]
	sector.handle_number_hotkey(1, true, false, false) # Ctrl+1 binds [2, 3]
	sector.select_squadron_by_click(1, false)
	sector.handle_number_hotkey(1, false, false, false) # Key 1 should now select [2, 3]!
	if sector.selected_squadron_ids != [2, 3]:
		_errors.append("[Hotkeys] Ctrl+1 custom binding failed, key 1 selected %s" % [sector.selected_squadron_ids])

	sector.handle_number_hotkey(1, false, true, false) # Alt+1 clears binding
	sector.handle_number_hotkey(1, false, false, false) # Key 1 should now select [1]!
	if sector.selected_squadron_ids != [1]:
		_errors.append("[Hotkeys] Alt+1 unbind failed, key 1 selected %s" % [sector.selected_squadron_ids])

	# 7c. STOP command cancels active movement and reforms around Flagship.
	CommandBus.issue_move_order(1, Vector2(3000.0, 3000.0), 0.0)
	hud.click_stop()
	if sq1.has_active_order():
		_errors.append("[STOP] Squadron still had active order after STOP")

	# 7d. Arrow Pad nudge & rotate dispatch cleanly via CommandBus.
	var before_nudge: Vector2 = sq1.global_position
	hud.click_nudge_advance()
	if sq1.global_position.distance_to(before_nudge) < 10.0:
		_errors.append("[Arrow Pad] Advance nudge did not move Squadron anchor")

	var before_rot: float = sq1.get_final_order_facing()
	hud.click_rotate_starboard()
	if absf(angle_difference(before_rot, sq1.get_final_order_facing())) < deg_to_rad(10.0):
		_errors.append("[Arrow Pad] Rotate Starboard did not change target facing")

	# 7e. Speed +/- buttons & LOCK FACING reverse (<= 50% speed without nose reversal).
	hud.click_speed_dec()
	if not is_equal_approx(sq1.speed_limit_ratio, 0.75):
		_errors.append("[Speed] Speed decrement expected 0.75, got %.2f" % sq1.speed_limit_ratio)
	hud.click_speed_inc()
	if not is_equal_approx(sq1.speed_limit_ratio, 1.0):
		_errors.append("[Speed] Speed increment expected 1.0, got %.2f" % sq1.speed_limit_ratio)

	sq1.global_position = Vector2(-1500.0, -2400.0)
	sq1.rotation = 0.0
	sq1._broadcast_slots(Vector2.ZERO, 0.0, true)
	hud.click_lock_facing_toggle()
	if not sq1.lock_facing:
		_errors.append("[Lock Facing] Toggle ON failed")

	# Order behind SQ-1 (-X) while locked facing East (0 rad).
	CommandBus.issue_move_order(1, Vector2(-2200.0, -2400.0), PI)
	var peak_rev_speed: float = 0.0
	var max_nose_drift_deg: float = 0.0
	for _s: int in range(180):
		sector.rebuild_spatial_grid()
		sq1._physics_process(dt)
		for ship: ShipUnit in sq1.ships:
			ship._physics_process(dt)
			peak_rev_speed = maxf(peak_rev_speed, ship.velocity.length())
			max_nose_drift_deg = maxf(max_nose_drift_deg, rad_to_deg(absf(angle_difference(ship.rotation, 0.0))))

	var allowed_rev: float = sq1.ships[0].ship_data.max_speed * sq1.ships[0].ship_data.reverse_speed_ratio
	if peak_rev_speed > allowed_rev + 3.0:
		_errors.append("[Lock Facing Reverse] Ship exceeded 50%% reverse speed cap (%.1f > %.1f)" % [peak_rev_speed, allowed_rev])
	if max_nose_drift_deg > 10.0:
		_errors.append("[Lock Facing Reverse] Ship rotated nose %.1f deg instead of holding locked heading" % max_nose_drift_deg)


func _finish() -> void:
	if _errors.is_empty():
		print("VERIFICATION_M1_7B_PASSED: All 7 Milestone 1.7b verification suites succeeded!")
		get_tree().quit(0)
	else:
		for err: String in _errors:
			printerr("VERIFICATION_M1_7B_FAILED: ", err)
		get_tree().quit(1)
