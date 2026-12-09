class_name SpatialHashGrid
extends RefCounted

## Lightweight 2D uniform cell hash grid rebuilt once per physics tick.
## Eliminates O(N^2) full-scene ship scans so 10 Squadrons (100-250+ ships)
## query nearby neighbors for avoidance_radius, hull_radius, and underpass in O(1) average time.

var cell_size: float = 160.0
var _inv_cell_size: float = 1.0 / 160.0
var _cells: Dictionary = {}
var _ship_count: int = 0


func _init(p_cell_size: float = 160.0) -> void:
	cell_size = maxf(p_cell_size, 32.0)
	_inv_cell_size = 1.0 / cell_size


func clear() -> void:
	_cells.clear()
	_ship_count = 0


func get_ship_count() -> int:
	return _ship_count


func insert(ship: ShipUnit) -> void:
	if ship == null or not is_instance_valid(ship):
		return
	var key: Vector2i = _world_to_cell(ship.global_position)
	if not _cells.has(key):
		var bucket: Array[ShipUnit] = []
		bucket.append(ship)
		_cells[key] = bucket
	else:
		var existing: Array = _cells[key]
		existing.append(ship)
	_ship_count += 1


func rebuild_from_ships(all_ships: Array[ShipUnit]) -> void:
	clear()
	for ship: ShipUnit in all_ships:
		insert(ship)


func query_radius_into(center: Vector2, radius: float, out_results: Array[ShipUnit]) -> void:
	out_results.clear()
	if _ship_count == 0:
		return

	var min_cx: int = floori((center.x - radius) * _inv_cell_size)
	var max_cx: int = floori((center.x + radius) * _inv_cell_size)
	var min_cy: int = floori((center.y - radius) * _inv_cell_size)
	var max_cy: int = floori((center.y + radius) * _inv_cell_size)
	var radius_sq: float = radius * radius

	for cx: int in range(min_cx, max_cx + 1):
		for cy: int in range(min_cy, max_cy + 1):
			var key: Vector2i = Vector2i(cx, cy)
			if not _cells.has(key):
				continue
			var bucket: Array = _cells[key]
			for item: Variant in bucket:
				var ship: ShipUnit = item as ShipUnit
				if ship != null and is_instance_valid(ship):
					if center.distance_squared_to(ship.global_position) <= radius_sq:
						out_results.append(ship)


func query_radius(center: Vector2, radius: float) -> Array[ShipUnit]:
	var results: Array[ShipUnit] = []
	query_radius_into(center, radius, results)
	return results


func _world_to_cell(pos: Vector2) -> Vector2i:
	return Vector2i(floori(pos.x * _inv_cell_size), floori(pos.y * _inv_cell_size))
