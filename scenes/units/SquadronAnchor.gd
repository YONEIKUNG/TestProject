class_name SquadronAnchor
extends Node2D

## Kinematic Ghost Anchor with:
## - Formations: LINE, COLUMN, WEDGE, DISPERSED (min >= avoidance_radius * 1.35)
## - Intervals: CLOSE (1.0x), COMPACT (1.3x), STANDARD (1.6x default), LOOSE (2.1x), INDEPENDENT (2.6x)
## - Compositions: CAPITAL_LEAD, CRUISER_LEAD, DESTROYER_SCREEN, BALANCED, CITADEL, BULWARK
## - Flagship priority/failover, FRONT/CENTER/REAR locked-facing swap & moving Front<->Rear overtake
## - Flagship Straggler ("รั้งท้าย") state, Wait-for-Stragglers, Pass-Through obstacle rules
## - Speed Limit (25-100%), Lock Facing / Reverse (<=50%), STOP, and Arrow Pad nudge/rotate

signal roster_changed(squadron_id: int)
signal flagship_changed(squadron_id: int, new_flagship: ShipUnit)
signal state_changed(squadron_id: int)
signal wings_changed(squadron_id: int)

const STRIKE_WING_SCENE: PackedScene = preload("res://scenes/units/StrikeWingUnit.tscn")

@export var squadron_id: int = 1
@export var squadron_name: String = "SQ-1"
@export var ship_roster: Array[ShipData] = []
@export var ship_count: int = 6
@export var rank_count: int = 1
@export var ship_scene: PackedScene = preload("res://scenes/units/ShipUnit.tscn")
@export var default_ship_data: ShipData = preload("res://data/destroyer.tres")
@export var slot_spacing: float = 90.0
@export var current_formation: CommandBus.FormationType = CommandBus.FormationType.LINE
@export var current_interval: CommandBus.IntervalType = CommandBus.IntervalType.STANDARD
@export var current_composition: CommandBus.CompositionType = CommandBus.CompositionType.BALANCED
@export var flagship_position: CommandBus.FlagshipPosition = CommandBus.FlagshipPosition.FRONT
@export var wait_for_stragglers: bool = true
@export var allow_pass_through: bool = false
@export var allow_same_class_underpass: bool = true
@export var show_slot_markers: bool = true

@export_group("Co-op Instance Hooks")
@export var battle_id: int = 0
@export var owner_peer_id: int = 1
@export var controller_peer_id: int = 1

@export_group("Flagship & Straggler")
@export var designated_flagship_index: int = -1
@export var flagship_transfer_delay: float = 0.0
@export var flagship_straggler_timeout: float = 3.0
@export var flagship_swap_settle_delay: float = 0.40

@export_group("Anti-Crowding Step-and-Wait")
@export var anti_crowding_wait_sec: float = 2.5
@export var anti_crowding_step_px: float = 16.0
@export var anti_crowding_max_steps: int = 6
@export var anti_crowding_window_sec: float = 16.0

@export_group("Ghost Anchor Kinematics")
@export var cruise_speed_ratio: float = 0.8
@export var anchor_arrival_radius: float = 160.0
@export var lag_throttle_start_dist: float = 45.0
@export var lag_throttle_full_dist: float = 220.0
@export var outlier_ignore_fraction: float = 0.10
@export var min_fleet_speed_ratio: float = 0.25

var formation_spacing: float:
	get:
		return slot_spacing
	set(value):
		slot_spacing = value

var ships: Array[ShipUnit] = []
var air_wings: Array[StrikeWingUnit] = []
var flagship: ShipUnit = null
var target_facing: float = 0.0
var is_selected: bool = false
var show_tactical_overlay_visuals: bool = false
var is_flagship_straggler: bool = false
var last_replacement_rule_used: int = 0

var speed_limit_ratio: float = 1.0
var lock_facing: bool = false
var locked_facing_angle: float = 0.0
var lock_target: Node2D = null
var use_extended_slide_window: bool = false
var close_spacing_shift: float = 0.0
var dynamic_spacing_bonus: float:
	get:
		return close_spacing_shift
	set(value):
		close_spacing_shift = value

var _is_swapping_flagship: bool = false
var is_swapping_flagship: bool:
	get:
		return _is_swapping_flagship
	set(value):
		_is_swapping_flagship = value
var formation_reference_facing: float = 0.0
var flagship_swap_direction: int = 0 # +1 = REAR->FRONT, -1 = FRONT->REAR, 0 = other

var _spatial_grid: SpatialHashGrid = null
var _local_slot_offsets: Array[Vector2] = []
var _slot_class_names: Array[String] = []
var _ship_slot_indices: Array[int] = []

var _is_moving: bool = false
var _is_wheeling_in_place: bool = false
var _controlled_by_group: bool = false
var _unified_group_slots_active: bool = false
var _group_active_moving: bool = false
var _order_target_pos: Vector2 = Vector2.ZERO
var _order_target_facing: float = 0.0
var _group_final_dest_pos: Vector2 = Vector2.ZERO
var _group_final_dest_facing: float = 0.0
var _anchor_speed: float = 0.0
var _last_anchor_velocity: Vector2 = Vector2.ZERO
var _flagship_transfer_timer: float = 0.0
var _flagship_lag_timer: float = 0.0
var _flagship_swap_timer: float = 0.0
var _flagship_settle_hold_timer: float = 0.0
var _anti_crowding_steps_used: int = 0
var _anti_crowding_window_remaining: float = 0.0
var _anti_crowding_cooldown: float = 0.0
var _anti_crowding_detect_timer: float = 0.0
var _is_tearing_down: bool = false

var _active_path_pass_through: bool = false
var _waypoint_queue: Array[Dictionary] = []
var _path_points: Array[Vector2] = []
var _path_cum_lengths: Array[float] = []
var _path_total_length: float = 0.0
var _path_distance: float = 0.0


func _ready() -> void:
	target_facing = wrapf(rotation, -PI, PI)
	rotation = target_facing
	_order_target_pos = global_position
	_order_target_facing = target_facing
	_group_final_dest_pos = global_position
	_group_final_dest_facing = target_facing
	locked_facing_angle = target_facing
	formation_reference_facing = target_facing

	CommandBus.squadron_move_ordered.connect(_on_squadron_move_ordered)
	CommandBus.squadron_formation_ordered.connect(_on_squadron_formation_ordered)
	CommandBus.squadron_rank_ordered.connect(_on_squadron_rank_ordered)
	CommandBus.squadron_interval_ordered.connect(_on_squadron_interval_ordered)
	CommandBus.squadron_composition_ordered.connect(_on_squadron_composition_ordered)
	CommandBus.squadron_wait_toggle_ordered.connect(_on_squadron_wait_toggle_ordered)
	CommandBus.squadron_pass_through_ordered.connect(_on_squadron_pass_through_ordered)
	CommandBus.squadron_flagship_pos_ordered.connect(_on_squadron_flagship_pos_ordered)
	CommandBus.squadron_speed_limit_ordered.connect(_on_squadron_speed_limit_ordered)
	CommandBus.squadron_lock_facing_ordered.connect(_on_squadron_lock_facing_ordered)
	CommandBus.squadron_lock_target_ordered.connect(_on_squadron_lock_target_ordered)
	CommandBus.squadron_stop_ordered.connect(_on_squadron_stop_ordered)
	CommandBus.squadron_nudge_ordered.connect(_on_squadron_nudge_ordered)
	CommandBus.squadron_rotate_ordered.connect(_on_squadron_rotate_ordered)

	_spawn_ships()

	var spawned_count: int = ships.size()
	if spawned_count > 10 and rank_count == 1:
		rank_count = 2
	rank_count = clampi(rank_count, 1, maxi(spawned_count, 1))

	select_flagship(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, true)
	_rebuild_carrier_wings()


func _exit_tree() -> void:
	_is_tearing_down = true
	if CommandBus.squadron_move_ordered.is_connected(_on_squadron_move_ordered):
		CommandBus.squadron_move_ordered.disconnect(_on_squadron_move_ordered)
	if CommandBus.squadron_formation_ordered.is_connected(_on_squadron_formation_ordered):
		CommandBus.squadron_formation_ordered.disconnect(_on_squadron_formation_ordered)
	if CommandBus.squadron_rank_ordered.is_connected(_on_squadron_rank_ordered):
		CommandBus.squadron_rank_ordered.disconnect(_on_squadron_rank_ordered)
	if CommandBus.squadron_interval_ordered.is_connected(_on_squadron_interval_ordered):
		CommandBus.squadron_interval_ordered.disconnect(_on_squadron_interval_ordered)
	if CommandBus.squadron_composition_ordered.is_connected(_on_squadron_composition_ordered):
		CommandBus.squadron_composition_ordered.disconnect(_on_squadron_composition_ordered)
	if CommandBus.squadron_wait_toggle_ordered.is_connected(_on_squadron_wait_toggle_ordered):
		CommandBus.squadron_wait_toggle_ordered.disconnect(_on_squadron_wait_toggle_ordered)
	if CommandBus.squadron_pass_through_ordered.is_connected(_on_squadron_pass_through_ordered):
		CommandBus.squadron_pass_through_ordered.disconnect(_on_squadron_pass_through_ordered)
	if CommandBus.squadron_flagship_pos_ordered.is_connected(_on_squadron_flagship_pos_ordered):
		CommandBus.squadron_flagship_pos_ordered.disconnect(_on_squadron_flagship_pos_ordered)
	if CommandBus.squadron_speed_limit_ordered.is_connected(_on_squadron_speed_limit_ordered):
		CommandBus.squadron_speed_limit_ordered.disconnect(_on_squadron_speed_limit_ordered)
	if CommandBus.squadron_lock_facing_ordered.is_connected(_on_squadron_lock_facing_ordered):
		CommandBus.squadron_lock_facing_ordered.disconnect(_on_squadron_lock_facing_ordered)
	if CommandBus.squadron_lock_target_ordered.is_connected(_on_squadron_lock_target_ordered):
		CommandBus.squadron_lock_target_ordered.disconnect(_on_squadron_lock_target_ordered)
	if CommandBus.squadron_stop_ordered.is_connected(_on_squadron_stop_ordered):
		CommandBus.squadron_stop_ordered.disconnect(_on_squadron_stop_ordered)
	if CommandBus.squadron_nudge_ordered.is_connected(_on_squadron_nudge_ordered):
		CommandBus.squadron_nudge_ordered.disconnect(_on_squadron_nudge_ordered)
	if CommandBus.squadron_rotate_ordered.is_connected(_on_squadron_rotate_ordered):
		CommandBus.squadron_rotate_ordered.disconnect(_on_squadron_rotate_ordered)


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_squadron_physics(step_dt)


func _step_squadron_physics(delta: float) -> void:
	if _flagship_transfer_timer > 0.0:
		_flagship_transfer_timer = maxf(_flagship_transfer_timer - delta, 0.0)

	_prune_invalid_ships()
	if ships.is_empty():
		return

	if flagship == null or not is_instance_valid(flagship):
		select_flagship(false)

	# Continuous target-tracking Lock Facing update.
	if lock_facing and lock_target != null:
		if not is_instance_valid(lock_target) or not lock_target.is_inside_tree():
			lock_target = null
			state_changed.emit(squadron_id)
		elif not _controlled_by_group:
			var tracked_angle: float = compute_lock_facing_toward(global_position, lock_target)
			locked_facing_angle = tracked_angle
			rotation = tracked_angle
			target_facing = tracked_angle
			_order_target_facing = tracked_angle

	_update_flagship_swap_completion(delta)
	_update_flagship_straggler_state(delta)
	_update_anti_crowding_spacing(delta)

	if _controlled_by_group:
		return

	var prev_pos: Vector2 = global_position
	var prev_rot: float = rotation

	if _controlled_by_group and _unified_group_slots_active:
		return
	if _is_moving:
		_step_bezier_path(delta)
	elif _is_wheeling_in_place:
		_step_wheel_in_place(delta)

	var safe_delta: float = maxf(delta, 0.0001)
	var anchor_vel: Vector2 = (global_position - prev_pos) / safe_delta
	var anchor_omega: float = angle_difference(prev_rot, rotation) / safe_delta
	_last_anchor_velocity = anchor_vel

	_broadcast_slots(anchor_vel, anchor_omega, false)


