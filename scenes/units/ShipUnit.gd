class_name ShipUnit
extends Node2D

## Lightweight kinematic Node2D ship with:
## - True velocity/angular inertia & 2-second RCS planar translation
## - SpatialHashGrid neighbor lookup (O(1) average per ship)
## - 3-Phase Space Underpass: 1.0s DIVING (<=75%) -> SUBMERGED (100% ships/bypassed, or obstacle cap) -> 1.0s CLIMBING (<=75%)
## - Lookahead trigger (current_speed * underpass_dive_duration) before hull_radius
## - Flagship Swap locked facing, moving Front->Rear sidestep, Lock-Facing / Reverse (<=50% speed)
## - Interval autonomy scaling & Flagship/Selection/Straggler visuals
## Orientation convention: 0 radians (+X, right) is always Bow (Forward).

enum UnderpassPhase {
	NORMAL,
	DIVING,
	SUBMERGED,
	CLIMBING,
}

class AvoidanceResult:
	var vector: Vector2 = Vector2.ZERO
	var urgency: float = 0.0
	var forward_block: float = 0.0
	var depenetration: Vector2 = Vector2.ZERO
	var wants_underpass: bool = false
	var wants_intra_squadron_underpass: bool = false
	var wants_inter_squadron_underpass: bool = false
	var wants_obstacle_underpass: bool = false
	var inside_non_bypass_obstacle: bool = false
	var obstacle_speed_cap_ratio: float = 1.0


static var BASE_HULL_POLYGON: PackedVector2Array = PackedVector2Array([
	Vector2(24.0, 0.0),
	Vector2(14.0, 6.0),
	Vector2(-4.0, 8.0),
	Vector2(-18.0, 6.0),
	Vector2(-22.0, 3.0),
	Vector2(-20.0, 0.0),
	Vector2(-22.0, -3.0),
	Vector2(-18.0, -6.0),
	Vector2(-4.0, -8.0),
	Vector2(14.0, -6.0),
])

const UNDERPASS_Z_INDEX: int = -5
const UNDERPASS_HYSTERESIS_PX: float = 18.0

@export var ship_data: ShipData

@onready var hull_polygon: Polygon2D = $HullPolygon
@onready var bridge_polygon: Polygon2D = $BridgePolygon
@onready var hull_sprite_node: Sprite2D = $HullSprite

var active_hitbox_polygon: PackedVector2Array = PackedVector2Array()

var squadron_id: int = 0
var ship_index: int = 0
var owner_squadron: SquadronAnchor = null
var is_flagship: bool = false
var is_flagship_straggler: bool = false
var is_squadron_selected: bool = false
var is_intra_squadron_underpassing: bool = false
var is_inter_squadron_underpassing: bool = false
var is_obstacle_underpassing: bool = false
var use_extended_slide_window: bool = false
var squadron_flagship: ShipUnit = null

var target_slot_pos: Vector2 = Vector2.ZERO
var target_slot_facing: float = 0.0
var target_slot_velocity: Vector2 = Vector2.ZERO
var velocity: Vector2 = Vector2.ZERO
var angular_velocity: float = 0.0
var current_speed: float = 0.0

var _spatial_grid: SpatialHashGrid = null
var _peer_ships: Array[ShipUnit] = []
var _neighbor_buffer: Array[ShipUnit] = []
var _is_rcs_mode: bool = true
var _underpass_phase: UnderpassPhase = UnderpassPhase.NORMAL
var _underpass_blend: float = 0.0
var _active_speed_cap_ratio: float = 1.0
var _straggler_pulse_time: float = 0.0
var _warned_missing_data: bool = false


func _ready() -> void:
	add_to_group("ships")
	apply_ship_data_visuals()


func apply_ship_data_visuals() -> void:
	if ship_data == null:
		return
	var visual_mult: float = lerpf(1.0, ship_data.underpass_scale, _underpass_blend)
	var final_scale: float = ship_data.visual_scale * visual_mult
	var scale_vec: Vector2 = Vector2(final_scale, final_scale)

	if ship_data.hull_sprite != null and hull_sprite_node != null:
		hull_sprite_node.visible = true
		hull_sprite_node.texture = ship_data.hull_sprite
		hull_sprite_node.scale = scale_vec
		if hull_polygon != null:
			hull_polygon.visible = false
		if bridge_polygon != null:
			bridge_polygon.visible = false

		var base_poly: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(
			ship_data.hull_sprite,
			ship_data.hitbox_epsilon
		)
		var scaled_poly: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in base_poly:
			scaled_poly.append(pt * ship_data.visual_scale)
		active_hitbox_polygon = scaled_poly
	else:
		if hull_sprite_node != null:
			hull_sprite_node.visible = false
			hull_sprite_node.texture = null
		if hull_polygon != null:
			hull_polygon.visible = true
			hull_polygon.scale = scale_vec
			hull_polygon.color = ship_data.hull_color
		if bridge_polygon != null:
			bridge_polygon.visible = true
			bridge_polygon.scale = scale_vec
			bridge_polygon.color = ship_data.hull_color.darkened(0.35)

		var fallback_poly: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in BASE_HULL_POLYGON:
			fallback_poly.append(pt * ship_data.visual_scale)
		active_hitbox_polygon = fallback_poly
	queue_redraw()


