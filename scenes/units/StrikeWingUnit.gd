class_name StrikeWingUnit
extends Node2D

## Independent Strike Craft Layer (z_index = 15) for Carrier Fighter Wings & Bomber Wings.
## - Flies completely above the main fleet layer (top_level = true).
## - NEVER registered in SpatialHashGrid, NEVER collides with Ship hull_radius,
##   and NEVER triggers Ship 3-Phase Underpass.
## - Steps strictly using SimulationClock.get_sim_delta(delta).
## - Terminology: always "Wings" (Fighter Wings / Bomber Wings).

signal wing_state_changed(wing: StrikeWingUnit)

enum WingType {
	FIGHTER,
	BOMBER,
}

enum WingOrder {
	DOCKED,
	CAP,
	INTERCEPT,
	STRIKE,
	RECALL,
}

const FIGHTER_MAX_SPEED: float = 260.0 # 520.0 km/s (Option 2: 1 px = 2.0 km)
const FIGHTER_TURN_RATE_DEG: float = 150.0
const BOMBER_MAX_SPEED: float = 210.0 # 420.0 km/s
const BOMBER_TURN_RATE_DEG: float = 105.0

@export var cap_orbit_radius: float = 140.0
@export var intercept_orbit_radius: float = 78.0
@export var dock_distance: float = 24.0

var wing_name: String = "SQ-1 FTR-1"
var wing_type: WingType = WingType.FIGHTER
var current_order: WingOrder = WingOrder.DOCKED
var craft_count: int = 4
var owner_squadron_id: int = 1
var parent_carrier: ShipUnit = null
var target_node: Node2D = null
var target_pos: Vector2 = Vector2.ZERO

var is_selected: bool = false
var show_tactical_overlay: bool = false
var is_orphaned: bool = false

var velocity: Vector2 = Vector2.ZERO
var current_speed: float = 0.0

var _orbit_angle: float = 0.0
var _strike_overshoot_timer: float = 0.0
var _strike_pass_dir: Vector2 = Vector2.RIGHT
var _wing_seed_angle: float = 0.0


func _ready() -> void:
	top_level = true
	z_index = 15
	if not CommandBus.wing_order_issued.is_connected(_on_wing_order_issued):
		CommandBus.wing_order_issued.connect(_on_wing_order_issued)
	_sync_docked_visibility()


func _exit_tree() -> void:
	if CommandBus.wing_order_issued.is_connected(_on_wing_order_issued):
		CommandBus.wing_order_issued.disconnect(_on_wing_order_issued)


func configure(
	p_name: String,
	p_type: WingType,
	p_craft_count: int,
	p_squadron_id: int,
	p_carrier: ShipUnit,
	p_seed_idx: int
) -> void:
	wing_name = p_name
	wing_type = p_type
	craft_count = clampi(p_craft_count, 1, 8)
	owner_squadron_id = p_squadron_id
	parent_carrier = p_carrier
	is_orphaned = (p_carrier == null or not is_instance_valid(p_carrier))
	_wing_seed_angle = float(p_seed_idx) * 1.37
	_orbit_angle = _wing_seed_angle
	current_order = WingOrder.DOCKED
	velocity = Vector2.ZERO
	current_speed = 0.0
	if parent_carrier != null and is_instance_valid(parent_carrier):
		global_position = parent_carrier.global_position
		global_rotation = parent_carrier.global_rotation
	_sync_docked_visibility()
	queue_redraw()


func get_max_speed() -> float:
	return FIGHTER_MAX_SPEED if wing_type == WingType.FIGHTER else BOMBER_MAX_SPEED


func get_turn_rate_rad() -> float:
	return deg_to_rad(FIGHTER_TURN_RATE_DEG if wing_type == WingType.FIGHTER else BOMBER_TURN_RATE_DEG)


func get_wing_type_label() -> String:
	return "FIGHTER" if wing_type == WingType.FIGHTER else "BOMBER"


func get_order_label() -> String:
	match current_order:
		WingOrder.DOCKED:
			return "DOCKED"
		WingOrder.CAP:
			return "CAP"
		WingOrder.INTERCEPT:
			return "INTERCEPT"
		WingOrder.STRIKE:
			return "STRIKE"
		WingOrder.RECALL:
			return "RECALL"
	return "DOCKED"


func set_selected(selected: bool) -> void:
	if is_selected != selected:
		is_selected = selected
		queue_redraw()


func set_tactical_overlay_visible(active: bool) -> void:
	if show_tactical_overlay != active:
		show_tactical_overlay = active
		queue_redraw()