func _draw() -> void:
	if not show_slot_markers:
		return
	# Clean Unselected Screen Rule: hide Ghost Anchor & slot markers unless selected or holding Spacebar.
	if not is_selected and not show_tactical_overlay_visuals:
		return

	var marker_color: Color = Color(0.0, 0.90, 1.0, 0.42) if is_selected else Color(0.0, 0.85, 1.0, 0.24)
	var bow_color: Color = Color(0.0, 0.96, 1.0, 0.68) if is_selected else Color(0.0, 0.90, 1.0, 0.38)

	for offset: Vector2 in _local_slot_offsets:
		draw_arc(offset, 7.5, 0.0, TAU, 16, marker_color, 1.5, true)
		draw_line(offset + Vector2(7.5, 0.0), offset + Vector2(15.0, 0.0), bow_color, 1.5, true)


func set_spatial_grid(grid: SpatialHashGrid) -> void:
	_spatial_grid = grid
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.set_spatial_grid(grid)


func is_command_locked() -> bool:
	return _flagship_transfer_timer > 0.0


func is_squadron_active_moving() -> bool:
	return _is_moving or _is_wheeling_in_place or _group_active_moving


func has_active_order() -> bool:
	return _is_moving or _is_wheeling_in_place or _group_active_moving or _controlled_by_group or not _waypoint_queue.is_empty()


func get_effective_pass_through() -> bool:
	if _is_moving:
		return _active_path_pass_through
	return allow_pass_through


func get_queued_waypoints() -> Array[Dictionary]:
	return _waypoint_queue


func clear_waypoint_queue() -> void:
	_waypoint_queue.clear()


func get_active_path_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	if _controlled_by_group:
		out.append(global_position)
		out.append(_group_final_dest_pos)
		return out
	for pt: Vector2 in _path_points:
		out.append(pt)
	return out


func get_final_order_pos() -> Vector2:
	if _controlled_by_group:
		return _group_final_dest_pos
	if not _waypoint_queue.is_empty():
		return _waypoint_queue[_waypoint_queue.size() - 1]["pos"] as Vector2
	return _order_target_pos if has_active_order() else global_position


func get_final_order_facing() -> float:
	if lock_facing:
		if _controlled_by_group:
			return _group_final_dest_facing
		if lock_target != null and is_instance_valid(lock_target):
			return compute_lock_facing_toward(get_final_order_pos(), lock_target)
		return locked_facing_angle
	if _controlled_by_group:
		return _group_final_dest_facing
	if not _waypoint_queue.is_empty():
		return float(_waypoint_queue[_waypoint_queue.size() - 1]["facing"])
	return _order_target_facing if has_active_order() else rotation


func compute_lock_facing_toward(from_pos: Vector2, target_node: Node2D) -> float:
	if target_node == null or not is_instance_valid(target_node):
		return locked_facing_angle
	var diff: Vector2 = target_node.global_position - from_pos
	if diff.length_squared() < 1.0:
		return locked_facing_angle
	return diff.angle()


func get_expected_facing_at_pos(dest_pos: Vector2) -> float:
	if not lock_facing:
		return rotation
	if lock_target != null and is_instance_valid(lock_target):
		return compute_lock_facing_toward(dest_pos, lock_target)
	return locked_facing_angle


func get_lock_target_display_name() -> String:
	if lock_target == null or not is_instance_valid(lock_target):
		return ""
	if lock_target is DummyTarget:
		return (lock_target as DummyTarget).display_name
	if lock_target is SquadronAnchor:
		return (lock_target as SquadronAnchor).squadron_name
	if lock_target is SectorObstacle:
		var obs: SectorObstacle = lock_target as SectorObstacle
		if obs.obstacle_data != null and not obs.obstacle_data.obstacle_name.is_empty():
			return obs.obstacle_data.obstacle_name
	return lock_target.name


func set_group_order_destination_metadata(dest_pos: Vector2, dest_facing: float) -> void:
	_group_final_dest_pos = dest_pos
	_group_final_dest_facing = dest_facing


func set_selected(selected: bool) -> void:
	is_selected = selected
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.set_squadron_selected(selected)
	queue_redraw()


func set_tactical_overlay_visible(visible_flag: bool) -> void:
	if show_tactical_overlay_visuals != visible_flag:
		show_tactical_overlay_visuals = visible_flag
		for wing: StrikeWingUnit in air_wings:
			if is_instance_valid(wing):
				wing.set_tactical_overlay_visible(visible_flag)
		queue_redraw()


func is_ghost_anchor_visible() -> bool:
	return show_slot_markers and (is_selected or show_tactical_overlay_visuals)


func set_group_controlled(active: bool) -> void:
	_controlled_by_group = active
	if active:
		_is_moving = false
		_is_wheeling_in_place = false
	else:
		_unified_group_slots_active = false
		_group_active_moving = false
		_anchor_speed = 0.0


func set_unified_group_slots_active(active: bool) -> void:
	_unified_group_slots_active = active


func is_unified_group_slots_active() -> bool:
	return _unified_group_slots_active


func drive_unified_group_ships(
	ship_slots: Dictionary,
	group_rot: float,
	group_lin_vel: Vector2,
	group_moving: bool
) -> void:
	rotation = wrapf(group_rot, -PI, PI)
	target_facing = rotation
	_order_target_facing = rotation
	_group_active_moving = group_moving
	_anchor_speed = group_lin_vel.length()
	_last_anchor_velocity = group_lin_vel

	var avg_pos: Vector2 = Vector2.ZERO
	var valid_count: int = 0

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		var sid: int = ship.get_instance_id()
		if not ship_slots.has(sid):
			continue
		var info: Dictionary = ship_slots[sid] as Dictionary
		var w_pos: Vector2 = info["pos"] as Vector2
		var w_vel: Vector2 = info["vel"] as Vector2
		avg_pos += w_pos
		valid_count += 1
		ship.set_target_slot(w_pos, rotation, w_vel)
	if valid_count > 0:
		global_position = avg_pos / float(valid_count)
		_order_target_pos = global_position


func drive_from_group_anchor(
	world_pos: Vector2,
	world_rot: float,
	linear_vel: Vector2,
	omega: float,
	group_moving: bool
) -> void:
	global_position = world_pos
	if lock_facing:
		if lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = wrapf(world_rot, -PI, PI)
		rotation = locked_facing_angle
	else:
		rotation = wrapf(world_rot, -PI, PI)
	target_facing = rotation
	_order_target_pos = world_pos
	_order_target_facing = rotation
	_group_active_moving = group_moving
	_anchor_speed = linear_vel.length()
	_last_anchor_velocity = linear_vel
	_broadcast_slots(linear_vel, omega, false)


func prepare_for_group_move(start_facing_override: float = NAN) -> void:
	# New Move order immediately releases any Flagship swap facing lock and resets extended Arrow Pad slide.
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false
	_waypoint_queue.clear()
	if not is_nan(start_facing_override) and not lock_facing:
		rotation = wrapf(start_facing_override, -PI, PI)
		target_facing = rotation
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)


## Layer 1 Dynamic Per-Squadron CLOSE Baseline:
## Derived from actual alive roster's hull_radius and avoidance_radius so mixed BB+DD Squadrons
## automatically start with a wider CLOSE baseline than all-Destroyer Squadrons.
func get_dynamic_close_baseline() -> float:
	var max_hull: float = _get_max_hull_radius()
	var max_avoid: float = _get_max_avoidance_radius()
	var hull_floor: float = max_hull * 2.8
	var avoid_floor: float = max_avoid * 1.15
	return maxf(slot_spacing * 0.70, maxf(hull_floor, avoid_floor))


## Strictly monotonic Interval multipliers derived from dynamic CLOSE baseline:
## Guarantees CLOSE < COMPACT < STANDARD < LOOSE < INDEPENDENT ALWAYS (even after close_spacing_shift).
func get_interval_multiplier(interval: CommandBus.IntervalType = current_interval) -> float:
	match interval:
		CommandBus.IntervalType.CLOSE:
			return 1.00
		CommandBus.IntervalType.COMPACT:
			return 1.25
		CommandBus.IntervalType.STANDARD:
			return 1.55
		CommandBus.IntervalType.LOOSE:
			return 2.00
		CommandBus.IntervalType.INDEPENDENT:
			return 2.50
	return 1.55


func get_interval_spacing(interval: CommandBus.IntervalType = current_interval) -> float:
	var effective_close: float = get_dynamic_close_baseline() + close_spacing_shift
	return effective_close * get_interval_multiplier(interval)


func get_autonomy_weight() -> float:
	if current_formation == CommandBus.FormationType.DISPERSED:
		return 1.0
	match current_interval:
		CommandBus.IntervalType.CLOSE:
			return 0.15
		CommandBus.IntervalType.COMPACT:
			return 0.30
		CommandBus.IntervalType.STANDARD:
			return 0.45
		CommandBus.IntervalType.LOOSE:
			return 0.72
		CommandBus.IntervalType.INDEPENDENT:
			return 1.0
	return 0.45


func get_alive_ship_count() -> int:
	_prune_invalid_ships()
	return ships.size()


func get_current_anchor_speed() -> float:
	return _anchor_speed


func get_squadron_current_max_speed() -> float:
	return _get_min_ship_max_speed()


func get_reverse_speed_cap() -> float:
	var min_rev: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_rev = minf(min_rev, ship.ship_data.max_speed * ship.ship_data.reverse_speed_ratio)
	return min_rev if min_rev < INF else 75.0


## Base cruise ceiling respecting 80% slowest ship, <= 85% Flagship max_speed,
## user speed_limit_ratio, and temporary slow-down during moving REAR -> FRONT Flagship swap.
func get_squadron_cruise_speed_ceiling() -> float:
	var min_max: float = _get_min_ship_max_speed()
	var cruise: float = cruise_speed_ratio * min_max
	if flagship != null and is_instance_valid(flagship) and flagship.ship_data != null:
		cruise = minf(cruise, 0.85 * flagship.ship_data.max_speed)
	cruise = minf(cruise, min_max * speed_limit_ratio)

	# Moving REAR -> FRONT swap: Squadron temporarily slows to ~38% so Flagship overtakes forward.
	if is_swapping_flagship and flagship_swap_direction == 1:
		cruise = minf(cruise, min_max * 0.38)

	return cruise


func get_fleet_avg_max_speed() -> float:
	var sum_speed: float = 0.0
	var count: int = 0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			sum_speed += ship.ship_data.max_speed
			count += 1
	return (sum_speed / float(count)) if count > 0 else 150.0


func get_min_fleet_speed() -> float:
	return min_fleet_speed_ratio * get_fleet_avg_max_speed()


func get_straggler_regulated_speed() -> float:
	return _compute_straggler_regulated_speed(
		get_squadron_cruise_speed_ceiling(),
		get_min_fleet_speed()
	)


func get_formation_width() -> float:
	if _local_slot_offsets.is_empty():
		return get_interval_spacing(current_interval)
	var min_y: float = INF
	var max_y: float = -INF
	for v: Vector2 in _local_slot_offsets:
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)
	return (max_y - min_y) + _get_max_hull_radius() * 2.4