func _draw() -> void:
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	var visual_mult: float = lerpf(1.0, sub_scale, _underpass_blend)
	var hull_r: float = (ship_data.hull_radius if ship_data != null else 20.0) * visual_mult

	if is_squadron_selected:
		var sel_color: Color = Color(0.0, 0.92, 1.0, 0.62)
		draw_arc(Vector2.ZERO, hull_r + 7.0 * visual_mult, 0.0, TAU, 28, sel_color, 1.6, true)

	if is_flagship:
		var gold_bright: Color = Color(1.0, 0.80, 0.14, 0.96)
		var gold_fill: Color = Color(1.0, 0.78, 0.12, 0.12)
		var diamond_r: float = hull_r + 12.0 * visual_mult
		var diamond: PackedVector2Array = PackedVector2Array([
			Vector2(diamond_r, 0.0),
			Vector2(0.0, diamond_r * 0.82),
			Vector2(-diamond_r, 0.0),
			Vector2(0.0, -diamond_r * 0.82),
			Vector2(diamond_r, 0.0),
		])
		draw_colored_polygon(
			PackedVector2Array([diamond[0], diamond[1], diamond[2], diamond[3]]),
			gold_fill
		)
		draw_polyline(diamond, gold_bright, 2.2, true)
		draw_arc(Vector2.ZERO, hull_r + 14.5 * visual_mult, 0.0, TAU, 32, Color(1.0, 0.78, 0.12, 0.45), 1.4, true)

		var shaft_start: Vector2 = Vector2(diamond_r + 2.0, 0.0)
		var shaft_tip: Vector2 = Vector2(diamond_r + 24.0 * visual_mult, 0.0)
		draw_line(shaft_start, shaft_tip, gold_bright, 2.4, true)
		draw_line(shaft_tip, shaft_tip + Vector2(-8.0, -5.5) * visual_mult, gold_bright, 2.4, true)
		draw_line(shaft_tip, shaft_tip + Vector2(-8.0, 5.5) * visual_mult, gold_bright, 2.4, true)

		if is_flagship_straggler:
			var pulse: float = 0.5 + 0.5 * sin(_straggler_pulse_time * 7.5)
			var straggler_r: float = hull_r + (19.0 + pulse * 6.0) * visual_mult
			var amber_pulse: Color = Color(1.0, 0.52, 0.08, 0.45 + 0.50 * pulse)
			draw_arc(Vector2.ZERO, straggler_r, 0.0, TAU, 32, amber_pulse, 2.8, true)


func set_spatial_grid(grid: SpatialHashGrid) -> void:
	_spatial_grid = grid


func set_peer_ships(peers: Array[ShipUnit]) -> void:
	_peer_ships = peers


func set_is_flagship(flag: bool) -> void:
	if is_flagship != flag:
		is_flagship = flag
		if not is_flagship:
			is_flagship_straggler = false
		queue_redraw()


func set_flagship_straggler(straggler: bool) -> void:
	if is_flagship_straggler != straggler:
		is_flagship_straggler = straggler
		queue_redraw()


func set_squadron_selected(selected: bool) -> void:
	if is_squadron_selected != selected:
		is_squadron_selected = selected
		queue_redraw()


func set_squadron_flagship(leader: ShipUnit) -> void:
	squadron_flagship = leader


func is_in_rcs_mode() -> bool:
	return _is_rcs_mode


func get_underpass_phase() -> UnderpassPhase:
	return _underpass_phase


func is_underpassing() -> bool:
	return _underpass_phase == UnderpassPhase.DIVING or _underpass_phase == UnderpassPhase.SUBMERGED


func get_underpass_blend() -> float:
	return _underpass_blend


func is_lower_layer() -> bool:
	return _underpass_phase == UnderpassPhase.SUBMERGED or _underpass_blend >= 0.45


func get_current_visual_scale() -> float:
	if hull_sprite_node != null and hull_sprite_node.visible:
		return hull_sprite_node.scale.x
	if hull_polygon != null:
		return hull_polygon.scale.x
	var base: float = ship_data.visual_scale if ship_data != null else 1.0
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	return base * lerpf(1.0, sub_scale, _underpass_blend)


func get_altitude_scale_factor() -> float:
	var sub_scale: float = ship_data.underpass_scale if ship_data != null else 0.50
	return lerpf(1.0, sub_scale, _underpass_blend)


func get_squadron_is_moving() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.is_squadron_active_moving()
	return velocity.length() > 15.0 or target_slot_velocity.length() > 5.0


func get_squadron_current_max_speed() -> float:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.get_squadron_current_max_speed()
	return ship_data.max_speed if ship_data != null else 150.0


func get_allow_pass_through() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.get_effective_pass_through()
	return false


func get_allow_same_class_underpass() -> bool:
	if owner_squadron != null and is_instance_valid(owner_squadron):
		return owner_squadron.allow_same_class_underpass
	return true


func set_target_slot(
	slot_pos: Vector2,
	slot_facing: float,
	slot_velocity: Vector2 = Vector2.ZERO
) -> void:
	target_slot_pos = slot_pos
	target_slot_facing = wrapf(slot_facing, -PI, PI)
	target_slot_velocity = slot_velocity


func snap_to_slot(slot_pos: Vector2, slot_facing: float) -> void:
	target_slot_pos = slot_pos
	target_slot_facing = wrapf(slot_facing, -PI, PI)
	target_slot_velocity = Vector2.ZERO
	global_position = target_slot_pos
	rotation = target_slot_facing
	velocity = Vector2.ZERO
	angular_velocity = 0.0
	current_speed = 0.0
	_is_rcs_mode = true
	_underpass_phase = UnderpassPhase.NORMAL
	_underpass_blend = 0.0
	is_intra_squadron_underpassing = false
	is_inter_squadron_underpassing = false
	is_obstacle_underpassing = false
	_active_speed_cap_ratio = 1.0
	_update_underpass_visuals()


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	# Sub-step when running at accelerated speeds (e.g., 3x) to preserve identical steering stability.
	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_ship_physics(step_dt)