func reassign_parent_carrier(new_carrier: ShipUnit) -> void:
	parent_carrier = new_carrier
	is_orphaned = (parent_carrier == null or not is_instance_valid(parent_carrier))
	if is_orphaned and current_order == WingOrder.RECALL:
		current_order = WingOrder.CAP
		target_node = null
		target_pos = global_position
		wing_state_changed.emit(self)


func apply_order(order_type: WingOrder, p_target_pos: Vector2 = Vector2.ZERO, p_target_node: Node2D = null) -> void:
	var was_docked: bool = (current_order == WingOrder.DOCKED)

	if order_type == WingOrder.RECALL:
		if parent_carrier == null or not is_instance_valid(parent_carrier):
			# Orphaned Wing cannot dock; fall back to local CAP hold.
			current_order = WingOrder.CAP
			target_node = null
			target_pos = global_position
			wing_state_changed.emit(self)
			queue_redraw()
			return
		if was_docked:
			wing_state_changed.emit(self)
			return
		current_order = WingOrder.RECALL
		target_node = parent_carrier
		target_pos = parent_carrier.global_position
		wing_state_changed.emit(self)
		queue_redraw()
		return

	if order_type == WingOrder.DOCKED:
		current_order = WingOrder.DOCKED
		target_node = null
		velocity = Vector2.ZERO
		current_speed = 0.0
		_sync_docked_visibility()
		wing_state_changed.emit(self)
		queue_redraw()
		return

	# Launching from Carrier bay if currently DOCKED.
	if was_docked:
		if parent_carrier != null and is_instance_valid(parent_carrier):
			global_position = parent_carrier.global_position + Vector2(18.0, 0.0).rotated(parent_carrier.global_rotation)
			global_rotation = parent_carrier.global_rotation
		current_speed = get_max_speed() * 0.55
		velocity = Vector2.RIGHT.rotated(global_rotation) * current_speed

	current_order = order_type
	target_node = p_target_node if (p_target_node != null and is_instance_valid(p_target_node)) else null
	if target_node != null:
		target_pos = target_node.global_position
	elif p_target_pos != Vector2.ZERO or order_type != WingOrder.CAP:
		target_pos = p_target_pos
	elif parent_carrier != null and is_instance_valid(parent_carrier):
		target_pos = parent_carrier.global_position
	else:
		target_pos = global_position

	_strike_overshoot_timer = 0.0
	_sync_docked_visibility()
	wing_state_changed.emit(self)
	queue_redraw()


func _on_wing_order_issued(
	wing_instance_ids: Array[int],
	order_type: int,
	p_target_pos: Vector2,
	p_target_node: Node2D
) -> void:
	if not wing_instance_ids.has(get_instance_id()):
		return
	var safe_order: WingOrder = clampi(order_type, int(WingOrder.DOCKED), int(WingOrder.RECALL)) as WingOrder
	apply_order(safe_order, p_target_pos, p_target_node)


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_wing_physics(step_dt)

	if visible and (is_selected or show_tactical_overlay):
		queue_redraw()