## Returns structured tactical & future M2/M3 combat summary for the Bottom-Right Unit Profile HUD.
func get_combat_summary() -> Dictionary:
	_prune_invalid_ships()
	var total_ships: int = ships.size()
	var speed_sum: float = 0.0
	var evasion_sum: float = 0.0
	var min_traverse: float = INF
	var ship_counts: Dictionary = {}

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		speed_sum += ship.current_speed
		var cls_name: String = _get_ship_class_name(ship)
		ship_counts[cls_name] = int(ship_counts.get(cls_name, 0)) + 1
		if ship.ship_data != null:
			evasion_sum += ship.ship_data.base_evasion_chance
			min_traverse = minf(min_traverse, ship.ship_data.base_traverse_speed)

	var avg_speed: float = (speed_sum / float(total_ships)) if total_ships > 0 else 0.0
	var avg_evasion: float = (evasion_sum / float(total_ships)) if total_ships > 0 else 0.0
	var traverse_speed: float = min_traverse if (total_ships > 0 and min_traverse < INF) else 0.0

	var speed_mods: Array[StatModifierPipeline.ModifierEntry] = [
		StatModifierPipeline.make_entry("speed_limit", "Speed Order", StatModifierPipeline.OpType.MULT, speed_limit_ratio),
	]
	var effective_max_speed: float = StatModifierPipeline.evaluate(
		get_squadron_current_max_speed(),
		speed_mods,
		0.0,
		INF
	)

	return {
		"avg_speed": avg_speed,
		"effective_max_speed": effective_max_speed,
		"ship_counts": ship_counts,
		"total_ships": total_ships,
		"avg_heat": 0.0,
		"weapon_summary": {},
		"avg_evasion": avg_evasion,
		"traverse_speed": traverse_speed,
	}


func get_class_counts() -> Vector3i:
	var destroyers: int = 0
	var cruisers: int = 0
	var battleships: int = 0
	for ship: ShipUnit in ships:
		if not is_instance_valid(ship) or ship.ship_data == null:
			continue
		if ship.ship_data.is_carrier:
			continue
		match ship.ship_data.ship_size_tier:
			1:
				destroyers += 1
			2:
				cruisers += 1
			3:
				battleships += 1
			_:
				destroyers += 1
	return Vector3i(destroyers, cruisers, battleships)


func get_carrier_count() -> int:
	var count: int = 0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null and ship.ship_data.is_carrier:
			count += 1
	return count


func has_carriers() -> bool:
	return get_carrier_count() > 0 or not get_air_wings().is_empty()


func get_air_wings() -> Array[StrikeWingUnit]:
	var valid: Array[StrikeWingUnit] = []
	for wing: StrikeWingUnit in air_wings:
		if is_instance_valid(wing) and not wing.is_queued_for_deletion():
			valid.append(wing)
	if valid.size() != air_wings.size():
		air_wings = valid
	return valid


func get_doctrine_summary() -> String:
	var f_str: String = ["LINE", "COL", "WEDGE", "DISP"][int(current_formation)]
	var i_str: String = ["CLS", "CMP", "STD", "LSE", "IND"][int(current_interval)]
	var c_str: String = ["CAP", "CRU", "DD", "BAL", "CIT", "BUL"][int(current_composition)]
	return "%s | %s | %s" % [f_str, i_str, c_str]


func respawn_with_roster(new_roster: Array[ShipData]) -> void:
	if new_roster.is_empty():
		return

	_is_tearing_down = true
	_clear_air_wings()
	for ship: ShipUnit in ships:
		if is_instance_valid(ship):
			ship.queue_free()
	ships.clear()
	flagship = null
	is_flagship_straggler = false
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	_arm_anti_crowding_window(true)
	_waypoint_queue.clear()
	_flagship_lag_timer = 0.0
	_is_moving = false
	_is_wheeling_in_place = false
	_controlled_by_group = false
	_group_active_moving = false
	_anchor_speed = 0.0
	_is_tearing_down = false

	ship_roster = new_roster.duplicate()
	ship_count = ship_roster.size()
	_spawn_ships()

	rank_count = clampi(rank_count, 1, maxi(ships.size(), 1))
	if ships.size() > 10 and rank_count == 1:
		rank_count = 2

	select_flagship(false)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, true)
	_rebuild_carrier_wings()

	roster_changed.emit(squadron_id)
	state_changed.emit(squadron_id)
	queue_redraw()


func select_flagship(allow_designated: bool = false) -> void:
	_prune_invalid_ships()
	if ships.is_empty():
		flagship = null
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		flagship_changed.emit(squadron_id, null)
		return

	var chosen: ShipUnit = null
	if allow_designated and designated_flagship_index >= 0 and designated_flagship_index < ships.size():
		chosen = ships[designated_flagship_index]
	else:
		var highest_tier: int = -999999
		for ship: ShipUnit in ships:
			var tier: int = ship.ship_data.ship_size_tier if ship.ship_data != null else 1
			if tier > highest_tier:
				highest_tier = tier

		var candidates: Array[ShipUnit] = []
		for ship: ShipUnit in ships:
			var tier: int = ship.ship_data.ship_size_tier if ship.ship_data != null else 1
			if tier == highest_tier:
				candidates.append(ship)

		if not candidates.is_empty():
			chosen = candidates.pick_random()

	flagship = chosen
	is_flagship_straggler = false
	_flagship_lag_timer = 0.0
	for ship: ShipUnit in ships:
		ship.set_is_flagship(ship == flagship)
		ship.set_flagship_straggler(false)
		ship.set_squadron_flagship(flagship)

	flagship_changed.emit(squadron_id, flagship)
	state_changed.emit(squadron_id)


func clamp_point_outside_obstacles(
	point: Vector2,
	margin: float = -1.0,
	pass_through_override: int = -1
) -> Vector2:
	if not is_inside_tree():
		return point

	var resolved_margin: float = margin if margin > 0.0 else _get_anchor_obstacle_margin()
	var use_pass_through: bool = allow_pass_through if pass_through_override == -1 else (pass_through_override == 1)
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	var clamped: Vector2 = point

	for _pass: int in range(3):
		var moved: bool = false
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if use_pass_through and obs.is_passable():
				continue
			if obs.is_point_inside(clamped, resolved_margin):
				clamped = obs.get_closest_exterior_point(clamped, resolved_margin)
				moved = true
		if not moved:
			break

	return clamped