func _step_ship_physics(delta: float) -> void:
	if ship_data == null:
		if not _warned_missing_data:
			push_warning("ShipUnit '%s' has no ShipData assigned." % name)
			_warned_missing_data = true
		return

	if is_flagship_straggler:
		_straggler_pulse_time += delta
		queue_redraw()

	var effective_target_pos: Vector2 = target_slot_pos
	var swapping_flagship: bool = (
		owner_squadron != null
		and is_instance_valid(owner_squadron)
		and owner_squadron.is_swapping_flagship
	)
	var lock_facing_active: bool = (
		owner_squadron != null
		and is_instance_valid(owner_squadron)
		and owner_squadron.lock_facing
	)

	# Moving Front -> Rear Flagship Swap: Flagship holds forward heading, brakes, and sidesteps
	# slightly laterally so the rest of the formation overtakes it cleanly without spinning.
	var moving_flagship_front_to_rear: bool = (
		swapping_flagship
		and is_flagship
		and owner_squadron.flagship_swap_direction == -1
		and owner_squadron.is_squadron_active_moving()
	)
	if moving_flagship_front_to_rear:
		var ref_fwd: Vector2 = Vector2.RIGHT.rotated(owner_squadron.formation_reference_facing)
		var ref_starboard: Vector2 = Vector2(-ref_fwd.y, ref_fwd.x)
		var behind_dist: float = (global_position - target_slot_pos).dot(ref_fwd)
		if behind_dist > 18.0:
			effective_target_pos = target_slot_pos + ref_starboard * 30.0

	var to_slot: Vector2 = effective_target_pos - global_position
	var dist_to_slot: float = to_slot.length()
	var slot_speed: float = target_slot_velocity.length()

	var avoidance: AvoidanceResult = _evaluate_neighbors_and_obstacles(dist_to_slot)
	_update_3phase_underpass_state(avoidance, delta)

	var speed_limit_ratio: float = 1.0
	if owner_squadron != null and is_instance_valid(owner_squadron):
		speed_limit_ratio = owner_squadron.speed_limit_ratio
		# Allow catch-up headroom above cruise limit if ship lags, while honoring explicit slow limits.
		if dist_to_slot > 80.0 and not lock_facing_active:
			speed_limit_ratio = minf(1.0, speed_limit_ratio + 0.15)

	var effective_max_speed: float = ship_data.max_speed * minf(_active_speed_cap_ratio, speed_limit_ratio)

	# Special Mode A: Lock Facing / Reverse Movement (never spin nose toward rear waypoints!).
	if lock_facing_active:
		_is_rcs_mode = false
		_step_lock_facing_mode(
			delta,
			to_slot,
			dist_to_slot,
			owner_squadron.locked_facing_angle,
			effective_max_speed,
			avoidance
		)
	# Special Mode B: Moving Front -> Rear Flagship overtake (hold forward facing, brake & sidestep).
	elif moving_flagship_front_to_rear:
		_is_rcs_mode = true
		_step_locked_overtake_mode(
			delta,
			to_slot,
			dist_to_slot,
			owner_squadron.formation_reference_facing,
			minf(ship_data.max_speed * 0.40, effective_max_speed),
			avoidance
		)
	else:
		var rcs_speed: float = ship_data.max_speed * ship_data.rcs_speed_ratio
		var est_slide_time: float = dist_to_slot / maxf(rcs_speed, 1.0)
		var extended_slide: bool = (
			use_extended_slide_window
			or (
				owner_squadron != null
				and is_instance_valid(owner_squadron)
				and owner_squadron.use_extended_slide_window
			)
		)
		var max_slide_sec: float = (
			ship_data.arrow_pad_max_slide_time_sec
			if extended_slide
			else ship_data.rcs_max_slide_time_sec
		)
		var reenter_slide_sec: float = (
			ship_data.arrow_pad_reenter_slide_time_sec
			if extended_slide
			else ship_data.rcs_reenter_slide_time_sec
		)

		# Select RCS Planar Translation vs Main-Engine Turn-and-Burn with hysteresis.
		# Arrow Pad orders enable the extended 5.0s slide window without kicking out on hold speed.
		if not extended_slide and slot_speed > rcs_speed * 0.65:
			_is_rcs_mode = false
		else:
			if _is_rcs_mode:
				if est_slide_time > max_slide_sec:
					_is_rcs_mode = false
			else:
				if est_slide_time <= reenter_slide_sec:
					_is_rcs_mode = true

		if _is_rcs_mode:
			_step_rcs_planar_mode(
				delta,
				to_slot,
				dist_to_slot,
				minf(rcs_speed, effective_max_speed),
				avoidance,
				swapping_flagship
			)
		else:
			_step_main_engine_mode(
				delta,
				to_slot,
				dist_to_slot,
				slot_speed,
				effective_max_speed,
				avoidance,
				swapping_flagship
			)

	# Hard physical push-out occurs ONLY at hull_radius AND ONLY on same altitude layer.
	if avoidance.depenetration.length_squared() > 0.0001:
		var max_push: float = ship_data.max_speed * 0.85 * delta
		global_position += avoidance.depenetration.limit_length(max_push)

	# Hard non-penetration clamp against non-passable (or Pass-Through OFF) SectorObstacles.
	_resolve_obstacle_penetration()


