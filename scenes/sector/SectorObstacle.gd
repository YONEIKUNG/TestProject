class_name SectorObstacle
extends Node2D

## Lightweight geometric obstacle supporting SQUARE, TRIANGLE, and CIRCLE shapes.
## Provides exact signed-distance, exterior projection, and tangential avoidance
## queries without requiring PhysicsBody2D.

enum ShapeType {
	SQUARE,
	TRIANGLE,
	CIRCLE,
}

@export var shape_type: ShapeType = ShapeType.SQUARE
@export var obstacle_data: ObstacleData
@export var radius: float = 125.0
@export var rect_extents: Vector2 = Vector2(130.0, 100.0)
@export var circle_segments: int = 32
@export var fill_color: Color = Color(0.14, 0.19, 0.27, 0.90)
@export var border_color: Color = Color(0.42, 0.62, 0.80, 0.95)
@export var border_width: float = 2.5

@onready var shape_polygon: Polygon2D = $ShapePolygon

var _local_polygon: PackedVector2Array = PackedVector2Array()
var _bounding_radius: float = 130.0


func _ready() -> void:
	add_to_group("sector_obstacles")
	rebuild_geometry()


func rebuild_geometry() -> void:
	_local_polygon = _build_local_polygon()
	_bounding_radius = _compute_bounding_radius()
	if shape_polygon != null:
		shape_polygon.polygon = _local_polygon
		shape_polygon.color = fill_color
	queue_redraw()


func _draw() -> void:
	if _local_polygon.size() < 3:
		return

	var outline: PackedVector2Array = PackedVector2Array(_local_polygon)
	outline.append(_local_polygon[0])
	draw_polyline(outline, border_color, border_width, true)


func get_bounding_radius() -> float:
	return _bounding_radius


func is_passable() -> bool:
	if obstacle_data != null:
		return obstacle_data.is_passable
	return true


func get_pass_speed_cap_ratio() -> float:
	if obstacle_data != null:
		return clampf(obstacle_data.pass_speed_cap_ratio, 0.05, 1.0)
	return 0.20


func underpass_bypasses_penalty() -> bool:
	if obstacle_data != null:
		return obstacle_data.underpass_bypasses_penalty
	return false


## Returns true if world-space `point` lies inside the obstacle expanded by `margin`.
func is_point_inside(point: Vector2, margin: float) -> bool:
	if global_position.distance_squared_to(point) > pow(_bounding_radius + margin + 4.0, 2.0):
		return false
	var local_p: Vector2 = to_local(point)
	var sdf: float = _signed_distance_local(local_p)
	return sdf < margin


## Projects world-space `point` to the closest safe exterior point at distance `margin`
## outside the obstacle boundary. Returns `point` unchanged if already outside.
func get_closest_exterior_point(point: Vector2, margin: float) -> Vector2:
	var local_p: Vector2 = to_local(point)
	var sdf: float = _signed_distance_local(local_p)
	if sdf >= margin:
		return point

	var local_out: Vector2 = _project_exterior_local(local_p, margin)
	return to_global(local_out)


