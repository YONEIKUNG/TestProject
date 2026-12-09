class_name GroupAnchor
extends Node2D

## Cohesive Group Formation controller for 2+ selected Squadrons.
## - Zero-jump continuity on frame 0: starts strictly at the live arithmetic centroid of
##   member Squadrons and blends each Squadron smoothly from its exact current offset into
##   its target Port-to-Starboard lateral slot during transit (eliminates -Y jump & stalling).
## - Strict Port/Starboard ID Rule (Option A): higher squadron_id is ALWAYS placed on the
##   Port (left, -Y when facing +X) flank and lower squadron_id on the Starboard (+Y) flank,
##   strictly centered around 0.0 (weighted arithmetic midpoint == 0.0 -> zero cumulative drift).
##
## Future Hooks:
## - Instant 180-deg Flip / Retreat doctrine can opt into side-preserving flip ordering.
## - Ctrl+1..0 Group Merge into a unified mega-squadron can reuse this controller's member list.

@export var group_arrival_radius: float = 180.0

var member_squadrons: Array[SquadronAnchor] = []
var _start_local_offsets: Array[Vector2] = []
var _target_local_offsets: Array[Vector2] = []
var _offset_blend: float = 1.0

var is_unified_formation: bool = false
var unified_formation_type: CommandBus.FormationType = CommandBus.FormationType.LINE
var _unified_ship_offsets: Dictionary = {} # int ship_instance_id -> Vector2 local offset relative to GroupAnchor

var _is_moving: bool = false
var _is_wheeling_in_place: bool = false
var _order_target_pos: Vector2 = Vector2.ZERO
var _order_target_facing: float = 0.0
var _group_speed: float = 0.0
var _is_reversing_locked: bool = false
var _locked_group_facing: float = 0.0
var _group_lock_target: Node2D = null
var _group_padding: float = 135.0
var _active_preserve_layout: bool = false
var _waypoint_queue: Array[Dictionary] = []

var _path_points: Array[Vector2] = []
var _path_cum_lengths: Array[float] = []
var _path_total_length: float = 0.0
var _path_distance: float = 0.0


func is_active() -> bool:
	return not member_squadrons.is_empty() and (is_unified_formation or _is_moving or _is_wheeling_in_place or not _waypoint_queue.is_empty())


func is_group_waiting_for_stragglers() -> bool:
	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq) and sq.wait_for_stragglers:
			return true
	return false


func get_queued_waypoints() -> Array[Dictionary]:
	return _waypoint_queue


func matches_members(squadrons_list: Array[SquadronAnchor]) -> bool:
	if squadrons_list.size() != member_squadrons.size():
		return false
	for sq: SquadronAnchor in squadrons_list:
		if not member_squadrons.has(sq):
			return false
	return true


func get_active_path_points() -> PackedVector2Array:
	var out: PackedVector2Array = PackedVector2Array()
	for pt: Vector2 in _path_points:
		out.append(pt)
	return out


func get_order_target_pos() -> Vector2:
	if not _waypoint_queue.is_empty():
		return _waypoint_queue[_waypoint_queue.size() - 1]["pos"] as Vector2
	return _order_target_pos


func get_order_target_facing() -> float:
	if not _waypoint_queue.is_empty():
		return float(_waypoint_queue[_waypoint_queue.size() - 1]["facing"])
	return _order_target_facing


func detach_squadron(sq: SquadronAnchor) -> void:
	var idx: int = member_squadrons.find(sq)
	if idx == -1:
		return
	sq.set_unified_group_slots_active(false)
	sq.set_group_controlled(false)
	member_squadrons.remove_at(idx)
	if idx < _start_local_offsets.size():
		_start_local_offsets.remove_at(idx)
	if idx < _target_local_offsets.size():
		_target_local_offsets.remove_at(idx)
	if is_unified_formation:
		if member_squadrons.size() < 2:
			clear_group()
		else:
			_rebuild_unified_formation_slots()
	elif member_squadrons.is_empty():
		_is_moving = false
		_is_wheeling_in_place = false


func clear_group() -> void:
	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq):
			sq.set_unified_group_slots_active(false)
			sq.set_group_controlled(false)
	member_squadrons.clear()
	_start_local_offsets.clear()
	_target_local_offsets.clear()
	is_unified_formation = false
	_unified_ship_offsets.clear()
	_is_moving = false
	_is_wheeling_in_place = false
	_group_speed = 0.0
	_group_lock_target = null
	_active_preserve_layout = false
	_waypoint_queue.clear()


