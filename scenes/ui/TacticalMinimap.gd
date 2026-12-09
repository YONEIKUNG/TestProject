class_name TacticalMinimap
extends Control

## Top-Right Tactical Radar Minimap for Millennial Sin: Battlefleet.
## - Maps BattleSector.grid_extent (-extent .. +extent) cleanly to minimap space.
## - Draws CameraRig viewport rect, SectorObstacles, DummyTarget, Friendly Squadrons
##   (rotated chevron + selection ring + gold Flagship pip), and airborne StrikeWingUnits.
## - Supports Left-Click/Drag camera panning and Right-Click tactical move/wing orders.
## - Includes future M2-M4 iconography helpers (Enemy diamond, Convoy hexagon, HQ star).

const BASE_SIZE: float = 220.0
const MAGNIFIED_SIZE: float = 330.0
const PAD_PX: float = 6.0

var _sector: BattleSector = null
var _hud: TacticalHUD = null
var _is_left_dragging: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	clip_contents = true


func setup(sector: BattleSector, hud: TacticalHUD) -> void:
	_sector = sector
	_hud = hud
	queue_redraw()


func _process(_delta: float) -> void:
	if visible and _sector != null:
		queue_redraw()


func get_map_extent() -> float:
	if _sector != null and _sector.grid_extent > 100.0:
		return _sector.grid_extent
	return TacticalUnits.TEST_MAP_EXTENT_PX


func world_to_minimap(world_pos: Vector2) -> Vector2:
	var extent: float = get_map_extent()
	var usable: Vector2 = Vector2(maxf(size.x - PAD_PX * 2.0, 1.0), maxf(size.y - PAD_PX * 2.0, 1.0))
	var nx: float = clampf((world_pos.x + extent) / (extent * 2.0), 0.0, 1.0)
	var ny: float = clampf((world_pos.y + extent) / (extent * 2.0), 0.0, 1.0)
	return Vector2(PAD_PX + nx * usable.x, PAD_PX + ny * usable.y)


func minimap_to_world(local_pos: Vector2) -> Vector2:
	var extent: float = get_map_extent()
	var usable: Vector2 = Vector2(maxf(size.x - PAD_PX * 2.0, 1.0), maxf(size.y - PAD_PX * 2.0, 1.0))
	var nx: float = clampf((local_pos.x - PAD_PX) / usable.x, 0.0, 1.0)
	var ny: float = clampf((local_pos.y - PAD_PX) / usable.y, 0.0, 1.0)
	return Vector2((nx * 2.0 - 1.0) * extent, (ny * 2.0 - 1.0) * extent)


func click_minimap_left(local_pos: Vector2) -> Vector2:
	var world_pos: Vector2 = minimap_to_world(local_pos)
	if _sector != null and _sector.camera_rig != null:
		_sector.camera_rig.focus_world_position(world_pos)
	queue_redraw()
	return world_pos


func click_minimap_right(local_pos: Vector2, shift_held: bool = false) -> Vector2:
	var world_pos: Vector2 = minimap_to_world(local_pos)
	if _sector != null:
		if _hud != null and _hud.is_air_wing_panel_open() and not _hud.get_selected_air_wings().is_empty():
			_sector.handle_wing_right_click_order(world_pos)
		else:
			_sector.handle_right_click_order(world_pos, world_pos, shift_held)
	queue_redraw()
	return world_pos


func _gui_input(event: InputEvent) -> void:
	if _sector == null:
		return
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_is_left_dragging = true
				click_minimap_left(mb.position)
			else:
				_is_left_dragging = false
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_RIGHT:
			if mb.pressed:
				click_minimap_right(mb.position, mb.shift_pressed)
			accept_event()
	elif event is InputEventMouseMotion:
		if _is_left_dragging:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			click_minimap_left(mm.position)
			accept_event()


