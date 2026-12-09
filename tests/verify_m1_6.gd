extends Node

## Mandatory Milestone 1.6 Headless Verification Suite
## Verifies:
## 1. Flagship Rules & Automatic Failover
## 2. Wait Toggle & 25% Floor / <10% Outlier Straggler Rules
## 3. 2-Second RCS Planar Translation vs Main-Engine Turn-and-Burn
## 4. Obstacle Pathing & Non-Penetration (Square, Triangle, Circle)
## 5. Multi-Squadron Selection & Bottom Tactical HUD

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

	if sector.squadrons.size() != 3:
		_errors.append("Expected 3 squadrons in BattleSector, got %d" % sector.squadrons.size())
		sector.queue_free()
		_finish()
		return

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var sq3: SquadronAnchor = sector.get_squadron_by_id(3)
	if sq1 == null or sq2 == null or sq3 == null:
		_errors.append("Could not find SQ-1, SQ-2, and SQ-3 by ID")
		sector.queue_free()
		_finish()
		return

	_test_flagship_rules_and_failover(sq1, sq2)
	_test_wait_toggle_and_straggler_rules(sq1)
	_test_2sec_rcs_cutoff(sq3)
	_test_obstacle_pathing_and_non_penetration(sector, sq1, sq2, sq3)
	_test_selection_and_bottom_hud(sector, sq1, sq2, sq3)

	sector.free()
	_finish()


func _test_flagship_rules_and_failover(sq1: SquadronAnchor, sq2: SquadronAnchor) -> void:
	# SQ-1 (12 Destroyers, same tier): must have a Flagship and choose randomly across trials.
	if sq1.flagship == null:
		_errors.append("[Flagship] SQ-1 did not assign an initial Flagship")
	else:
		var seen_ids: Dictionary = {}
		for _trial: int in range(32):
			sq1.select_flagship(false)
			if sq1.flagship != null:
				seen_ids[sq1.flagship.get_instance_id()] = true
		if seen_ids.size() < 3:
			_errors.append("[Flagship] SQ-1 same-class selection did not appear random (unique=%d)" % seen_ids.size())

	# SQ-2 (1 Cruiser tier 2 + 7 Destroyers tier 1): Cruiser MUST always be Flagship.
	if sq2.ships.size() != 8:
		_errors.append("[Flagship] SQ-2 expected 8 ships (1 Cruiser + 7 Destroyers), got %d" % sq2.ships.size())

	for _trial: int in range(20):
		sq2.select_flagship(false)
		if sq2.flagship == null or sq2.flagship.ship_data == null:
			_errors.append("[Flagship] SQ-2 Flagship is null")
			break
		if sq2.flagship.ship_data.ship_size_tier != 2 or sq2.flagship.ship_data.ship_class_name != "Cruiser":
			_errors.append(
				"[Flagship] SQ-2 mixed fleet chose %s (tier %d) instead of Cruiser (tier 2)"
				% [sq2.flagship.ship_data.ship_class_name, sq2.flagship.ship_data.ship_size_tier]
			)
			break

	# Automatic Failover: remove SQ-2's Cruiser Flagship and verify immediate promotion to a Destroyer.
	var old_cruiser: ShipUnit = sq2.flagship
	if old_cruiser != null:
		old_cruiser.free()
		if sq2.ships.size() != 7:
			_errors.append("[Flagship] SQ-2 expected 7 remaining ships after Cruiser removal, got %d" % sq2.ships.size())
		if sq2.flagship == null or not is_instance_valid(sq2.flagship):
			_errors.append("[Flagship] SQ-2 failed to promote a new Flagship after Cruiser destruction")
		elif sq2.flagship.ship_data.ship_class_name != "Destroyer" or not sq2.flagship.is_flagship:
			_errors.append("[Flagship] SQ-2 promoted invalid replacement Flagship")