## Pools ALL alive Ships across bound member Squadrons into ONE seamless unified mega-formation
## (Line (GROUP), Column (GROUP), Wedge (GROUP), or Dispersed (GROUP)).
func start_unified_formation(
	squadrons_list: Array[SquadronAnchor],
	formation: CommandBus.FormationType
) -> void:
	if squadrons_list.size() < 2:
		return

	var preserve_members: bool = matches_members(squadrons_list) and is_unified_formation
	if not preserve_members:
		clear_group()
		for sq: SquadronAnchor in squadrons_list:
			if is_instance_valid(sq):
				member_squadrons.append(sq)

		var centroid: Vector2 = Vector2.ZERO
		var heading_sum: Vector2 = Vector2.ZERO
		for sq: SquadronAnchor in member_squadrons:
			centroid += sq.global_position
			heading_sum += Vector2.RIGHT.rotated(sq.rotation)
		centroid /= float(member_squadrons.size())
		var avg_facing: float = (
			heading_sum.angle()
			if heading_sum.length_squared() > 0.01
			else member_squadrons[0].rotation
		)
		global_position = centroid
		rotation = wrapf(avg_facing, -PI, PI)
		_order_target_pos = global_position
		_order_target_facing = rotation
		_start_local_offsets.clear()
		_target_local_offsets.clear()
		for sq: SquadronAnchor in member_squadrons:
			var loc: Vector2 = (sq.global_position - global_position).rotated(-rotation)
			_start_local_offsets.append(loc)
			_target_local_offsets.append(loc)
		_offset_blend = 1.0

	is_unified_formation = true
	unified_formation_type = formation
	for sq: SquadronAnchor in member_squadrons:
		sq.set_group_controlled(true)
		sq.set_unified_group_slots_active(true)
		sq.current_formation = formation
		sq.state_changed.emit(sq.squadron_id)

	_rebuild_unified_formation_slots()
	_drive_unified_members(Vector2.ZERO, 0.0)


func _rebuild_unified_formation_slots() -> void:
	_unified_ship_offsets.clear()
	if member_squadrons.is_empty():
		return

	var pooled_ships: Array[ShipUnit] = []
	var max_avoid: float = 54.0
	var max_hull: float = 20.0
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				pooled_ships.append(ship)
				if ship.ship_data != null:
					max_avoid = maxf(max_avoid, ship.ship_data.avoidance_radius)
					max_hull = maxf(max_hull, ship.ship_data.hull_radius)

	if pooled_ships.is_empty():
		return

	var ref_sq: SquadronAnchor = member_squadrons[0]
	var total_n: int = pooled_ships.size()
	var unified_ranks: int = clampi(ref_sq.rank_count, 1, total_n)
	if total_n > 12 and unified_ranks == 1 and unified_formation_type != CommandBus.FormationType.DISPERSED:
		unified_ranks = 2

	# Compute one unified formation geometry scaled to the largest ship across the entire Group.
	var base_close: float = maxf(max_avoid * 1.15, max_hull * 2.6 + 18.0)
	var mult: float = ref_sq.get_interval_multiplier(ref_sq.current_interval)
	var spacing: float = maxf(base_close * mult, ref_sq.get_interval_spacing(ref_sq.current_interval))
	var offsets: Array[Vector2] = _compute_unified_offsets(total_n, unified_formation_type, unified_ranks, spacing, max_avoid)

	# Assign each pooled ship cleanly to its nearest available slot (minimizing crossing paths).
	var used_slots: Array[bool] = []
	used_slots.resize(offsets.size())
	used_slots.fill(false)

	var assigned_slot: Array[int] = []
	assigned_slot.resize(total_n)
	assigned_slot.fill(0)

	# Greedy nearest assignment in local Group frame.
	for i: int in range(total_n):
		var ship_local: Vector2 = (pooled_ships[i].global_position - global_position).rotated(-rotation)
		var best_j: int = -1
		var best_d2: float = INF
		for j: int in range(offsets.size()):
			if used_slots[j]:
				continue
			var d2: float = ship_local.distance_squared_to(offsets[j])
			if d2 < best_d2:
				best_d2 = d2
				best_j = j
		if best_j == -1:
			best_j = mini(i, offsets.size() - 1)
		used_slots[best_j] = true
		assigned_slot[i] = best_j

	# 2-opt swap refinement to guarantee zero crossing paths across the mega-formation.
	var local_positions: Array[Vector2] = []
	for ship: ShipUnit in pooled_ships:
		local_positions.append((ship.global_position - global_position).rotated(-rotation))
	for _pass: int in range(4):
		var improved: bool = false
		for i: int in range(total_n):
			for j: int in range(i + 1, total_n):
				var si: int = assigned_slot[i]
				var sj: int = assigned_slot[j]
				var cur_cost: float = local_positions[i].distance_squared_to(offsets[si]) + local_positions[j].distance_squared_to(offsets[sj])
				var swap_cost: float = local_positions[i].distance_squared_to(offsets[sj]) + local_positions[j].distance_squared_to(offsets[si])
				if swap_cost + 1.0 < cur_cost:
					assigned_slot[i] = sj
					assigned_slot[j] = si
					improved = true
		if not improved:
			break

	for i: int in range(total_n):
		_unified_ship_offsets[pooled_ships[i].get_instance_id()] = offsets[assigned_slot[i]]