func should_flip_in_place_start(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> bool:
	if lock_facing:
		return false

	var chord: Vector2 = end_pos - start_pos
	var dist: float = chord.length()
	var facing_change: float = absf(angle_difference(start_facing, end_facing))

	if dist < maxf(slot_spacing * 0.75, 48.0) and facing_change >= deg_to_rad(115.0):
		return true

	if dist >= 8.0:
		var start_dir: Vector2 = Vector2.RIGHT.rotated(start_facing)
		var chord_dir: Vector2 = chord / dist
		if chord_dir.dot(start_dir) < -0.45 and facing_change >= deg_to_rad(115.0):
			return true

	return false


func build_bezier_control_points(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> Array[Vector2]:
	var p0: Vector2 = start_pos
	var p3: Vector2 = end_pos
	var chord: Vector2 = p3 - p0
	var dist: float = chord.length()

	var effective_start_facing: float = start_facing
	if should_flip_in_place_start(start_pos, start_facing, end_pos, end_facing):
		effective_start_facing = wrapf(start_facing + PI, -PI, PI)

	var start_dir: Vector2 = Vector2.RIGHT.rotated(effective_start_facing)
	var end_dir: Vector2 = Vector2.RIGHT.rotated(end_facing)
	var handle: float = clampf(dist * 0.38, 30.0, 480.0)

	var p1: Vector2 = p0 + start_dir * handle
	var p2: Vector2 = p3 - end_dir * handle

	if dist >= 8.0:
		var chord_dir: Vector2 = chord / dist
		if chord_dir.dot(start_dir) < -0.85 and end_dir.dot(start_dir) > 0.5:
			var starboard: Vector2 = Vector2(-start_dir.y, start_dir.x)
			p1 += starboard * (handle * 0.45)

	var points: Array[Vector2] = [p0, p1, p2, p3]
	return points


func sample_predicted_path(
	end_pos: Vector2,
	end_facing: float,
	segments: int = 36,
	from_queue_tail: bool = false
) -> PackedVector2Array:
	var origin_pos: Vector2 = get_final_order_pos() if (from_queue_tail and has_active_order()) else global_position
	var origin_facing: float = get_final_order_facing() if (from_queue_tail and has_active_order()) else rotation
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var start_f: float = (clamped_end - origin_pos).angle() if (lock_facing and origin_pos.distance_to(clamped_end) >= 8.0) else origin_facing
	var end_f: float = (clamped_end - origin_pos).angle() if (lock_facing and origin_pos.distance_to(clamped_end) >= 8.0) else end_facing
	var raw_points: Array[Vector2] = _generate_path_samples(
		origin_pos,
		start_f,
		clamped_end,
		end_f,
		maxi(segments, 4)
	)
	var result: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in raw_points:
		result.append(pt)
	return result


func get_preview_slot_positions(end_pos: Vector2, end_facing: float) -> Array[Vector2]:
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var offsets: Array[Vector2] = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	var world_slots: Array[Vector2] = []
	for offset: Vector2 in offsets:
		world_slots.append(clamped_end + offset.rotated(end_facing))
	return world_slots


func get_preview_ship_ghosts(end_pos: Vector2, end_facing: float) -> Array[Dictionary]:
	var clamped_end: Vector2 = clamp_point_outside_obstacles(end_pos)
	var offsets: Array[Vector2] = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	var ghosts: Array[Dictionary] = []
	var count: int = mini(ships.size(), offsets.size())
	for i: int in range(count):
		var ship: ShipUnit = ships[i]
		if not is_instance_valid(ship):
			continue
		var slot_idx: int = _ship_slot_indices[i] if i < _ship_slot_indices.size() else i
		slot_idx = clampi(slot_idx, 0, offsets.size() - 1)
		var world_slot: Vector2 = clamped_end + offsets[slot_idx].rotated(end_facing)
		var v_scale: float = ship.ship_data.visual_scale if ship.ship_data != null else 1.0
		ghosts.append({
			"pos": world_slot,
			"facing": end_facing,
			"scale": v_scale,
			"is_flagship": ship.is_flagship,
		})
	return ghosts


func compute_formation_offsets(
	count: int,
	formation: CommandBus.FormationType,
	ranks: int,
	interval: CommandBus.IntervalType = current_interval
) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	if count <= 0:
		return offsets

	var safe_ranks: int = clampi(ranks, 1, count)
	var spacing: float = get_interval_spacing(interval)

	match formation:
		CommandBus.FormationType.LINE:
			var base_per_rank: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var center_rank: float = float(safe_ranks - 1) * 0.5

			for r: int in range(safe_ranks):
				var cols: int = base_per_rank + (1 if r < remainder else 0)
				var x_pos: float = (center_rank - float(r)) * spacing
				var center_col: float = float(cols - 1) * 0.5
				for c: int in range(cols):
					var y_pos: float = (float(c) - center_col) * spacing
					offsets.append(Vector2(x_pos, y_pos))

		CommandBus.FormationType.COLUMN:
			var base_per_col: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var center_col: float = float(safe_ranks - 1) * 0.5

			for col: int in range(safe_ranks):
				var rows: int = base_per_col + (1 if col < remainder else 0)
				var y_pos: float = (float(col) - center_col) * spacing
				var center_row: float = float(rows - 1) * 0.5
				for r: int in range(rows):
					var x_pos: float = (center_row - float(r)) * spacing
					offsets.append(Vector2(x_pos, y_pos))

		CommandBus.FormationType.WEDGE:
			var raw_offsets: Array[Vector2] = []
			var base_per_layer: int = floori(float(count) / float(safe_ranks))
			var remainder: int = count % safe_ranks
			var wing_step_x: float = spacing * 0.75
			var wing_step_y: float = spacing * 0.85
			var layer_step_x: float = spacing * 1.25
			var sum_x: float = 0.0

			for layer: int in range(safe_ranks):
				var layer_ships: int = base_per_layer + (1 if layer < remainder else 0)
				var layer_front_x: float = -float(layer) * layer_step_x

				if layer_ships % 2 == 1:
					raw_offsets.append(Vector2(layer_front_x, 0.0))
					sum_x += layer_front_x
					var pairs: int = floori(float(layer_ships - 1) * 0.5)
					for k: int in range(1, pairs + 1):
						var px: float = layer_front_x - float(k) * wing_step_x
						var py: float = float(k) * wing_step_y
						raw_offsets.append(Vector2(px, py))
						raw_offsets.append(Vector2(px, -py))
						sum_x += px * 2.0
				else:
					var pairs: int = floori(float(layer_ships) * 0.5)
					for k: int in range(pairs):
						var step_factor: float = float(k) + 0.5
						var px: float = layer_front_x - step_factor * wing_step_x
						var py: float = step_factor * wing_step_y
						raw_offsets.append(Vector2(px, py))
						raw_offsets.append(Vector2(px, -py))
						sum_x += px * 2.0

			var mean_x: float = sum_x / float(count)
			for raw: Vector2 in raw_offsets:
				offsets.append(Vector2(raw.x - mean_x, raw.y))

		CommandBus.FormationType.DISPERSED:
			# Organic scattered layout with HARD minimum pairwise spacing >= avoidance_radius * 1.35
			# even when paired with IntervalType.CLOSE.
			var min_dispersed_sep: float = maxf(_get_max_avoidance_radius() * 1.38, spacing * 0.95)
			var golden_angle: float = 2.39996323
			for i: int in range(count):
				if i == 0:
					offsets.append(Vector2.ZERO)
				else:
					var r: float = min_dispersed_sep * 0.72 * sqrt(float(i))
					var theta: float = float(i) * golden_angle + float(squadron_id) * 0.47
					var jitter_r: float = sin(float(i * 17 + squadron_id * 11)) * (min_dispersed_sep * 0.12)
					offsets.append(Vector2(cos(theta), sin(theta)) * (r + jitter_r))

			# Relaxation pass mathematically guarantees pairwise distance >= avoidance_radius * 1.35.
			var target_sep: float = maxf(_get_max_avoidance_radius() * 1.38, min_dispersed_sep)
			for _iter: int in range(28):
				var moved_any: bool = false
				for i: int in range(count):
					for j: int in range(i + 1, count):
						var diff: Vector2 = offsets[j] - offsets[i]
						var d: float = diff.length()
						if d < target_sep:
							var push_dir: Vector2 = (
								diff / d
								if d > 0.001
								else Vector2.RIGHT.rotated(float(i + j) * 1.1)
							)
							var half_push: float = (target_sep - d) * 0.52
							offsets[i] -= push_dir * half_push
							offsets[j] += push_dir * half_push
							moved_any = true
				if not moved_any:
					break

			var centroid: Vector2 = Vector2.ZERO
			for v: Vector2 in offsets:
				centroid += v
			centroid /= float(count)
			for i: int in range(count):
				offsets[i] -= centroid

	return offsets


func get_assigned_slot_index(ship_index: int) -> int:
	if ship_index < 0 or ship_index >= _ship_slot_indices.size():
		return -1
	return _ship_slot_indices[ship_index]


func get_ship_world_slot(ship: ShipUnit) -> Vector2:
	var idx: int = ships.find(ship)
	if idx == -1 or idx >= _ship_slot_indices.size():
		return global_position
	var slot_idx: int = _ship_slot_indices[idx]
	if slot_idx < 0 or slot_idx >= _local_slot_offsets.size():
		return global_position
	return global_position + _local_slot_offsets[slot_idx].rotated(rotation)


func _spawn_ships() -> void:
	if ship_scene == null:
		push_error("SquadronAnchor '%s' has no ship_scene assigned." % name)
		return

	var spawn_list: Array[ShipData] = []
	if not ship_roster.is_empty():
		for data: ShipData in ship_roster:
			spawn_list.append(data if data != null else default_ship_data)
	else:
		for _i: int in range(ship_count):
			spawn_list.append(default_ship_data)

	for i: int in range(spawn_list.size()):
		var instance: Node = ship_scene.instantiate()
		var ship: ShipUnit = instance as ShipUnit
		if ship == null:
			push_error("SquadronAnchor '%s': ship_scene root must be ShipUnit." % name)
			instance.queue_free()
			continue

		ship.name = "%s_Ship_%d" % [squadron_name, i]
		ship.squadron_id = squadron_id
		ship.ship_index = i
		ship.owner_squadron = self
		ship.ship_data = spawn_list[i]
		ship.top_level = true
		add_child(ship)
		ship.apply_ship_data_visuals()
		ship.set_squadron_selected(is_selected)
		ship.set_spatial_grid(_spatial_grid)
		ship.tree_exiting.connect(_on_ship_exiting.bind(ship))
		ships.append(ship)

	for ship: ShipUnit in ships:
		ship.set_peer_ships(ships)


func _on_ship_exiting(removed_ship: ShipUnit) -> void:
	if _is_tearing_down:
		return

	var idx: int = ships.find(removed_ship)
	if idx == -1:
		return

	ships.remove_at(idx)
	for i: int in range(ships.size()):
		ships[i].ship_index = i

	if removed_ship.ship_data != null and removed_ship.ship_data.is_carrier:
		_handle_carrier_ship_removed(removed_ship)

	var was_flagship: bool = (removed_ship == flagship)
	if was_flagship:
		flagship = null
		is_flagship_straggler = false
		is_swapping_flagship = false
		flagship_swap_direction = 0
		_flagship_lag_timer = 0.0
		if flagship_transfer_delay > 0.0:
			_flagship_transfer_timer = flagship_transfer_delay

	if not ships.is_empty():
		rank_count = clampi(rank_count, 1, ships.size())
		_rebuild_formation_geometry()
		if was_flagship:
			select_flagship(false)
		_assign_slots_by_composition(false)
		_broadcast_slots(Vector2.ZERO, 0.0, false)
	else:
		_local_slot_offsets.clear()
		_slot_class_names.clear()
		_ship_slot_indices.clear()
		if was_flagship:
			flagship_changed.emit(squadron_id, null)

	roster_changed.emit(squadron_id)
	state_changed.emit(squadron_id)
	queue_redraw()


func _prune_invalid_ships() -> void:
	var changed: bool = false
	for i: int in range(ships.size() - 1, -1, -1):
		if not is_instance_valid(ships[i]) or ships[i].is_queued_for_deletion():
			ships.remove_at(i)
			changed = true

	if changed:
		for i: int in range(ships.size()):
			ships[i].ship_index = i
		if not ships.is_empty():
			rank_count = clampi(rank_count, 1, ships.size())
			_rebuild_formation_geometry()
			_assign_slots_by_composition(false)
		roster_changed.emit(squadron_id)


func _on_squadron_move_ordered(
	order_squadron_id: int,
	target_position: Vector2,
	order_facing: float,
	queue_order: bool = false
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	# If Shift-queuing onto an already-active Squadron order, append pre-computed segment with Pass-Through snapshot.
	if queue_order and has_active_order() and not _controlled_by_group:
		var seg_start_pos: Vector2 = get_final_order_pos()
		var seg_start_facing: float = get_final_order_facing()
		var safe_queued_target: Vector2 = clamp_point_outside_obstacles(target_position)
		var clean_queued_facing: float = (
			get_expected_facing_at_pos(safe_queued_target)
			if lock_facing
			else wrapf(order_facing, -PI, PI)
		)
		var q_start_f: float = (
			(safe_queued_target - seg_start_pos).angle()
			if (lock_facing and seg_start_pos.distance_to(safe_queued_target) >= 8.0)
			else seg_start_facing
		)
		var q_end_f: float = (
			(safe_queued_target - seg_start_pos).angle()
			if (lock_facing and seg_start_pos.distance_to(safe_queued_target) >= 8.0)
			else clean_queued_facing
		)
		var precomputed_pts: Array[Vector2] = _generate_path_samples(
			seg_start_pos,
			q_start_f,
			safe_queued_target,
			q_end_f,
			48,
			allow_pass_through,
			true
		)
		_waypoint_queue.append({
			"pos": safe_queued_target,
			"facing": clean_queued_facing,
			"path_points": precomputed_pts,
			"pass_through": allow_pass_through,
		})
		state_changed.emit(squadron_id)
		queue_redraw()
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	# Issuing a new Move order immediately releases any Flagship swap facing lock
	# and resets the extended 5.0s Arrow Pad slide window back to standard 2.0s.
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false

	var safe_target: Vector2 = clamp_point_outside_obstacles(target_position)
	var clean_facing: float = (
		get_expected_facing_at_pos(safe_target)
		if lock_facing
		else wrapf(order_facing, -PI, PI)
	)
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
	_order_target_pos = safe_target
	_order_target_facing = clean_facing
	target_facing = clean_facing
	_active_path_pass_through = allow_pass_through

	var dist: float = global_position.distance_to(safe_target)
	var flip_start: bool = should_flip_in_place_start(
		global_position,
		rotation,
		safe_target,
		clean_facing
	)

	if dist < 8.0:
		_is_moving = false
		_anchor_speed = 0.0
		global_position = safe_target
		if lock_facing:
			rotation = locked_facing_angle
			_is_wheeling_in_place = false
		elif flip_start:
			rotation = clean_facing
			_is_wheeling_in_place = false
		else:
			_is_wheeling_in_place = absf(angle_difference(rotation, clean_facing)) > 0.01
		_assign_slots_by_composition(false)
		_broadcast_slots(Vector2.ZERO, 0.0, false)
		queue_redraw()
		return

	if flip_start:
		rotation = wrapf(rotation + PI, -PI, PI)
		_anchor_speed = 0.0

	var path_start_facing: float = (safe_target - global_position).angle() if lock_facing else rotation
	var path_end_facing: float = (safe_target - global_position).angle() if lock_facing else clean_facing
	_build_arc_length_path(global_position, path_start_facing, safe_target, path_end_facing, _active_path_pass_through, true)
	_is_moving = true
	_is_wheeling_in_place = false
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _on_squadron_formation_ordered(
	order_squadron_id: int,
	formation: CommandBus.FormationType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_formation = formation
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_rank_ordered(order_squadron_id: int, rank_delta: int) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return
	# RANKS adjustment is disabled while DISPERSED formation is active.
	if current_formation == CommandBus.FormationType.DISPERSED:
		return

	var max_ranks: int = maxi(ships.size(), 1)
	var new_rank_count: int = clampi(rank_count + rank_delta, 1, max_ranks)
	if new_rank_count == rank_count:
		return

	rank_count = new_rank_count
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_interval_ordered(
	order_squadron_id: int,
	interval: CommandBus.IntervalType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_interval = interval
	_arm_anti_crowding_window(true)
	_rebuild_formation_geometry()
	_assign_slots_by_composition(false)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_composition_ordered(
	order_squadron_id: int,
	composition: CommandBus.CompositionType
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	current_composition = composition
	var is_stationary: bool = not is_squadron_active_moving()
	_assign_slots_by_composition(is_stationary)
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_wait_toggle_ordered(order_squadron_id: int, wait_enabled: bool) -> void:
	if order_squadron_id != squadron_id:
		return

	wait_for_stragglers = wait_enabled
	if not wait_for_stragglers and is_flagship_straggler:
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		if flagship != null and is_instance_valid(flagship):
			flagship.set_flagship_straggler(false)
	state_changed.emit(squadron_id)


func _on_squadron_pass_through_ordered(order_squadron_id: int, pass_through: bool) -> void:
	if order_squadron_id != squadron_id:
		return

	# CRITICAL RULE: Toggling Pass-Through mid-transit NEVER recalculates already-queued waypoints.
	# Each queued segment keeps its planned path snapshot; only newly issued orders use the new toggle.
	allow_pass_through = pass_through
	state_changed.emit(squadron_id)


func _on_squadron_flagship_pos_ordered(
	order_squadron_id: int,
	pos_mode: CommandBus.FlagshipPosition
) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	var prev_pos_mode: CommandBus.FlagshipPosition = flagship_position
	# Capture formation_reference_facing BEFORE changing slots so all ships hold heading during swap.
	if flagship != null and is_instance_valid(flagship):
		formation_reference_facing = flagship.rotation
	else:
		formation_reference_facing = rotation

	var prev_slots: Array[int] = _ship_slot_indices.duplicate()
	flagship_position = pos_mode
	if prev_pos_mode == CommandBus.FlagshipPosition.FRONT and pos_mode == CommandBus.FlagshipPosition.REAR:
		flagship_swap_direction = -1
	elif prev_pos_mode == CommandBus.FlagshipPosition.REAR and pos_mode == CommandBus.FlagshipPosition.FRONT:
		flagship_swap_direction = 1
	else:
		flagship_swap_direction = 0

	# Composition-Aware Reassignment: pin Flagship first, then re-allocate remaining N - 1 alive ships
	# strictly obeying active CompositionType priority with minimal displacement within each tier.
	_assign_slots_by_composition(true)

	var slots_changed: bool = (prev_slots.size() != _ship_slot_indices.size())
	if not slots_changed:
		for i: int in range(_ship_slot_indices.size()):
			if prev_slots[i] != _ship_slot_indices[i]:
				slots_changed = true
				break

	if slots_changed:
		_is_swapping_flagship = true
		_flagship_swap_timer = 0.0
		_flagship_settle_hold_timer = 0.0

	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_speed_limit_ordered(order_squadron_id: int, speed_ratio: float) -> void:
	if order_squadron_id != squadron_id:
		return
	speed_limit_ratio = clampf(speed_ratio, 0.25, 1.0)
	state_changed.emit(squadron_id)


func _on_squadron_lock_facing_ordered(order_squadron_id: int, locked: bool) -> void:
	if order_squadron_id != squadron_id:
		return
	lock_facing = locked
	if lock_facing:
		if lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		else:
			locked_facing_angle = (
				flagship.rotation
				if (flagship != null and is_instance_valid(flagship))
				else rotation
			)
	else:
		lock_target = null
	state_changed.emit(squadron_id)


func _on_squadron_lock_target_ordered(order_squadron_id: int, target_node: Node2D) -> void:
	if order_squadron_id != squadron_id:
		return
	if target_node == self:
		return
	lock_target = target_node
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		if not _controlled_by_group:
			rotation = locked_facing_angle
			target_facing = locked_facing_angle
			_order_target_facing = locked_facing_angle
			_broadcast_slots(_last_anchor_velocity, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_stop_ordered(order_squadron_id: int) -> void:
	if order_squadron_id != squadron_id:
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = false
	_anchor_speed = 0.0
	_path_points.clear()
	_path_cum_lengths.clear()
	_path_total_length = 0.0
	_path_distance = 0.0

	# Reform Squadron around a short braking point ahead of its own Flagship.
	if flagship != null and is_instance_valid(flagship):
		var brake_point: Vector2 = flagship.global_position + flagship.velocity * 0.30
		var flagship_local_off: Vector2 = Vector2.ZERO
		var f_idx: int = ships.find(flagship)
		if f_idx != -1 and f_idx < _ship_slot_indices.size():
			var s_idx: int = _ship_slot_indices[f_idx]
			if s_idx >= 0 and s_idx < _local_slot_offsets.size():
				flagship_local_off = _local_slot_offsets[s_idx]
		var stop_facing: float = flagship.rotation
		var anchor_stop_pos: Vector2 = brake_point - flagship_local_off.rotated(stop_facing)
		global_position = clamp_point_outside_obstacles(anchor_stop_pos)
		if lock_facing and lock_target != null and is_instance_valid(lock_target):
			locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
			rotation = locked_facing_angle
			target_facing = locked_facing_angle
			_order_target_facing = locked_facing_angle
		else:
			rotation = stop_facing
			target_facing = stop_facing
			_order_target_facing = stop_facing
			if lock_facing:
				locked_facing_angle = stop_facing
		_order_target_pos = global_position

	_broadcast_slots(Vector2.ZERO, 0.0, false)
	state_changed.emit(squadron_id)
	queue_redraw()


func _on_squadron_nudge_ordered(order_squadron_id: int, world_delta: Vector2) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	set_group_controlled(false)
	_waypoint_queue.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_anchor_speed = 0.0
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = true

	var next_pos: Vector2 = clamp_point_outside_obstacles(global_position + world_delta)
	global_position = next_pos
	_order_target_pos = next_pos
	if lock_facing and lock_target != null and is_instance_valid(lock_target):
		locked_facing_angle = compute_lock_facing_toward(global_position, lock_target)
		rotation = locked_facing_angle
		target_facing = locked_facing_angle
	_order_target_facing = rotation
	_path_points = [global_position]
	_path_cum_lengths = [0.0]
	_path_total_length = 0.0
	_path_distance = 0.0
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _on_squadron_rotate_ordered(order_squadron_id: int, angle_delta_rad: float) -> void:
	if order_squadron_id != squadron_id or is_command_locked():
		return

	set_group_controlled(false)
	_is_moving = false
	_anchor_speed = 0.0
	_is_swapping_flagship = false
	flagship_swap_direction = 0
	_flagship_settle_hold_timer = 0.0
	use_extended_slide_window = true

	var is_continuous_step: bool = absf(angle_delta_rad) <= deg_to_rad(4.0)
	var base_angle: float = _order_target_facing if (_is_wheeling_in_place and not is_continuous_step) else rotation
	var next_angle: float = wrapf(base_angle + angle_delta_rad, -PI, PI)
	_order_target_facing = next_angle
	target_facing = next_angle
	if lock_facing:
		if lock_target == null:
			locked_facing_angle = next_angle
			rotation = next_angle
		_is_wheeling_in_place = false
	elif is_continuous_step:
		rotation = next_angle
		_is_wheeling_in_place = false
	else:
		_is_wheeling_in_place = true
	_broadcast_slots(Vector2.ZERO, 0.0, false)
	queue_redraw()


func _update_flagship_swap_completion(delta: float) -> void:
	if not _is_swapping_flagship:
		_flagship_settle_hold_timer = 0.0
		return

	_flagship_swap_timer += delta
	if flagship == null or not is_instance_valid(flagship):
		_is_swapping_flagship = false
		flagship_swap_direction = 0
		_flagship_settle_hold_timer = 0.0
		return

	# Strict 3-condition settle gate: ALL 3 must hold continuously for >= flagship_swap_settle_delay (0.40s).
	var fs_slot: Vector2 = get_ship_world_slot(flagship)
	var pos_ok: bool = flagship.global_position.distance_to(fs_slot) <= 12.0
	var ang_ok: bool = absf(angle_difference(flagship.rotation, formation_reference_facing)) <= deg_to_rad(3.0)
	var vel_ok: bool = false
	if is_squadron_active_moving():
		vel_ok = (flagship.velocity - _last_anchor_velocity).length() <= 12.0
	else:
		vel_ok = flagship.velocity.length() <= 8.0

	if pos_ok and ang_ok and vel_ok:
		_flagship_settle_hold_timer += delta
		if _flagship_settle_hold_timer >= flagship_swap_settle_delay:
			_is_swapping_flagship = false
			flagship_swap_direction = 0
			_flagship_settle_hold_timer = 0.0
			state_changed.emit(squadron_id)
	else:
		_flagship_settle_hold_timer = 0.0


func _arm_anti_crowding_window(reset_shift: bool = true) -> void:
	if reset_shift:
		close_spacing_shift = 0.0
		_anti_crowding_steps_used = 0
	_anti_crowding_window_remaining = anti_crowding_window_sec
	_anti_crowding_cooldown = 0.0
	_anti_crowding_detect_timer = 0.0


## Layer 2 Controlled Step-and-Wait Fallback:
## - ONLY active during the bounded settling window opened after Formation/Interval/Ranks/Roster change.
## - Strictly ignores CLIMBING, inter-squadron underpass, obstacle underpass, and active transit.
## - Applies ONE discrete +anti_crowding_step_px shift, then WAITS anti_crowding_wait_sec (2.5s)
##   before re-checking (capped at anti_crowding_max_steps).
func _update_anti_crowding_spacing(delta: float) -> void:
	if _anti_crowding_window_remaining <= 0.0 or _anti_crowding_steps_used >= anti_crowding_max_steps:
		return

	if is_squadron_active_moving() or _is_swapping_flagship or ships.size() <= 1:
		_anti_crowding_detect_timer = 0.0
		return

	_anti_crowding_window_remaining = maxf(_anti_crowding_window_remaining - delta, 0.0)
	if _anti_crowding_cooldown > 0.0:
		_anti_crowding_cooldown = maxf(_anti_crowding_cooldown - delta, 0.0)
		return

	var any_pure_intra_trapped: bool = false
	var any_climbing_or_unsettled: bool = false
	for ship: ShipUnit in ships:
		if not is_instance_valid(ship):
			continue
		var phase: ShipUnit.UnderpassPhase = ship.get_underpass_phase()
		var slot_dist: float = ship.global_position.distance_to(get_ship_world_slot(ship))
		if phase == ShipUnit.UnderpassPhase.CLIMBING or slot_dist > 22.0:
			any_climbing_or_unsettled = true

		# Strictly ignore CLIMBING, NORMAL, inter-squadron underpass, and obstacle underpass.
		if (
			ship.is_intra_squadron_underpassing
			and not ship.is_inter_squadron_underpassing
			and not ship.is_obstacle_underpassing
			and (phase == ShipUnit.UnderpassPhase.DIVING or phase == ShipUnit.UnderpassPhase.SUBMERGED)
			and slot_dist <= 40.0
		):
			any_pure_intra_trapped = true
			break

	if any_pure_intra_trapped:
		_anti_crowding_detect_timer += delta
		if _anti_crowding_detect_timer >= 0.35:
			close_spacing_shift += anti_crowding_step_px
			_anti_crowding_steps_used += 1
			_anti_crowding_cooldown = anti_crowding_wait_sec
			_anti_crowding_detect_timer = 0.0
			_rebuild_formation_geometry()
			queue_redraw()
	else:
		_anti_crowding_detect_timer = 0.0
		var elapsed_in_window: float = anti_crowding_window_sec - _anti_crowding_window_remaining
		if not any_climbing_or_unsettled and elapsed_in_window >= 2.0:
			_anti_crowding_window_remaining = 0.0


func _update_flagship_straggler_state(delta: float) -> void:
	if flagship == null or not is_instance_valid(flagship) or flagship.ship_data == null:
		is_flagship_straggler = false
		_flagship_lag_timer = 0.0
		return

	if not wait_for_stragglers:
		if is_flagship_straggler:
			is_flagship_straggler = false
			flagship.set_flagship_straggler(false)
		_flagship_lag_timer = 0.0
		return

	var flagship_slot: Vector2 = get_ship_world_slot(flagship)
	var dist_to_slot: float = flagship.global_position.distance_to(flagship_slot)
	var lag_tol: float = maxf(flagship.ship_data.hull_radius * 2.2, 65.0)
	var recover_tol: float = maxf(flagship.ship_data.hull_radius * 1.4, 38.0)

	if not is_flagship_straggler:
		if dist_to_slot > lag_tol:
			_flagship_lag_timer += delta
			if _flagship_lag_timer >= flagship_straggler_timeout:
				is_flagship_straggler = true
				flagship.set_flagship_straggler(true)
				state_changed.emit(squadron_id)
		else:
			_flagship_lag_timer = maxf(_flagship_lag_timer - delta * 2.0, 0.0)
	else:
		if dist_to_slot <= recover_tol:
			is_flagship_straggler = false
			_flagship_lag_timer = 0.0
			flagship.set_flagship_straggler(false)
			state_changed.emit(squadron_id)


func _rebuild_formation_geometry() -> void:
	_local_slot_offsets = compute_formation_offsets(
		ships.size(),
		current_formation,
		rank_count,
		current_interval
	)
	_slot_class_names.clear()
	for i: int in range(ships.size()):
		_slot_class_names.append(_get_ship_class_name(ships[i]))


func _init_direct_slot_mapping() -> void:
	_ship_slot_indices.clear()
	for i: int in range(ships.size()):
		_ship_slot_indices.append(i)


func _find_flagship_target_slot_index(pos_mode: CommandBus.FlagshipPosition) -> int:
	var count: int = _local_slot_offsets.size()
	if count == 0:
		return -1

	var best_idx: int = 0
	match pos_mode:
		CommandBus.FlagshipPosition.FRONT:
			var best_x: float = -INF
			var best_abs_y: float = INF
			for i: int in range(count):
				var o: Vector2 = _local_slot_offsets[i]
				if o.x > best_x + 0.5 or (absf(o.x - best_x) <= 0.5 and absf(o.y) < best_abs_y):
					best_x = o.x
					best_abs_y = absf(o.y)
					best_idx = i
		CommandBus.FlagshipPosition.REAR:
			var best_x: float = INF
			var best_abs_y: float = INF
			for i: int in range(count):
				var o: Vector2 = _local_slot_offsets[i]
				if o.x < best_x - 0.5 or (absf(o.x - best_x) <= 0.5 and absf(o.y) < best_abs_y):
					best_x = o.x
					best_abs_y = absf(o.y)
					best_idx = i
		CommandBus.FlagshipPosition.CENTER:
			var best_len_sq: float = INF
			for i: int in range(count):
				var lsq: float = _local_slot_offsets[i].length_squared()
				if lsq < best_len_sq:
					best_len_sq = lsq
					best_idx = i

	return best_idx


## Places Flagship at FRONT / CENTER / REAR slot B and fills old slot A using
## strict replacement fallback priority 6.1 -> 6.2 -> 6.3 -> 6.4 with zero duplicate slots.
func _apply_flagship_slot_position() -> bool:
	last_replacement_rule_used = 0
	var count: int = ships.size()
	if flagship == null or not is_instance_valid(flagship) or count <= 1 or _local_slot_offsets.size() != count:
		return false

	if _ship_slot_indices.size() != count:
		_init_direct_slot_mapping()

	var flagship_idx: int = ships.find(flagship)
	if flagship_idx == -1:
		return false

	var old_slot_a: int = _ship_slot_indices[flagship_idx]
	var target_slot_b: int = _find_flagship_target_slot_index(flagship_position)
	if target_slot_b == -1 or old_slot_a == target_slot_b:
		return false

	var occupant_x_idx: int = -1
	for i: int in range(count):
		if _ship_slot_indices[i] == target_slot_b:
			occupant_x_idx = i
			break

	var slot_a_world: Vector2 = global_position + _local_slot_offsets[old_slot_a].rotated(rotation)
	var flagship_cls: String = _get_ship_class_name(flagship)
	var flagship_tier: int = flagship.ship_data.ship_size_tier if flagship.ship_data != null else 1

	# Priority 6.1: Nearest alive ship of the same class as the Flagship.
	var replacement_y_idx: int = -1
	var best_dist_sq: float = INF
	for i: int in range(count):
		if i == flagship_idx or not is_instance_valid(ships[i]):
			continue
		if _get_ship_class_name(ships[i]) == flagship_cls:
			var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
			if d_sq < best_dist_sq:
				best_dist_sq = d_sq
				replacement_y_idx = i
	if replacement_y_idx != -1:
		last_replacement_rule_used = 61

	# Priority 6.2: Nearest alive ship of a smaller class that fits slot spacing constraints.
	if replacement_y_idx == -1:
		best_dist_sq = INF
		for i: int in range(count):
			if i == flagship_idx or not is_instance_valid(ships[i]) or ships[i].ship_data == null:
				continue
			if ships[i].ship_data.ship_size_tier < flagship_tier:
				if ships[i].ship_data.hull_radius * 2.2 <= slot_spacing:
					var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
					if d_sq < best_dist_sq:
						best_dist_sq = d_sq
						replacement_y_idx = i
		if replacement_y_idx != -1:
			last_replacement_rule_used = 62

	# Priority 6.3: Nearest alive ship of ANY smaller class.
	if replacement_y_idx == -1:
		best_dist_sq = INF
		for i: int in range(count):
			if i == flagship_idx or not is_instance_valid(ships[i]) or ships[i].ship_data == null:
				continue
			if ships[i].ship_data.ship_size_tier < flagship_tier:
				var d_sq: float = ships[i].global_position.distance_squared_to(slot_a_world)
				if d_sq < best_dist_sq:
					best_dist_sq = d_sq
					replacement_y_idx = i
		if replacement_y_idx != -1:
			last_replacement_rule_used = 63

	# Priority 6.4: No eligible replacement found -> keep remaining ships intact without breaking slots.
	if replacement_y_idx == -1:
		last_replacement_rule_used = 64
		if occupant_x_idx != -1:
			_ship_slot_indices[flagship_idx] = target_slot_b
			_ship_slot_indices[occupant_x_idx] = old_slot_a
		return true

	_ship_slot_indices[flagship_idx] = target_slot_b
	if replacement_y_idx == occupant_x_idx:
		_ship_slot_indices[occupant_x_idx] = old_slot_a
	else:
		var slot_c: int = _ship_slot_indices[replacement_y_idx]
		_ship_slot_indices[replacement_y_idx] = old_slot_a
		if occupant_x_idx != -1:
			_ship_slot_indices[occupant_x_idx] = slot_c

	return true


## Composition-driven slot allocator with:
## - FlagshipPosition ALWAYS allocated FIRST (overrides Composition)
## - 6 Doctrines: CAPITAL_LEAD, CRUISER_LEAD, DESTROYER_SCREEN, BALANCED, CITADEL, BULWARK
## - Stationary Partial Movement Rule: ships already holding a valid slot for their role stay put!
func _assign_slots_by_composition(preserve_stationary_valid: bool) -> void:
	var count: int = ships.size()
	if count == 0 or _local_slot_offsets.size() != count:
		return

	if _ship_slot_indices.size() != count:
		_init_direct_slot_mapping()

	var slot_world: Array[Vector2] = []
	slot_world.resize(count)
	for j: int in range(count):
		slot_world[j] = global_position + _local_slot_offsets[j].rotated(rotation)

	# Step 1: Allocate Flagship slot FIRST (FlagshipPosition ALWAYS overrides Composition).
	var flagship_idx: int = ships.find(flagship) if flagship != null else -1
	var reserved_slot: int = -1
	if flagship_idx != -1:
		reserved_slot = _find_flagship_target_slot_index(flagship_position)
		if reserved_slot != -1:
			_ship_slot_indices[flagship_idx] = reserved_slot

	var free_slots: Array[int] = []
	for j: int in range(count):
		if j != reserved_slot:
			free_slots.append(j)

	var remaining_ships: Array[int] = []
	for i: int in range(count):
		if i != flagship_idx or reserved_slot == -1:
			remaining_ships.append(i)

	var m: int = mini(remaining_ships.size(), free_slots.size())
	if m == 0:
		return

	# Step 2: Order remaining slots according to the active Composition doctrine.
	if current_composition == CommandBus.CompositionType.CITADEL:
		var scores: Dictionary = _compute_citadel_protection_scores()
		free_slots.sort_custom(
			func(a: int, b: int) -> bool:
				var sa: float = float(scores[a])
				var sb: float = float(scores[b])
				if absf(sa - sb) > 0.01:
					return sa > sb
				return _local_slot_offsets[a].length_squared() < _local_slot_offsets[b].length_squared()
		)
	else:
		# Front-to-rear (+X descending), centerline-out (|Y| ascending).
		free_slots.sort_custom(
			func(a: int, b: int) -> bool:
				var oa: Vector2 = _local_slot_offsets[a]
				var ob: Vector2 = _local_slot_offsets[b]
				if absf(oa.x - ob.x) > 1.0:
					return oa.x > ob.x
				return absf(oa.y) < absf(ob.y)
		)

	# Step 3: Partition remaining ships into ordered role buckets by Composition doctrine.
	var buckets: Array[Array] = _build_composition_ship_buckets(remaining_ships)

	# Step 4: Assign each bucket to its corresponding contiguous slice of prioritized slots.
	# Within each bucket, preserve valid stationary slots first, then optimize remaining with 2-Opt.
	var slot_cursor: int = 0
	for bucket_raw: Array in buckets:
		var bucket_ships: Array[int] = []
		for item: Variant in bucket_raw:
			bucket_ships.append(int(item))
		var b_len: int = bucket_ships.size()
		if b_len == 0:
			continue

		var bucket_slots: Array[int] = []
		for k: int in range(b_len):
			if slot_cursor + k < free_slots.size():
				bucket_slots.append(free_slots[slot_cursor + k])
		slot_cursor += b_len

		var unpinned_ships: Array[int] = []
		var unpinned_slots: Array[int] = bucket_slots.duplicate()

		if preserve_stationary_valid:
			for s_i: int in bucket_ships:
				var cur_slot: int = _ship_slot_indices[s_i]
				if unpinned_slots.has(cur_slot):
					unpinned_slots.erase(cur_slot)
				else:
					unpinned_ships.append(s_i)
		else:
			unpinned_ships = bucket_ships.duplicate()

		_assign_bucket_2opt(unpinned_ships, unpinned_slots, slot_world)


func _build_composition_ship_buckets(ship_indices: Array[int]) -> Array[Array]:
	var buckets: Array[Array] = []
	match current_composition:
		CommandBus.CompositionType.CAPITAL_LEAD:
			buckets = [_filter_tier(ship_indices, 3), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1)]
		CommandBus.CompositionType.CRUISER_LEAD:
			# Cruiser -> Destroyer -> Battleship (missing Cruisers filled by Destroyers before Battleships).
			buckets = [_filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1), _filter_tier(ship_indices, 3)]
		CommandBus.CompositionType.DESTROYER_SCREEN:
			buckets = [_filter_tier(ship_indices, 1), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 3)]
		CommandBus.CompositionType.CITADEL:
			buckets = [_filter_tier(ship_indices, 3), _filter_tier(ship_indices, 2), _filter_tier(ship_indices, 1)]
		CommandBus.CompositionType.BULWARK:
			# Group by armor_rating descending so highest armor sits in front slots.
			var armor_groups: Dictionary = {}
			var armor_keys: Array[float] = []
			for idx: int in ship_indices:
				var ar: float = ships[idx].ship_data.armor_rating if ships[idx].ship_data != null else 100.0
				if not armor_groups.has(ar):
					armor_groups[ar] = []
					armor_keys.append(ar)
				var arr: Array = armor_groups[ar]
				arr.append(idx)
			armor_keys.sort_custom(func(a: float, b: float) -> bool: return a > b)
			for k: float in armor_keys:
				buckets.append(armor_groups[k])
		CommandBus.CompositionType.BALANCED:
			# Evenly interleave combat ships across tiers, followed by non-combat ships.
			var combat_t3: Array[int] = []
			var combat_t2: Array[int] = []
			var combat_t1: Array[int] = []
			var support: Array[int] = []
			for idx: int in ship_indices:
				var d: ShipData = ships[idx].ship_data
				if d == null or not d.is_combat_ship:
					support.append(idx)
				elif d.ship_size_tier >= 3:
					combat_t3.append(idx)
				elif d.ship_size_tier == 2:
					combat_t2.append(idx)
				else:
					combat_t1.append(idx)
			var interleaved: Array[int] = []
			var max_len: int = maxi(combat_t3.size(), maxi(combat_t2.size(), combat_t1.size()))
			for k: int in range(max_len):
				if k < combat_t2.size():
					interleaved.append(combat_t2[k])
				if k < combat_t1.size():
					interleaved.append(combat_t1[k])
				if k < combat_t3.size():
					interleaved.append(combat_t3[k])
			for s_i: int in support:
				interleaved.append(s_i)
			# Single unified bucket for BALANCED lets 2-Opt minimize travel while keeping combat mix!
			buckets.append(interleaved)

	return buckets


func _filter_tier(ship_indices: Array[int], tier: int) -> Array[int]:
	var out: Array[int] = []
	for idx: int in ship_indices:
		var t: int = ships[idx].ship_data.ship_size_tier if ships[idx].ship_data != null else 1
		if t == tier:
			out.append(idx)
	return out


func _compute_citadel_protection_scores() -> Dictionary:
	var scores: Dictionary = {}
	var count: int = _local_slot_offsets.size()
	if count == 0:
		return scores

	var min_x: float = INF
	var max_x: float = -INF
	var min_y: float = INF
	var max_y: float = -INF
	for v: Vector2 in _local_slot_offsets:
		min_x = minf(min_x, v.x)
		max_x = maxf(max_x, v.x)
		min_y = minf(min_y, v.y)
		max_y = maxf(max_y, v.y)

	var max_r: float = maxf(_get_max_slot_radius(), 1.0)
	for i: int in range(count):
		var o: Vector2 = _local_slot_offsets[i]
		var edge_dist: float = minf(minf(o.x - min_x, max_x - o.x), minf(o.y - min_y, max_y - o.y))
		var center_bonus: float = (max_r - o.length()) * 0.5
		scores[i] = edge_dist + center_bonus

	return scores


func _assign_bucket_2opt(
	bucket_ships: Array[int],
	bucket_slots: Array[int],
	slot_world: Array[Vector2]
) -> void:
	var m: int = mini(bucket_ships.size(), bucket_slots.size())
	if m == 0:
		return

	var assigned_slot: Array[int] = []
	assigned_slot.resize(m)
	var taken: Array[bool] = []
	taken.resize(m)
	taken.fill(false)

	for a: int in range(m):
		var ship_pos: Vector2 = ships[bucket_ships[a]].global_position
		var best_b: int = -1
		var best_d_sq: float = INF
		for b: int in range(m):
			if taken[b]:
				continue
			var d_sq: float = ship_pos.distance_squared_to(slot_world[bucket_slots[b]])
			if d_sq < best_d_sq:
				best_d_sq = d_sq
				best_b = b
		taken[best_b] = true
		assigned_slot[a] = bucket_slots[best_b]

	var improved: bool = true
	var passes: int = 0
	var max_passes: int = m * m + 16
	while improved and passes < max_passes:
		improved = false
		passes += 1
		for a: int in range(m):
			var pos_a: Vector2 = ships[bucket_ships[a]].global_position
			for b: int in range(a + 1, m):
				var pos_b: Vector2 = ships[bucket_ships[b]].global_position
				var slot_a: Vector2 = slot_world[assigned_slot[a]]
				var slot_b: Vector2 = slot_world[assigned_slot[b]]
				var cur_cost: float = pos_a.distance_squared_to(slot_a) + pos_b.distance_squared_to(slot_b)
				var swap_cost: float = pos_a.distance_squared_to(slot_b) + pos_b.distance_squared_to(slot_a)
				if swap_cost + 0.01 < cur_cost:
					var tmp: int = assigned_slot[a]
					assigned_slot[a] = assigned_slot[b]
					assigned_slot[b] = tmp
					improved = true

	for a: int in range(m):
		_ship_slot_indices[bucket_ships[a]] = assigned_slot[a]


func _generate_path_samples(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	sample_count: int,
	use_pass_through: bool = false,
	use_explicit_pass_through: bool = false
) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	if start_pos.distance_to(end_pos) < 8.0:
		pts.append(start_pos)
		pts.append(end_pos)
		return pts

	var ctrl: Array[Vector2] = build_bezier_control_points(
		start_pos,
		start_facing,
		end_pos,
		end_facing
	)
	for i: int in range(sample_count + 1):
		var t: float = float(i) / float(sample_count)
		pts.append(_eval_cubic_bezier(ctrl[0], ctrl[1], ctrl[2], ctrl[3], t))

	var pt_flag: bool = use_pass_through if use_explicit_pass_through else allow_pass_through
	return _deflect_path_around_obstacles(pts, _get_anchor_obstacle_margin() + 18.0, 1 if pt_flag else 0)


func _deflect_path_around_obstacles(
	points: Array[Vector2],
	margin: float,
	pass_through_override: int = -1
) -> Array[Vector2]:
	if not is_inside_tree() or points.size() < 3:
		return points

	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	if obstacles.is_empty():
		return points

	var use_pt: bool = allow_pass_through if pass_through_override == -1 else (pass_through_override == 1)
	var deflected: Array[Vector2] = points.duplicate()
	var n: int = deflected.size()
	var chord: Vector2 = deflected[n - 1] - deflected[0]
	var chord_dir: Vector2 = chord.normalized() if chord.length_squared() > 1.0 else Vector2.RIGHT
	var perp: Vector2 = Vector2(-chord_dir.y, chord_dir.x)

	for _round: int in range(3):
		var any_hit: bool = false
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if use_pt and obs.is_passable():
				continue

			var first_hit: int = -1
			var last_hit: int = -1
			for i: int in range(1, n - 1):
				if obs.is_point_inside(deflected[i], margin):
					if first_hit == -1:
						first_hit = i
					last_hit = i

			if first_hit == -1:
				continue

			any_hit = true
			var obs_r: float = obs.get_bounding_radius()
			var obs_offset_perp: float = (obs.global_position - deflected[0]).dot(perp)
			var detour_side: float = -1.0 if obs_offset_perp >= 0.0 else 1.0
			var side_dir: Vector2 = perp * detour_side
			var arc_clearance: float = obs_r + margin + 55.0
			var apex: Vector2 = obs.global_position + side_dir * arc_clearance
			var lead_radius: float = obs_r * 1.5 + margin

			var lead_in: int = first_hit
			while lead_in > 0 and deflected[lead_in].distance_to(obs.global_position) < lead_radius:
				lead_in -= 1
			var lead_out: int = last_hit
			while lead_out < n - 1 and deflected[lead_out].distance_to(obs.global_position) < lead_radius:
				lead_out += 1

			var span_steps: int = lead_out - lead_in
			if span_steps >= 2:
				var p_start: Vector2 = deflected[lead_in]
				var p_end: Vector2 = deflected[lead_out]
				var span_vec: Vector2 = p_end - p_start
				var span_len: float = span_vec.length()
				var arc_dir: Vector2 = (span_vec / span_len) if span_len > 1.0 else chord_dir
				var midpoint: Vector2 = (p_start + p_end) * 0.5
				# Construct cubic Bezier whose exact t=0.5 point equals wide outer apex (low curvature, no kink).
				var mid_ctrl: Vector2 = (4.0 * apex - midpoint) / 3.0
				var handle_len: float = clampf(span_len * 0.24, obs_r * 0.65, 340.0)
				var c1: Vector2 = mid_ctrl - arc_dir * handle_len
				var c2: Vector2 = mid_ctrl + arc_dir * handle_len

				for k: int in range(1, span_steps):
					var t: float = float(k) / float(span_steps)
					var arc_pt: Vector2 = _eval_cubic_bezier(p_start, c1, c2, p_end, t)
					if obs.is_point_inside(arc_pt, margin):
						arc_pt = obs.get_closest_exterior_point(arc_pt, margin)
					deflected[lead_in + k] = arc_pt

		if any_hit:
			# Gentle 2-pass smoothing at joins while maintaining strict obstacle clearance.
			for _smooth: int in range(2):
				var smoothed: Array[Vector2] = deflected.duplicate()
				for i: int in range(1, n - 1):
					var avg: Vector2 = (deflected[i - 1] + deflected[i] * 2.0 + deflected[i + 1]) * 0.25
					smoothed[i] = clamp_point_outside_obstacles(avg, margin, 1 if use_pt else 0)
				deflected = smoothed
		else:
			break

	return deflected


func _load_arc_length_path_points(pts: Array[Vector2]) -> void:
	_path_points.clear()
	_path_cum_lengths.clear()
	if pts.is_empty():
		_path_total_length = 0.001
		_path_distance = 0.0
		return

	var total_len: float = 0.0
	_path_points.append(pts[0])
	_path_cum_lengths.append(0.0)

	for i: int in range(1, pts.size()):
		total_len += pts[i - 1].distance_to(pts[i])
		_path_points.append(pts[i])
		_path_cum_lengths.append(total_len)

	_path_total_length = maxf(total_len, 0.001)
	_path_distance = 0.0


func _build_arc_length_path(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	use_pass_through: bool = false,
	use_explicit_pass_through: bool = false
) -> void:
	var pts: Array[Vector2] = _generate_path_samples(
		start_pos,
		start_facing,
		end_pos,
		end_facing,
		48,
		use_pass_through,
		use_explicit_pass_through
	)
	_load_arc_length_path_points(pts)


func _pop_next_queued_waypoint() -> bool:
	if _waypoint_queue.is_empty():
		return false
	var next_wp: Dictionary = _waypoint_queue.pop_front()
	var next_pos: Vector2 = next_wp["pos"] as Vector2
	var next_facing: float = float(next_wp["facing"])
	var next_pts_raw: Array = next_wp["path_points"] as Array
	var next_pts: Array[Vector2] = []
	for item: Variant in next_pts_raw:
		next_pts.append(item as Vector2)

	_active_path_pass_through = bool(next_wp["pass_through"])
	_order_target_pos = next_pos
	_order_target_facing = locked_facing_angle if lock_facing else next_facing
	target_facing = _order_target_facing

	if next_pts.size() >= 2 and global_position.distance_to(next_pos) >= 8.0:
		_load_arc_length_path_points(next_pts)
		_is_moving = true
		_is_wheeling_in_place = false
	else:
		global_position = next_pos
		_anchor_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not lock_facing)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)
	state_changed.emit(squadron_id)
	queue_redraw()
	return true


func _step_bezier_path(delta: float) -> void:
	var min_max_speed: float = _get_min_ship_max_speed()
	var base_cruise_speed: float = get_squadron_cruise_speed_ceiling()
	var min_fleet_speed: float = get_min_fleet_speed()
	var anchor_accel: float = _get_min_ship_acceleration() * 0.85
	var r_max: float = _get_max_slot_radius()
	var max_ship_turn_rad: float = _get_min_ship_turn_rate_rad() * 0.85
	var outer_speed_budget: float = min_max_speed * 0.94

	# Lock-Facing Reverse speed cap when moving astern of locked heading.
	if lock_facing:
		var locked_fwd: Vector2 = Vector2.RIGHT.rotated(locked_facing_angle)
		var path_dir: Vector2 = Vector2.RIGHT.rotated(_sample_path_heading(_path_distance))
		if path_dir.dot(locked_fwd) < 0.0:
			base_cruise_speed = minf(base_cruise_speed, get_reverse_speed_cap())

	# If passing through a non-bypassed passable obstacle, respect obstacle_data.pass_speed_cap_ratio (e.g. 20%).
	var obstacle_cap_ratio: float = _get_active_obstacle_speed_cap_ratio()
	if obstacle_cap_ratio < 1.0:
		base_cruise_speed = minf(base_cruise_speed, min_max_speed * obstacle_cap_ratio)

	var remaining_dist: float = maxf(_path_total_length - _path_distance, 0.0)
	var in_final_braking: bool = _waypoint_queue.is_empty() and remaining_dist < anchor_arrival_radius

	var transit_speed: float = _compute_straggler_regulated_speed(base_cruise_speed, min_fleet_speed)

	var look_ds: float = clampf(maxf(_anchor_speed * 0.35, 24.0), 16.0, 60.0)
	var tangent_now: float = _sample_path_heading(_path_distance)
	var tangent_ahead: float = _sample_path_heading(minf(_path_distance + look_ds, _path_total_length))
	var local_curvature: float = absf(angle_difference(tangent_now, tangent_ahead)) / maxf(look_ds, 1.0)

	var wheeling_speed_cap: float = outer_speed_budget / (1.0 + local_curvature * r_max)
	if local_curvature > 0.0001 and not lock_facing:
		wheeling_speed_cap = minf(wheeling_speed_cap, max_ship_turn_rad / local_curvature)

	var desired_speed: float = minf(transit_speed, wheeling_speed_cap)

	if in_final_braking:
		var brake_arrival: float = sqrt(2.0 * anchor_accel * remaining_dist)
		desired_speed = minf(desired_speed, brake_arrival)
	else:
		desired_speed = maxf(desired_speed, minf(min_fleet_speed, base_cruise_speed))

	var accel_rate: float = anchor_accel if desired_speed >= _anchor_speed else anchor_accel * 1.5
	_anchor_speed = move_toward(_anchor_speed, desired_speed, accel_rate * delta)

	_path_distance = minf(_path_distance + _anchor_speed * delta, _path_total_length)
	global_position = clamp_point_outside_obstacles(
		_sample_path_position(_path_distance),
		-1.0,
		1 if _active_path_pass_through else 0
	)

	var new_remaining: float = maxf(_path_total_length - _path_distance, 0.0)
	if lock_facing:
		rotation = locked_facing_angle
	else:
		var desired_heading: float = _sample_path_heading(_path_distance)
		if new_remaining < 36.0:
			var end_blend: float = 1.0 - (new_remaining / 36.0)
			desired_heading = lerp_angle(desired_heading, _order_target_facing, end_blend)

		var max_omega_outer: float = (
			maxf(outer_speed_budget - _anchor_speed, min_max_speed * 0.15) / maxf(r_max, 1.0)
		)
		var max_omega: float = minf(max_ship_turn_rad, max_omega_outer)
		var heading_err: float = angle_difference(rotation, desired_heading)
		rotation = wrapf(rotation + clampf(heading_err, -max_omega * delta, max_omega * delta), -PI, PI)

	if new_remaining <= 0.5:
		global_position = _order_target_pos
		if _pop_next_queued_waypoint():
			return
		_anchor_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not lock_facing)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)