## 3-Phase Space Underpass state machine:
## 1. DIVING (1.0s): interpolate 1.0 -> underpass_scale, speed <= 75% max_speed (or obstacle cap if tighter).
## 2. SUBMERGED: 100% speed under friendly ships / bypass obstacles, OR pass_speed_cap_ratio inside non-bypass obstacles.
## 3. CLIMBING (1.0s): interpolate underpass_scale -> 1.0, speed <= 75% max_speed.
func _update_3phase_underpass_state(avoidance: AvoidanceResult, delta: float) -> void:
	var dive_duration: float = maxf(ship_data.underpass_dive_duration, 0.05)
	var step_rate: float = 1.0 / dive_duration
	var trans_cap: float = ship_data.underpass_transition_speed_ratio
	var prev_blend: float = _underpass_blend
	var prev_phase: UnderpassPhase = _underpass_phase

	match _underpass_phase:
		UnderpassPhase.NORMAL:
			if avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.DIVING
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = 0.0
				_active_speed_cap_ratio = 1.0

		UnderpassPhase.DIVING:
			if not avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.CLIMBING
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
				if _underpass_blend >= 0.999:
					_underpass_blend = 1.0
					_underpass_phase = UnderpassPhase.SUBMERGED
					_active_speed_cap_ratio = 1.0

		UnderpassPhase.SUBMERGED:
			if not avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.CLIMBING
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = 1.0
				# Fully submerged: 100% speed under friendly ships / bypassed obstacles!
				_active_speed_cap_ratio = 1.0

		UnderpassPhase.CLIMBING:
			if avoidance.wants_underpass:
				_underpass_phase = UnderpassPhase.DIVING
				_underpass_blend = move_toward(_underpass_blend, 1.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
			else:
				_underpass_blend = move_toward(_underpass_blend, 0.0, step_rate * delta)
				_active_speed_cap_ratio = trans_cap
				if _underpass_blend <= 0.001:
					_underpass_blend = 0.0
					_underpass_phase = UnderpassPhase.NORMAL
					_active_speed_cap_ratio = 1.0

	# Enforce environmental/field obstacle speed penalty (e.g. 20%) whenever inside an obstacle
	# whose underpass_bypasses_penalty == false, regardless of underpass phase.
	if avoidance.inside_non_bypass_obstacle:
		_active_speed_cap_ratio = minf(_active_speed_cap_ratio, avoidance.obstacle_speed_cap_ratio)

	# Explicitly track intra-squadron, inter-squadron, and obstacle underpass separately.
	# Only DIVING/SUBMERGED count (strictly FALSE while CLIMBING or NORMAL).
	var actively_submerged_or_diving: bool = is_underpassing()
	is_intra_squadron_underpassing = avoidance.wants_intra_squadron_underpass and actively_submerged_or_diving
	is_inter_squadron_underpassing = avoidance.wants_inter_squadron_underpass and actively_submerged_or_diving
	is_obstacle_underpassing = avoidance.wants_obstacle_underpass and actively_submerged_or_diving

	if not is_equal_approx(prev_blend, _underpass_blend) or prev_phase != _underpass_phase:
		_update_underpass_visuals()


func _update_underpass_visuals() -> void:
	if ship_data != null:
		var visual_mult: float = lerpf(1.0, ship_data.underpass_scale, _underpass_blend)
		var final_scale: float = ship_data.visual_scale * visual_mult
		var scale_vec: Vector2 = Vector2(final_scale, final_scale)
		if hull_sprite_node != null and hull_sprite_node.visible:
			hull_sprite_node.scale = scale_vec
		if hull_polygon != null:
			hull_polygon.scale = scale_vec
		if bridge_polygon != null:
			bridge_polygon.scale = scale_vec

	z_index = UNDERPASS_Z_INDEX if _underpass_blend > 0.35 else 0
	modulate = Color.WHITE.lerp(Color(0.65, 0.68, 0.76, 0.92), _underpass_blend)
	queue_redraw()


func _step_lock_facing_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	locked_heading: float,
	effective_max_speed: float,
	avoidance: AvoidanceResult
) -> void:
	_apply_angular_inertia(locked_heading, delta)

	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var desired_vel: Vector2 = target_slot_velocity
	if dist_to_slot > 0.5:
		var dir: Vector2 = to_slot / dist_to_slot
		var moving_reverse: bool = dir.dot(forward) < 0.0
		var mode_cap: float = (
			minf(effective_max_speed, ship_data.max_speed * ship_data.reverse_speed_ratio)
			if moving_reverse
			else effective_max_speed
		)
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		var arrival_spd: float = minf(mode_cap, minf(brake_spd, dist_to_slot * 2.4))
		desired_vel += dir * arrival_spd

	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_vel: Vector2 = avoidance.vector.normalized() * minf(effective_max_speed, ship_data.max_speed * 0.6)
		desired_vel = desired_vel.lerp(avoid_vel, clampf(avoidance.urgency * 0.85, 0.0, 1.0))

	# Cap reverse velocity strictly to <= reverse_speed_ratio * max_speed.
	var final_cap: float = effective_max_speed
	if desired_vel.length_squared() > 1.0 and desired_vel.normalized().dot(forward) < 0.0:
		final_cap = minf(effective_max_speed, ship_data.max_speed * ship_data.reverse_speed_ratio)
	desired_vel = desired_vel.limit_length(final_cap)

	velocity = velocity.move_toward(desired_vel, ship_data.acceleration * 1.2 * delta)
	if velocity.length() > final_cap:
		velocity = velocity.normalized() * final_cap
	current_speed = velocity.length()
	global_position += velocity * delta


