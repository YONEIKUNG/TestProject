extends Node

## Headless behavioral verification suite for Milestone 1.5.
## Tests:
## 1. InputMap actions (+ / -, Numpad +/-) & CommandBus signals
## 2. 12-ship default startup & auto rank_count = 2
## 3. Multi-Rank geometry test (rank_count 1 -> 2 -> 3 across LINE_ABREAST, LINE_AHEAD, WEDGE)
## 4. 180-degree Flip Test (zero crossing paths + in-place turn without overlapping)
## 5. Curved Wheeling & Cohesion Test (smooth Bezier curve, no ship overlap > hull_radius * 1.5, clean convergence)

func _ready() -> void:
	var errors: Array[String] = []

	# 1. Verify InputMap actions
	var expected_actions: Array[String] = [
		"cam_up", "cam_down", "cam_left", "cam_right",
		"zoom_in", "zoom_out",
		"formation_line", "formation_column", "formation_wedge",
		"formation_rank_inc", "formation_rank_dec",
	]
	for action: String in expected_actions:
		if not InputMap.has_action(action):
			errors.append("Missing InputMap action: %s" % action)
		elif InputMap.action_get_events(action).is_empty():
			errors.append("InputMap action has no events: %s" % action)

	# 2. Verify CommandBus signals
	if not CommandBus.has_signal("squadron_move_ordered"):
		errors.append("CommandBus missing signal squadron_move_ordered")
	if not CommandBus.has_signal("squadron_formation_ordered"):
		errors.append("CommandBus missing signal squadron_formation_ordered")
	if not CommandBus.has_signal("squadron_rank_ordered"):
		errors.append("CommandBus missing signal squadron_rank_ordered")

	# 3. Instantiate BattleSector.tscn
	var sector_scene: PackedScene = load("res://scenes/sector/BattleSector.tscn") as PackedScene
	if sector_scene == null:
		errors.append("Failed to load res://scenes/sector/BattleSector.tscn")
		_finish(errors)
		return

	var sector: BattleSector = sector_scene.instantiate() as BattleSector
	if sector == null:
		errors.append("BattleSector root is not BattleSector")
		_finish(errors)
		return

	add_child(sector)

	var anchor: SquadronAnchor = sector.squadron_anchor
	if anchor == null:
		errors.append("SquadronAnchor not found on BattleSector")
		_finish(errors)
		return

	if anchor.ships.size() != 12:
		errors.append("Expected 12 ships in BattleSector, got %d" % anchor.ships.size())
	if anchor.rank_count != 2:
		errors.append("Expected auto rank_count = 2 for 12 ships, got %d" % anchor.rank_count)

	# 4. Multi-Rank Geometry Test (rank_count 1 -> 2 -> 3 for all 3 formations)
	_test_multi_rank_geometry(anchor, errors)

	# Reset to 2-rank LINE_ABREAST facing East (0 rad)
	CommandBus.issue_formation_order(0, CommandBus.FormationType.LINE_ABREAST)
	while anchor.rank_count > 2:
		CommandBus.issue_rank_order(0, -1)
	while anchor.rank_count < 2:
		CommandBus.issue_rank_order(0, 1)
	var dt: float = 1.0 / 60.0
	_step_simulation(anchor, 15.0, dt, errors, "SetupReset", false)

	# 5. 180-Degree Flip Test (zero crossing paths + clean convergence)
	_test_180_flip(anchor, dt, errors)

	# 6. Wheeling & Cohesion Test (90-degree curved path + multi-rank switch + no overlap)
	_test_wheeling_and_cohesion(anchor, dt, errors)

	sector.queue_free()
	_finish(errors)