func _test_wait_toggle_and_straggler_rules(sq1: SquadronAnchor) -> void:
	var dt: float = 1.0 / 60.0
	var avg_max: float = sq1.get_fleet_avg_max_speed()
	var floor_speed: float = 0.25 * avg_max

	# Reset SQ-1 cleanly in open space far from obstacles.
	sq1.global_position = Vector2(-1800.0, 1200.0)
	sq1.rotation = 0.0
	for i: int in range(sq1.ships.size()):
		var slot_idx: int = sq1.get_assigned_slot_index(i)
		var slot_world: Vector2 = sq1.global_position + sq1.compute_formation_offsets(
			sq1.ships.size(),
			sq1.current_formation,
			sq1.rank_count
		)[slot_idx]
		sq1.ships[i].snap_to_slot(slot_world, 0.0)

	CommandBus.issue_wait_toggle_order(1, true)
	CommandBus.issue_move_order(1, Vector2(1800.0, 1200.0), 0.0)

	# 1. 1 straggler out of 12 (8.3% < 10%): MUST be ignored -> normal cruise speed.
	for _s: int in range(180):
		sq1.ships[0].global_position = sq1.global_position + Vector2(-700.0, 0.0)
		sq1._physics_process(dt)
		for k: int in range(1, sq1.ships.size()):
			sq1.ships[k].global_position = sq1.ships[k].target_slot_pos
			sq1.ships[k].rotation = sq1.rotation

	var speed_1_straggler: float = sq1.get_current_anchor_speed()
	if speed_1_straggler < 105.0:
		_errors.append(
			"[Straggler] 1/12 (8.3%%) outlier should be ignored, expected >105 px/s, got %.2f"
			% speed_1_straggler
		)

	# 2. 3 stragglers out of 12 (25% >= 10%): MUST slow down, yet NEVER below 25% hard floor.
	var min_observed_speed: float = INF
	for _s: int in range(210):
		for idx: int in range(3):
			sq1.ships[idx].global_position = sq1.global_position + Vector2(-700.0, float(idx) * 80.0)
		sq1._physics_process(dt)
		for k: int in range(3, sq1.ships.size()):
			sq1.ships[k].global_position = sq1.ships[k].target_slot_pos
			sq1.ships[k].rotation = sq1.rotation
		if _s > 120:
			min_observed_speed = minf(min_observed_speed, sq1.get_current_anchor_speed())

	var speed_3_stragglers: float = sq1.get_current_anchor_speed()
	if speed_3_stragglers > 60.0:
		_errors.append(
			"[Straggler] 3/12 (25%%) stragglers should throttle squadron down, got %.2f px/s"
			% speed_3_stragglers
		)
	if min_observed_speed < floor_speed - 1.0:
		_errors.append(
			"[Straggler] Squadron dropped below 25%% hard floor (%.2f < %.2f)"
			% [min_observed_speed, floor_speed]
		)

	# 3. Toggle wait_for_stragglers = false via CommandBus: 3 stragglers must NOT slow squadron.
	CommandBus.issue_wait_toggle_order(1, false)
	if sq1.wait_for_stragglers:
		_errors.append("[Straggler] CommandBus.issue_wait_toggle_order(1, false) did not update SQ-1")

	for _s: int in range(180):
		for idx: int in range(3):
			sq1.ships[idx].global_position = sq1.global_position + Vector2(-700.0, float(idx) * 80.0)
		sq1._physics_process(dt)
		for k: int in range(3, sq1.ships.size()):
			sq1.ships[k].global_position = sq1.ships[k].target_slot_pos
			sq1.ships[k].rotation = sq1.rotation

	var speed_wait_off: float = sq1.get_current_anchor_speed()
	if speed_wait_off < 105.0:
		_errors.append(
			"[Straggler] With wait_for_stragglers=false, expected full cruise (>105 px/s), got %.2f"
			% speed_wait_off
		)

	CommandBus.issue_wait_toggle_order(1, true)