func _step_locked_overtake_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	ref_facing: float,
	cap_speed: float,
	avoidance: AvoidanceResult
) -> void:
	_apply_angular_inertia(ref_facing, delta)
	var desired_vel: Vector2 = target_slot_velocity * 0.25
	if dist_to_slot > 0.5:
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		desired_vel += (to_slot / dist_to_slot) * minf(cap_speed, brake_spd)
	if avoidance.urgency > 0.05 and avoidance.vector.length_squared() > 0.0001:
		desired_vel = desired_vel.lerp(avoidance.vector.normalized() * cap_speed, avoidance.urgency * 0.7)
	desired_vel = desired_vel.limit_length(cap_speed)
	velocity = velocity.move_toward(desired_vel, ship_data.acceleration * 1.4 * delta)
	current_speed = velocity.length()
	global_position += velocity * delta


func _step_rcs_planar_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	rcs_speed: float,
	avoidance: AvoidanceResult,
	swapping_flagship: bool
) -> void:
	var desired_align_heading: float = target_slot_facing
	if swapping_flagship and owner_squadron != null:
		# Locked facing during Flagship position swap: hold formation_reference_facing!
		desired_align_heading = owner_squadron.formation_reference_facing
	elif not is_flagship and squadron_flagship != null and is_instance_valid(squadron_flagship):
		desired_align_heading = squadron_flagship.rotation

	_apply_angular_inertia(desired_align_heading, delta)

	var desired_planar_vel: Vector2 = target_slot_velocity
	if dist_to_slot > 0.4:
		var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
		var prop_spd: float = dist_to_slot * 3.0
		var slide_mag: float = minf(rcs_speed, minf(brake_spd, prop_spd))
		desired_planar_vel += (to_slot / dist_to_slot) * slide_mag

	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_planar: Vector2 = avoidance.vector.normalized() * rcs_speed
		var override_w: float = clampf(avoidance.urgency * 0.95, 0.0, 1.0)
		desired_planar_vel = desired_planar_vel.lerp(avoid_planar, override_w)

	desired_planar_vel = desired_planar_vel.limit_length(rcs_speed)

	var rcs_accel: float = ship_data.acceleration * 1.15
	if velocity.length() > rcs_speed:
		velocity = velocity.move_toward(desired_planar_vel, ship_data.acceleration * 1.8 * delta)
	else:
		velocity = velocity.move_toward(desired_planar_vel, rcs_accel * delta)
		velocity = velocity.limit_length(rcs_speed)

	current_speed = velocity.length()
	global_position += velocity * delta

	if dist_to_slot <= 0.4 and current_speed < 2.0 and avoidance.urgency <= 0.02 and target_slot_velocity.length_squared() < 1.0:
		global_position = target_slot_pos
		velocity = Vector2.ZERO
		current_speed = 0.0


func _step_main_engine_mode(
	delta: float,
	to_slot: Vector2,
	dist_to_slot: float,
	slot_speed: float,
	effective_max_speed: float,
	avoidance: AvoidanceResult,
	swapping_flagship: bool
) -> void:
	var slot_desired_vel: Vector2 = _compute_slot_desired_velocity(
		to_slot,
		dist_to_slot,
		slot_speed,
		effective_max_speed
	)
	var desired_heading: float = rotation

	if swapping_flagship and not is_flagship and owner_squadron != null and dist_to_slot < 45.0:
		# Non-flagship ships hold formation_reference_facing cleanly during Flagship swaps.
		desired_heading = owner_squadron.formation_reference_facing
	elif swapping_flagship and is_flagship and owner_squadron != null and dist_to_slot <= 24.0:
		# Upon arriving at its new slot during a swap, Flagship explicitly aligns nose to reference facing.
		var fs_align: float = 1.0 - clampf((dist_to_slot - 10.0) / 14.0, 0.0, 1.0)
		var base_h: float = slot_desired_vel.angle() if slot_desired_vel.length() > 8.0 else owner_squadron.formation_reference_facing
		desired_heading = lerp_angle(base_h, owner_squadron.formation_reference_facing, fs_align)
	elif slot_desired_vel.length() > 8.0:
		desired_heading = slot_desired_vel.angle()
		if slot_speed > 5.0 and dist_to_slot < 24.0:
			var align_blend: float = 1.0 - clampf(dist_to_slot / 24.0, 0.0, 1.0)
			var ref_angle: float = (
				owner_squadron.formation_reference_facing
				if (swapping_flagship and owner_squadron != null)
				else target_slot_facing
			)
			desired_heading = lerp_angle(desired_heading, ref_angle, align_blend * 0.65)
	elif dist_to_slot > 4.0:
		desired_heading = to_slot.angle()
	else:
		desired_heading = (
			owner_squadron.formation_reference_facing
			if (swapping_flagship and owner_squadron != null)
			else target_slot_facing
		)

	var combined_vel: Vector2 = slot_desired_vel
	if avoidance.urgency > 0.02 and avoidance.vector.length_squared() > 0.0001:
		var avoid_dir: Vector2 = avoidance.vector.normalized()
		var avoid_speed: float = effective_max_speed * clampf(0.5 + avoidance.urgency * 0.5, 0.5, 1.0)
		var avoid_target_vel: Vector2 = avoid_dir * avoid_speed
		var override_weight: float = clampf(avoidance.urgency * 1.05, 0.0, 1.0)
		combined_vel = slot_desired_vel.lerp(avoid_target_vel, override_weight)
		if combined_vel.length() > 5.0:
			desired_heading = combined_vel.angle()
		else:
			desired_heading = avoid_dir.angle()

	_apply_angular_inertia(desired_heading, delta)

	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var heading_err: float = absf(angle_difference(rotation, desired_heading))
	var alignment_factor: float = clampf(cos(heading_err), 0.0, 1.0)
	var target_speed_mag: float = minf(combined_vel.length(), effective_max_speed)

	if slot_speed <= 5.0 and avoidance.urgency <= 0.05 and heading_err > 0.05:
		var turn_rate_rad: float = deg_to_rad(ship_data.turn_rate_deg)
		var sin_clamped: float = sin(minf(heading_err, PI * 0.5))
		var no_orbit_cap: float = (dist_to_slot * turn_rate_rad) / maxf(2.0 * sin_clamped, 0.001)
		target_speed_mag = minf(target_speed_mag, no_orbit_cap)

	var desired_fwd_speed: float = target_speed_mag * alignment_factor

	if avoidance.forward_block > 0.0:
		desired_fwd_speed *= clampf(1.0 - avoidance.forward_block * 0.80, 0.15, 1.0)

	if avoidance.urgency > 0.5 and avoidance.vector.dot(forward) > 0.2:
		desired_fwd_speed = maxf(desired_fwd_speed, effective_max_speed * 0.35)

	_apply_translational_inertia(desired_fwd_speed, effective_max_speed, delta)