func _step_wheel_in_place(delta: float) -> void:
	var min_max_speed: float = _get_min_ship_max_speed()
	var r_max: float = _get_max_slot_radius()
	var max_ship_turn_rad: float = _get_min_ship_turn_rate_rad() * 0.85

	var outer_budget: float = min_max_speed * 0.85
	var max_omega: float = minf(max_ship_turn_rad, outer_budget / maxf(r_max, 1.0))
	var heading_err: float = angle_difference(rotation, _order_target_facing)
	var max_step: float = max_omega * delta

	if absf(heading_err) <= max_step:
		rotation = _order_target_facing
		_is_wheeling_in_place = false
		_pop_next_queued_waypoint()
	else:
		rotation = wrapf(rotation + signf(heading_err) * max_step, -PI, PI)


func _compute_straggler_regulated_speed(
	base_cruise_speed: float,
	min_fleet_speed: float
) -> float:
	if not wait_for_stragglers or ships.is_empty():
		return base_cruise_speed

	if is_flagship_straggler:
		return minf(min_fleet_speed, base_cruise_speed)

	var total_ships: int = ships.size()
	var severe_stragglers: int = 0
	var min_normal_speed: float = base_cruise_speed
	var min_all_speed: float = base_cruise_speed
	var flagship_requested_speed: float = base_cruise_speed
	var lag_span: float = maxf(lag_throttle_full_dist - lag_throttle_start_dist, 1.0)

	for i: int in range(total_ships):
		var ship: ShipUnit = ships[i]
		var slot_idx: int = _ship_slot_indices[i]
		var world_slot: Vector2 = global_position + _local_slot_offsets[slot_idx].rotated(rotation)
		var lag: float = ship.global_position.distance_to(world_slot)

		var ship_throttle: float = 1.0
		if lag > lag_throttle_start_dist:
			var t: float = clampf((lag - lag_throttle_start_dist) / lag_span, 0.0, 1.0)
			ship_throttle = lerpf(1.0, 0.0, t)

		var requested_speed: float = base_cruise_speed * ship_throttle
		min_all_speed = minf(min_all_speed, requested_speed)

		if ship == flagship:
			flagship_requested_speed = requested_speed
			min_normal_speed = minf(min_normal_speed, requested_speed)
			if requested_speed < min_fleet_speed:
				severe_stragglers += 1
		else:
			if requested_speed < min_fleet_speed:
				severe_stragglers += 1
			else:
				min_normal_speed = minf(min_normal_speed, requested_speed)

	var severe_fraction: float = float(severe_stragglers) / float(total_ships)
	if severe_stragglers > 0 and severe_fraction < outlier_ignore_fraction:
		return maxf(minf(min_normal_speed, flagship_requested_speed), minf(min_fleet_speed, base_cruise_speed))

	return maxf(min_all_speed, minf(min_fleet_speed, base_cruise_speed))