static func _compute_unified_offsets(
	count: int,
	formation: CommandBus.FormationType,
	ranks: int,
	spacing: float,
	max_avoid: float
) -> Array[Vector2]:
	var offsets: Array[Vector2] = []
	if count <= 0:
		return offsets
	var safe_ranks: int = clampi(ranks, 1, count)

	match formation:
		CommandBus.FormationType.LINE:
			var base_per_rank: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var center_r: float = float(safe_ranks - 1) * 0.5
			for r: int in range(safe_ranks):
				var cols: int = base_per_rank + (1 if r < rem else 0)
				var x_pos: float = (center_r - float(r)) * spacing
				var center_c: float = float(cols - 1) * 0.5
				for c: int in range(cols):
					offsets.append(Vector2(x_pos, (float(c) - center_c) * spacing))

		CommandBus.FormationType.COLUMN:
			var base_per_col: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var center_c: float = float(safe_ranks - 1) * 0.5
			for col: int in range(safe_ranks):
				var rows: int = base_per_col + (1 if col < rem else 0)
				var y_pos: float = (float(col) - center_c) * spacing
				var center_r: float = float(rows - 1) * 0.5
				for r: int in range(rows):
					offsets.append(Vector2((center_r - float(r)) * spacing, y_pos))

		CommandBus.FormationType.WEDGE:
			var raw: Array[Vector2] = []
			var base_per_layer: int = floori(float(count) / float(safe_ranks))
			var rem: int = count % safe_ranks
			var wing_x: float = spacing * 0.75
			var wing_y: float = spacing * 0.85
			var layer_x: float = spacing * 1.25
			var sum_x: float = 0.0
			for layer: int in range(safe_ranks):
				var layer_ships: int = base_per_layer + (1 if layer < rem else 0)
				var front_x: float = -float(layer) * layer_x
				if layer_ships % 2 == 1:
					raw.append(Vector2(front_x, 0.0))
					sum_x += front_x
					var pairs: int = floori(float(layer_ships - 1) * 0.5)
					for k: int in range(1, pairs + 1):
						var px: float = front_x - float(k) * wing_x
						var py: float = float(k) * wing_y
						raw.append(Vector2(px, py))
						raw.append(Vector2(px, -py))
						sum_x += px * 2.0
				else:
					var pairs: int = floori(float(layer_ships) * 0.5)
					for k: int in range(pairs):
						var sf: float = float(k) + 0.5
						var px: float = front_x - sf * wing_x
						var py: float = sf * wing_y
						raw.append(Vector2(px, py))
						raw.append(Vector2(px, -py))
						sum_x += px * 2.0
			var mean_x: float = sum_x / float(count)
			for v: Vector2 in raw:
				offsets.append(Vector2(v.x - mean_x, v.y))

		CommandBus.FormationType.DISPERSED:
			var min_sep: float = maxf(max_avoid * 1.38, spacing * 0.95)
			var golden: float = 2.39996323
			for i: int in range(count):
				if i == 0:
					offsets.append(Vector2.ZERO)
				else:
					var r: float = min_sep * 0.72 * sqrt(float(i))
					var theta: float = float(i) * golden
					offsets.append(Vector2(cos(theta), sin(theta)) * r)
			for _it: int in range(20):
				for i: int in range(count):
					for j: int in range(i + 1, count):
						var diff: Vector2 = offsets[j] - offsets[i]
						var d: float = diff.length()
						if d < min_sep:
							var dir: Vector2 = diff / d if d > 0.001 else Vector2.RIGHT.rotated(float(i + j))
							var push: float = (min_sep - d) * 0.52
							offsets[i] -= dir * push
							offsets[j] += dir * push
	return offsets


func get_unified_preview_ghosts(dest_pos: Vector2, dest_facing: float) -> Array[Dictionary]:
	var ghosts: Array[Dictionary] = []
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var sid: int = ship.get_instance_id()
			if not _unified_ship_offsets.has(sid):
				continue
			var loc: Vector2 = _unified_ship_offsets[sid] as Vector2
			var v_scale: float = ship.ship_data.visual_scale if ship.ship_data != null else 1.0
			ghosts.append({
				"pos": dest_pos + loc.rotated(dest_facing),
				"facing": dest_facing,
				"scale": v_scale,
				"is_flagship": ship.is_flagship,
			})
	return ghosts


func nudge_unified_group(world_delta: Vector2) -> void:
	if not is_unified_formation:
		return
	global_position += world_delta
	_order_target_pos = global_position
	_is_moving = false
	_is_wheeling_in_place = false
	_drive_unified_members(Vector2.ZERO, 0.0)


func rotate_unified_group(angle_delta_rad: float) -> void:
	if not is_unified_formation:
		return
	rotation = wrapf(rotation + angle_delta_rad, -PI, PI)
	_order_target_facing = rotation
	_is_moving = false
	_is_wheeling_in_place = false
	_drive_unified_members(Vector2.ZERO, 0.0)


func _drive_unified_members(lin_vel: Vector2, omega: float) -> void:
	var moving_flag: bool = _is_moving or _is_wheeling_in_place
	var ship_slots: Dictionary = {}
	for sq: SquadronAnchor in member_squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var sid: int = ship.get_instance_id()
			if not _unified_ship_offsets.has(sid):
				continue
			var loc: Vector2 = _unified_ship_offsets[sid] as Vector2
			var world_off: Vector2 = loc.rotated(rotation)
			var w_pos: Vector2 = global_position + world_off
			var tang_vel: Vector2 = Vector2(-world_off.y, world_off.x) * omega
			ship_slots[sid] = {
				"pos": w_pos,
				"vel": lin_vel + tang_vel,
			}

	for sq: SquadronAnchor in member_squadrons:
		if is_instance_valid(sq):
			sq.drive_unified_group_ships(ship_slots, rotation, lin_vel, moving_flag)


