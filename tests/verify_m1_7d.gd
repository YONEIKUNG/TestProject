extends Node

## Milestone 1.7d Automated Headless Verification Suite:
## 1. Dynamic Interval Baseline, Strict Monotonic Ordering & Controlled Step-and-Wait
## 2. Clean Unselected Visuals (hidden highlights/anchors/waypoints when unselected & Spacebar up; Flagship visible)
## 3. SimulationClock (Pause 0x / 1x / 3x, Engine.time_scale==1.0, P hotkey resume, Co-op vote hooks, FOCUS_NONE)
## 4. Total War / RTS Controls (Alt+Left-Drag pure translation & RC cancel, Shift+RC waypoint queue & Pass-Through freeze, Backspace stop)
## 5. Unit Profile Panel & HOI4 StatModifierPipeline (+ traverse_speed min)
## 6. Non-Regression & Clean BattleSector.tscn Boot

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7d Headless Verification Start ===")
	await get_tree().process_frame

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_dynamic_interval_and_step_and_wait()
	await _test_2_clean_unselected_visuals()
	await _test_3_simulation_clock_and_coop_votes()
	await _test_4_rts_controls_alt_drag_waypoints_backspace()
	await _test_5_unit_profile_and_stat_pipeline()
	await _test_6_non_regression_and_clean_boot()

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7d TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7d VERIFICATION FAILED (%d failures) ===" % _failures.size())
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


func _assert_strict_monotonic_intervals(sq: SquadronAnchor, label: String) -> void:
	var s_close: float = sq.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	var s_compact: float = sq.get_interval_spacing(CommandBus.IntervalType.COMPACT)
	var s_std: float = sq.get_interval_spacing(CommandBus.IntervalType.STANDARD)
	var s_loose: float = sq.get_interval_spacing(CommandBus.IntervalType.LOOSE)
	var s_indep: float = sq.get_interval_spacing(CommandBus.IntervalType.INDEPENDENT)
	_check(
		s_close < s_compact and s_compact < s_std and s_std < s_loose and s_loose < s_indep,
		"%s: strict monotonic ordering violated (%.1f, %.1f, %.1f, %.1f, %.1f)" % [label, s_close, s_compact, s_std, s_loose, s_indep]
	)