func _test_multi_rank_geometry(anchor: SquadronAnchor, errors: Array[String]) -> void:
	# LINE_ABREAST: increasing ranks 1 -> 2 -> 3 must strictly reduce width (Y span) and increase depth (X span)
	var ab1: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_ABREAST, 1))
	var ab2: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_ABREAST, 2))
	var ab3: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_ABREAST, 3))
	if not (ab1.y > ab2.y and ab2.y > ab3.y):
		errors.append("LINE_ABREAST width did not decrease with ranks 1->2->3: %s, %s, %s" % [ab1, ab2, ab3])
	if not (ab1.x < ab2.x and ab2.x < ab3.x):
		errors.append("LINE_ABREAST depth did not increase with ranks 1->2->3: %s, %s, %s" % [ab1, ab2, ab3])

	# LINE_AHEAD: increasing ranks 1 -> 2 -> 3 must strictly reduce depth (X span) and increase width (Y span)
	var ah1: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_AHEAD, 1))
	var ah2: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_AHEAD, 2))
	var ah3: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.LINE_AHEAD, 3))
	if not (ah1.x > ah2.x and ah2.x > ah3.x):
		errors.append("LINE_AHEAD depth did not decrease with ranks 1->2->3: %s, %s, %s" % [ah1, ah2, ah3])
	if not (ah1.y < ah2.y and ah2.y < ah3.y):
		errors.append("LINE_AHEAD width did not increase with ranks 1->2->3: %s, %s, %s" % [ah1, ah2, ah3])

	# WEDGE: increasing ranks 1 -> 2 -> 3 must reduce lateral width (Y span) via nested V-layers
	var w1: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.WEDGE, 1))
	var w2: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.WEDGE, 2))
	var w3: Vector2 = _measure_span(anchor.compute_formation_offsets(12, CommandBus.FormationType.WEDGE, 3))
	if not (w1.y > w2.y and w2.y > w3.y):
		errors.append("WEDGE width did not decrease with ranks 1->2->3: %s, %s, %s" % [w1, w2, w3])

	# Verify CommandBus rank_count switching 1 -> 2 -> 3 works via signals
	CommandBus.issue_rank_order(0, -1)
	if anchor.rank_count != 1:
		errors.append("Expected rank_count=1 after decrement, got %d" % anchor.rank_count)
	CommandBus.issue_rank_order(0, 1)
	if anchor.rank_count != 2:
		errors.append("Expected rank_count=2 after increment, got %d" % anchor.rank_count)
	CommandBus.issue_rank_order(0, 1)
	if anchor.rank_count != 3:
		errors.append("Expected rank_count=3 after second increment, got %d" % anchor.rank_count)


func _test_180_flip(anchor: SquadronAnchor, dt: float, errors: Array[String]) -> void:
	var start_positions: Array[Vector2] = []
	for ship: ShipUnit in anchor.ships:
		start_positions.append(ship.global_position)

	var flipped_facing: float = wrapf(anchor.rotation + PI, -PI, PI)
	CommandBus.issue_move_order(0, anchor.global_position, flipped_facing)

	# Verify optimal slot reassignment produced zero crossing straight-line segments
	var target_positions: Array[Vector2] = []
	var max_shift: float = 0.0
	for i: int in range(anchor.ships.size()):
		var t_pos: Vector2 = anchor.ships[i].target_slot_pos
		target_positions.append(t_pos)
		max_shift = maxf(max_shift, start_positions[i].distance_to(t_pos))

	var crossings: int = _count_crossing_segments(start_positions, target_positions)
	if crossings > 0:
		errors.append("[180Flip] Detected %d crossing assignment paths!" % crossings)
	if max_shift > 10.0:
		errors.append("[180Flip] Ships shifted %.2f px instead of turning in place!" % max_shift)

	_step_simulation(anchor, 12.0, dt, errors, "180Flip", true)
	_assert_converged(anchor, errors, "180Flip")