## Computes strict Port/Starboard lateral Group layout (Option A):
## Higher squadron_id is ALWAYS on Port (-Y in +X bow frame), lower squadron_id on Starboard (+Y).
## Offsets are strictly centered around 0.0 (arithmetic mean == 0.0) so repeated Group orders
## have zero cumulative drift and the Group midpoint matches the exact target click position.
static func compute_port_starboard_group_layout(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float
) -> Dictionary:
	var count: int = squadrons_list.size()
	var result: Dictionary = {
		"local_offsets": {},
		"world_targets": {},
		"ordered_squadrons": [],
	}
	if count == 0:
		return result

	# Sort strictly by squadron_id DESCENDING: highest ID -> Port (-Y), lowest ID -> Starboard (+Y).
	var ordered: Array[SquadronAnchor] = squadrons_list.duplicate()
	ordered.sort_custom(
		func(a: SquadronAnchor, b: SquadronAnchor) -> bool:
			return a.squadron_id > b.squadron_id
	)

	var raw_y: Array[float] = []
	var cursor: float = 0.0
	var sum_y: float = 0.0
	for k: int in range(count):
		var w: float = ordered[k].get_formation_width()
		var center_y: float = cursor + w * 0.5
		raw_y.append(center_y)
		sum_y += center_y
		cursor += w + padding

	# Strict symmetric centering around 0.0 (exact arithmetic midpoint == 0.0).
	var mean_y: float = sum_y / float(count)
	var forward_dir: Vector2 = Vector2.RIGHT.rotated(target_facing)
	var perp_starboard: Vector2 = Vector2(-forward_dir.y, forward_dir.x)

	var local_map: Dictionary = {}
	var world_map: Dictionary = {}
	for k: int in range(count):
		var sq: SquadronAnchor = ordered[k]
		var centered_y: float = raw_y[k] - mean_y
		var local_off: Vector2 = Vector2(0.0, centered_y)
		var raw_world: Vector2 = target_pos + perp_starboard * centered_y
		var safe_world: Vector2 = sq.clamp_point_outside_obstacles(raw_world)
		local_map[sq.squadron_id] = local_off
		world_map[sq.squadron_id] = safe_world

	result["local_offsets"] = local_map
	result["world_targets"] = world_map
	result["ordered_squadrons"] = ordered
	return result


## Backward-compatible alias used by BattleSector preview and tests.
static func compute_optimal_group_layout(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float
) -> Dictionary:
	return compute_port_starboard_group_layout(squadrons_list, target_pos, target_facing, padding)


func start_group_move(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	padding: float,
	preserve_layout: bool = false
) -> void:
	var keep_unified: bool = is_unified_formation and matches_members(squadrons_list)
	var saved_unified_type: CommandBus.FormationType = unified_formation_type
	var saved_unified_offsets: Dictionary = _unified_ship_offsets.duplicate()
	clear_group()
	if squadrons_list.is_empty():
		return
	if keep_unified:
		is_unified_formation = true
		unified_formation_type = saved_unified_type
		_unified_ship_offsets = saved_unified_offsets

	var clean_facing: float = wrapf(target_facing, -PI, PI)
	_group_padding = padding
	_active_preserve_layout = preserve_layout

	# 1. Compute exact live arithmetic centroid & average facing of participating Squadrons.
	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var all_lock_facing: bool = true
	var shared_lock_target: Node2D = null
	for sq: SquadronAnchor in squadrons_list:
		member_squadrons.append(sq)
		centroid += sq.global_position
		heading_sum += Vector2.RIGHT.rotated(sq.rotation)
		if not sq.lock_facing:
			all_lock_facing = false
		if shared_lock_target == null and sq.lock_target != null and is_instance_valid(sq.lock_target):
			shared_lock_target = sq.lock_target

	centroid /= float(member_squadrons.size())
	var start_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else member_squadrons[0].rotation
	)

	_is_reversing_locked = all_lock_facing
	_group_lock_target = shared_lock_target if _is_reversing_locked else null

	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var start_to_tgt: Vector2 = _group_lock_target.global_position - centroid
			_locked_group_facing = start_to_tgt.angle() if start_to_tgt.length_squared() > 1.0 else start_facing
			var dest_to_tgt: Vector2 = _group_lock_target.global_position - target_pos
			clean_facing = dest_to_tgt.angle() if dest_to_tgt.length_squared() > 1.0 else _locked_group_facing
		else:
			_locked_group_facing = member_squadrons[0].locked_facing_angle
			clean_facing = _locked_group_facing
		start_facing = _locked_group_facing

	var layout: Dictionary = compute_port_starboard_group_layout(
		squadrons_list,
		target_pos,
		clean_facing,
		padding
	)
	var local_map: Dictionary = layout["local_offsets"]

	global_position = centroid
	rotation = wrapf(start_facing, -PI, PI)
	_order_target_pos = target_pos
	_order_target_facing = clean_facing
	if not _is_reversing_locked:
		_locked_group_facing = rotation

	# 2. Zero-Jump Continuity: capture each Squadron's EXACT current world offset at frame 0!
	# Blending _start_local_offsets -> _target_local_offsets smoothly guarantees 0.0 px frame-0 jump.
	# When preserve_layout == true (Alt+Left-Drag Pure Translation), keep exact relative offsets!
	_start_local_offsets.clear()
	_target_local_offsets.clear()
	var preserved_world_targets: Dictionary = {}
	for sq: SquadronAnchor in member_squadrons:
		var exact_start_local: Vector2 = (sq.global_position - centroid).rotated(-rotation)
		_start_local_offsets.append(exact_start_local)
		if preserve_layout:
			_target_local_offsets.append(exact_start_local)
			preserved_world_targets[sq.squadron_id] = sq.clamp_point_outside_obstacles(
				target_pos + exact_start_local.rotated(clean_facing)
			)
		else:
			_target_local_offsets.append(local_map[sq.squadron_id] as Vector2)

	var final_world_targets: Dictionary = preserved_world_targets if preserve_layout else layout["world_targets"]
	_offset_blend = 1.0 if preserve_layout else 0.0

	for sq: SquadronAnchor in member_squadrons:
		sq.set_group_controlled(true)
		sq.set_unified_group_slots_active(is_unified_formation)
		sq.prepare_for_group_move()

	var dist: float = centroid.distance_to(target_pos)
	if dist < 8.0:
		_path_points = [centroid, target_pos]
		_path_cum_lengths = [0.0, dist]
		_path_total_length = maxf(dist, 0.001)
		_path_distance = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and (absf(angle_difference(rotation, clean_facing)) > 0.01 or _max_offset_delta() > 2.0)
		)
		# Do NOT teleport members on frame 0; only update their target facing/order metadata.
		_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)
		return

	var path_start_facing: float = (target_pos - centroid).angle() if _is_reversing_locked else rotation
	var path_end_facing: float = (target_pos - centroid).angle() if _is_reversing_locked else clean_facing
	_build_shared_bezier_path(centroid, path_start_facing, target_pos, path_end_facing)
	_is_moving = true
	_is_wheeling_in_place = false
	_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)