func _test_2sec_rcs_cutoff(sq3: SquadronAnchor) -> void:
	var dt: float = 1.0 / 60.0
	if sq3.ships.size() < 2 or sq3.flagship == null:
		_errors.append("[RCS] SQ-3 lacks sufficient ships for RCS test")
		return

	# Pick a non-flagship Destroyer and move it to open space away from peers & obstacles.
	var test_ship: ShipUnit = null
	for ship: ShipUnit in sq3.ships:
		if ship != sq3.flagship:
			test_ship = ship
			break

	if test_ship == null:
		_errors.append("[RCS] No non-flagship ship found in SQ-3")
		return

	var rcs_speed: float = test_ship.ship_data.max_speed * test_ship.ship_data.rcs_speed_ratio
	var flagship_heading: float = deg_to_rad(45.0)
	sq3.flagship.rotation = flagship_heading

	# Case A: 1.2s at 25% RCS speed (<= 2.0s) -> stay in RCS mode, speed <= 25%, align to flagship.rotation.
	var slot_center: Vector2 = Vector2(-2400.0, -1800.0)
	var dist_short: float = 1.2 * rcs_speed
	test_ship.snap_to_slot(slot_center + Vector2(0.0, -dist_short), 0.0)
	test_ship.set_target_slot(slot_center, 0.0, Vector2.ZERO)

	var max_rcs_observed: float = 0.0
	var stayed_rcs: bool = true
	for _s: int in range(120):
		test_ship._physics_process(dt)
		max_rcs_observed = maxf(max_rcs_observed, test_ship.velocity.length())
		if not test_ship.is_in_rcs_mode():
			stayed_rcs = false

	var rcs_ang_err_deg: float = rad_to_deg(absf(angle_difference(test_ship.rotation, flagship_heading)))
	if not stayed_rcs:
		_errors.append("[RCS] Ship at 1.2s distance unexpectedly exited RCS mode")
	if max_rcs_observed > rcs_speed + 0.5:
		_errors.append("[RCS] Ship in RCS mode exceeded 25%% max_speed (%.2f > %.2f)" % [max_rcs_observed, rcs_speed])
	if rcs_ang_err_deg > 5.0:
		_errors.append("[RCS] Ship in RCS mode did not align to flagship.rotation (err=%.2f deg)" % rcs_ang_err_deg)

	# Case B: 3.5s at 25% RCS speed (> 2.0s) -> switch to Main-Engine Turn-and-Burn & exceed 25% speed.
	var dist_long: float = 3.5 * rcs_speed
	test_ship.snap_to_slot(slot_center + Vector2(0.0, -dist_long), 0.0)
	test_ship.set_target_slot(slot_center, 0.0, Vector2.ZERO)

	var entered_main_engine: bool = false
	var peak_main_speed: float = 0.0
	var turned_toward_slot: bool = false
	var dir_to_slot: float = (slot_center - test_ship.global_position).angle()

	for _s: int in range(180):
		test_ship._physics_process(dt)
		if not test_ship.is_in_rcs_mode():
			entered_main_engine = true
		peak_main_speed = maxf(peak_main_speed, test_ship.velocity.length())
		if absf(angle_difference(test_ship.rotation, dir_to_slot)) < deg_to_rad(25.0):
			turned_toward_slot = true

	if not entered_main_engine:
		_errors.append("[RCS] Ship at 3.5s distance failed to enter Main-Engine Turn-and-Burn mode")
	if peak_main_speed <= rcs_speed + 5.0:
		_errors.append("[RCS] Ship in Main-Engine mode did not exceed 25%% speed (peak=%.2f)" % peak_main_speed)
	if not turned_toward_slot:
		_errors.append("[RCS] Ship in Main-Engine mode did not rotate nose toward slot")


