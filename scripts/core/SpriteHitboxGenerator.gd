class_name SpriteHitboxGenerator
extends RefCounted

## Generates and caches simplified centered hull polygons from Sprite2D Texture2D alpha masks.
## Runs ONCE per (texture, epsilon, alpha_threshold) via Godot 4 BitMap.opaque_to_polygons()
## and caches results in memory so zero per-frame alpha pixel scanning ever occurs.

static var _cache: Dictionary = {}


static func _make_cache_key(texture: Texture2D, epsilon: float, alpha_threshold: float) -> String:
	return "%d_%.3f_%.3f" % [texture.get_instance_id(), epsilon, alpha_threshold]


static func has_cached(
	texture: Texture2D,
	epsilon: float = 2.0,
	alpha_threshold: float = 0.1
) -> bool:
	if texture == null:
		return false
	return _cache.has(_make_cache_key(texture, epsilon, alpha_threshold))


static func clear_cache() -> void:
	_cache.clear()


static func generate_hitbox_polygon(
	texture: Texture2D,
	epsilon: float = 2.0,
	alpha_threshold: float = 0.1
) -> PackedVector2Array:
	if texture == null:
		return PackedVector2Array()

	var key: String = _make_cache_key(texture, epsilon, alpha_threshold)
	if _cache.has(key):
		var cached: PackedVector2Array = _cache[key] as PackedVector2Array
		return PackedVector2Array(cached)

	var img: Image = texture.get_image()
	if img == null or img.is_empty():
		return PackedVector2Array()

	var img_size: Vector2i = img.get_size()
	var half_size: Vector2 = Vector2(float(img_size.x) * 0.5, float(img_size.y) * 0.5)

	var bitmap: BitMap = BitMap.new()
	bitmap.create_from_image_alpha(img, clampf(alpha_threshold, 0.01, 0.99))

	var raw_polys: Array[PackedVector2Array] = bitmap.opaque_to_polygons(
		Rect2i(Vector2i.ZERO, img_size),
		maxf(epsilon, 0.5)
	)

	var best_poly: PackedVector2Array = PackedVector2Array()
	var best_area: float = -1.0
	for poly: PackedVector2Array in raw_polys:
		if poly.size() < 3:
			continue
		var area: float = _polygon_abs_area(poly)
		if area > best_area:
			best_area = area
			best_poly = poly

	var centered: PackedVector2Array = PackedVector2Array()
	if best_poly.size() >= 3:
		for pt: Vector2 in best_poly:
			centered.append(pt - half_size)
	else:
		# Safe fallback bounding box if texture alpha is fully transparent/empty.
		centered = PackedVector2Array([
			Vector2(-half_size.x, -half_size.y),
			Vector2(half_size.x, -half_size.y),
			Vector2(half_size.x, half_size.y),
			Vector2(-half_size.x, half_size.y),
		])

	_cache[key] = centered
	return PackedVector2Array(centered)


static func compute_bounding_radius(polygon: PackedVector2Array) -> float:
	var max_r_sq: float = 0.0
	for pt: Vector2 in polygon:
		max_r_sq = maxf(max_r_sq, pt.length_squared())
	return sqrt(max_r_sq)


static func _polygon_abs_area(poly: PackedVector2Array) -> float:
	var n: int = poly.size()
	if n < 3:
		return 0.0
	var area2: float = 0.0
	for i: int in range(n):
		var a: Vector2 = poly[i]
		var b: Vector2 = poly[(i + 1) % n]
		area2 += a.x * b.y - b.x * a.y
	return absf(area2) * 0.5