func enqueue_group_waypoint(
	target_pos: Vector2,
	target_facing: float,
	padding: float,
	preserve_layout: bool = false
) -> void:
	if member_squadrons.is_empty():
		return
	var seg_start: Vector2 = get_order_target_pos()
	var seg_start_facing: float = get_order_target_facing()
	var clean_facing: float = wrapf(target_facing, -PI, PI)
	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var to_t: Vector2 = _group_lock_target.global_position - target_pos
			clean_facing = to_t.angle() if to_t.length_squared() > 1.0 else _locked_group_facing
		else:
			clean_facing = _locked_group_facing

	var path_start_f: float = (target_pos - seg_start).angle() if (_is_reversing_locked and seg_start.distance_to(target_pos) >= 8.0) else seg_start_facing
	var path_end_f: float = (target_pos - seg_start).angle() if (_is_reversing_locked and seg_start.distance_to(target_pos) >= 8.0) else clean_facing
	var pts: Array[Vector2] = _generate_group_bezier_samples(seg_start, path_start_f, target_pos, path_end_f, 48)
	var should_detour: bool = false
	for sq: SquadronAnchor in member_squadrons:
		if not sq.allow_pass_through:
			should_detour = true
			break
	if should_detour:
		pts = member_squadrons[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	var final_world_targets: Dictionary = {}
	if preserve_layout:
		for i: int in range(member_squadrons.size()):
			var sq: SquadronAnchor = member_squadrons[i]
			var off: Vector2 = _target_local_offsets[i] if i < _target_local_offsets.size() else Vector2.ZERO
			final_world_targets[sq.squadron_id] = sq.clamp_point_outside_obstacles(target_pos + off.rotated(clean_facing))
	else:
		var layout: Dictionary = compute_port_starboard_group_layout(member_squadrons, target_pos, clean_facing, padding)
		final_world_targets = layout["world_targets"]

	_waypoint_queue.append({
		"pos": target_pos,
		"facing": clean_facing,
		"path_points": pts,
		"preserve_layout": preserve_layout,
		"world_targets": final_world_targets,
	})
	_broadcast_final_order_preview_metadata(final_world_targets, clean_facing)


static func sample_group_path(
	squadrons_list: Array[SquadronAnchor],
	target_pos: Vector2,
	target_facing: float,
	segments: int = 36,
	from_queue_tail: bool = false
) -> PackedVector2Array:
	var result: PackedVector2Array = PackedVector2Array()
	if squadrons_list.is_empty():
		return result

	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var any_detour: bool = false
	var all_locked: bool = true
	for sq: SquadronAnchor in squadrons_list:
		var use_tail: bool = from_queue_tail and sq.has_active_order()
		var sq_pos: Vector2 = sq.get_final_order_pos() if use_tail else sq.global_position
		var sq_rot: float = sq.get_final_order_facing() if use_tail else sq.rotation
		centroid += sq_pos
		heading_sum += Vector2.RIGHT.rotated(sq_rot)
		if not sq.allow_pass_through:
			any_detour = true
		if not sq.lock_facing:
			all_locked = false
	centroid /= float(squadrons_list.size())
	var fallback_rot: float = (
		squadrons_list[0].get_final_order_facing()
		if (from_queue_tail and squadrons_list[0].has_active_order())
		else squadrons_list[0].rotation
	)
	var start_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else fallback_rot
	)

	var path_start_f: float = (target_pos - centroid).angle() if (all_locked and centroid.distance_to(target_pos) >= 8.0) else start_facing
	var path_end_f: float = (target_pos - centroid).angle() if (all_locked and centroid.distance_to(target_pos) >= 8.0) else target_facing
	var pts: Array[Vector2] = _generate_group_bezier_samples(
		centroid,
		path_start_f,
		target_pos,
		path_end_f,
		maxi(segments, 4)
	)
	if any_detour and not squadrons_list.is_empty():
		pts = squadrons_list[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	for pt: Vector2 in pts:
		result.append(pt)
	return result


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return

	var sub_steps: int = maxi(ceili(sim_delta / 0.025), 1)
	var step_dt: float = sim_delta / float(sub_steps)
	for _s: int in range(sub_steps):
		_step_group_physics(step_dt)


func _step_group_physics(delta: float) -> void:
	if member_squadrons.is_empty():
		return

	for i: int in range(member_squadrons.size() - 1, -1, -1):
		if not is_instance_valid(member_squadrons[i]):
			member_squadrons.remove_at(i)
			if i < _start_local_offsets.size():
				_start_local_offsets.remove_at(i)
			if i < _target_local_offsets.size():
				_target_local_offsets.remove_at(i)
	if member_squadrons.is_empty():
		_is_moving = false
		_is_wheeling_in_place = false
		_waypoint_queue.clear()
		return

	if not _is_moving and not _is_wheeling_in_place:
		if not _pop_next_group_waypoint():
			if is_unified_formation:
				_drive_unified_members(Vector2.ZERO, 0.0)
			return

	# Sync live target lock changes if player locks/retargets during Group transit.
	if _is_reversing_locked and not member_squadrons.is_empty():
		var live_tgt: Node2D = member_squadrons[0].lock_target
		if live_tgt != _group_lock_target:
			_group_lock_target = live_tgt
		if _group_lock_target != null and not is_instance_valid(_group_lock_target):
			_group_lock_target = null

	var prev_pos: Vector2 = global_position
	var prev_rot: float = rotation

	if _is_moving:
		_step_group_bezier(delta)
	elif _is_wheeling_in_place:
		_step_group_wheel(delta)

	var safe_delta: float = maxf(delta, 0.0001)
	var lin_vel: Vector2 = (global_position - prev_pos) / safe_delta
	var omega: float = angle_difference(prev_rot, rotation) / safe_delta
	if is_unified_formation:
		_drive_unified_members(lin_vel, omega)
	else:
		_drive_members(lin_vel, omega)

	if not is_unified_formation and not _is_moving and not _is_wheeling_in_place and _waypoint_queue.is_empty():
		for sq: SquadronAnchor in member_squadrons:
			sq.set_group_controlled(false)
		member_squadrons.clear()
		_start_local_offsets.clear()
		_target_local_offsets.clear()


func _step_group_bezier(delta: float) -> void:
	var group_cruise_ceiling: float = INF
	var group_min_floor: float = INF
	var group_regulated_speed: float = INF
	var group_accel: float = INF
	var group_turn_rad: float = INF
	var group_r_max: float = 1.0

	var group_wait_enabled: bool = is_group_waiting_for_stragglers()
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_cruise_speed_ceiling())
		group_min_floor = minf(group_min_floor, sq.get_min_fleet_speed())
		if group_wait_enabled and sq.wait_for_stragglers:
			group_regulated_speed = minf(group_regulated_speed, sq.get_straggler_regulated_speed())
		group_accel = minf(group_accel, sq._get_min_ship_acceleration() * 0.85)
		group_turn_rad = minf(group_turn_rad, sq._get_min_ship_turn_rate_rad() * 0.85)
		group_r_max = maxf(group_r_max, _target_local_offsets[i].length() + sq.get_formation_width() * 0.5)
	if not group_wait_enabled:
		group_regulated_speed = group_cruise_ceiling

	# Respect Lock-Facing Reverse speed cap when moving astern of locked heading.
	if _is_reversing_locked:
		var locked_fwd: Vector2 = Vector2.RIGHT.rotated(_locked_group_facing)
		var path_dir: Vector2 = Vector2.RIGHT.rotated(_sample_path_heading(_path_distance))
		if path_dir.dot(locked_fwd) < 0.0:
			var min_rev_speed: float = INF
			for sq: SquadronAnchor in member_squadrons:
				min_rev_speed = minf(min_rev_speed, sq.get_reverse_speed_cap())
			group_cruise_ceiling = minf(group_cruise_ceiling, min_rev_speed)

	# Respect obstacle speed cap when passing through non-bypassed passable obstacles.
	for sq: SquadronAnchor in member_squadrons:
		var obs_cap: float = sq._get_active_obstacle_speed_cap_ratio()
		if obs_cap < 1.0:
			group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_current_max_speed() * obs_cap)

	var outer_budget: float = (group_cruise_ceiling / 0.8) * 0.94
	var remaining_dist: float = maxf(_path_total_length - _path_distance, 0.0)
	var in_final_braking: bool = _waypoint_queue.is_empty() and remaining_dist < group_arrival_radius

	var look_ds: float = clampf(maxf(_group_speed * 0.35, 28.0), 18.0, 68.0)
	var t_now: float = _sample_path_heading(_path_distance)
	var t_ahead: float = _sample_path_heading(minf(_path_distance + look_ds, _path_total_length))
	var curvature: float = absf(angle_difference(t_now, t_ahead)) / maxf(look_ds, 1.0)

	var wheel_cap: float = outer_budget / (1.0 + curvature * group_r_max)
	if curvature > 0.0001 and not _is_reversing_locked:
		wheel_cap = minf(wheel_cap, group_turn_rad / curvature)

	var desired_speed: float = minf(minf(group_cruise_ceiling, group_regulated_speed), wheel_cap)
	if in_final_braking:
		var brake_arrival: float = sqrt(2.0 * group_accel * remaining_dist)
		desired_speed = minf(desired_speed, brake_arrival)
	else:
		desired_speed = maxf(desired_speed, minf(group_min_floor, group_cruise_ceiling))

	var accel_rate: float = group_accel if desired_speed >= _group_speed else group_accel * 1.5
	_group_speed = move_toward(_group_speed, desired_speed, accel_rate * delta)

	_path_distance = minf(_path_distance + _group_speed * delta, _path_total_length)
	global_position = _sample_path_position(_path_distance)

	# Smoothly blend lateral offsets from exact start positions into Port/Starboard Group slots.
	var progress_blend: float = clampf(_path_distance / maxf(_path_total_length * 0.65, 60.0), 0.0, 1.0)
	_offset_blend = maxf(_offset_blend, progress_blend)
	_offset_blend = move_toward(_offset_blend, 1.0, delta * 0.45)

	if _is_reversing_locked:
		if _group_lock_target != null and is_instance_valid(_group_lock_target):
			var to_tgt: Vector2 = _group_lock_target.global_position - global_position
			if to_tgt.length_squared() > 1.0:
				_locked_group_facing = to_tgt.angle()
			var dest_to_tgt: Vector2 = _group_lock_target.global_position - _order_target_pos
			if dest_to_tgt.length_squared() > 1.0:
				_order_target_facing = dest_to_tgt.angle()
				var live_layout: Dictionary = compute_port_starboard_group_layout(
					member_squadrons,
					_order_target_pos,
					_order_target_facing,
					_group_padding
				)
				_broadcast_final_order_preview_metadata(live_layout["world_targets"], _order_target_facing)
		rotation = _locked_group_facing
	else:
		var desired_heading: float = _sample_path_heading(_path_distance)
		var new_remaining: float = maxf(_path_total_length - _path_distance, 0.0)
		if new_remaining < 48.0:
			var blend: float = 1.0 - (new_remaining / 48.0)
			desired_heading = lerp_angle(desired_heading, _order_target_facing, blend)

		var max_omega_outer: float = (
			maxf(outer_budget - _group_speed, group_cruise_ceiling * 0.2) / maxf(group_r_max, 1.0)
		)
		var max_omega: float = minf(group_turn_rad, max_omega_outer)
		var heading_err: float = angle_difference(rotation, desired_heading)
		rotation = wrapf(rotation + clampf(heading_err, -max_omega * delta, max_omega * delta), -PI, PI)

	if maxf(_path_total_length - _path_distance, 0.0) <= 0.5:
		global_position = _order_target_pos
		_offset_blend = 1.0
		if _pop_next_group_waypoint():
			return
		_group_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)