func _compute_slot_desired_velocity(
	to_slot: Vector2,
	dist_to_slot: float,
	slot_speed: float,
	effective_max_speed: float
) -> Vector2:
	if slot_speed > 5.0:
		var catchup_vec: Vector2 = Vector2.ZERO
		if dist_to_slot > 1.0:
			var safe_arrival: float = maxf(ship_data.arrival_radius, 1.0)
			var brake_spd: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
			var prop_spd: float = effective_max_speed * clampf(dist_to_slot / (safe_arrival * 0.75), 0.0, 1.0)
			var catchup_mag: float = minf(effective_max_speed, minf(brake_spd, prop_spd))
			catchup_vec = (to_slot / dist_to_slot) * catchup_mag

		var blended: Vector2 = target_slot_velocity + catchup_vec
		return blended.limit_length(effective_max_speed)

	if dist_to_slot <= 0.5:
		return Vector2.ZERO

	var safe_arrival_radius: float = maxf(ship_data.arrival_radius, 1.0)
	var arrival_factor: float = clampf(dist_to_slot / safe_arrival_radius, 0.0, 1.0)
	var kinematic_brake: float = sqrt(2.0 * ship_data.acceleration * dist_to_slot)
	var speed_mag: float = minf(effective_max_speed * arrival_factor, kinematic_brake)
	return (to_slot / dist_to_slot) * speed_mag


func _apply_angular_inertia(desired_angle: float, delta: float) -> void:
	var max_turn_rad: float = deg_to_rad(ship_data.turn_rate_deg)
	var ang_accel_rad: float = deg_to_rad(ship_data.angular_accel_deg)
	var angle_err: float = angle_difference(rotation, desired_angle)
	var abs_err: float = absf(angle_err)

	var desired_ang_vel: float = 0.0
	if abs_err > 0.008:
		var brake_ang_vel: float = sqrt(2.0 * ang_accel_rad * abs_err)
		desired_ang_vel = signf(angle_err) * minf(max_turn_rad, brake_ang_vel)

	angular_velocity = move_toward(angular_velocity, desired_ang_vel, ang_accel_rad * delta)

	if abs_err < 0.008 and absf(angular_velocity) < 0.04:
		rotation = desired_angle
		angular_velocity = 0.0
	else:
		rotation = wrapf(rotation + angular_velocity * delta, -PI, PI)


func _apply_translational_inertia(
	desired_fwd_speed: float,
	effective_max_speed: float,
	delta: float
) -> void:
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var starboard: Vector2 = Vector2(-forward.y, forward.x)

	var fwd_speed: float = velocity.dot(forward)
	var lat_speed: float = velocity.dot(starboard)

	var thrust_rate: float = (
		ship_data.acceleration
		if desired_fwd_speed >= fwd_speed
		else ship_data.acceleration * 1.4
	)
	fwd_speed = move_toward(fwd_speed, desired_fwd_speed, thrust_rate * delta)
	lat_speed *= exp(-ship_data.lateral_drag * delta)

	velocity = forward * fwd_speed + starboard * lat_speed
	var speed_len: float = velocity.length()
	if speed_len > effective_max_speed:
		var clamped_len: float = move_toward(speed_len, effective_max_speed, ship_data.acceleration * 2.5 * delta)
		if _active_speed_cap_ratio < 0.99:
			clamped_len = minf(clamped_len, effective_max_speed)
		velocity = (velocity / speed_len) * clamped_len

	current_speed = velocity.length()
	global_position += velocity * delta