## Computes a smooth tangential + outward avoidance steering vector for an agent
## at world `pos` moving with world `vel` needing clearance `margin`.
func get_avoidance_vector(pos: Vector2, vel: Vector2, margin: float) -> Vector2:
	var influence_radius: float = margin + 72.0
	var max_check: float = _bounding_radius + influence_radius + 200.0
	if global_position.distance_squared_to(pos) > max_check * max_check:
		return Vector2.ZERO

	var local_p: Vector2 = to_local(pos)
	var sdf: float = _signed_distance_local(local_p)
	var avoid_world: Vector2 = Vector2.ZERO

	# 1. Near-field smooth repulsion + tangent deflection around boundary.
	if sdf < influence_radius:
		var local_normal: Vector2 = _outward_normal_local(local_p)
		var world_normal: Vector2 = _local_dir_to_world(local_normal)
		var denom: float = maxf(influence_radius - margin * 0.5, 1.0)
		var urgency: float = clampf((influence_radius - sdf) / denom, 0.0, 2.2)

		var tangent_cw: Vector2 = Vector2(-world_normal.y, world_normal.x)
		var tangent_ccw: Vector2 = Vector2(world_normal.y, -world_normal.x)
		var chosen_tangent: Vector2 = tangent_cw

		if vel.length_squared() > 9.0:
			var vel_dir: Vector2 = vel.normalized()
			var dot_cw: float = vel_dir.dot(tangent_cw)
			var dot_ccw: float = vel_dir.dot(tangent_ccw)
			# Starboard-biased tie break prevents head-on stall.
			if dot_ccw > dot_cw + 0.12:
				chosen_tangent = tangent_ccw

		var outward_weight: float = 0.70 + 0.75 * clampf(urgency - 0.55, 0.0, 1.6)
		avoid_world += (world_normal * outward_weight + chosen_tangent * 1.15) * urgency

	# 2. Forward lookahead probe so fast ships/anchors bend around early.
	var speed: float = vel.length()
	if speed > 15.0:
		var probe_dist: float = clampf(speed * 1.35, 45.0, 185.0)
		var vel_dir: Vector2 = vel / speed
		var probe_world: Vector2 = pos + vel_dir * probe_dist
		var probe_local: Vector2 = to_local(probe_world)
		var probe_sdf: float = _signed_distance_local(probe_local)
		var probe_margin: float = margin + 18.0
		if probe_sdf < probe_margin:
			var probe_normal: Vector2 = _local_dir_to_world(_outward_normal_local(probe_local))
			var tangent_cw: Vector2 = Vector2(-probe_normal.y, probe_normal.x)
			var tangent_ccw: Vector2 = Vector2(probe_normal.y, -probe_normal.x)
			var chosen_tangent: Vector2 = tangent_cw
			if vel_dir.dot(tangent_ccw) > vel_dir.dot(tangent_cw) + 0.12:
				chosen_tangent = tangent_ccw

			var look_u: float = clampf((probe_margin - probe_sdf) / maxf(probe_margin, 1.0), 0.0, 1.0)
			avoid_world += (chosen_tangent * 0.95 + probe_normal * 0.45) * look_u

	return avoid_world


func _get_effective_rect_extents() -> Vector2:
	if rect_extents.x > 1.0 and rect_extents.y > 1.0:
		return rect_extents
	return Vector2(radius, radius)


func _build_local_polygon() -> PackedVector2Array:
	var pts: PackedVector2Array = PackedVector2Array()
	match shape_type:
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			pts.append(Vector2(-e.x, -e.y))
			pts.append(Vector2(e.x, -e.y))
			pts.append(Vector2(e.x, e.y))
			pts.append(Vector2(-e.x, e.y))
		ShapeType.TRIANGLE:
			# Convex equilateral triangle pointing along +X.
			pts.append(Vector2(radius, 0.0))
			pts.append(Vector2(-0.5 * radius, 0.8660254 * radius))
			pts.append(Vector2(-0.5 * radius, -0.8660254 * radius))
		ShapeType.CIRCLE:
			var segs: int = maxi(circle_segments, 12)
			for i: int in range(segs):
				var angle: float = TAU * float(i) / float(segs)
				pts.append(Vector2(cos(angle), sin(angle)) * radius)
	return pts


func _compute_bounding_radius() -> float:
	match shape_type:
		ShapeType.SQUARE:
			return _get_effective_rect_extents().length()
		ShapeType.TRIANGLE:
			return radius
		ShapeType.CIRCLE:
			return radius
	return radius


func _signed_distance_local(local_p: Vector2) -> float:
	match shape_type:
		ShapeType.CIRCLE:
			return local_p.length() - radius
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var q: Vector2 = local_p.abs() - e
			var outside_d: float = Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length()
			var inside_d: float = minf(maxf(q.x, q.y), 0.0)
			return outside_d + inside_d
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return local_p.length() - radius
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var min_edge_dist: float = INF
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				min_edge_dist = minf(min_edge_dist, local_p.distance_to(closest))
			return -min_edge_dist if inside_raw else min_edge_dist
	return local_p.length() - radius