func _test_obstacle_pathing_and_non_penetration(
	sector: BattleSector,
	sq1: SquadronAnchor,
	sq2: SquadronAnchor,
	sq3: SquadronAnchor
) -> void:
	var dt: float = 1.0 / 60.0
	var obstacles: Array[SectorObstacle] = []
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs != null:
			obstacles.append(obs)

	if obstacles.size() != 3:
		_errors.append("[Obstacles] Expected 3 SectorObstacles in scene, got %d" % obstacles.size())
		return

	# Place each squadron on one side of a distinct obstacle and order straight across it.
	var pairs: Array[Dictionary] = [
		{"sq": sq1, "obs": sector.get_node("ObstacleSquare") as SectorObstacle, "dir": Vector2(1.0, 0.0)},
		{"sq": sq2, "obs": sector.get_node("ObstacleTriangle") as SectorObstacle, "dir": Vector2(1.0, 0.0)},
		{"sq": sq3, "obs": sector.get_node("ObstacleCircle") as SectorObstacle, "dir": Vector2(1.0, 0.0)},
	]

	for entry: Dictionary in pairs:
		var sq: SquadronAnchor = entry["sq"] as SquadronAnchor
		var obs: SectorObstacle = entry["obs"] as SectorObstacle
		var dir: Vector2 = entry["dir"] as Vector2
		var start_p: Vector2 = obs.global_position - dir * 360.0
		var end_p: Vector2 = obs.global_position + dir * 380.0

		sq.global_position = start_p
		sq.rotation = dir.angle()
		var offsets: Array[Vector2] = sq.compute_formation_offsets(sq.ships.size(), sq.current_formation, sq.rank_count)
		for i: int in range(sq.ships.size()):
			var slot_idx: int = sq.get_assigned_slot_index(i)
			var p: Vector2 = sq.clamp_point_outside_obstacles(start_p + offsets[slot_idx].rotated(sq.rotation), 36.0)
			sq.ships[i].snap_to_slot(p, sq.rotation)

		CommandBus.issue_move_order(sq.squadron_id, end_p, dir.angle())

	# Simulate transit across all 3 obstacle types and verify zero penetration every tick.
	var penetration_reported: bool = false
	for _s: int in range(1200):
		for sq: SquadronAnchor in [sq1, sq2, sq3]:
			sq._physics_process(dt)
			for ship: ShipUnit in sq.ships:
				ship._physics_process(dt)

		if not penetration_reported:
			for sq: SquadronAnchor in [sq1, sq2, sq3]:
				for ship: ShipUnit in sq.ships:
					var check_margin: float = ship.ship_data.hull_radius * 0.85
					for obs: SectorObstacle in obstacles:
						if obs.is_point_inside(ship.global_position, check_margin):
							_errors.append(
								"[Obstacles] Ship %s penetrated obstacle %s at %s"
								% [ship.name, obs.name, ship.global_position]
							)
							penetration_reported = true
							break
					if penetration_reported:
						break
				if penetration_reported:
					break

	# Verify all 3 anchors reached the exterior destination area cleanly.
	for entry: Dictionary in pairs:
		var sq: SquadronAnchor = entry["sq"] as SquadronAnchor
		var obs: SectorObstacle = entry["obs"] as SectorObstacle
		var dir: Vector2 = entry["dir"] as Vector2
		var end_p: Vector2 = obs.global_position + dir * 380.0
		if sq.global_position.distance_to(end_p) > 80.0:
			_errors.append(
				"[Obstacles] %s did not reach target across %s (dist=%.1f)"
				% [sq.squadron_name, obs.name, sq.global_position.distance_to(end_p)]
			)