func _pop_next_group_waypoint() -> bool:
	if _waypoint_queue.is_empty():
		return false
	var next_wp: Dictionary = _waypoint_queue.pop_front()
	var next_pos: Vector2 = next_wp["pos"] as Vector2
	var next_facing: float = float(next_wp["facing"])
	var raw_pts: Array = next_wp["path_points"] as Array
	var pts: Array[Vector2] = []
	for item: Variant in raw_pts:
		pts.append(item as Vector2)

	_order_target_pos = next_pos
	_order_target_facing = _locked_group_facing if _is_reversing_locked else next_facing
	_active_preserve_layout = bool(next_wp["preserve_layout"])

	if not _active_preserve_layout:
		var layout: Dictionary = compute_port_starboard_group_layout(
			member_squadrons,
			next_pos,
			_order_target_facing,
			_group_padding
		)
		var local_map: Dictionary = layout["local_offsets"]
		_start_local_offsets = _target_local_offsets.duplicate()
		_target_local_offsets.clear()
		for sq: SquadronAnchor in member_squadrons:
			_target_local_offsets.append(local_map[sq.squadron_id] as Vector2)
		_offset_blend = 0.0

	if pts.size() >= 2 and global_position.distance_to(next_pos) >= 8.0:
		_load_group_path_points(pts)
		_is_moving = true
		_is_wheeling_in_place = false
	else:
		global_position = next_pos
		_group_speed = 0.0
		_is_moving = false
		_is_wheeling_in_place = (
			(not _is_reversing_locked)
			and absf(angle_difference(rotation, _order_target_facing)) > 0.01
		)
	return true