func _test_wheeling_and_cohesion(anchor: SquadronAnchor, dt: float, errors: Array[String]) -> void:
	# Issue curved 90-degree wheeling move order across the sector
	var start_pos: Vector2 = anchor.global_position
	var start_facing: float = anchor.rotation
	var dest_pos: Vector2 = start_pos + Vector2.RIGHT.rotated(start_facing) * 600.0 + Vector2.RIGHT.rotated(start_facing + PI * 0.5) * 400.0
	var dest_facing: float = wrapf(start_facing + PI * 0.5, -PI, PI)

	# Verify predicted Bezier path sampling works
	var preview_path: PackedVector2Array = anchor.sample_predicted_path(dest_pos, dest_facing, 32)
	if preview_path.size() < 10:
		errors.append("[Wheeling] Predicted Bezier path returned too few points: %d" % preview_path.size())

	CommandBus.issue_move_order(0, dest_pos, dest_facing)

	# Anchor must NOT teleport immediately to dest_pos
	if anchor.global_position.distance_to(dest_pos) < 50.0:
		errors.append("[Wheeling] SquadronAnchor teleported instead of moving smoothly!")

	_step_simulation(anchor, 35.0, dt, errors, "Wheeling90", true)
	_assert_converged(anchor, errors, "Wheeling90")

	# Switch to WEDGE (rank 2) mid-sandbox and verify clean convergence without overlaps
	CommandBus.issue_formation_order(0, CommandBus.FormationType.WEDGE)
	_step_simulation(anchor, 20.0, dt, errors, "SwitchToWedge", true)
	_assert_converged(anchor, errors, "SwitchToWedge")


func _step_simulation(
	anchor: SquadronAnchor,
	seconds: float,
	dt: float,
	errors: Array[String],
	label: String,
	check_overlap: bool
) -> void:
	var steps: int = int(seconds / dt)
	var min_allowed_dist: float = anchor.default_ship_data.hull_radius * 1.5
	var recorded_overlap: bool = false

	for _s: int in range(steps):
		anchor._physics_process(dt)
		for ship: ShipUnit in anchor.ships:
			ship._physics_process(dt)

		if check_overlap and not recorded_overlap:
			var n: int = anchor.ships.size()
			for i: int in range(n):
				for j: int in range(i + 1, n):
					var d: float = anchor.ships[i].global_position.distance_to(anchor.ships[j].global_position)
					if d < min_allowed_dist:
						errors.append(
							"[%s] Overlap detected between %s and %s: dist=%.2f < %.2f"
							% [label, anchor.ships[i].name, anchor.ships[j].name, d, min_allowed_dist]
						)
						recorded_overlap = true
						break
				if recorded_overlap:
					break


func _assert_converged(anchor: SquadronAnchor, errors: Array[String], label: String) -> void:
	for ship: ShipUnit in anchor.ships:
		var pos_err: float = ship.global_position.distance_to(ship.target_slot_pos)
		var ang_err_deg: float = rad_to_deg(absf(angle_difference(ship.rotation, ship.target_slot_facing)))
		if pos_err > 4.0:
			errors.append("[%s] %s did not converge to slot (pos_err=%.2f px)" % [label, ship.name, pos_err])
		if ang_err_deg > 2.0:
			errors.append("[%s] %s did not align facing (ang_err=%.2f deg)" % [label, ship.name, ang_err_deg])


func _measure_span(offsets: Array[Vector2]) -> Vector2:
	var min_x: float = INF
	var max_x: float = -INF
	var min_y: float = INF
	var max_y: float = -INF
	for v: Vector2 in offsets:
		min_x = minf(min_x, v.x)
		max_x = maxf(max_x, v.x)
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)
	return Vector2(max_x - min_x, max_y - min_y)


func _count_crossing_segments(starts: Array[Vector2], ends: Array[Vector2]) -> int:
	var crossings: int = 0
	var n: int = starts.size()
	for i: int in range(n):
		if starts[i].distance_to(ends[i]) < 1.0:
			continue
		for j: int in range(i + 1, n):
			if starts[j].distance_to(ends[j]) < 1.0:
				continue
			var hit: Variant = Geometry2D.segment_intersects_segment(starts[i], ends[i], starts[j], ends[j])
			if hit != null:
				crossings += 1
	return crossings


func _finish(errors: Array[String]) -> void:
	if errors.is_empty():
		print("VERIFICATION_M1_5_PASSED: All 12-ship naval kinematics, 180-flip, multi-rank, and avoidance tests succeeded!")
		get_tree().quit(0)
	else:
		for err: String in errors:
			printerr("VERIFICATION_M1_5_FAILED: ", err)
		get_tree().quit(1)