func _step_wing_physics(delta: float) -> void:
	if target_node != null and not is_instance_valid(target_node):
		target_node = null
	if parent_carrier != null and not is_instance_valid(parent_carrier):
		parent_carrier = null
		is_orphaned = true

	if current_order == WingOrder.DOCKED:
		if parent_carrier != null:
			global_position = parent_carrier.global_position
			global_rotation = parent_carrier.global_rotation
		velocity = Vector2.ZERO
		current_speed = 0.0
		visible = false
		return

	visible = true
	var max_spd: float = get_max_speed()
	var turn_rad: float = get_turn_rate_rad()
	var desired_point: Vector2 = global_position

	match current_order:
		WingOrder.CAP:
			var center: Vector2 = _resolve_cap_center()
			var omega: float = (max_spd * 0.85) / maxf(cap_orbit_radius, 40.0)
			_orbit_angle = wrapf(_orbit_angle + omega * delta, -PI, PI)
			var lead_angle: float = _orbit_angle + 0.42
			desired_point = center + Vector2(cos(lead_angle), sin(lead_angle)) * cap_orbit_radius

		WingOrder.INTERCEPT:
			var tgt: Vector2 = target_node.global_position if target_node != null else target_pos
			target_pos = tgt
			var dist_to_tgt: float = global_position.distance_to(tgt)
			if dist_to_tgt > intercept_orbit_radius * 1.15:
				desired_point = tgt
			else:
				var omega: float = max_spd / maxf(intercept_orbit_radius, 35.0)
				_orbit_angle = wrapf(_orbit_angle + omega * delta, -PI, PI)
				desired_point = tgt + Vector2(cos(_orbit_angle), sin(_orbit_angle)) * intercept_orbit_radius

		WingOrder.STRIKE:
			var tgt: Vector2 = target_node.global_position if target_node != null else target_pos
			target_pos = tgt
			if _strike_overshoot_timer > 0.0:
				_strike_overshoot_timer = maxf(_strike_overshoot_timer - delta, 0.0)
				desired_point = global_position + _strike_pass_dir * 160.0
			else:
				desired_point = tgt
				if global_position.distance_to(tgt) <= 34.0:
					_strike_pass_dir = Vector2.RIGHT.rotated(global_rotation)
					_strike_overshoot_timer = 0.72

		WingOrder.RECALL:
			if parent_carrier == null:
				current_order = WingOrder.CAP
				target_node = null
				target_pos = global_position
				wing_state_changed.emit(self)
				return
			var carrier_pos: Vector2 = parent_carrier.global_position
			target_pos = carrier_pos
			if global_position.distance_to(carrier_pos) <= dock_distance:
				current_order = WingOrder.DOCKED
				global_position = carrier_pos
				velocity = Vector2.ZERO
				current_speed = 0.0
				_sync_docked_visibility()
				wing_state_changed.emit(self)
				queue_redraw()
				return
			desired_point = carrier_pos

	var to_target: Vector2 = desired_point - global_position
	var steer_dir: Vector2 = to_target.normalized() if to_target.length_squared() > 1.0 else Vector2.RIGHT.rotated(global_rotation)
	steer_dir = _apply_massive_obstacle_detour(steer_dir, max_spd)

	if steer_dir.length_squared() > 0.01:
		var desired_angle: float = steer_dir.angle()
		var ang_err: float = angle_difference(global_rotation, desired_angle)
		var max_step: float = turn_rad * delta
		global_rotation = wrapf(global_rotation + clampf(ang_err, -max_step, max_step), -PI, PI)

	var accel: float = max_spd * 2.4
	current_speed = move_toward(current_speed, max_spd, accel * delta)
	velocity = Vector2.RIGHT.rotated(global_rotation) * current_speed
	global_position += velocity * delta
	_clamp_outside_detour_obstacles()


func _apply_massive_obstacle_detour(desired_dir: Vector2, max_spd: float) -> Vector2:
	if not is_inside_tree():
		return desired_dir
	var margin: float = 28.0
	var lookahead: float = maxf(max_spd * 0.55, 95.0)
	var deflect: Vector2 = Vector2.ZERO
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or obs.obstacle_data == null:
			continue
		if not obs.obstacle_data.wings_must_detour:
			continue
		var obs_r: float = obs.get_bounding_radius() + margin
		var to_obs: Vector2 = obs.global_position - global_position
		var dist: float = to_obs.length()
		if dist > obs_r + lookahead:
			continue
		var avoid_vec: Vector2 = obs.get_avoidance_vector(global_position, desired_dir * max_spd, margin)
		if avoid_vec.length_squared() > 0.001:
			deflect += avoid_vec * 2.2
		elif dist < obs_r + lookahead * 0.85:
			var proj: float = to_obs.dot(desired_dir)
			if proj > 0.0 and proj < lookahead + obs_r:
				var perp: Vector2 = to_obs - desired_dir * proj
				if perp.length() < obs_r:
					var side: Vector2 = (
						-perp.normalized()
						if perp.length_squared() > 1.0
						else Vector2(-desired_dir.y, desired_dir.x)
					)
					var weight: float = clampf(1.0 - (perp.length() / maxf(obs_r, 1.0)), 0.25, 1.0)
					deflect += side * (weight * 2.0)
	if deflect.length_squared() > 0.001:
		return (desired_dir + deflect).normalized()
	return desired_dir


func _clamp_outside_detour_obstacles() -> void:
	if not is_inside_tree():
		return
	var margin: float = 18.0
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs) or obs.obstacle_data == null:
			continue
		if not obs.obstacle_data.wings_must_detour:
			continue
		if obs.is_point_inside(global_position, margin):
			global_position = obs.get_closest_exterior_point(global_position, margin)


func _resolve_cap_center() -> Vector2:
	if target_node != null and is_instance_valid(target_node):
		target_pos = target_node.global_position
		return target_pos
	if parent_carrier != null and is_instance_valid(parent_carrier):
		target_pos = parent_carrier.global_position
		return target_pos
	return target_pos


func _sync_docked_visibility() -> void:
	visible = (current_order != WingOrder.DOCKED)