func _step_group_wheel(delta: float) -> void:
	var group_cruise_ceiling: float = INF
	var group_turn_rad: float = INF
	var group_r_max: float = 1.0
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		group_cruise_ceiling = minf(group_cruise_ceiling, sq.get_squadron_cruise_speed_ceiling())
		group_turn_rad = minf(group_turn_rad, sq._get_min_ship_turn_rate_rad() * 0.85)
		group_r_max = maxf(group_r_max, _target_local_offsets[i].length() + sq.get_formation_width() * 0.5)

	_offset_blend = move_toward(_offset_blend, 1.0, delta * 0.65)
	var max_omega: float = minf(group_turn_rad, group_cruise_ceiling / maxf(group_r_max, 1.0))
	var err: float = angle_difference(rotation, _order_target_facing)
	var step: float = max_omega * delta
	if absf(err) <= step:
		rotation = _order_target_facing
		if _offset_blend >= 0.999:
			_is_wheeling_in_place = false
	else:
		rotation = wrapf(rotation + signf(err) * step, -PI, PI)


func _drive_members(lin_vel: Vector2, omega: float) -> void:
	var moving_flag: bool = _is_moving or _is_wheeling_in_place
	var smooth_b: float = _offset_blend * _offset_blend * (3.0 - 2.0 * _offset_blend)
	for i: int in range(member_squadrons.size()):
		var sq: SquadronAnchor = member_squadrons[i]
		var local_off: Vector2 = _start_local_offsets[i].lerp(_target_local_offsets[i], smooth_b)
		var world_off: Vector2 = local_off.rotated(rotation)
		var raw_pos: Vector2 = global_position + world_off
		var world_pos: Vector2 = sq.clamp_point_outside_obstacles(raw_pos) if _offset_blend > 0.05 else raw_pos
		var tang_vel: Vector2 = Vector2(-world_off.y, world_off.x) * omega
		sq.drive_from_group_anchor(world_pos, rotation, lin_vel + tang_vel, omega, moving_flag)