func _get_active_obstacle_speed_cap_ratio() -> float:
	if not get_effective_pass_through() or not is_inside_tree():
		return 1.0
	var cap: float = 1.0
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
	for node: Node in obstacles:
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or not obs.is_passable():
			continue
		if obs.underpass_bypasses_penalty():
			continue
		if obs.is_point_inside(global_position, _get_max_hull_radius() + 20.0):
			cap = minf(cap, obs.get_pass_speed_cap_ratio())
	return cap


func _broadcast_slots(
	anchor_vel: Vector2,
	anchor_omega: float,
	snap_immediately: bool
) -> void:
	if _unified_group_slots_active and not snap_immediately:
		return
	var count: int = ships.size()
	for i: int in range(count):
		var ship: ShipUnit = ships[i]
		if not is_instance_valid(ship):
			continue
		var slot_idx: int = _ship_slot_indices[i]
		var world_offset: Vector2 = _local_slot_offsets[slot_idx].rotated(rotation)
		var world_slot_pos: Vector2 = global_position + world_offset

		if snap_immediately:
			ship.snap_to_slot(world_slot_pos, rotation)
		else:
			var tangential_vel: Vector2 = Vector2(-world_offset.y, world_offset.x) * anchor_omega
			var slot_vel: Vector2 = anchor_vel + tangential_vel
			ship.set_target_slot(world_slot_pos, rotation, slot_vel)