func _draw() -> void:
	if not visible:
		return

	# Clean Screen Visuals: only draw flight path/target vector when Wing is selected or holding Spacebar.
	if is_selected or show_tactical_overlay:
		var world_goal: Vector2 = _resolve_draw_goal()
		var local_goal: Vector2 = to_local(world_goal)
		var line_col: Color = _get_order_color()
		_draw_dashed_line_local(Vector2.ZERO, local_goal, line_col, 1.5, 9.0, 6.0)
		draw_arc(local_goal, 11.0, 0.0, TAU, 18, line_col, 1.5, true)
		if current_order == WingOrder.CAP:
			draw_arc(local_goal, cap_orbit_radius, 0.0, TAU, 36, Color(line_col.r, line_col.g, line_col.b, 0.25), 1.2, true)

	if is_selected:
		draw_arc(Vector2.ZERO, 24.0, 0.0, TAU, 24, Color(0.20, 0.98, 1.0, 0.90), 1.8, true)

	# Draw V-formation cluster of individual Fighter or Bomber strike craft (+X bow).
	var offsets: Array[Vector2] = _compute_craft_v_offsets()
	for off: Vector2 in offsets:
		if wing_type == WingType.FIGHTER:
			_draw_fighter_craft(off)
		else:
			_draw_bomber_craft(off)


func _resolve_draw_goal() -> Vector2:
	if current_order == WingOrder.CAP:
		return _resolve_cap_center()
	if current_order == WingOrder.RECALL and parent_carrier != null and is_instance_valid(parent_carrier):
		return parent_carrier.global_position
	if target_node != null and is_instance_valid(target_node):
		return target_node.global_position
	return target_pos


func _get_order_color() -> Color:
	match current_order:
		WingOrder.CAP:
			return Color(0.25, 0.94, 1.0, 0.78)
		WingOrder.INTERCEPT:
			return Color(1.0, 0.80, 0.22, 0.84)
		WingOrder.STRIKE:
			return Color(1.0, 0.36, 0.30, 0.86)
		WingOrder.RECALL:
			return Color(0.55, 0.95, 0.58, 0.78)
	return Color(0.65, 0.82, 0.92, 0.65)


func _compute_craft_v_offsets() -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var step_x: float = 9.0 if wing_type == WingType.FIGHTER else 11.0
	var step_y: float = 8.5 if wing_type == WingType.FIGHTER else 10.5
	for i: int in range(craft_count):
		if i == 0:
			pts.append(Vector2(6.0, 0.0))
		else:
			var rank: int = ceili(float(i) * 0.5)
			var side: float = 1.0 if (i % 2 == 1) else -1.0
			pts.append(Vector2(6.0 - float(rank) * step_x, side * float(rank) * step_y))
	return pts


func _draw_fighter_craft(center: Vector2) -> void:
	# Crisp delta-wing arrowhead pointing +X.
	var poly: PackedVector2Array = PackedVector2Array([
		center + Vector2(6.5, 0.0),
		center + Vector2(-4.5, 4.5),
		center + Vector2(-2.2, 0.0),
		center + Vector2(-4.5, -4.5),
	])
	draw_colored_polygon(poly, Color(0.70, 0.96, 1.0, 0.95))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[0]]), Color(0.10, 0.40, 0.52, 0.95), 1.0, true)


func _draw_bomber_craft(center: Vector2) -> void:
	# Heavier twin-hull strike bomber pointing +X.
	var poly: PackedVector2Array = PackedVector2Array([
		center + Vector2(7.0, -2.5),
		center + Vector2(7.0, 2.5),
		center + Vector2(1.0, 5.5),
		center + Vector2(-6.0, 4.2),
		center + Vector2(-4.5, 0.0),
		center + Vector2(-6.0, -4.2),
		center + Vector2(1.0, -5.5),
	])
	draw_colored_polygon(poly, Color(1.0, 0.78, 0.28, 0.96))
	draw_polyline(PackedVector2Array([poly[0], poly[1], poly[2], poly[3], poly[4], poly[5], poly[6], poly[0]]), Color(0.45, 0.26, 0.06, 0.95), 1.0, true)


func _draw_dashed_line_local(
	from_pt: Vector2,
	to_pt: Vector2,
	col: Color,
	width: float,
	dash_len: float,
	gap_len: float
) -> void:
	var diff: Vector2 = to_pt - from_pt
	var total: float = diff.length()
	if total < 2.0:
		return
	var dir: Vector2 = diff / total
	var dist: float = 0.0
	var step: float = dash_len + gap_len
	while dist < total:
		var seg_end: float = minf(dist + dash_len, total)
		draw_line(from_pt + dir * dist, from_pt + dir * seg_end, col, width, true)
		dist += step