## Deterministic antisymmetric predicate deciding whether `self` should underpass `other`.
func should_yield_underpass_to(other: ShipUnit) -> bool:
	if other == null or other == self or ship_data == null or other.ship_data == null:
		return false

	# Priority 0: Straggler Flagship universal underpass rule.
	if is_flagship_straggler and other.is_flagship_straggler:
		var my_sq_max: float = get_squadron_current_max_speed()
		var other_sq_max: float = other.get_squadron_current_max_speed()
		if absf(my_sq_max - other_sq_max) > 0.1:
			return my_sq_max > other_sq_max
		if squadron_id != other.squadron_id:
			return squadron_id > other.squadron_id
		return ship_index > other.ship_index
	if is_flagship_straggler:
		return true
	if other.is_flagship_straggler:
		return false

	# Rule 3.1: Inter-Squadron Stationary & Crossing Priority.
	if squadron_id != other.squadron_id:
		var my_sq_moving: bool = get_squadron_is_moving()
		var other_sq_moving: bool = other.get_squadron_is_moving()
		if my_sq_moving and not other_sq_moving:
			return true
		if not my_sq_moving and other_sq_moving:
			return false
		var my_sq_max: float = get_squadron_current_max_speed()
		var other_sq_max: float = other.get_squadron_current_max_speed()
		if absf(my_sq_max - other_sq_max) > 0.1:
			return my_sq_max > other_sq_max
		return squadron_id > other.squadron_id

	# Rule 3.2: Intra-Squadron Size Tier Priority (smaller tier underpasses larger tier).
	if ship_data.ship_size_tier != other.ship_data.ship_size_tier:
		return ship_data.ship_size_tier < other.ship_data.ship_size_tier

	# Rule 3.3: Intra-Squadron Same-Class Deterministic Tie-Breaker.
	if not get_allow_same_class_underpass():
		return false

	if absf(current_speed - other.current_speed) > 4.0:
		return current_speed > other.current_speed

	var my_slot_dist: float = global_position.distance_to(target_slot_pos)
	var other_slot_dist: float = other.global_position.distance_to(other.target_slot_pos)
	if absf(my_slot_dist - other_slot_dist) > 8.0:
		return my_slot_dist > other_slot_dist

	return ship_index > other.ship_index