func _broadcast_final_order_preview_metadata(world_targets: Dictionary, final_facing: float) -> void:
	for sq: SquadronAnchor in member_squadrons:
		if world_targets.has(sq.squadron_id):
			sq.set_group_order_destination_metadata(
				world_targets[sq.squadron_id] as Vector2,
				final_facing
			)


func _max_offset_delta() -> float:
	var max_d: float = 0.0
	for i: int in range(mini(_start_local_offsets.size(), _target_local_offsets.size())):
		max_d = maxf(max_d, _start_local_offsets[i].distance_to(_target_local_offsets[i]))
	return max_d


func _build_shared_bezier_path(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float
) -> void:
	var pts: Array[Vector2] = _generate_group_bezier_samples(start_pos, start_facing, end_pos, end_facing, 48)

	# Preserve Pass-Through behavior: detour around obstacles if any member has allow_pass_through == false.
	var should_detour: bool = false
	for sq: SquadronAnchor in member_squadrons:
		if not sq.allow_pass_through:
			should_detour = true
			break
	if should_detour and not member_squadrons.is_empty():
		pts = member_squadrons[0]._deflect_path_around_obstacles(pts, 78.0, 0)

	_load_group_path_points(pts)


func _load_group_path_points(pts: Array[Vector2]) -> void:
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


static func _generate_group_bezier_samples(
	start_pos: Vector2,
	start_facing: float,
	end_pos: Vector2,
	end_facing: float,
	sample_count: int
) -> Array[Vector2]:
	var pts: Array[Vector2] = []
	var chord: Vector2 = end_pos - start_pos
	var dist: float = chord.length()
	if dist < 8.0:
		pts.append(start_pos)
		pts.append(end_pos)
		return pts

	var start_dir: Vector2 = Vector2.RIGHT.rotated(start_facing)
	var end_dir: Vector2 = Vector2.RIGHT.rotated(end_facing)
	var handle: float = clampf(dist * 0.38, 30.0, 480.0)
	var p0: Vector2 = start_pos
	var p3: Vector2 = end_pos
	var p1: Vector2 = p0 + start_dir * handle
	var p2: Vector2 = p3 - end_dir * handle

	# Avoid a degenerate collinear cusp if backtracking directly along the start heading.
	var chord_dir: Vector2 = chord / dist
	if chord_dir.dot(start_dir) < -0.85:
		var starboard: Vector2 = Vector2(-start_dir.y, start_dir.x)
		p1 += starboard * (handle * 0.40)

	for i: int in range(sample_count + 1):
		var t: float = float(i) / float(sample_count)
		var u: float = 1.0 - t
		var pt: Vector2 = (u * u * u) * p0 + (3.0 * u * u * t) * p1 + (3.0 * u * t * t) * p2 + (t * t * t) * p3
		pts.append(pt)

	return pts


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
			return _path_points[i].lerp(_path_points[i + 1], clampf((clamped - len_a) / seg_len, 0.0, 1.0))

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