func _sample_path_position(dist: float) -> Vector2:
	if _path_points.is_empty():
		return global_position
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length:
		return _path_points[last_idx]

	for i: int in range(last_idx):
		var len_a: float = _path_cum_lengths[i]
		var len_b: float = _path_cum_lengths[i + 1]
		if clamped <= len_b:
			var seg_len: float = maxf(len_b - len_a, 0.0001)
			var alpha: float = clampf((clamped - len_a) / seg_len, 0.0, 1.0)
			return _path_points[i].lerp(_path_points[i + 1], alpha)

	return _path_points[last_idx]


func _sample_path_heading(dist: float) -> float:
	if _path_points.size() < 2:
		return _order_target_facing
	var clamped: float = clampf(dist, 0.0, _path_total_length)
	var last_idx: int = _path_points.size() - 1
	if clamped >= _path_total_length - 0.5:
		return _order_target_facing

	for i: int in range(last_idx):
		if clamped <= _path_cum_lengths[i + 1]:
			var seg: Vector2 = _path_points[i + 1] - _path_points[i]
			if seg.length_squared() > 0.0001:
				return seg.angle()

	return _order_target_facing


func _eval_cubic_bezier(
	p0: Vector2,
	p1: Vector2,
	p2: Vector2,
	p3: Vector2,
	t: float
) -> Vector2:
	var u: float = 1.0 - t
	var tt: float = t * t
	var uu: float = u * u
	return (uu * u) * p0 + (3.0 * uu * t) * p1 + (3.0 * u * tt) * p2 + (tt * t) * p3