## TEST 1: Dynamic Interval Baseline & Controlled Step-and-Wait
func _test_1_dynamic_interval_and_step_and_wait() -> void:
	print("--- Test 1: Dynamic Interval Baseline & Controlled Step-and-Wait ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2600.0 + float(existing.squadron_id) * 600.0, -2200.0)
		_snap_squadron_to_slots(existing)

	var sq_mixed: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(0.0, -1000.0))
	var sq_dd: SquadronAnchor = sector.add_sandbox_squadron(5, 0, 0, Vector2(900.0, -1000.0))
	_check(sq_mixed != null and sq_dd != null, "T1: failed to spawn test squadrons")
	if sq_mixed == null or sq_dd == null:
		await _cleanup_sector(sector)
		return

	# 1a. Strict monotonic ordering on BOTH squadrons + mixed BB+DD CLOSE > all-DD CLOSE.
	_assert_strict_monotonic_intervals(sq_mixed, "T1a-mixed")
	_assert_strict_monotonic_intervals(sq_dd, "T1a-dd")
	var close_mixed: float = sq_mixed.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	var close_dd: float = sq_dd.get_interval_spacing(CommandBus.IntervalType.CLOSE)
	_check(close_mixed > close_dd + 20.0, "T1a: mixed BB+DD CLOSE baseline (%.1f) must exceed all-DD CLOSE baseline (%.1f)" % [close_mixed, close_dd])

	# 1b. Obstacle underpass & inter-squadron underpass for > 4.0s must NEVER increase close_spacing_shift.
	var sq_obs: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 0, Vector2(260.0, -320.0))
	_snap_squadron_to_slots(sq_obs)
	CommandBus.issue_pass_through_order(sq_obs.squadron_id, true)
	CommandBus.issue_move_order(sq_obs.squadron_id, Vector2(860.0, -320.0), 0.0)
	_step_sector(sector, 4.5)
	_check(is_zero_approx(sq_obs.close_spacing_shift), "T1b: obstacle underpass must NEVER increase close_spacing_shift (got %.2f)" % sq_obs.close_spacing_shift)

	var sq_cross_a: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(-240.0, -1500.0))
	var sq_cross_b: SquadronAnchor = sector.add_sandbox_squadron(3, 0, 0, Vector2(0.0, -1500.0))
	_snap_squadron_to_slots(sq_cross_a)
	_snap_squadron_to_slots(sq_cross_b)
	sector.rebuild_spatial_grid()
	CommandBus.issue_move_order(sq_cross_a.squadron_id, Vector2(260.0, -1500.0), 0.0)
	_step_sector(sector, 4.2)
	_check(is_zero_approx(sq_cross_a.close_spacing_shift) and is_zero_approx(sq_cross_b.close_spacing_shift), "T1b: inter-squadron pass must NEVER increase close_spacing_shift")

	# 1c. Controlled Step-and-Wait: trigger tight crowding after CLOSE Interval change ->
	#     discrete +16px shift then WAIT >= 2.5s before re-checking (preserving monotonic order).
	sq_mixed.slot_spacing = 90.0
	CommandBus.issue_interval_order(sq_mixed.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq_mixed)
	# Nudge one adjacent Destroyer 16px inward inside Battleship avoidance_radius (102px) while staying near its slot (<= 40px).
	for ship: ShipUnit in sq_mixed.ships:
		if ship != sq_mixed.flagship and ship.global_position.distance_to(sq_mixed.flagship.global_position) < 130.0:
			var inward: Vector2 = (sq_mixed.flagship.global_position - ship.global_position).normalized()
			ship.global_position += inward * 16.0
			break
	sector.rebuild_spatial_grid()

	# Step 0.6s -> should apply AT MOST 1 discrete shift (+16px), NOT expand every frame!
	_step_sector(sector, 0.6)
	var shift_after_first: float = sq_mixed.close_spacing_shift
	_check(is_equal_approx(shift_after_first, sq_mixed.anti_crowding_step_px), "T1c: expected exactly 1 discrete shift (%.1f px), got %.1f px" % [sq_mixed.anti_crowding_step_px, shift_after_first])

	# Step another 1.5s (total 2.1s < 2.5s wait cooldown) -> MUST STILL be waiting, ZERO additional shift!
	_step_sector(sector, 1.5)
	_check(is_equal_approx(sq_mixed.close_spacing_shift, shift_after_first), "T1c: Step-and-Wait MUST wait >= 2.5s before re-checking (shifted early to %.1f)" % sq_mixed.close_spacing_shift)
	_assert_strict_monotonic_intervals(sq_mixed, "T1c-after-shift")

	await _cleanup_sector(sector)