func _draw() -> void:
	# 1. Radar background & tactical grid crosshairs.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.03, 0.06, 0.10, 0.94), true)
	var mid: Vector2 = size * 0.5
	var grid_col: Color = Color(0.14, 0.24, 0.34, 0.38)
	draw_line(Vector2(mid.x, PAD_PX), Vector2(mid.x, size.y - PAD_PX), grid_col, 1.0)
	draw_line(Vector2(PAD_PX, mid.y), Vector2(size.x - PAD_PX, mid.y), grid_col, 1.0)
	for frac: float in [0.25, 0.75]:
		var gx: float = PAD_PX + (size.x - PAD_PX * 2.0) * frac
		var gy: float = PAD_PX + (size.y - PAD_PX * 2.0) * frac
		draw_line(Vector2(gx, PAD_PX), Vector2(gx, size.y - PAD_PX), Color(0.12, 0.20, 0.28, 0.22), 1.0)
		draw_line(Vector2(PAD_PX, gy), Vector2(size.x - PAD_PX, gy), Color(0.12, 0.20, 0.28, 0.22), 1.0)

	if _sector == null or not is_instance_valid(_sector) or not _sector.is_inside_tree():
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.44, 0.58, 0.85), false, 1.5)
		return

	# 2. SectorObstacles (muted dark-slate silhouettes).
	for node: Node in _sector.get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs == null or not is_instance_valid(obs):
			continue
		if obs.shape_polygon != null and obs.shape_polygon.polygon.size() >= 3:
			var mapped: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in obs.shape_polygon.polygon:
				mapped.append(world_to_minimap(obs.to_global(pt)))
			draw_colored_polygon(mapped, Color(0.24, 0.32, 0.42, 0.72))
			var outline: PackedVector2Array = PackedVector2Array(mapped)
			outline.append(mapped[0])
			draw_polyline(outline, Color(0.45, 0.60, 0.74, 0.80), 1.0, true)
		else:
			var c: Vector2 = world_to_minimap(obs.global_position)
			draw_circle(c, 4.5, Color(0.28, 0.36, 0.46, 0.78))

	# 3. DummyTarget (hollow amber circle).
	for dt: DummyTarget in _sector.get_dummy_targets():
		var dt_pos: Vector2 = world_to_minimap(dt.global_position)
		draw_arc(dt_pos, 4.5, 0.0, TAU, 16, Color(1.0, 0.78, 0.24, 0.94), 1.5, true)

	# 4. Friendly Squadrons (cyan directional chevron, selection ring, gold Flagship pip) & Airborne Wings.
	for sq: SquadronAnchor in _sector.squadrons:
		if not is_instance_valid(sq):
			continue
		var is_sel: bool = _sector.selected_squadron_ids.has(sq.squadron_id)
		var sq_pt: Vector2 = world_to_minimap(sq.global_position)
		var fwd: Vector2 = Vector2.RIGHT.rotated(sq.rotation)
		var stbd: Vector2 = Vector2(-fwd.y, fwd.x)

		var chev_col: Color = Color(0.16, 0.96, 1.0, 1.0) if is_sel else Color(0.18, 0.74, 0.88, 0.88)
		var tip: Vector2 = sq_pt + fwd * 6.5
		var wing_l: Vector2 = sq_pt - fwd * 4.5 - stbd * 4.5
		var wing_r: Vector2 = sq_pt - fwd * 4.5 + stbd * 4.5
		draw_colored_polygon(PackedVector2Array([tip, wing_r, sq_pt - fwd * 2.0, wing_l]), chev_col)

		if is_sel:
			draw_arc(sq_pt, 8.5, 0.0, TAU, 18, Color(0.42, 0.98, 1.0, 0.92), 1.4, true)

		if sq.flagship != null and is_instance_valid(sq.flagship):
			var fs_pt: Vector2 = world_to_minimap(sq.flagship.global_position)
			draw_circle(fs_pt, 2.2, Color(1.0, 0.84, 0.20, 0.98))

		# Airborne Wings (fast-moving V-ticks).
		for w: StrikeWingUnit in sq.get_air_wings():
			if not w.visible:
				continue
			var wp: Vector2 = world_to_minimap(w.global_position)
			var wf: Vector2 = Vector2.RIGHT.rotated(w.global_rotation)
			var ws: Vector2 = Vector2(-wf.y, wf.x)
			var w_col: Color = (
				Color(0.55, 0.98, 1.0, 0.96)
				if w.wing_type == StrikeWingUnit.WingType.FIGHTER
				else Color(1.0, 0.68, 0.24, 0.96)
			)
			draw_line(wp + wf * 3.2, wp - wf * 2.4 + ws * 2.6, w_col, 1.3, true)
			draw_line(wp + wf * 3.2, wp - wf * 2.4 - ws * 2.6, w_col, 1.3, true)

	# 5. Live CameraRig viewport rectangle.
	if _sector.camera_rig != null and is_instance_valid(_sector.camera_rig):
		var cam: CameraRig = _sector.camera_rig
		var vp_size: Vector2 = get_viewport_rect().size
		if vp_size.x > 10.0 and vp_size.y > 10.0:
			var safe_zoom: Vector2 = Vector2(maxf(cam.zoom.x, 0.05), maxf(cam.zoom.y, 0.05))
			var half_world: Vector2 = (vp_size / safe_zoom) * 0.5
			var tl: Vector2 = world_to_minimap(cam.global_position - half_world)
			var br: Vector2 = world_to_minimap(cam.global_position + half_world)
			draw_rect(Rect2(tl, br - tl), Color(0.82, 0.96, 1.0, 0.82), false, 1.3)

	# Outer radar frame.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.24, 0.44, 0.58, 0.90), false, 1.5)


## Future M2-M4 Iconography Helpers (Enemy crimson diamond, Convoy green hexagon, HQ gold star).
func draw_enemy_icon(world_pos: Vector2, col: Color = Color(0.95, 0.22, 0.24, 0.95)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var r: float = 5.0
	draw_colored_polygon(PackedVector2Array([
		c + Vector2(0.0, -r),
		c + Vector2(r, 0.0),
		c + Vector2(0.0, r),
		c + Vector2(-r, 0.0),
	]), col)


func draw_convoy_icon(world_pos: Vector2, col: Color = Color(0.30, 0.92, 0.45, 0.95)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(6):
		var a: float = float(i) * TAU / 6.0
		pts.append(c + Vector2(cos(a), sin(a)) * 5.0)
	draw_colored_polygon(pts, col)


func draw_hq_icon(world_pos: Vector2, col: Color = Color(1.0, 0.84, 0.20, 0.98)) -> void:
	var c: Vector2 = world_to_minimap(world_pos)
	var pts: PackedVector2Array = PackedVector2Array()
	for i: int in range(10):
		var a: float = float(i) * TAU / 10.0 - PI * 0.5
		var rad: float = 6.5 if (i % 2 == 0) else 2.8
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	draw_colored_polygon(pts, col)