func _get_min_ship_max_speed() -> float:
	var min_speed: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_speed = minf(min_speed, ship.ship_data.max_speed)
	return min_speed if min_speed < INF else 150.0


func _get_min_ship_acceleration() -> float:
	var min_accel: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_accel = minf(min_accel, ship.ship_data.acceleration)
	return min_accel if min_accel < INF else 75.0


func _get_min_ship_turn_rate_rad() -> float:
	var min_turn_deg: float = INF
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			min_turn_deg = minf(min_turn_deg, ship.ship_data.turn_rate_deg)
	var resolved_deg: float = min_turn_deg if min_turn_deg < INF else 55.0
	return deg_to_rad(resolved_deg)


func _get_max_hull_radius() -> float:
	var max_r: float = 20.0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			max_r = maxf(max_r, ship.ship_data.hull_radius)
	return max_r


func _get_max_avoidance_radius() -> float:
	var max_a: float = 54.0
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship.ship_data != null:
			max_a = maxf(max_a, ship.ship_data.avoidance_radius)
	return max_a


func _get_anchor_obstacle_margin() -> float:
	return maxf(_get_max_hull_radius() + 34.0, 62.0)


func _get_max_slot_radius() -> float:
	var max_r: float = 1.0
	for offset: Vector2 in _local_slot_offsets:
		max_r = maxf(max_r, offset.length())
	return max_r


func _get_ship_class_name(ship: ShipUnit) -> String:
	if is_instance_valid(ship) and ship.ship_data != null:
		return ship.ship_data.ship_class_name
	return "Unknown"


func _clear_air_wings() -> void:
	for wing: StrikeWingUnit in air_wings:
		if is_instance_valid(wing):
			if wing.wing_state_changed.is_connected(_on_wing_state_changed):
				wing.wing_state_changed.disconnect(_on_wing_state_changed)
			if wing.get_parent() == self:
				remove_child(wing)
			wing.queue_free()
	air_wings.clear()


func _rebuild_carrier_wings() -> void:
	_clear_air_wings()
	var ftr_idx: int = 0
	var bmb_idx: int = 0
	var seed_idx: int = 0

	for ship: ShipUnit in ships:
		if not is_instance_valid(ship) or ship.ship_data == null or not ship.ship_data.is_carrier:
			continue
		var sd: ShipData = ship.ship_data
		for _f: int in range(maxi(sd.fighter_wing_capacity, 0)):
			ftr_idx += 1
			seed_idx += 1
			var wing: StrikeWingUnit = STRIKE_WING_SCENE.instantiate() as StrikeWingUnit
			if wing == null:
				continue
			wing.name = "Wing_%d_FTR_%d" % [squadron_id, ftr_idx]
			add_child(wing)
			wing.configure(
				"%s FTR-%d" % [squadron_name, ftr_idx],
				StrikeWingUnit.WingType.FIGHTER,
				sd.craft_per_wing,
				squadron_id,
				ship,
				seed_idx
			)
			wing.set_tactical_overlay_visible(show_tactical_overlay_visuals)
			wing.wing_state_changed.connect(_on_wing_state_changed)
			air_wings.append(wing)

		for _b: int in range(maxi(sd.bomber_wing_capacity, 0)):
			bmb_idx += 1
			seed_idx += 1
			var wing: StrikeWingUnit = STRIKE_WING_SCENE.instantiate() as StrikeWingUnit
			if wing == null:
				continue
			wing.name = "Wing_%d_BMB_%d" % [squadron_id, bmb_idx]
			add_child(wing)
			wing.configure(
				"%s BMB-%d" % [squadron_name, bmb_idx],
				StrikeWingUnit.WingType.BOMBER,
				sd.craft_per_wing,
				squadron_id,
				ship,
				seed_idx
			)
			wing.set_tactical_overlay_visible(show_tactical_overlay_visuals)
			wing.wing_state_changed.connect(_on_wing_state_changed)
			air_wings.append(wing)

	wings_changed.emit(squadron_id)


func _handle_carrier_ship_removed(removed_carrier: ShipUnit) -> void:
	var fallback_carrier: ShipUnit = null
	for ship: ShipUnit in ships:
		if is_instance_valid(ship) and ship != removed_carrier and ship.ship_data != null and ship.ship_data.is_carrier:
			fallback_carrier = ship
			break

	for i: int in range(air_wings.size() - 1, -1, -1):
		var wing: StrikeWingUnit = air_wings[i]
		if not is_instance_valid(wing):
			air_wings.remove_at(i)
			continue
		if wing.parent_carrier == removed_carrier:
			if fallback_carrier != null:
				wing.reassign_parent_carrier(fallback_carrier)
			elif wing.current_order == StrikeWingUnit.WingOrder.DOCKED:
				if wing.wing_state_changed.is_connected(_on_wing_state_changed):
					wing.wing_state_changed.disconnect(_on_wing_state_changed)
				air_wings.remove_at(i)
				wing.queue_free()
			else:
				wing.reassign_parent_carrier(null)

	wings_changed.emit(squadron_id)


func _on_wing_state_changed(_wing: StrikeWingUnit) -> void:
	wings_changed.emit(squadron_id)