func _outward_normal_local(local_p: Vector2) -> Vector2:
	match shape_type:
		ShapeType.CIRCLE:
			if local_p.length_squared() < 0.0001:
				return Vector2.RIGHT
			return local_p.normalized()
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var clamped: Vector2 = Vector2(clampf(local_p.x, -e.x, e.x), clampf(local_p.y, -e.y, e.y))
			var diff: Vector2 = local_p - clamped
			if diff.length_squared() > 0.0001:
				return diff.normalized()
			var dx: float = e.x - absf(local_p.x)
			var dy: float = e.y - absf(local_p.y)
			if dx <= dy:
				return Vector2(1.0 if local_p.x >= 0.0 else -1.0, 0.0)
			return Vector2(0.0, 1.0 if local_p.y >= 0.0 else -1.0)
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return Vector2.RIGHT
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var best_dist: float = INF
			var best_closest: Vector2 = Vector2.ZERO
			var best_normal: Vector2 = Vector2.RIGHT
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				var d: float = local_p.distance_to(closest)
				if d < best_dist:
					best_dist = d
					best_closest = closest
					var edge: Vector2 = b - a
					var n: Vector2 = Vector2(edge.y, -edge.x).normalized()
					if n.dot((a + b) * 0.5) < 0.0:
						n = -n
					best_normal = n
			if not inside_raw and best_dist > 0.001:
				return (local_p - best_closest) / best_dist
			return best_normal
	return Vector2.RIGHT


func _project_exterior_local(local_p: Vector2, margin: float) -> Vector2:
	match shape_type:
		ShapeType.CIRCLE:
			var target_r: float = radius + margin
			if local_p.length_squared() < 0.0001:
				return Vector2(target_r, 0.0)
			return local_p.normalized() * target_r
		ShapeType.SQUARE:
			var e: Vector2 = _get_effective_rect_extents()
			var clamped: Vector2 = Vector2(clampf(local_p.x, -e.x, e.x), clampf(local_p.y, -e.y, e.y))
			var diff: Vector2 = local_p - clamped
			if diff.length_squared() > 0.0001:
				return clamped + diff.normalized() * margin
			var dx: float = e.x - absf(local_p.x)
			var dy: float = e.y - absf(local_p.y)
			if dx <= dy:
				return Vector2((e.x + margin) * (1.0 if local_p.x >= 0.0 else -1.0), local_p.y)
			return Vector2(local_p.x, (e.y + margin) * (1.0 if local_p.y >= 0.0 else -1.0))
		ShapeType.TRIANGLE:
			if _local_polygon.size() < 3:
				return Vector2(radius + margin, 0.0)
			var inside_raw: bool = Geometry2D.is_point_in_polygon(local_p, _local_polygon)
			var best_dist: float = INF
			var best_closest: Vector2 = Vector2.ZERO
			var best_normal: Vector2 = Vector2.RIGHT
			var count: int = _local_polygon.size()
			for i: int in range(count):
				var a: Vector2 = _local_polygon[i]
				var b: Vector2 = _local_polygon[(i + 1) % count]
				var closest: Vector2 = Geometry2D.get_closest_point_to_segment(local_p, a, b)
				var d: float = local_p.distance_to(closest)
				if d < best_dist:
					best_dist = d
					best_closest = closest
					var edge: Vector2 = b - a
					var n: Vector2 = Vector2(edge.y, -edge.x).normalized()
					if n.dot((a + b) * 0.5) < 0.0:
						n = -n
					best_normal = n
			if inside_raw or best_dist <= 0.001:
				return best_closest + best_normal * margin
			return best_closest + ((local_p - best_closest) / best_dist) * margin
	return local_p


func _local_dir_to_world(local_dir: Vector2) -> Vector2:
	return local_dir.rotated(global_rotation).normalized()