## TEST 2: Clean Unselected Visuals
func _test_2_clean_unselected_visuals() -> void:
	print("--- Test 2: Clean Unselected Visuals ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	sector.select_squadron_by_click(1, false)
	sector.set_tactical_overlay_forced(false)
	await get_tree().process_frame

	_check(sq1.is_selected and sq1.is_ghost_anchor_visible(), "T2: selected SQ-1 must show Ghost Anchor & highlights")
	_check(not sq2.is_selected and not sq2.is_ghost_anchor_visible(), "T2: unselected SQ-2 must HIDE Ghost Anchor & slot markers when Spacebar is up")
	_check(not sector.is_squadron_decorations_visible(sq2), "T2: unselected SQ-2 decorations/waypoints must be hidden")
	_check(sq2.flagship != null and sq2.flagship.is_flagship and sq2.flagship.visible, "T2: unselected SQ-2 must keep Flagship marking visible")
	_check(not sq2.flagship.is_squadron_selected, "T2: unselected SQ-2 ships must hide cyan selection ring")

	# Holding Spacebar reveals unselected decorations & Ghost Anchors.
	sector.set_tactical_overlay_forced(true)
	_check(sq2.is_ghost_anchor_visible() and sector.is_squadron_decorations_visible(sq2), "T2: holding Spacebar must reveal unselected Ghost Anchors & Waypoints")
	sector.set_tactical_overlay_forced(false)
	_check(not sq2.is_ghost_anchor_visible(), "T2: releasing Spacebar must re-hide unselected Ghost Anchors")

	# Selecting SQ-2 reveals its Ghost Anchor & highlights.
	sector.select_squadron_by_click(2, false)
	_check(sq2.is_ghost_anchor_visible() and not sq1.is_ghost_anchor_visible(), "T2: switching selection must show SQ-2 and hide SQ-1 decorations")

	await _cleanup_sector(sector)


## TEST 3: SimulationClock, Time Buttons, P Hotkey & Co-op Vote Hooks
func _test_3_simulation_clock_and_coop_votes() -> void:
	print("--- Test 3: SimulationClock, Time Controls & Co-op Votes ---")
	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)

	# Verify all 3 Time Control buttons have FOCUS_NONE.
	_check(hud.time_pause_button.focus_mode == Control.FOCUS_NONE, "T3: TimePauseButton must have FOCUS_NONE")
	_check(hud.time_normal_button.focus_mode == Control.FOCUS_NONE, "T3: TimeNormalButton must have FOCUS_NONE")
	_check(hud.time_fast_button.focus_mode == Control.FOCUS_NONE, "T3: TimeFastButton must have FOCUS_NONE")

	# Order SQ-3 to move, then Pause -> positions stay frozen while Engine.time_scale == 1.0!
	CommandBus.issue_move_order(sq3.squadron_id, sq3.global_position + Vector2(400.0, 0.0), 0.0)
	hud.click_time_pause()
	_check(SimulationClock.is_paused(), "T3: Pause button must set SimulationClock paused (0x)")
	_check(is_equal_approx(Engine.time_scale, 1.0), "T3: Engine.time_scale MUST remain 1.0 while paused")
	_check(is_zero_approx(SimulationClock.get_sim_delta(STEP_DT)), "T3: sim_delta must be 0.0 while paused")

	var frozen_anchor_pos: Vector2 = sq3.global_position
	var frozen_ship_pos: Vector2 = sq3.flagship.global_position
	_step_sector(sector, 1.0)
	_check(sq3.global_position.distance_to(frozen_anchor_pos) < 0.001, "T3: SquadronAnchor must not move while paused")
	_check(sq3.flagship.global_position.distance_to(frozen_ship_pos) < 0.001, "T3: ShipUnit must not move while paused")

	# Switch to 3x, press P (toggle_pause) to pause, press P again -> MUST restore 3x (not 1x)!
	hud.click_time_fast()
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: Fast button must set 3x")
	_check(is_equal_approx(SimulationClock.get_sim_delta(STEP_DT), STEP_DT * 3.0), "T3: 3x sim_delta must equal 3 * raw_delta")
	_step_sector(sector, 0.5)
	_check(sq3.global_position.distance_to(frozen_anchor_pos) > 30.0, "T3: Squadron must advance rapidly at 3x")

	var p_ev: InputEventKey = InputEventKey.new()
	p_ev.keycode = KEY_P
	p_ev.physical_keycode = KEY_P
	p_ev.pressed = true
	sector._unhandled_input(p_ev)
	_check(SimulationClock.is_paused(), "T3: pressing P must pause from 3x")
	sector._unhandled_input(p_ev)
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: pressing P again must restore 3x (got %.1f)" % SimulationClock.current_time_scale)

	# Co-op Host Authority + Unanimous Non-Host Override hooks.
	SimulationClock.reset_coop_state()
	SimulationClock.host_peer_id = 1
	SimulationClock.connected_non_host_peers = [2, 3]
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	# Peer 2 votes Pause -> 1/2 votes, speed stays 1x.
	SimulationClock.request_time_scale(2, SimulationClock.SPEED_PAUSE)
	_check(SimulationClock.get_vote_count(SimulationClock.SPEED_PAUSE) == 1, "T3: 1st non-host vote should record 1/2")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_NORMAL), "T3: single non-host vote must NOT change speed yet")

	# Peer 3 matches vote -> 2/2 unanimous override applies Pause automatically!
	SimulationClock.request_time_scale(3, SimulationClock.SPEED_PAUSE)
	_check(SimulationClock.is_paused(), "T3: unanimous non-host vote (2/2) must trigger override automatically")

	# Host call overrides immediately!
	SimulationClock.request_time_scale(1, SimulationClock.SPEED_FAST)
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T3: Host request must override immediately")

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	await _cleanup_sector(sector)