func _evaluate_neighbors_and_obstacles(dist_to_slot: float) -> AvoidanceResult:
	var result: AvoidanceResult = AvoidanceResult.new()
	var forward: Vector2 = Vector2.RIGHT.rotated(rotation)
	var my_hull: float = ship_data.hull_radius
	var my_avoid: float = ship_data.avoidance_radius
	var lookahead_dist: float = current_speed * maxf(ship_data.underpass_dive_duration, 0.25)
	var query_radius: float = maxf(my_avoid * 2.5 + lookahead_dist, 240.0)

	if _spatial_grid != null:
		_spatial_grid.query_radius_into(global_position, query_radius, _neighbor_buffer)
	else:
		_neighbor_buffer.clear()
		for p: ShipUnit in _peer_ships:
			if is_instance_valid(p):
				_neighbor_buffer.append(p)

	var allow_pt: bool = get_allow_pass_through()
	var my_lower: bool = is_lower_layer()
	var autonomy_w: float = (
		owner_squadron.get_autonomy_weight()
		if (owner_squadron != null and is_instance_valid(owner_squadron))
		else 0.45
	)
	var move_dir: Vector2 = velocity.normalized() if velocity.length_squared() > 9.0 else forward
	var lookahead_end: Vector2 = global_position + move_dir * lookahead_dist

	for other: ShipUnit in _neighbor_buffer:
		if other == self or not is_instance_valid(other) or other.ship_data == null:
			continue

		var rel_pos: Vector2 = other.global_position - global_position
		var dist_sq: float = rel_pos.length_squared()
		var other_hull: float = other.ship_data.hull_radius
		var other_avoid: float = other.ship_data.avoidance_radius
		var combined_hull: float = my_hull + other_hull
		var trigger_rad: float = maxf(my_avoid, other_avoid)
		var exit_rad: float = trigger_rad + UNDERPASS_HYSTERESIS_PX

		var max_check_r: float = exit_rad + lookahead_dist + 40.0
		if dist_sq > max_check_r * max_check_r:
			continue

		var dist: float = sqrt(dist_sq)
		var away_dir: Vector2 = (
			-rel_pos / dist
			if dist > 0.01
			else Vector2.RIGHT.rotated(float(get_instance_id() % 360) * 0.01745)
		)
		var starboard_tangent: Vector2 = (
			Vector2(-rel_pos.y, rel_pos.x).normalized()
			if dist > 0.01
			else Vector2(-forward.y, forward.x)
		)

		var same_squadron: bool = (squadron_id == other.squadron_id)
		var same_class_intra: bool = (
			same_squadron
			and ship_data.ship_size_tier == other.ship_data.ship_size_tier
			and not is_flagship_straggler
			and not other.is_flagship_straggler
		)

		var yields_to_other: bool = should_yield_underpass_to(other)
		var other_yields_to_me: bool = (not yields_to_other) and other.should_yield_underpass_to(self)

		# Lookahead trigger: start Phase 1 (DIVING) BEFORE reaching physical hull_radius.
		# For same-squadron neighbors, use RELATIVE closing velocity so ships moving together
		# in tight formation at equal cruise velocity never false-dive into each other.
		var lookahead_hit: bool = false
		if same_squadron:
			var rel_vel: Vector2 = velocity - other.velocity
			var dir_to_other: Vector2 = (rel_pos / dist) if dist > 0.01 else forward
			var closing_speed: float = rel_vel.dot(dir_to_other)
			if closing_speed > 10.0:
				var intra_lookahead_dist: float = closing_speed * maxf(ship_data.underpass_dive_duration, 0.25)
				var rel_dir: Vector2 = rel_vel.normalized()
				var intra_ray_end: Vector2 = global_position + rel_dir * intra_lookahead_dist
				var closest_on_rel: Vector2 = Geometry2D.get_closest_point_to_segment(
					other.global_position,
					global_position,
					intra_ray_end
				)
				if closest_on_rel.distance_to(other.global_position) < trigger_rad:
					lookahead_hit = true
		elif lookahead_dist > 10.0 and rel_pos.dot(move_dir) > 0.0:
			var closest_on_ray: Vector2 = Geometry2D.get_closest_point_to_segment(
				other.global_position,
				global_position,
				lookahead_end
			)
			if closest_on_ray.distance_to(other.global_position) < trigger_rad:
				lookahead_hit = true

		var trigger_underpass_here: bool = false
		if yields_to_other:
			if is_underpassing():
				if dist < exit_rad or lookahead_hit:
					trigger_underpass_here = true
			elif not same_class_intra:
				if dist < trigger_rad or lookahead_hit:
					trigger_underpass_here = true
			else:
				var severe_block: bool = (dist < combined_hull * 1.25) or (
					(dist_to_slot > 30.0 or allow_pt) and dist < trigger_rad * 0.78
				)
				if severe_block:
					trigger_underpass_here = true

		if trigger_underpass_here:
			result.wants_underpass = true
			if same_squadron:
				result.wants_intra_squadron_underpass = true
			else:
				result.wants_inter_squadron_underpass = true
			continue

		var other_lower: bool = other.is_lower_layer()
		if my_lower != other_lower:
			continue

		if other_yields_to_me and (other.is_underpassing() or not same_class_intra):
			continue

		# Soft tactical avoidance_radius steering scaled by Interval autonomy.
		if dist < trigger_rad:
			var soft_u: float = clampf((trigger_rad - dist) / maxf(trigger_rad - combined_hull * 0.5, 1.0), 0.0, 1.0)
			var soft_weight: float = lerpf(0.35, 0.80, autonomy_w)
			result.vector += (starboard_tangent * 0.80 + away_dir * 0.55) * (soft_u * soft_weight)
			result.urgency = maxf(result.urgency, soft_u * soft_weight)

			var fwd_dot: float = (-away_dir).dot(forward)
			if fwd_dot > 0.72 and dist < combined_hull * 1.35:
				result.forward_block = maxf(result.forward_block, clampf(soft_u * fwd_dot * 0.7, 0.0, 0.8))

		# Hard non-penetration push-out occurs ONLY at physical hull_radius on SAME altitude layer.
		if dist < combined_hull:
			result.depenetration += away_dir * (combined_hull - dist)
			result.urgency = maxf(result.urgency, 0.85)
			result.vector += away_dir * 1.2

	# 2. SectorObstacle evaluation (Rule 4: Pass-Through + 3-phase underpass penalty rules vs Detour).
	if is_inside_tree():
		var obs_margin: float = my_hull + 14.0
		var probe_vel: Vector2 = velocity if velocity.length_squared() > 16.0 else forward * (ship_data.max_speed * 0.5)
		var obs_lookahead_pt: Vector2 = global_position + move_dir * minf(lookahead_dist, 160.0)
		var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue

			if allow_pt and obs.is_passable():
				var inside_now: bool = obs.is_point_inside(global_position, my_hull + 8.0)
				var inside_hyst: bool = obs.is_point_inside(
					global_position,
					my_hull + (20.0 if is_underpassing() else 12.0)
				)
				var lookahead_obs_hit: bool = (
					lookahead_dist > 10.0 and obs.is_point_inside(obs_lookahead_pt, my_hull + 10.0)
				)
				if inside_hyst or lookahead_obs_hit:
					result.wants_underpass = true
					result.wants_obstacle_underpass = true
				if inside_now and not obs.underpass_bypasses_penalty():
					result.inside_non_bypass_obstacle = true
					result.obstacle_speed_cap_ratio = minf(
						result.obstacle_speed_cap_ratio,
						obs.get_pass_speed_cap_ratio()
					)
			else:
				var obs_avoid: Vector2 = obs.get_avoidance_vector(global_position, probe_vel, obs_margin)
				var obs_len: float = obs_avoid.length()
				if obs_len > 0.01:
					result.vector += obs_avoid * 1.5
					result.urgency = maxf(result.urgency, clampf(obs_len, 0.0, 1.0))

	result.urgency = clampf(result.urgency, 0.0, 1.0)
	return result


func _resolve_obstacle_penetration() -> void:
	if not is_inside_tree() or ship_data == null:
		return

	var allow_pt: bool = get_allow_pass_through()
	var hard_margin: float = ship_data.hull_radius + 2.0
	var obstacles: Array[Node] = get_tree().get_nodes_in_group("sector_obstacles")

	for _pass: int in range(2):
		for node: Node in obstacles:
			var obs: SectorObstacle = node as SectorObstacle
			if obs == null or not is_instance_valid(obs):
				continue
			if allow_pt and obs.is_passable():
				continue
			if obs.is_point_inside(global_position, hard_margin):
				var safe_pt: Vector2 = obs.get_closest_exterior_point(global_position, hard_margin)
				var push_vec: Vector2 = safe_pt - global_position
				global_position = safe_pt
				if push_vec.length_squared() > 0.0001:
					var push_dir: Vector2 = push_vec.normalized()
					var inward: float = velocity.dot(-push_dir)
					if inward > 0.0:
						velocity += push_dir * inward
						current_speed = velocity.length()