func _test_selection_and_bottom_hud(
	sector: BattleSector,
	sq1: SquadronAnchor,
	sq2: SquadronAnchor,
	sq3: SquadronAnchor
) -> void:
	var hud: TacticalHUD = sector.tactical_hud
	if hud == null:
		_errors.append("[HUD] TacticalHUD is null on BattleSector")
		return

	# 1. Unit Card click -> select SQ-2
	hud.click_unit_card(2, false)
	if sector.selected_squadron_ids != [2]:
		_errors.append("[HUD] Unit Card click SQ-2 failed, selected=%s" % [sector.selected_squadron_ids])

	# 2. Shift+Click Unit Card -> multi-select SQ-2 + SQ-3
	hud.click_unit_card(3, true)
	if sector.selected_squadron_ids != [2, 3]:
		_errors.append("[HUD] Shift+Click Unit Card SQ-3 failed, selected=%s" % [sector.selected_squadron_ids])

	# 3. Screen click on SQ-1 ship -> selects SQ-1
	var sq1_ship_pos: Vector2 = sq1.ships[0].global_position
	var hit_id: int = sector.pick_squadron_at_world_pos(sq1_ship_pos)
	sector.select_squadron_by_click(hit_id, false)
	if sector.selected_squadron_ids != [1]:
		_errors.append("[Selection] Screen click on SQ-1 failed (hit=%d, selected=%s)" % [hit_id, sector.selected_squadron_ids])

	# 4. Marquee Box Select covering SQ-2 and SQ-3
	var p_a: Vector2 = sq2.ships[0].global_position
	var p_b: Vector2 = sq3.ships[0].global_position
	var box_min: Vector2 = Vector2(minf(p_a.x, p_b.x) - 20.0, minf(p_a.y, p_b.y) - 20.0)
	var box_max: Vector2 = Vector2(maxf(p_a.x, p_b.x) + 20.0, maxf(p_a.y, p_b.y) + 20.0)
	sector.select_squadrons_in_world_rect(Rect2(box_min, box_max - box_min), false)
	if not (sector.selected_squadron_ids.has(2) and sector.selected_squadron_ids.has(3)):
		_errors.append("[Selection] Marquee box select missed SQ-2/SQ-3, got %s" % [sector.selected_squadron_ids])

	# 5. HUD single-button formation cycle: I -> - -> ^ -> I
	hud.click_unit_card(1, false)
	CommandBus.issue_formation_order(1, CommandBus.FormationType.LINE_AHEAD)
	if hud.formation_button.text != "I":
		_errors.append("[HUD] Expected 'I' for LINE_AHEAD, got '%s'" % hud.formation_button.text)

	hud.click_formation_cycle()
	if sq1.current_formation != CommandBus.FormationType.LINE_ABREAST or hud.formation_button.text != "-":
		_errors.append("[HUD] Cycle I -> - failed (form=%d, text='%s')" % [sq1.current_formation, hud.formation_button.text])

	hud.click_formation_cycle()
	if sq1.current_formation != CommandBus.FormationType.WEDGE or hud.formation_button.text != "^":
		_errors.append("[HUD] Cycle - -> ^ failed (form=%d, text='%s')" % [sq1.current_formation, hud.formation_button.text])

	hud.click_formation_cycle()
	if sq1.current_formation != CommandBus.FormationType.LINE_AHEAD or hud.formation_button.text != "I":
		_errors.append("[HUD] Cycle ^ -> I failed (form=%d, text='%s')" % [sq1.current_formation, hud.formation_button.text])

	# 6. HUD Rank +/- buttons
	var start_rank: int = sq1.rank_count
	hud.click_rank_inc()
	if sq1.rank_count != start_rank + 1 or hud.rank_label.text != ("R%d" % sq1.rank_count):
		_errors.append("[HUD] RankInc failed (rank=%d, label='%s')" % [sq1.rank_count, hud.rank_label.text])
	hud.click_rank_dec()
	if sq1.rank_count != start_rank or hud.rank_label.text != ("R%d" % sq1.rank_count):
		_errors.append("[HUD] RankDec failed (rank=%d, label='%s')" % [sq1.rank_count, hud.rank_label.text])

	# 7. HUD Wait-for-Stragglers single-button toggle: || -> >> -> ||
	CommandBus.issue_wait_toggle_order(1, true)
	if hud.wait_button.text != "||":
		_errors.append("[HUD] Expected '||' when wait ON, got '%s'" % hud.wait_button.text)
	hud.click_wait_toggle()
	if sq1.wait_for_stragglers or hud.wait_button.text != ">>":
		_errors.append("[HUD] Wait toggle || -> >> failed (wait=%s, text='%s')" % [sq1.wait_for_stragglers, hud.wait_button.text])
	hud.click_wait_toggle()
	if not sq1.wait_for_stragglers or hud.wait_button.text != "||":
		_errors.append("[HUD] Wait toggle >> -> || failed (wait=%s, text='%s')" % [sq1.wait_for_stragglers, hud.wait_button.text])


func _finish() -> void:
	if _errors.is_empty():
		print("VERIFICATION_M1_6_PASSED: All Flagship, Wait/Straggler, 2s RCS, Obstacle, Selection & TacticalHUD checks succeeded!")
		get_tree().quit(0)
	else:
		for err: String in _errors:
			printerr("VERIFICATION_M1_6_FAILED: ", err)
		get_tree().quit(1)