## TEST 4: Total War / RTS Controls (Alt+Left-Drag, Shift+Right-Click Queue, Backspace)
func _test_4_rts_controls_alt_drag_waypoints_backspace() -> void:
	print("--- Test 4: RTS Controls (Alt+Left-Drag, Shift+RC Queue, Backspace) ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	sq3.global_position = Vector2(-1200.0, 900.0)
	sq3.rotation = deg_to_rad(35.0)
	_snap_squadron_to_slots(sq3)
	sector.select_squadron_by_click(3, false)

	# 4a. Alt + Left-Drag Pure Translation (including Right-Click cancel test first!).
	var start_pos: Vector2 = sq3.global_position
	var start_rot: float = sq3.rotation
	sector.begin_formation_drag_at(start_pos)
	sector.update_formation_drag_at(start_pos + Vector2(260.0, -140.0))
	_check(sector.is_formation_dragging(), "T4a: FORMATION_DRAG should be active")
	sector.cancel_formation_drag()
	_check(not sector.is_formation_dragging() and not sq3.has_active_order(), "T4a: Right-Click cancel mid-drag must cancel cleanly with zero orders")

	# Commit Pure Translation drag (simulating Alt released mid-drag before Left-Mouse release).
	sector.begin_formation_drag_at(start_pos)
	sector.update_formation_drag_at(start_pos + Vector2(240.0, -120.0))
	var committed: bool = sector.commit_formation_drag(false)
	_check(committed, "T4a: committing Alt+Left-Drag must issue Pure Translation order")
	_check(sq3.get_final_order_pos().distance_to(start_pos + Vector2(240.0, -120.0)) < 2.0, "T4a: translated destination must match exact drag delta")
	_check(absf(angle_difference(sq3.get_final_order_facing(), start_rot)) <= deg_to_rad(1.0), "T4a: Pure Translation MUST preserve exact current facing")

	# 4b. Shift + Right-Click Waypoint Queueing + Pass-Through toggle MUST NOT recalculate queued path!
	CommandBus.issue_stop_order(sq3.squadron_id)
	sq3.global_position = Vector2(180.0, -320.0)
	sq3.rotation = 0.0
	_snap_squadron_to_slots(sq3)
	CommandBus.issue_pass_through_order(sq3.squadron_id, false)

	var wp1: Vector2 = Vector2(240.0, -320.0) # Short leg 1
	var wp2: Vector2 = Vector2(880.0, -320.0) # Leg 2 crosses ObstacleSquare (560, -320) -> planned with detour!
	sector.handle_right_click_order(wp1, wp1, false)
	sector.handle_right_click_order(wp2, wp2, true) # Shift-queued waypoint 2!
	_check(sq3.get_queued_waypoints().size() == 1, "T4b: Shift+Right-Click must append waypoint 2 to queue")

	var queued_pts_before: Array = (sq3.get_queued_waypoints()[0]["path_points"] as Array).duplicate()
	var obs_sq: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle
	var max_dev_before: float = 0.0
	for item: Variant in queued_pts_before:
		max_dev_before = maxf(max_dev_before, absf((item as Vector2).y - obs_sq.global_position.y))
	_check(max_dev_before > 45.0, "T4b: queued leg 2 planned with Pass-Through OFF should detour around ObstacleSquare (dev=%.1f)" % max_dev_before)

	# Toggle Pass-Through ON mid-transit -> queued waypoint 2 MUST NOT be recalculated!
	CommandBus.issue_pass_through_order(sq3.squadron_id, true)
	var queued_pts_after: Array = sq3.get_queued_waypoints()[0]["path_points"] as Array
	var unchanged_queue: bool = (queued_pts_before.size() == queued_pts_after.size())
	if unchanged_queue:
		for i: int in range(queued_pts_before.size()):
			if (queued_pts_before[i] as Vector2).distance_to(queued_pts_after[i] as Vector2) > 0.01:
				unchanged_queue = false
				break
	_check(unchanged_queue, "T4b: toggling Pass-Through mid-transit MUST NOT recalculate already-queued waypoints")

	# Simulate forward: SQ-3 completes wp1, pops wp2, and advances past wp1 toward wp2!
	_step_sector(sector, 3.5)
	_check(sq3.get_queued_waypoints().is_empty(), "T4b: SQ-3 must advance cleanly from wp1 into wp2")
	_check(sq3.global_position.x > wp1.x + 80.0, "T4b: SQ-3 must progress toward wp2 after finishing wp1")

	# 4c. Backspace immediately halts active movement AND clears queued waypoints.
	sector.handle_right_click_order(Vector2(1100.0, -320.0), Vector2(1100.0, -320.0), true)
	_check(sq3.get_queued_waypoints().size() >= 1, "T4c: queued waypoint expected before Backspace")
	var bs_ev: InputEventKey = InputEventKey.new()
	bs_ev.keycode = KEY_BACKSPACE
	bs_ev.physical_keycode = KEY_BACKSPACE
	bs_ev.pressed = true
	sector._unhandled_input(bs_ev)
	_check(not sq3.has_active_order() and sq3.get_queued_waypoints().is_empty(), "T4c: Backspace must stop movement AND clear all queued waypoints")

	await _cleanup_sector(sector)


## TEST 5: Unit Profile Panel & HOI4 StatModifierPipeline
func _test_5_unit_profile_and_stat_pipeline() -> void:
	print("--- Test 5: Unit Profile Panel & HOI4 StatModifierPipeline ---")
	# 5a. StatModifierPipeline math: ((100 + 20) * (1.0 + 0.25 - 0.10)) * 0.5 = 120 * 1.15 * 0.5 = 69.0
	var mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("eng", "Engine Upgrade", StatModifierPipeline.OpType.FLAT, 20.0),
		StatModifierPipeline.make_entry("doc", "Fleet Doctrine", StatModifierPipeline.OpType.ADD_PCT, 0.25),
		StatModifierPipeline.make_entry("dmg", "Minor Drag", StatModifierPipeline.OpType.ADD_PCT, -0.10),
		StatModifierPipeline.make_entry("neb", "Ion Nebula", StatModifierPipeline.OpType.MULT, 0.50),
	]
	var eval_res: float = StatModifierPipeline.evaluate(100.0, mods, 10.0, 200.0)
	_check(is_equal_approx(eval_res, 69.0), "T5a: StatModifierPipeline expected 69.0, got %.3f" % eval_res)

	# Clamping & 0.1 additive floor check: base=100, add_pct=-2.0 -> 100 * max(0.1, -1.0) = 10.0, clamped [15, 50] -> 15.0.
	var floor_mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("sev", "Severe Penalty", StatModifierPipeline.OpType.ADD_PCT, -2.0),
	]
	var floor_res: float = StatModifierPipeline.evaluate(100.0, floor_mods, 15.0, 50.0)
	_check(is_equal_approx(floor_res, 15.0), "T5a: StatModifierPipeline floor+clamp expected 15.0, got %.3f" % floor_res)

	# 5b. Single Squadron & Group Unit Profile Panel + traverse_speed (min of alive ships).
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2) # Mixed BB (220) + CA (300) + DD (380)

	var sq2_sum: Dictionary = sq2.get_combat_summary()
	_check(is_equal_approx(float(sq2_sum["traverse_speed"]), 220.0), "T5b: mixed SQ-2 traverse_speed must be min (220.0), got %.1f" % float(sq2_sum["traverse_speed"]))
	_check(int(sq2_sum["total_ships"]) == sq2.get_alive_ship_count(), "T5b: total_ships must match alive count")

	sector.select_squadron_by_click(1, false)
	hud.refresh_all()
	_check(hud.unit_profile_panel.visible, "T5b: Unit Profile Panel must be visible when SQ-1 is selected")
	_check(hud.profile_header_label.text == "SQ-1", "T5b: expected header 'SQ-1', got '%s'" % hud.profile_header_label.text)
	_check(hud.profile_speed_label.text.begins_with("AVG SPEED:"), "T5b: expected numeric AVG SPEED readout")
	_check(hud.profile_roster_label.text.contains("Cruiser:"), "T5b: SQ-1 roster readout should list Cruiser count")

	# Multi-Squadron Group selection (SQ-1 + SQ-2).
	sector.select_squadron_by_click(2, true)
	hud.refresh_all()
	_check(hud.profile_header_label.text == "GROUP (2 SQs)", "T5b: expected 'GROUP (2 SQs)', got '%s'" % hud.profile_header_label.text)
	_check(hud.profile_roster_label.text.contains("Battleship:") and hud.profile_roster_label.text.contains("Destroyer:"), "T5b: Group profile should aggregate all ship classes")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean BattleSector Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6: NavBarPanel elevated bottom margin must remain -56.0")
	_check(is_equal_approx(hud.unit_profile_panel.offset_bottom, -56.0), "T6: UnitProfilePanel bottom margin must align at -56.0")
	_check(not hud.future_combat_metrics_container.visible, "T6: Future M2 metrics placeholder must stay invisible")
	_check(sector.get_dummy_targets().size() >= 1, "T6: DummyTarget must remain present in BattleSector.tscn")

	# Step 15 clean frames and tear down cleanly.
	_step_sector(sector, 15.0 * STEP_DT)
	await _cleanup_sector(sector)
