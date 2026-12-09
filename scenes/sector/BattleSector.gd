@tool
class_name BattleSector
extends Node2D

## Milestone 1.7b Tactical Sandbox Controller:
## - Owns SpatialHashGrid rebuilt once per physics tick (scales to 10 Squadrons / 250+ ships)
## - Orchestrates zero-jump GroupAnchor movement (Port/Starboard Option A) via CommandBus
## - Renders Total-War-style Spacebar Tactical Overlay (active paths, destination ghosts, badges)
## - Handles 1-9/0 Squadron hotkeys, Ctrl+1..0 custom Group bindings, Alt+1..0 unbind
## - Provides Sandbox Config API (1-10 Squadrons, templates, live Underpass Scale, tuning)

signal selection_changed(selected_ids: Array[int])
signal squadrons_changed()
signal hotkeys_changed()

const MIN_SQUADRONS: int = 1
const MAX_SQUADRONS: int = 10

const SQUADRON_SCENE: PackedScene = preload("res://scenes/units/SquadronAnchor.tscn")
static var DESTROYER_DATA: ShipData = preload("res://data/destroyer.tres")
static var CRUISER_DATA: ShipData = preload("res://data/cruiser.tres")
static var BATTLESHIP_DATA: ShipData = preload("res://data/battleship.tres")
static var CARRIER_DATA: ShipData = preload("res://data/carrier.tres")

@export var min_facing_drag_distance: float = 16.0
@export var multi_squadron_padding: float = 135.0
@export var arrow_pad_nudge_distance: float = 55.0
@export var arrow_pad_rotate_deg: float = 15.0
@export var arrow_pad_hold_speed_ratio: float = 0.35
@export var arrow_pad_hold_rotate_deg_sec: float = 30.0
@export var show_sector_grid: bool = true
@export var grid_extent: float = TacticalUnits.TEST_MAP_EXTENT_PX
@export var grid_spacing: float = TacticalUnits.DEFAULT_GRID_SPACING_PX
@export var show_setup_popup_on_start: bool = true

@export_group("Pre-F5 Squadron Setup")
@export var use_inspector_setup: bool = true
@export_range(1, 10, 1) var initial_squadron_count: int = 3:
	set(value):
		initial_squadron_count = clampi(value, MIN_SQUADRONS, MAX_SQUADRONS)
		_sync_squadron_config_array_size()
@export var squadron_configs: Array[SquadronSetupConfig] = []:
	set(value):
		for old_cfg: SquadronSetupConfig in squadron_configs:
			if old_cfg != null and old_cfg.changed.is_connected(_on_inspector_config_changed):
				old_cfg.changed.disconnect(_on_inspector_config_changed)
		squadron_configs = value
		for cfg: SquadronSetupConfig in squadron_configs:
			if cfg != null and not cfg.changed.is_connected(_on_inspector_config_changed):
				cfg.changed.connect(_on_inspector_config_changed)
		if not squadron_configs.is_empty():
			var clamped_n: int = clampi(squadron_configs.size(), MIN_SQUADRONS, MAX_SQUADRONS)
			if initial_squadron_count != clamped_n:
				initial_squadron_count = clamped_n
		refresh_fleet_summary()
@export var total_fleet_summary: String = ""

@onready var camera_rig: CameraRig = $CameraRig
@onready var tactical_hud: TacticalHUD = $TacticalHUD
@onready var main_menu: MainMenu = get_node_or_null("MainMenu") as MainMenu
@onready var fleet_setup_popup: FleetSetupPopup = get_node_or_null("FleetSetupPopup") as FleetSetupPopup

var spatial_grid: SpatialHashGrid = SpatialHashGrid.new(160.0)
var squadrons: Array[SquadronAnchor] = []
var group_anchors: Array[GroupAnchor] = []
var selected_squadron_ids: Array[int] = [1]
var custom_group_bindings: Dictionary = {} # int slot (1..10) -> Array[int] squadron_ids

var global_straggler_timeout: float = 3.0
var global_allow_same_class_underpass: bool = true
var global_underpass_scale: float = 0.50

var squadron_anchor: SquadronAnchor:
	get:
		return squadrons[0] if not squadrons.is_empty() else null

var _all_ships_cache: Array[ShipUnit] = []
var _is_dragging_order: bool = false
var _drag_start_world: Vector2 = Vector2.ZERO
var _drag_current_world: Vector2 = Vector2.ZERO

var _is_left_dragging: bool = false
var _box_start_screen: Vector2 = Vector2.ZERO
var _box_start_world: Vector2 = Vector2.ZERO
var _box_current_world: Vector2 = Vector2.ZERO

var _is_formation_dragging: bool = false
var _formation_drag_origin_world: Vector2 = Vector2.ZERO
var _formation_drag_current_world: Vector2 = Vector2.ZERO
var _formation_drag_angle_delta: float = 0.0
var _formation_drag_last_mouse_x: float = 0.0
var _formation_drag_squadrons: Array[SquadronAnchor] = []
var _formation_drag_start_positions: Dictionary = {} # int sq_id -> Vector2
var _formation_drag_start_facings: Dictionary = {} # int sq_id -> float

var _last_hotkey_slot: int = -1
var _last_hotkey_time_ms: int = 0

var _tactical_overlay_forced: bool = false
var _tactical_overlay_active: bool = false

var _arrow_hold_active: bool = false
var _arrow_hold_local_dir: Vector2 = Vector2.ZERO
var _arrow_hold_rot_sign: float = 0.0
var _arrow_hold_elapsed: float = 0.0
var _arrow_hold_applied_dist: float = 0.0
var _arrow_hold_applied_rot_deg: float = 0.0


func _ready() -> void:
	refresh_fleet_summary()
	if Engine.is_editor_hint():
		return

	CommandBus.group_move_ordered.connect(_on_group_move_ordered)
	CommandBus.group_unified_formation_ordered.connect(_on_group_unified_formation_ordered)
	CommandBus.squadron_stop_ordered.connect(_on_squadron_stop_ordered)

	if use_inspector_setup and not squadron_configs.is_empty():
		apply_inspector_squadron_setup()

	_discover_squadrons()
	_sanitize_initial_selection()
	_apply_selection_visuals()
	rebuild_spatial_grid()

	if tactical_hud != null:
		tactical_hud.setup(self)
	if fleet_setup_popup != null:
		fleet_setup_popup.setup(self, tactical_hud)
	if main_menu != null:
		main_menu.setup(tactical_hud, fleet_setup_popup)

	# On F5 interactive launch, open Pre-Battle Fleet Setup Popup (paused) so the player
	# can pick 1-10 temporary Squadrons or Load Default (3 SQ). Skipped in --headless tests.
	if show_setup_popup_on_start and DisplayServer.get_name() != "headless" and fleet_setup_popup != null:
		fleet_setup_popup.open_popup(true)


func _exit_tree() -> void:
	if Engine.is_editor_hint():
		return
	if CommandBus.group_move_ordered.is_connected(_on_group_move_ordered):
		CommandBus.group_move_ordered.disconnect(_on_group_move_ordered)
	if CommandBus.group_unified_formation_ordered.is_connected(_on_group_unified_formation_ordered):
		CommandBus.group_unified_formation_ordered.disconnect(_on_group_unified_formation_ordered)
	if CommandBus.squadron_stop_ordered.is_connected(_on_squadron_stop_ordered):
		CommandBus.squadron_stop_ordered.disconnect(_on_squadron_stop_ordered)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta > 0.0:
		step_arrow_pad_hold(sim_delta)
	rebuild_spatial_grid()
	_prune_finished_groups()


func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var overlay_now: bool = _tactical_overlay_forced or Input.is_action_pressed("tactical_overlay_hold")
	var needs_redraw: bool = false

	if overlay_now != _tactical_overlay_active:
		_tactical_overlay_active = overlay_now
		_sync_overlay_visibility_to_squadrons()
		needs_redraw = true
	elif _tactical_overlay_active:
		needs_redraw = true

	if _is_formation_dragging:
		_formation_drag_current_world = get_global_mouse_position()
		needs_redraw = true
	elif _is_dragging_order:
		_drag_current_world = get_global_mouse_position()
		needs_redraw = true
	elif _is_left_dragging:
		_box_current_world = get_global_mouse_position()
		needs_redraw = true

	if not needs_redraw:
		for sq: SquadronAnchor in get_selected_squadrons():
			if sq.has_active_order() or (sq.lock_facing and sq.lock_target != null and is_instance_valid(sq.lock_target)):
				needs_redraw = true
				break

	if needs_redraw:
		queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if Engine.is_editor_hint():
		return
	if fleet_setup_popup != null and fleet_setup_popup.is_popup_open():
		return
	if main_menu != null and main_menu.is_menu_open():
		return
	if event.is_action_pressed("toggle_pause"):
		SimulationClock.toggle_pause()
		return
	if event.is_action_pressed("focus_selected"):
		focus_camera_on_selection()
		return
	if event.is_action_pressed("toggle_lock_facing"):
		toggle_lock_facing_on_selected()
		return
	if event.is_action_pressed("stop_selected"):
		_issue_stop_to_selected()
		return
	if event.is_action_pressed("formation_rank_inc"):
		_issue_rank_to_selected(1)
		return
	if event.is_action_pressed("formation_rank_dec"):
		_issue_rank_to_selected(-1)
		return

	# Number keys 1-9, 0 for Squadron Selection, Ctrl+1..0 custom Group bind, Alt+1..0 unbind.
	if event is InputEventKey:
		var key_ev: InputEventKey = event as InputEventKey
		if key_ev.pressed and not key_ev.echo:
			var slot_num: int = _keycode_to_slot_number(key_ev.physical_keycode)
			if slot_num == -1:
				slot_num = _keycode_to_slot_number(key_ev.keycode)
			if slot_num != -1:
				handle_number_hotkey(slot_num, key_ev.ctrl_pressed, key_ev.alt_pressed, key_ev.shift_pressed)
				return

	if event is InputEventMouseButton:
		var mouse_event: InputEventMouseButton = event as InputEventMouseButton
		if mouse_event.pressed and tactical_hud != null:
			tactical_hud.close_all_submenus()

		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed:
				if mouse_event.alt_pressed and not selected_squadron_ids.is_empty():
					begin_formation_drag_at(get_global_mouse_position())
				else:
					_begin_left_select(mouse_event.position)
			else:
				if _is_formation_dragging:
					commit_formation_drag(mouse_event.shift_pressed)
				elif _is_left_dragging:
					_commit_left_select(mouse_event.position, mouse_event.shift_pressed)
		elif mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			if mouse_event.pressed:
				if _is_formation_dragging:
					cancel_formation_drag()
				elif tactical_hud != null and tactical_hud.is_air_wing_panel_open() and not tactical_hud.get_selected_air_wings().is_empty():
					handle_wing_right_click_order(get_global_mouse_position())
				else:
					_begin_order_drag()
			elif _is_dragging_order:
				_commit_order_drag(mouse_event.shift_pressed)
	elif event is InputEventMouseMotion:
		if _is_formation_dragging:
			var mm: InputEventMouseMotion = event as InputEventMouseMotion
			update_formation_drag_at(get_global_mouse_position(), mm.ctrl_pressed)
		elif _is_dragging_order:
			_drag_current_world = get_global_mouse_position()
			queue_redraw()
		elif _is_left_dragging:
			_box_current_world = get_global_mouse_position()
			queue_redraw()


func _draw() -> void:
	if Engine.is_editor_hint():
		return
	if show_sector_grid:
		_draw_sector_grid()

	_draw_lock_target_indicators()

	if _tactical_overlay_active:
		_draw_tactical_overlay()
	else:
		_draw_selected_active_paths()

	if _is_left_dragging:
		_draw_selection_box()

	if _is_formation_dragging:
		_draw_formation_drag_preview()
	elif _is_dragging_order:
		_draw_order_preview()


func _sync_squadron_config_array_size() -> void:
	var target_count: int = clampi(initial_squadron_count, MIN_SQUADRONS, MAX_SQUADRONS)
	var resized: Array[SquadronSetupConfig] = squadron_configs.duplicate()
	while resized.size() < target_count:
		var idx: int = resized.size()
		var cfg: SquadronSetupConfig = SquadronSetupConfig.new()
		cfg.squadron_name = "SQ-%d" % (idx + 1)
		cfg.spawn_position = Vector2(-360.0 + float(idx % 5) * 280.0, 40.0 + float(floori(float(idx) / 5.0)) * 320.0)
		var grp_entry: ShipGroupEntry = ShipGroupEntry.new()
		grp_entry.ship_class = ShipGroupEntry.ShipClassPreset.DESTROYER
		grp_entry.quantity = 6
		var groups: Array[ShipGroupEntry] = [grp_entry]
		cfg.ship_groups = groups
		cfg.refresh_summary()
		resized.append(cfg)
	while resized.size() > target_count:
		resized.pop_back()
	squadron_configs = resized
	refresh_fleet_summary()


func _on_inspector_config_changed() -> void:
	refresh_fleet_summary()


func refresh_fleet_summary() -> void:
	var sq_total: int = 0
	var ship_total: int = 0
	for cfg: SquadronSetupConfig in squadron_configs:
		if cfg == null:
			continue
		cfg.refresh_summary()
		sq_total += 1
		ship_total += maxi(cfg.get_total_ship_count(), 1)
	total_fleet_summary = "Fleet: %d Squadrons | %d Ships" % [sq_total, ship_total]


func apply_inspector_squadron_setup() -> void:
	if squadron_configs.is_empty():
		return

	# Cleanly remove any pre-existing scene SquadronAnchor children so zero duplicates/orphans remain.
	var to_remove: Array[Node] = []
	for child: Node in get_children():
		if child is SquadronAnchor:
			to_remove.append(child)
	for node: Node in to_remove:
		remove_child(node)
		node.queue_free()

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()
			grp.queue_free()
	group_anchors.clear()
	squadrons.clear()

	var count: int = mini(squadron_configs.size(), MAX_SQUADRONS)
	for i: int in range(count):
		var cfg: SquadronSetupConfig = squadron_configs[i]
		if cfg == null:
			continue
		var roster: Array[ShipData] = cfg.build_ship_roster()
		var instance: Node = SQUADRON_SCENE.instantiate()
		var sq: SquadronAnchor = instance as SquadronAnchor
		if sq == null:
			instance.queue_free()
			continue
		var sq_id: int = i + 1
		sq.name = "Squadron_%d" % sq_id
		sq.squadron_id = sq_id
		sq.squadron_name = cfg.squadron_name if not cfg.squadron_name.is_empty() else ("SQ-%d" % sq_id)
		sq.position = cfg.spawn_position
		sq.current_formation = cfg.default_formation
		sq.current_interval = cfg.default_interval
		sq.ship_roster = roster
		sq.ship_count = roster.size()
		sq.default_ship_data = DESTROYER_DATA
		sq.flagship_straggler_timeout = global_straggler_timeout
		sq.allow_same_class_underpass = global_allow_same_class_underpass
		add_child(sq)


## Spawns 1..10 temporary test Squadrons from FleetSetupPopup or Default Reset specs
## without modifying BattleSector.tscn or saved resources.
func spawn_from_setup_specs(specs: Array[Dictionary]) -> void:
	if specs.is_empty():
		return

	# Cleanly remove all active Squadrons and GroupAnchors (zero stale nodes or orphans).
	var to_remove: Array[Node] = []
	for child: Node in get_children():
		if child is SquadronAnchor:
			to_remove.append(child)
	for node: Node in to_remove:
		remove_child(node)
		node.queue_free()

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.clear_group()
			remove_child(grp)
			grp.queue_free()
	group_anchors.clear()
	squadrons.clear()
	custom_group_bindings.clear()

	var count: int = clampi(specs.size(), MIN_SQUADRONS, MAX_SQUADRONS)
	for i: int in range(count):
		var spec: Dictionary = specs[i]
		var roster: Array[ShipData] = []
		var entries: Array = spec.get("entries", []) as Array
		for e_item: Variant in entries:
			var entry: Dictionary = e_item as Dictionary
			var sd: ShipData = entry.get("ship_data", null) as ShipData
			var qty: int = clampi(int(entry.get("quantity", 0)), 0, 60)
			if sd != null and qty > 0:
				for _k: int in range(qty):
					roster.append(sd)

		if roster.is_empty():
			roster.append(DESTROYER_DATA)

		var instance: Node = SQUADRON_SCENE.instantiate()
		var sq: SquadronAnchor = instance as SquadronAnchor
		if sq == null:
			instance.queue_free()
			continue

		var sq_id: int = i + 1
		var raw_name: String = str(spec.get("name", "")).strip_edges()
		sq.name = "Squadron_%d" % sq_id
		sq.squadron_id = sq_id
		sq.squadron_name = raw_name if not raw_name.is_empty() else ("SQ-%d" % sq_id)
		sq.ship_roster = roster
		sq.ship_count = roster.size()
		sq.default_ship_data = DESTROYER_DATA
		sq.flagship_straggler_timeout = global_straggler_timeout
		sq.allow_same_class_underpass = global_allow_same_class_underpass

		var desired_pos: Vector2 = Vector2.INF
		if spec.has("spawn_pos") and (spec["spawn_pos"] as Vector2) != Vector2.INF:
			desired_pos = spec["spawn_pos"] as Vector2
		else:
			var col: int = i % 5
			var row: int = floori(float(i) / 5.0)
			var cols_in_row: int = mini(5, count - row * 5)
			# Wide >= 520 px default spawn spacing so 4-10 Squadrons never overlap on frame 0.
			var spacing_x: float = 540.0
			var spacing_y: float = 540.0
			var start_x: float = -float(cols_in_row - 1) * spacing_x * 0.5
			desired_pos = Vector2(start_x + float(col) * spacing_x, 40.0 + float(row) * spacing_y)

		sq.position = desired_pos
		add_child(sq)
		var safe_pos: Vector2 = sq.clamp_point_outside_obstacles(sq.global_position)
		if safe_pos.distance_squared_to(sq.global_position) > 1.0:
			sq.global_position = safe_pos
			sq.respawn_with_roster(roster)
		sq.set_spatial_grid(spatial_grid)
		sq.set_tactical_overlay_visible(_tactical_overlay_active)
		squadrons.append(sq)

	squadrons.sort_custom(func(a: SquadronAnchor, b: SquadronAnchor) -> bool: return a.squadron_id < b.squadron_id)
	selected_squadron_ids.clear()
	if not squadrons.is_empty():
		selected_squadron_ids.append(squadrons[0].squadron_id)

	_apply_selection_visuals()
	rebuild_spatial_grid()
	squadrons_changed.emit()
	selection_changed.emit(selected_squadron_ids.duplicate())
	hotkeys_changed.emit()
	queue_redraw()


## 1-click return to the canonical 3 Default Test Squadrons without touching scene files.
func reset_to_default_squadrons() -> void:
	spawn_from_setup_specs(ShipDataRegistry.build_default_3_squadron_specs())


## Re-opens the Pre-Battle Fleet Setup Popup mid-test (accessible from in-game Config panel).
func open_fleet_setup_popup(reset_to_single: bool = false) -> void:
	if fleet_setup_popup != null:
		fleet_setup_popup.open_popup(reset_to_single)


func set_tactical_overlay_forced(forced: bool) -> void:
	_tactical_overlay_forced = forced
	_tactical_overlay_active = forced or Input.is_action_pressed("tactical_overlay_hold")
	_sync_overlay_visibility_to_squadrons()
	queue_redraw()


func is_tactical_overlay_active() -> bool:
	return _tactical_overlay_active


func _sync_overlay_visibility_to_squadrons() -> void:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.set_tactical_overlay_visible(_tactical_overlay_active)


func is_squadron_decorations_visible(sq: SquadronAnchor) -> bool:
	if sq == null or not is_instance_valid(sq):
		return false
	return selected_squadron_ids.has(sq.squadron_id) or _tactical_overlay_active


## Returns structured snapshot of active Tactical Overlay entries for verification.
func get_tactical_overlay_snapshot() -> Dictionary:
	var entries: Array[Dictionary] = []
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		var dest_pos: Vector2 = sq.get_final_order_pos()
		var dest_facing: float = sq.get_final_order_facing()
		entries.append({
			"squadron_id": sq.squadron_id,
			"selected": selected_squadron_ids.has(sq.squadron_id),
			"has_active_order": sq.has_active_order(),
			"path_points": sq.get_active_path_points(),
			"dest_pos": dest_pos,
			"dest_facing": dest_facing,
			"ghosts": sq.get_preview_ship_ghosts(dest_pos, dest_facing),
			"summary": sq.get_doctrine_summary(),
		})
	return {
		"active": _tactical_overlay_active,
		"entries": entries,
	}


func handle_number_hotkey(
	slot_num: int,
	ctrl_held: bool,
	alt_held: bool,
	shift_held: bool
) -> void:
	if slot_num < 1 or slot_num > MAX_SQUADRONS:
		return

	if ctrl_held:
		if not selected_squadron_ids.is_empty():
			custom_group_bindings[slot_num] = selected_squadron_ids.duplicate()
			hotkeys_changed.emit()
		return

	if alt_held:
		if custom_group_bindings.has(slot_num):
			custom_group_bindings.erase(slot_num)
			hotkeys_changed.emit()
		return

	# Default / Custom selection for keys 1-9, 0 (slot 10) with double-tap camera focus.
	var now_ms: int = Time.get_ticks_msec()
	var is_double_tap: bool = (not shift_held) and (_last_hotkey_slot == slot_num) and ((now_ms - _last_hotkey_time_ms) <= 350)
	_last_hotkey_slot = slot_num
	_last_hotkey_time_ms = now_ms

	if custom_group_bindings.has(slot_num):
		var raw_ids: Array = custom_group_bindings[slot_num]
		var valid_ids: Array[int] = []
		for item: Variant in raw_ids:
			var sq_id: int = int(item)
			if get_squadron_by_id(sq_id) != null:
				valid_ids.append(sq_id)
		if not valid_ids.is_empty():
			if shift_held:
				for sq_id: int in valid_ids:
					if not selected_squadron_ids.has(sq_id):
						selected_squadron_ids.append(sq_id)
			else:
				selected_squadron_ids = valid_ids
			_sort_selected_ids()
			_apply_selection_visuals()
			selection_changed.emit(selected_squadron_ids.duplicate())
			if is_double_tap:
				focus_camera_on_selection()
		return

	# Unbound number key selects Squadron with matching squadron_id (1..10).
	if get_squadron_by_id(slot_num) != null:
		select_squadron_by_click(slot_num, shift_held)
		if is_double_tap:
			focus_camera_on_selection()


func is_selection_bound_group(ids: Array[int] = []) -> bool:
	var target_ids: Array[int] = selected_squadron_ids if ids.is_empty() else ids
	if target_ids.size() < 2:
		return false
	var sorted_sel: Array[int] = target_ids.duplicate()
	sorted_sel.sort()
	for slot_key: Variant in custom_group_bindings.keys():
		var raw: Array = custom_group_bindings[slot_key] as Array
		if raw.size() != sorted_sel.size():
			continue
		var sorted_bound: Array[int] = []
		for item: Variant in raw:
			sorted_bound.append(int(item))
		sorted_bound.sort()
		if sorted_bound == sorted_sel:
			return true
	return false


func get_active_unified_group_for_selection(selected: Array[SquadronAnchor]) -> GroupAnchor:
	if selected.size() < 2:
		return null
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.matches_members(selected):
			return grp
	return null


func break_unified_group_for_squadron(sq: SquadronAnchor) -> void:
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.member_squadrons.has(sq):
			grp.clear_group()


func focus_camera_on_selection() -> Vector2:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return camera_rig._target_position if camera_rig != null else Vector2.ZERO

	var focus_pos: Vector2 = Vector2.ZERO
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		focus_pos = (
			sq.flagship.global_position
			if (sq.flagship != null and is_instance_valid(sq.flagship))
			else sq.global_position
		)
	else:
		for sq: SquadronAnchor in selected:
			focus_pos += sq.global_position
		focus_pos /= float(selected.size())

	if camera_rig != null:
		camera_rig.focus_world_position(focus_pos)
	return focus_pos


func toggle_lock_facing_on_selected() -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var next_lock: bool = not selected[0].lock_facing
	for sq: SquadronAnchor in selected:
		CommandBus.issue_lock_facing_order(sq.squadron_id, next_lock)


func get_custom_hotkey_badges_for_squadron(squadron_id: int) -> Array[int]:
	var badges: Array[int] = []
	for slot_key: Variant in custom_group_bindings.keys():
		var arr: Array = custom_group_bindings[slot_key]
		if arr.has(squadron_id):
			badges.append(int(slot_key))
	badges.sort()
	return badges


func issue_selected_nudge(local_dir: Vector2) -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var dir_norm: Vector2 = local_dir.normalized()
	if dir_norm.length_squared() < 0.01:
		return

	for sq: SquadronAnchor in selected:
		_detach_squadron_from_groups(sq)
		var ref_angle: float = (
			sq.flagship.rotation
			if (sq.flagship != null and is_instance_valid(sq.flagship))
			else sq.rotation
		)
		var world_delta: Vector2 = dir_norm.rotated(ref_angle) * arrow_pad_nudge_distance
		CommandBus.issue_nudge_order(sq.squadron_id, world_delta)


func issue_selected_rotate(angle_delta_deg: float) -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return
	var delta_rad: float = deg_to_rad(angle_delta_deg)
	for sq: SquadronAnchor in selected:
		_detach_squadron_from_groups(sq)
		CommandBus.issue_rotate_order(sq.squadron_id, delta_rad)


func begin_arrow_pad_hold(local_dir: Vector2, rot_sign: float) -> void:
	_arrow_hold_active = true
	_arrow_hold_local_dir = local_dir.normalized() if local_dir.length_squared() > 0.01 else Vector2.ZERO
	_arrow_hold_rot_sign = rot_sign
	_arrow_hold_elapsed = 0.0
	_arrow_hold_applied_dist = 0.0
	_arrow_hold_applied_rot_deg = 0.0


func end_arrow_pad_hold(apply_tap_completion: bool = true) -> void:
	if not _arrow_hold_active:
		return

	var was_short_tap: bool = (_arrow_hold_elapsed < 0.16)
	var saved_dir: Vector2 = _arrow_hold_local_dir
	var saved_rot: float = _arrow_hold_rot_sign
	var applied_dist: float = _arrow_hold_applied_dist
	var applied_rot_deg: float = _arrow_hold_applied_rot_deg

	_arrow_hold_active = false
	_arrow_hold_local_dir = Vector2.ZERO
	_arrow_hold_rot_sign = 0.0
	_arrow_hold_elapsed = 0.0
	_arrow_hold_applied_dist = 0.0
	_arrow_hold_applied_rot_deg = 0.0

	if not apply_tap_completion or not was_short_tap:
		return

	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return

	if saved_dir.length_squared() > 0.01:
		var rem_dist: float = maxf(arrow_pad_nudge_distance - applied_dist, 0.0)
		if rem_dist > 1.0:
			for sq: SquadronAnchor in selected:
				_detach_squadron_from_groups(sq)
				var world_delta: Vector2 = saved_dir.rotated(sq.rotation) * rem_dist
				CommandBus.issue_nudge_order(sq.squadron_id, world_delta)
	elif absf(saved_rot) > 0.01:
		var rem_deg: float = maxf(arrow_pad_rotate_deg - applied_rot_deg, 0.0)
		if rem_deg > 0.5:
			var delta_rad: float = deg_to_rad(saved_rot * rem_deg)
			for sq: SquadronAnchor in selected:
				_detach_squadron_from_groups(sq)
				CommandBus.issue_rotate_order(sq.squadron_id, delta_rad)


func step_arrow_pad_hold(delta: float) -> void:
	if not _arrow_hold_active:
		return

	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		end_arrow_pad_hold(false)
		return

	_arrow_hold_elapsed += delta
	var unified_grp: GroupAnchor = get_active_unified_group_for_selection(selected)
	if unified_grp == null:
		for sq: SquadronAnchor in selected:
			_detach_squadron_from_groups(sq)

	if _arrow_hold_local_dir.length_squared() > 0.01:
		var min_max_speed: float = INF
		for sq: SquadronAnchor in selected:
			min_max_speed = minf(min_max_speed, sq.get_squadron_current_max_speed())
		if min_max_speed >= INF:
			min_max_speed = 120.0
		var hold_speed: float = min_max_speed * arrow_pad_hold_speed_ratio
		var step_dist: float = hold_speed * delta
		_arrow_hold_applied_dist += step_dist
		if unified_grp != null:
			unified_grp.nudge_unified_group(_arrow_hold_local_dir.rotated(unified_grp.rotation) * step_dist)
		elif selected.size() >= 2:
			# Exception 2: Arrow Pad moves entire Group cohesively along shared Group heading.
			var heading_sum: Vector2 = Vector2.ZERO
			for sq: SquadronAnchor in selected:
				heading_sum += Vector2.RIGHT.rotated(sq.rotation)
			var shared_rot: float = heading_sum.angle() if heading_sum.length_squared() > 0.01 else selected[0].rotation
			var world_step: Vector2 = _arrow_hold_local_dir.rotated(shared_rot) * step_dist
			for sq: SquadronAnchor in selected:
				CommandBus.issue_nudge_order(sq.squadron_id, world_step)
		else:
			var world_step: Vector2 = _arrow_hold_local_dir.rotated(selected[0].rotation) * step_dist
			CommandBus.issue_nudge_order(selected[0].squadron_id, world_step)
	elif absf(_arrow_hold_rot_sign) > 0.01:
		var step_deg: float = _arrow_hold_rot_sign * arrow_pad_hold_rotate_deg_sec * delta
		_arrow_hold_applied_rot_deg += absf(step_deg)
		var step_rad: float = deg_to_rad(step_deg)
		if unified_grp != null:
			unified_grp.rotate_unified_group(step_rad)
		elif selected.size() == 1:
			CommandBus.issue_rotate_order(selected[0].squadron_id, step_rad)
		else:
			var centroid: Vector2 = Vector2.ZERO
			for sq: SquadronAnchor in selected:
				centroid += sq.global_position
			centroid /= float(selected.size())
			for sq: SquadronAnchor in selected:
				var rel: Vector2 = sq.global_position - centroid
				var rotated_rel: Vector2 = rel.rotated(step_rad)
				CommandBus.issue_nudge_order(sq.squadron_id, rotated_rel - rel)
				CommandBus.issue_rotate_order(sq.squadron_id, step_rad)


func _detach_squadron_from_groups(sq: SquadronAnchor) -> void:
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)


func get_dummy_targets() -> Array[DummyTarget]:
	var result: Array[DummyTarget] = []
	if not is_inside_tree():
		return result
	for node: Node in get_tree().get_nodes_in_group("lockable_targets"):
		var dt: DummyTarget = node as DummyTarget
		if dt != null and is_instance_valid(dt):
			result.append(dt)
	return result


func is_dummy_patrol_enabled() -> bool:
	for dt: DummyTarget in get_dummy_targets():
		if dt.patrol_enabled:
			return true
	return false


func set_dummy_patrol_enabled(enabled: bool) -> void:
	for dt: DummyTarget in get_dummy_targets():
		dt.set_patrol_enabled(enabled)


func is_selection_lock_facing_active(selected: Array[SquadronAnchor]) -> bool:
	if selected.is_empty():
		return false
	for sq: SquadronAnchor in selected:
		if not sq.lock_facing:
			return false
	return true


func pick_lockable_target_at_world_pos(
	world_pos: Vector2,
	excluded_squadron_ids: Array[int]
) -> Node2D:
	if not is_inside_tree():
		return null

	# 1. DummyTarget / lockable_targets group (highest priority).
	for node: Node in get_tree().get_nodes_in_group("lockable_targets"):
		var dt: DummyTarget = node as DummyTarget
		if dt != null and is_instance_valid(dt) and dt.is_point_inside(world_pos):
			return dt

	# 2. Other Squadrons NOT in current selection (strictly ignores self-targeting).
	var best_sq: SquadronAnchor = null
	var best_dist: float = INF
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or excluded_squadron_ids.has(sq.squadron_id):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var pick_r: float = (ship.ship_data.hull_radius if ship.ship_data != null else 20.0) + 18.0
			var d: float = ship.global_position.distance_to(world_pos)
			if d <= pick_r and d < best_dist:
				best_dist = d
				best_sq = sq
	if best_sq != null:
		return best_sq

	# 3. Any SectorObstacle.
	for node: Node in get_tree().get_nodes_in_group("sector_obstacles"):
		var obs: SectorObstacle = node as SectorObstacle
		if obs != null and is_instance_valid(obs) and obs.is_point_inside(world_pos, 10.0):
			return obs

	return null


func is_formation_dragging() -> bool:
	return _is_formation_dragging


func begin_formation_drag_at(world_pos: Vector2) -> bool:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return false
	_is_left_dragging = false
	_is_dragging_order = false
	_is_formation_dragging = true
	_formation_drag_origin_world = world_pos
	_formation_drag_current_world = world_pos
	_formation_drag_angle_delta = 0.0
	_formation_drag_last_mouse_x = world_pos.x
	_formation_drag_squadrons = selected.duplicate()
	_formation_drag_start_positions.clear()
	_formation_drag_start_facings.clear()
	for sq: SquadronAnchor in _formation_drag_squadrons:
		_formation_drag_start_positions[sq.squadron_id] = sq.global_position
		_formation_drag_start_facings[sq.squadron_id] = sq.rotation
	queue_redraw()
	return true


func update_formation_drag_at(world_pos: Vector2, ctrl_held: bool = false) -> void:
	if not _is_formation_dragging:
		return
	if ctrl_held:
		var dx: float = world_pos.x - _formation_drag_last_mouse_x
		_formation_drag_angle_delta = wrapf(_formation_drag_angle_delta + dx * 0.008, -PI, PI)
	else:
		_formation_drag_current_world = world_pos
	_formation_drag_last_mouse_x = world_pos.x
	queue_redraw()


func cancel_formation_drag() -> void:
	if not _is_formation_dragging:
		return
	_is_formation_dragging = false
	_formation_drag_angle_delta = 0.0
	_formation_drag_squadrons.clear()
	_formation_drag_start_positions.clear()
	_formation_drag_start_facings.clear()
	queue_redraw()


func commit_formation_drag(queue_waypoint: bool = false) -> bool:
	if not _is_formation_dragging:
		return false

	var delta_world: Vector2 = _formation_drag_current_world - _formation_drag_origin_world
	var angle_delta: float = _formation_drag_angle_delta
	var active_members: Array[SquadronAnchor] = []
	for sq: SquadronAnchor in _formation_drag_squadrons:
		if is_instance_valid(sq):
			active_members.append(sq)

	var saved_positions: Dictionary = _formation_drag_start_positions.duplicate()
	var saved_facings: Dictionary = _formation_drag_start_facings.duplicate()
	cancel_formation_drag()

	if active_members.is_empty() or (delta_world.length() < 4.0 and absf(angle_delta) < 0.02):
		return false

	if active_members.size() == 1:
		var sq: SquadronAnchor = active_members[0]
		var start_p: Vector2 = saved_positions[sq.squadron_id] as Vector2
		var start_f: float = wrapf(float(saved_facings[sq.squadron_id]) + angle_delta, -PI, PI)
		var dest: Vector2 = sq.clamp_point_outside_obstacles(start_p + delta_world)
		CommandBus.issue_move_order(sq.squadron_id, dest, start_f, queue_waypoint)
		return true

	# Exception 3: Alt+Left-Drag (+ optional Ctrl rotation) moves Group cohesively preserving relative layout.
	var centroid: Vector2 = Vector2.ZERO
	var heading_sum: Vector2 = Vector2.ZERO
	var ids: Array[int] = []
	for sq: SquadronAnchor in active_members:
		var start_p: Vector2 = saved_positions[sq.squadron_id] as Vector2
		var start_f: float = float(saved_facings[sq.squadron_id])
		centroid += start_p
		heading_sum += Vector2.RIGHT.rotated(start_f)
		ids.append(sq.squadron_id)
	centroid /= float(active_members.size())
	var base_facing: float = (
		heading_sum.angle()
		if heading_sum.length_squared() > 0.01
		else float(saved_facings[active_members[0].squadron_id])
	)
	var group_facing: float = wrapf(base_facing + angle_delta, -PI, PI)
	CommandBus.issue_group_move_order(ids, centroid + delta_world, group_facing, queue_waypoint, true)
	return true


func get_selected_combat_summary() -> Dictionary:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return {
			"selected_count": 0,
			"header": "",
			"avg_speed": 0.0,
			"effective_max_speed": 0.0,
			"ship_counts": {},
			"total_ships": 0,
			"avg_heat": 0.0,
			"weapon_summary": {},
			"avg_evasion": 0.0,
			"traverse_speed": 0.0,
		}

	if selected.size() == 1:
		var single_sum: Dictionary = selected[0].get_combat_summary()
		single_sum["selected_count"] = 1
		single_sum["header"] = selected[0].squadron_name
		return single_sum

	var total_ships: int = 0
	var weighted_speed: float = 0.0
	var weighted_evasion: float = 0.0
	var min_eff_max: float = INF
	var min_traverse: float = INF
	var merged_counts: Dictionary = {}

	for sq: SquadronAnchor in selected:
		var s: Dictionary = sq.get_combat_summary()
		var cnt: int = int(s["total_ships"])
		total_ships += cnt
		weighted_speed += float(s["avg_speed"]) * float(cnt)
		weighted_evasion += float(s["avg_evasion"]) * float(cnt)
		if cnt > 0:
			min_eff_max = minf(min_eff_max, float(s["effective_max_speed"]))
			min_traverse = minf(min_traverse, float(s["traverse_speed"]))
		var counts: Dictionary = s["ship_counts"]
		for cls_key: Variant in counts.keys():
			var cls_name: String = str(cls_key)
			merged_counts[cls_name] = int(merged_counts.get(cls_name, 0)) + int(counts[cls_key])

	return {
		"selected_count": selected.size(),
		"header": "GROUP (%d SQs)" % selected.size(),
		"avg_speed": (weighted_speed / float(total_ships)) if total_ships > 0 else 0.0,
		"effective_max_speed": min_eff_max if min_eff_max < INF else 0.0,
		"ship_counts": merged_counts,
		"total_ships": total_ships,
		"avg_heat": 0.0,
		"weapon_summary": {},
		"avg_evasion": (weighted_evasion / float(total_ships)) if total_ships > 0 else 0.0,
		"traverse_speed": min_traverse if min_traverse < INF else 0.0,
	}


func handle_wing_right_click_order(world_pos: Vector2) -> bool:
	if tactical_hud == null or not tactical_hud.is_air_wing_panel_open():
		return false
	var sel_wings: Array[StrikeWingUnit] = tactical_hud.get_selected_air_wings()
	if sel_wings.is_empty():
		return false

	var hit_target: Node2D = _pick_wing_target_at_world_pos(world_pos)
	var armed: int = tactical_hud.get_armed_wing_order()
	if armed == int(StrikeWingUnit.WingOrder.INTERCEPT) or armed == int(StrikeWingUnit.WingOrder.STRIKE):
		var all_ids: Array[int] = []
		for w: StrikeWingUnit in sel_wings:
			all_ids.append(w.get_instance_id())
		CommandBus.issue_wing_order(all_ids, armed, world_pos, hit_target)
		tactical_hud.clear_armed_wing_order()
		return true

	# Default role-based Right-Click dispatch: Fighters -> INTERCEPT, Bombers -> STRIKE (does NOT move Ships).
	var fighter_ids: Array[int] = []
	var bomber_ids: Array[int] = []
	for w: StrikeWingUnit in sel_wings:
		if w.wing_type == StrikeWingUnit.WingType.FIGHTER:
			fighter_ids.append(w.get_instance_id())
		else:
			bomber_ids.append(w.get_instance_id())

	if not fighter_ids.is_empty():
		CommandBus.issue_wing_order(fighter_ids, StrikeWingUnit.WingOrder.INTERCEPT, world_pos, hit_target)
	if not bomber_ids.is_empty():
		CommandBus.issue_wing_order(bomber_ids, StrikeWingUnit.WingOrder.STRIKE, world_pos, hit_target)
	return true


func _pick_wing_target_at_world_pos(world_pos: Vector2) -> Node2D:
	# 1. Check airborne StrikeWingUnits first (for Fighter INTERCEPT).
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or selected_squadron_ids.has(sq.squadron_id):
			continue
		for w: StrikeWingUnit in sq.get_air_wings():
			if w.visible and w.global_position.distance_to(world_pos) <= 34.0:
				return w
	# 2. Check DummyTarget, other Squadrons, and SectorObstacles.
	return pick_lockable_target_at_world_pos(world_pos, selected_squadron_ids)


func handle_right_click_order(
	start_world: Vector2,
	end_world: Vector2,
	queue_order: bool = false
) -> String:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return "none"

	var drag_dist: float = start_world.distance_to(end_world)
	var lock_active: bool = is_selection_lock_facing_active(selected)

	# Short Right-Click (Tap) while Lock Facing == ON (and not Shift-queuing): lock onto target without moving.
	if lock_active and not queue_order and drag_dist < min_facing_drag_distance:
		var hit_target: Node2D = pick_lockable_target_at_world_pos(start_world, selected_squadron_ids)
		if hit_target != null:
			for sq: SquadronAnchor in selected:
				CommandBus.issue_lock_target_order(sq.squadron_id, hit_target)
			queue_redraw()
			return "lock_target"

	var target_facing: float = _resolve_order_facing(selected, start_world, end_world, queue_order)
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		_detach_squadron_from_groups(sq)
		var dest: Vector2 = sq.clamp_point_outside_obstacles(start_world)
		CommandBus.issue_move_order(sq.squadron_id, dest, target_facing, queue_order)
	else:
		var unified_grp: GroupAnchor = get_active_unified_group_for_selection(selected)
		if unified_grp != null:
			# Exception 1: Bound Group with active (GROUP) unified formation moves cohesively.
			var ids: Array[int] = []
			for sq: SquadronAnchor in selected:
				ids.append(sq.squadron_id)
			CommandBus.issue_group_move_order(ids, start_world, target_facing, queue_order, false)
		else:
			# Default Independent Group Move: each Squadron moves at its own speed to its Port/Starboard destination.
			var destinations: Dictionary = compute_multi_squadron_targets(start_world, target_facing, selected)
			for sq: SquadronAnchor in selected:
				if not queue_order:
					_detach_squadron_from_groups(sq)
				var dest: Vector2 = destinations[sq.squadron_id] as Vector2
				CommandBus.issue_move_order(sq.squadron_id, dest, target_facing, queue_order)

	queue_redraw()
	return "move"


func rebuild_spatial_grid() -> void:
	_all_ships_cache.clear()
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				_all_ships_cache.append(ship)
	spatial_grid.rebuild_from_ships(_all_ships_cache)


func get_total_ship_count() -> int:
	var total: int = 0
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			total += sq.get_alive_ship_count()
	return total


func get_squadron_by_id(squadron_id: int) -> SquadronAnchor:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq) and sq.squadron_id == squadron_id:
			return sq
	return null


func get_selected_squadrons() -> Array[SquadronAnchor]:
	var result: Array[SquadronAnchor] = []
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq) and selected_squadron_ids.has(sq.squadron_id):
			result.append(sq)
	return result


func select_squadron_by_click(squadron_id: int, shift_held: bool) -> void:
	if squadron_id == -1:
		if not shift_held:
			selected_squadron_ids.clear()
			_apply_selection_visuals()
			selection_changed.emit(selected_squadron_ids.duplicate())
		return

	if get_squadron_by_id(squadron_id) == null:
		return

	if shift_held:
		if selected_squadron_ids.has(squadron_id):
			selected_squadron_ids.erase(squadron_id)
		else:
			selected_squadron_ids.append(squadron_id)
	else:
		selected_squadron_ids = [squadron_id]

	_sort_selected_ids()
	_apply_selection_visuals()
	selection_changed.emit(selected_squadron_ids.duplicate())


func pick_squadron_at_world_pos(world_pos: Vector2) -> int:
	var best_id: int = -1
	var best_dist: float = INF

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if not is_instance_valid(ship):
				continue
			var pick_r: float = (ship.ship_data.hull_radius if ship.ship_data != null else 20.0) + 18.0
			var d: float = ship.global_position.distance_to(world_pos)
			if d <= pick_r and d < best_dist:
				best_dist = d
				best_id = sq.squadron_id

	return best_id


func select_squadrons_in_world_rect(world_rect: Rect2, shift_held: bool) -> void:
	var clean_rect: Rect2 = world_rect.abs()
	var matched: Array[int] = []

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship) and clean_rect.has_point(ship.global_position):
				matched.append(sq.squadron_id)
				break

	if shift_held:
		for sq_id: int in matched:
			if not selected_squadron_ids.has(sq_id):
				selected_squadron_ids.append(sq_id)
	else:
		selected_squadron_ids = matched

	_sort_selected_ids()
	_apply_selection_visuals()
	selection_changed.emit(selected_squadron_ids.duplicate())


## Sandbox Config API: Add a new Squadron (up to MAX_SQUADRONS = 10).
func add_sandbox_squadron(
	destroyers: int = 6,
	cruisers: int = 0,
	battleships: int = 0,
	spawn_pos: Vector2 = Vector2.INF
) -> SquadronAnchor:
	if squadrons.size() >= MAX_SQUADRONS:
		return null

	var next_id: int = 1
	while get_squadron_by_id(next_id) != null:
		next_id += 1

	var roster: Array[ShipData] = _build_roster(destroyers, cruisers, battleships)
	var instance: Node = SQUADRON_SCENE.instantiate()
	var sq: SquadronAnchor = instance as SquadronAnchor
	if sq == null:
		instance.queue_free()
		return null

	sq.name = "Squadron_%d" % next_id
	sq.squadron_id = next_id
	sq.squadron_name = "SQ-%d" % next_id
	sq.ship_roster = roster
	sq.ship_count = roster.size()
	sq.default_ship_data = DESTROYER_DATA
	sq.flagship_straggler_timeout = global_straggler_timeout
	sq.allow_same_class_underpass = global_allow_same_class_underpass

	if spawn_pos == Vector2.INF:
		var idx: int = squadrons.size()
		var col: int = idx % 5
		var row: int = floori(float(idx) / 5.0)
		sq.position = Vector2(-500.0 + float(col) * 320.0, 460.0 + float(row) * 340.0)
	else:
		sq.position = spawn_pos

	add_child(sq)
	sq.set_spatial_grid(spatial_grid)
	sq.set_tactical_overlay_visible(_tactical_overlay_active)
	squadrons.append(sq)
	squadrons.sort_custom(func(a: SquadronAnchor, b: SquadronAnchor) -> bool: return a.squadron_id < b.squadron_id)
	rebuild_spatial_grid()
	squadrons_changed.emit()
	return sq


func remove_sandbox_squadron(squadron_id: int = -1) -> bool:
	if squadrons.size() <= MIN_SQUADRONS:
		return false

	var target: SquadronAnchor = (
		get_squadron_by_id(squadron_id)
		if squadron_id != -1
		else squadrons[squadrons.size() - 1]
	)
	if target == null:
		return false

	var removed_id: int = target.squadron_id
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(target)

	squadrons.erase(target)
	selected_squadron_ids.erase(removed_id)
	target.queue_free()

	if selected_squadron_ids.is_empty() and not squadrons.is_empty():
		selected_squadron_ids.append(squadrons[0].squadron_id)

	_apply_selection_visuals()
	rebuild_spatial_grid()
	squadrons_changed.emit()
	selection_changed.emit(selected_squadron_ids.duplicate())
	return true


func apply_squadron_roster(
	squadron_id: int,
	destroyers: int,
	cruisers: int,
	battleships: int,
	carriers: int = 0
) -> bool:
	var sq: SquadronAnchor = get_squadron_by_id(squadron_id)
	if sq == null:
		return false

	var roster: Array[ShipData] = _build_roster(destroyers, cruisers, battleships, carriers)
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)

	sq.respawn_with_roster(roster)
	sq.set_spatial_grid(spatial_grid)
	rebuild_spatial_grid()
	squadrons_changed.emit()
	return true


func set_global_straggler_timeout(timeout_sec: float) -> void:
	global_straggler_timeout = maxf(timeout_sec, 0.5)
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.flagship_straggler_timeout = global_straggler_timeout


func set_global_same_class_underpass(enabled: bool) -> void:
	global_allow_same_class_underpass = enabled
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.allow_same_class_underpass = enabled


func set_global_underpass_scale(scale_val: float) -> void:
	global_underpass_scale = clampf(scale_val, 0.30, 0.95)
	DESTROYER_DATA.underpass_scale = global_underpass_scale
	CRUISER_DATA.underpass_scale = global_underpass_scale
	BATTLESHIP_DATA.underpass_scale = global_underpass_scale
	CARRIER_DATA.underpass_scale = global_underpass_scale
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship):
				if ship.ship_data != null:
					ship.ship_data.underpass_scale = global_underpass_scale
				ship.apply_ship_data_visuals()


func compute_multi_squadron_targets(
	anchor_center: Vector2,
	target_facing: float,
	selected: Array[SquadronAnchor]
) -> Dictionary:
	if selected.size() == 1:
		var sq: SquadronAnchor = selected[0]
		return {sq.squadron_id: sq.clamp_point_outside_obstacles(anchor_center)}

	var layout: Dictionary = GroupAnchor.compute_port_starboard_group_layout(
		selected,
		anchor_center,
		target_facing,
		multi_squadron_padding
	)
	return layout["world_targets"]


func _on_group_unified_formation_ordered(
	squadron_ids: Array[int],
	formation: CommandBus.FormationType
) -> void:
	var members: Array[SquadronAnchor] = []
	for sq_id: int in squadron_ids:
		var sq: SquadronAnchor = get_squadron_by_id(sq_id)
		if sq != null and not sq.is_command_locked():
			members.append(sq)
	if members.size() < 2:
		return

	var target_grp: GroupAnchor = null
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.matches_members(members):
			target_grp = grp
			break
	if target_grp == null:
		for sq: SquadronAnchor in members:
			_detach_squadron_from_groups(sq)
		target_grp = GroupAnchor.new()
		target_grp.name = "GroupAnchor_%d" % (group_anchors.size() + 1)
		add_child(target_grp)
		group_anchors.append(target_grp)

	target_grp.start_unified_formation(members, formation)
	queue_redraw()


func _on_group_move_ordered(
	squadron_ids: Array[int],
	target_pos: Vector2,
	target_facing: float,
	queue_order: bool = false,
	preserve_layout: bool = false
) -> void:
	var members: Array[SquadronAnchor] = []
	for sq_id: int in squadron_ids:
		var sq: SquadronAnchor = get_squadron_by_id(sq_id)
		if sq != null and not sq.is_command_locked():
			members.append(sq)

	if members.is_empty():
		return

	if members.size() == 1:
		CommandBus.issue_move_order(members[0].squadron_id, target_pos, target_facing, queue_order)
		return

	if queue_order:
		for grp: GroupAnchor in group_anchors:
			if is_instance_valid(grp) and grp.is_active() and grp.matches_members(members):
				grp.enqueue_group_waypoint(target_pos, target_facing, multi_squadron_padding, preserve_layout)
				queue_redraw()
				return

	# Reuse existing unified (GROUP) GroupAnchor directly so unified mega-formation persists across moves!
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp) and grp.is_unified_formation and grp.matches_members(members):
			grp.start_group_move(members, target_pos, target_facing, multi_squadron_padding, preserve_layout)
			queue_redraw()
			return

	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			for sq: SquadronAnchor in members:
				grp.detach_squadron(sq)
	_prune_finished_groups()

	var group: GroupAnchor = GroupAnchor.new()
	group.name = "GroupAnchor_%d" % Time.get_ticks_msec()
	add_child(group)
	group_anchors.append(group)
	group.start_group_move(members, target_pos, target_facing, multi_squadron_padding, preserve_layout)


func _on_squadron_stop_ordered(squadron_id: int) -> void:
	var sq: SquadronAnchor = get_squadron_by_id(squadron_id)
	if sq == null:
		return
	for grp: GroupAnchor in group_anchors:
		if is_instance_valid(grp):
			grp.detach_squadron(sq)
	_prune_finished_groups()


func _prune_finished_groups() -> void:
	for i: int in range(group_anchors.size() - 1, -1, -1):
		var grp: GroupAnchor = group_anchors[i]
		if not is_instance_valid(grp) or not grp.is_active():
			if is_instance_valid(grp):
				grp.queue_free()
			group_anchors.remove_at(i)


func _keycode_to_slot_number(code: int) -> int:
	if code >= KEY_1 and code <= KEY_9:
		return (code - KEY_1) + 1
	if code == KEY_0:
		return 10
	return -1


func _build_roster(
	destroyers: int,
	cruisers: int,
	battleships: int,
	carriers: int = 0
) -> Array[ShipData]:
	var roster: Array[ShipData] = []
	for _cv: int in range(maxi(carriers, 0)):
		roster.append(CARRIER_DATA)
	for _b: int in range(maxi(battleships, 0)):
		roster.append(BATTLESHIP_DATA)
	for _c: int in range(maxi(cruisers, 0)):
		roster.append(CRUISER_DATA)
	for _d: int in range(maxi(destroyers, 0)):
		roster.append(DESTROYER_DATA)
	if roster.is_empty():
		roster.append(DESTROYER_DATA)
	return roster


func _discover_squadrons() -> void:
	squadrons.clear()
	for child: Node in get_children():
		var sq: SquadronAnchor = child as SquadronAnchor
		if sq != null:
			sq.set_spatial_grid(spatial_grid)
			sq.set_tactical_overlay_visible(_tactical_overlay_active)
			sq.flagship_straggler_timeout = global_straggler_timeout
			sq.allow_same_class_underpass = global_allow_same_class_underpass
			squadrons.append(sq)

	squadrons.sort_custom(
		func(a: SquadronAnchor, b: SquadronAnchor) -> bool:
			return a.squadron_id < b.squadron_id
	)


func _sanitize_initial_selection() -> void:
	var valid_ids: Array[int] = []
	for sq_id: int in selected_squadron_ids:
		if get_squadron_by_id(sq_id) != null and not valid_ids.has(sq_id):
			valid_ids.append(sq_id)

	if valid_ids.is_empty() and not squadrons.is_empty():
		valid_ids.append(squadrons[0].squadron_id)

	selected_squadron_ids = valid_ids


func _sort_selected_ids() -> void:
	selected_squadron_ids.sort()


func _apply_selection_visuals() -> void:
	for sq: SquadronAnchor in squadrons:
		if is_instance_valid(sq):
			sq.set_selected(selected_squadron_ids.has(sq.squadron_id))
	queue_redraw()


func _issue_rank_to_selected(rank_delta: int) -> void:
	for sq: SquadronAnchor in get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, rank_delta)
	queue_redraw()


func _issue_stop_to_selected() -> void:
	for sq: SquadronAnchor in get_selected_squadrons():
		CommandBus.issue_stop_order(sq.squadron_id)
	queue_redraw()


func _begin_left_select(screen_pos: Vector2) -> void:
	_is_left_dragging = true
	_box_start_screen = screen_pos
	_box_start_world = get_global_mouse_position()
	_box_current_world = _box_start_world
	queue_redraw()


func _commit_left_select(screen_pos: Vector2, shift_held: bool) -> void:
	_is_left_dragging = false
	_box_current_world = get_global_mouse_position()

	if _box_start_screen.distance_to(screen_pos) < 8.0:
		var hit_wing: StrikeWingUnit = pick_air_wing_at_world_pos(_box_current_world)
		if hit_wing != null:
			select_squadron_by_click(hit_wing.owner_squadron_id, false)
			if tactical_hud != null:
				tactical_hud.open_air_wing_panel()
				tactical_hud.click_wing_card(hit_wing.get_instance_id(), shift_held)
			queue_redraw()
			return
		var hit_id: int = pick_squadron_at_world_pos(_box_current_world)
		select_squadron_by_click(hit_id, shift_held)
	else:
		var world_rect: Rect2 = Rect2(_box_start_world, _box_current_world - _box_start_world).abs()
		select_squadrons_in_world_rect(world_rect, shift_held)

	queue_redraw()


func pick_air_wing_at_world_pos(world_pos: Vector2) -> StrikeWingUnit:
	var best_wing: StrikeWingUnit = null
	var best_dist: float = 28.0
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue
		for w: StrikeWingUnit in sq.get_air_wings():
			if not w.visible:
				continue
			var d: float = w.global_position.distance_to(world_pos)
			if d <= best_dist:
				best_dist = d
				best_wing = w
	return best_wing


func _begin_order_drag() -> void:
	if selected_squadron_ids.is_empty():
		return
	_is_dragging_order = true
	_drag_start_world = get_global_mouse_position()
	_drag_current_world = _drag_start_world
	queue_redraw()


func _commit_order_drag(shift_held: bool = false) -> void:
	_is_dragging_order = false
	_drag_current_world = get_global_mouse_position()
	handle_right_click_order(_drag_start_world, _drag_current_world, shift_held)
	queue_redraw()


func _resolve_order_facing(
	selected: Array[SquadronAnchor],
	start_world: Vector2 = Vector2.INF,
	end_world: Vector2 = Vector2.INF,
	from_queue_tail: bool = false
) -> float:
	var resolved_start: Vector2 = _drag_start_world if start_world == Vector2.INF else start_world
	var resolved_end: Vector2 = _drag_current_world if end_world == Vector2.INF else end_world

	# When Lock Facing == ON, strictly IGNORE mouse drag angle for facing!
	if is_selection_lock_facing_active(selected):
		var lock_tgt: Node2D = null
		for sq: SquadronAnchor in selected:
			if sq.lock_target != null and is_instance_valid(sq.lock_target):
				lock_tgt = sq.lock_target
				break
		if lock_tgt != null:
			var to_tgt: Vector2 = lock_tgt.global_position - resolved_start
			if to_tgt.length_squared() > 1.0:
				return to_tgt.angle()
		return selected[0].locked_facing_angle

	var drag_vec: Vector2 = resolved_end - resolved_start
	if drag_vec.length() >= min_facing_drag_distance:
		return drag_vec.angle()

	if not selected.is_empty():
		var centroid: Vector2 = Vector2.ZERO
		for sq: SquadronAnchor in selected:
			centroid += sq.get_final_order_pos() if from_queue_tail else sq.global_position
		centroid /= float(selected.size())

		var to_dest: Vector2 = resolved_start - centroid
		if to_dest.length() >= min_facing_drag_distance:
			return to_dest.angle()
		return selected[0].get_final_order_facing() if from_queue_tail else selected[0].rotation

	return 0.0


func _draw_dashed_segment(p0: Vector2, p1: Vector2, col: Color, width: float, dash_len: float = 12.0, gap_len: float = 8.0) -> void:
	var diff: Vector2 = p1 - p0
	var total_len: float = diff.length()
	if total_len < 1.0:
		return
	var dir: Vector2 = diff / total_len
	var dist: float = 0.0
	while dist < total_len:
		var seg_end: float = minf(dist + dash_len, total_len)
		draw_line(p0 + dir * dist, p0 + dir * seg_end, col, width, true)
		dist += dash_len + gap_len


func _draw_lock_target_indicators() -> void:
	var drawn_reticles: Dictionary = {}
	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq) or not sq.lock_facing:
			continue
		if sq.lock_target == null or not is_instance_valid(sq.lock_target):
			continue
		var is_sel: bool = selected_squadron_ids.has(sq.squadron_id)
		if not is_sel and not _tactical_overlay_active:
			continue

		var from_local: Vector2 = to_local(sq.global_position)
		var tgt_local: Vector2 = to_local(sq.lock_target.global_position)
		var line_col: Color = Color(1.0, 0.72, 0.24, 0.58) if is_sel else Color(1.0, 0.72, 0.24, 0.28)
		_draw_dashed_segment(from_local, tgt_local, line_col, 1.6 if is_sel else 1.2, 12.0, 8.0)

		var tgt_id: int = sq.lock_target.get_instance_id()
		if not drawn_reticles.has(tgt_id):
			drawn_reticles[tgt_id] = true
			var ret_col: Color = Color(1.0, 0.76, 0.24, 0.90) if is_sel else Color(1.0, 0.76, 0.24, 0.45)
			var ret_r: float = 42.0
			if sq.lock_target is DummyTarget:
				ret_r = (sq.lock_target as DummyTarget).radius + 10.0
			elif sq.lock_target is SectorObstacle:
				ret_r = (sq.lock_target as SectorObstacle).get_bounding_radius() + 12.0
			draw_arc(tgt_local, ret_r, 0.0, TAU, 36, ret_col, 1.8, true)
			# Subtle 4-corner tick marks.
			for k: int in range(4):
				var ang: float = float(k) * PI * 0.5 + PI * 0.25
				var d_vec: Vector2 = Vector2(cos(ang), sin(ang))
				draw_line(tgt_local + d_vec * (ret_r - 5.0), tgt_local + d_vec * (ret_r + 7.0), ret_col, 2.0, true)


func _draw_sector_grid() -> void:
	var grid_color: Color = Color(0.14, 0.22, 0.34, 0.26)
	var axis_color: Color = Color(0.20, 0.34, 0.50, 0.42)

	var coord: float = -grid_extent
	while coord <= grid_extent:
		var line_color: Color = axis_color if is_zero_approx(coord) else grid_color
		draw_line(Vector2(coord, -grid_extent), Vector2(coord, grid_extent), line_color, 1.0)
		draw_line(Vector2(-grid_extent, coord), Vector2(grid_extent, coord), line_color, 1.0)
		coord += grid_spacing


func _draw_selection_box() -> void:
	var p0: Vector2 = to_local(_box_start_world)
	var p1: Vector2 = to_local(_box_current_world)
	var rect: Rect2 = Rect2(p0, p1 - p0).abs()
	if rect.size.x < 3.0 and rect.size.y < 3.0:
		return

	draw_rect(rect, Color(0.0, 0.85, 1.0, 0.14), true)
	draw_rect(rect, Color(0.0, 0.92, 1.0, 0.85), false, 2.0)


func _draw_ship_ghost_list(
	ghosts: Array[Dictionary],
	fill_col: Color,
	line_col: Color,
	fs_fill_col: Color,
	fs_line_col: Color
) -> void:
	for g: Dictionary in ghosts:
		var g_pos: Vector2 = to_local(g["pos"] as Vector2)
		var g_facing: float = float(g["facing"])
		var g_scale: float = float(g["scale"])
		var g_flagship: bool = bool(g["is_flagship"])

		var poly: PackedVector2Array = PackedVector2Array()
		var outline: PackedVector2Array = PackedVector2Array()
		for v: Vector2 in ShipUnit.BASE_HULL_POLYGON:
			var world_v: Vector2 = g_pos + (v * g_scale).rotated(g_facing)
			poly.append(world_v)
			outline.append(world_v)
		if not outline.is_empty():
			outline.append(outline[0])

		draw_colored_polygon(poly, fs_fill_col if g_flagship else fill_col)
		draw_polyline(outline, fs_line_col if g_flagship else line_col, 1.5, true)


func _draw_waypoint_chain_for_squadron(
	sq: SquadronAnchor,
	is_sel: bool,
	path_col: Color,
	ghost_fill: Color,
	ghost_line: Color,
	fs_fill: Color,
	fs_line: Color
) -> void:
	var font: Font = ThemeDB.fallback_font
	var pts: PackedVector2Array = sq.get_active_path_points()
	if pts.size() >= 2:
		var local_pts: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in pts:
			local_pts.append(to_local(pt))
		draw_polyline(local_pts, path_col, 2.2 if is_sel else 1.5, true)

	var queued: Array[Dictionary] = sq.get_queued_waypoints()
	var wp_index: int = 1
	if not queued.is_empty():
		# Draw intermediate marker at end of current active leg.
		var leg1_end: Vector2 = to_local(sq._order_target_pos)
		draw_arc(leg1_end, 10.0, 0.0, TAU, 20, path_col, 1.6, true)
		if font != null:
			draw_string(font, leg1_end + Vector2(-4.0, 4.0), "%d" % wp_index, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, path_col)
		wp_index += 1

		for q_idx: int in range(queued.size()):
			var wp: Dictionary = queued[q_idx]
			var raw_pts: Array = wp["path_points"] as Array
			if raw_pts.size() >= 2:
				var local_q: PackedVector2Array = PackedVector2Array()
				for item: Variant in raw_pts:
					local_q.append(to_local(item as Vector2))
				draw_polyline(local_q, path_col.lerp(Color(0.65, 0.95, 1.0, path_col.a), 0.3), 2.0 if is_sel else 1.4, true)
			var wp_local: Vector2 = to_local(wp["pos"] as Vector2)
			draw_arc(wp_local, 10.0, 0.0, TAU, 20, path_col, 1.6, true)
			if font != null:
				draw_string(font, wp_local + Vector2(-4.0, 4.0), "%d" % wp_index, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, path_col)
			wp_index += 1

	var dest_pos: Vector2 = sq.get_final_order_pos()
	var dest_facing: float = sq.get_final_order_facing()
	var dest_local: Vector2 = to_local(dest_pos)
	var bow: Vector2 = Vector2.RIGHT.rotated(dest_facing)
	draw_arc(dest_local, 14.0, 0.0, TAU, 24, path_col, 1.8, true)
	draw_line(dest_local, dest_local + bow * 42.0, path_col, 2.0, true)

	var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_pos, dest_facing)
	_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, fs_fill, fs_line)


## Clean Unselected Screen Rule: when Spacebar is NOT held, draw active/queued waypoints
## ONLY for currently selected Squadrons and active selected Groups.
func _draw_selected_active_paths() -> void:
	var font: Font = ThemeDB.fallback_font
	for grp: GroupAnchor in group_anchors:
		if not is_instance_valid(grp) or not grp.is_active():
			continue
		var grp_selected: bool = false
		for m: SquadronAnchor in grp.member_squadrons:
			if is_instance_valid(m) and selected_squadron_ids.has(m.squadron_id):
				grp_selected = true
				break
		if not grp_selected:
			continue
		_draw_group_waypoint_chain(grp, Color(0.25, 0.95, 1.0, 0.65), font)

	var path_col: Color = Color(0.0, 0.92, 1.0, 0.72)
	var ghost_fill: Color = Color(0.0, 0.88, 1.0, 0.14)
	var ghost_line: Color = Color(0.0, 0.94, 1.0, 0.54)
	var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.20)
	var fs_line: Color = Color(1.0, 0.84, 0.20, 0.82)
	for sq: SquadronAnchor in get_selected_squadrons():
		if sq.has_active_order():
			_draw_waypoint_chain_for_squadron(sq, true, path_col, ghost_fill, ghost_line, fs_fill, fs_line)


func _draw_group_waypoint_chain(grp: GroupAnchor, col: Color, font: Font) -> void:
	var grp_pts: PackedVector2Array = grp.get_active_path_points()
	if grp_pts.size() >= 2:
		var local_grp: PackedVector2Array = PackedVector2Array()
		for pt: Vector2 in grp_pts:
			local_grp.append(to_local(pt))
		draw_polyline(local_grp, col, 2.4, true)
	var queued: Array[Dictionary] = grp.get_queued_waypoints()
	if not queued.is_empty():
		var leg1_local: Vector2 = to_local(grp._order_target_pos)
		draw_arc(leg1_local, 11.0, 0.0, TAU, 20, col, 1.8, true)
		if font != null:
			draw_string(font, leg1_local + Vector2(-4.0, 4.0), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
		var wp_n: int = 2
		for wp: Dictionary in queued:
			var raw_pts: Array = wp["path_points"] as Array
			if raw_pts.size() >= 2:
				var local_q: PackedVector2Array = PackedVector2Array()
				for item: Variant in raw_pts:
					local_q.append(to_local(item as Vector2))
				draw_polyline(local_q, col, 2.2, true)
			var p_loc: Vector2 = to_local(wp["pos"] as Vector2)
			draw_arc(p_loc, 11.0, 0.0, TAU, 20, col, 1.8, true)
			if font != null:
				draw_string(font, p_loc + Vector2(-4.0, 4.0), "%d" % wp_n, HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
			wp_n += 1


func _draw_formation_drag_preview() -> void:
	var delta_world: Vector2 = _formation_drag_current_world - _formation_drag_origin_world
	var angle_delta: float = _formation_drag_angle_delta
	var cyan_solid: Color = Color(0.15, 0.96, 0.85, 0.92)
	var ghost_fill: Color = Color(0.10, 0.92, 0.82, 0.18)
	var ghost_line: Color = Color(0.15, 0.96, 0.88, 0.68)
	var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.24)
	var fs_line: Color = Color(1.0, 0.86, 0.22, 0.92)

	var centroid: Vector2 = Vector2.ZERO
	var valid_n: int = 0
	for sq: SquadronAnchor in _formation_drag_squadrons:
		if is_instance_valid(sq) and _formation_drag_start_positions.has(sq.squadron_id):
			centroid += _formation_drag_start_positions[sq.squadron_id] as Vector2
			valid_n += 1
	if valid_n > 0:
		centroid /= float(valid_n)

	for sq: SquadronAnchor in _formation_drag_squadrons:
		if not is_instance_valid(sq) or not _formation_drag_start_positions.has(sq.squadron_id):
			continue
		var start_p: Vector2 = _formation_drag_start_positions[sq.squadron_id] as Vector2
		var rel: Vector2 = (start_p - centroid).rotated(angle_delta)
		var start_f: float = wrapf(float(_formation_drag_start_facings[sq.squadron_id]) + angle_delta, -PI, PI)
		var dest_world: Vector2 = sq.clamp_point_outside_obstacles(centroid + rel + delta_world)
		var start_local: Vector2 = to_local(start_p)
		var dest_local: Vector2 = to_local(dest_world)
		_draw_dashed_segment(start_local, dest_local, cyan_solid, 1.8, 10.0, 6.0)
		var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_world, start_f)
		_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, fs_fill, fs_line)
		var bow: Vector2 = Vector2.RIGHT.rotated(start_f)
		draw_arc(dest_local, 14.0, 0.0, TAU, 24, cyan_solid, 1.8, true)
		draw_line(dest_local, dest_local + bow * 42.0, cyan_solid, 2.0, true)


## Total-War-style Spacebar Tactical Overlay:
## Displays active paths, queued waypoints, destination ghosts, avoidance_radius rings, Flagship vectors,
## and crisp doctrine/flag badges for ALL Squadrons (bright for selected, softer for unselected).
func _draw_tactical_overlay() -> void:
	var font: Font = ThemeDB.fallback_font

	# Draw active Group shared paths & queued segments first.
	for grp: GroupAnchor in group_anchors:
		if not is_instance_valid(grp) or not grp.is_active():
			continue
		_draw_group_waypoint_chain(grp, Color(0.25, 0.95, 1.0, 0.55), font)

	for sq: SquadronAnchor in squadrons:
		if not is_instance_valid(sq):
			continue

		var is_sel: bool = selected_squadron_ids.has(sq.squadron_id)
		var path_col: Color = Color(0.0, 0.95, 1.0, 0.85) if is_sel else Color(0.45, 0.68, 0.82, 0.42)
		var ghost_fill: Color = Color(0.0, 0.90, 1.0, 0.18) if is_sel else Color(0.45, 0.65, 0.80, 0.08)
		var ghost_line: Color = Color(0.0, 0.96, 1.0, 0.68) if is_sel else Color(0.50, 0.72, 0.86, 0.34)
		var fs_fill: Color = Color(1.0, 0.80, 0.14, 0.24) if is_sel else Color(0.95, 0.76, 0.25, 0.12)
		var fs_line: Color = Color(1.0, 0.86, 0.22, 0.92) if is_sel else Color(0.92, 0.75, 0.30, 0.52)

		# 1. Subtle avoidance_radius rings on live ships.
		var avoid_ring_col: Color = Color(0.0, 0.88, 1.0, 0.18) if is_sel else Color(0.50, 0.68, 0.82, 0.10)
		for ship: ShipUnit in sq.ships:
			if is_instance_valid(ship) and ship.ship_data != null:
				draw_arc(to_local(ship.global_position), ship.ship_data.avoidance_radius, 0.0, TAU, 24, avoid_ring_col, 1.0, true)

		# 2 & 3. Active movement path, queued waypoints, destination anchor marker & ghosts.
		if sq.has_active_order():
			_draw_waypoint_chain_for_squadron(sq, is_sel, path_col, ghost_fill, ghost_line, fs_fill, fs_line)

		# 4. Flagship live facing vector.
		if sq.flagship != null and is_instance_valid(sq.flagship):
			var fs_pos: Vector2 = to_local(sq.flagship.global_position)
			var fs_bow: Vector2 = Vector2.RIGHT.rotated(sq.flagship.rotation)
			draw_line(fs_pos, fs_pos + fs_bow * 75.0, fs_line, 2.0, true)

		# 5. Crisp tactical badge above Squadron & destination.
		if font != null:
			var flags: Array[String] = []
			if not sq.wait_for_stragglers:
				flags.append("WAIT OFF")
			if sq.allow_pass_through:
				flags.append("PASS ON")
			if sq.lock_facing:
				var tgt_label: String = sq.get_lock_target_display_name()
				if tgt_label.is_empty():
					flags.append("LOCK: NO TGT")
				else:
					flags.append("LOCK: %s" % tgt_label.to_upper())
			if sq.is_flagship_straggler:
				flags.append("STRAGGLER")
			if sq.speed_limit_ratio < 0.99:
				flags.append("SPD %d%%" % int(round(sq.speed_limit_ratio * 100.0)))

			var line1: String = "%s (%d) %s" % [sq.squadron_name, sq.get_alive_ship_count(), sq.get_doctrine_summary()]
			var line2: String = " | ".join(flags)
			var badge_anchor: Vector2 = to_local(sq.global_position) + Vector2(-60.0, -56.0)
			var text_col: Color = Color(0.86, 0.98, 1.0, 0.96) if is_sel else Color(0.68, 0.80, 0.90, 0.72)
			draw_string(font, badge_anchor, line1, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, text_col)
			if not line2.is_empty():
				draw_string(font, badge_anchor + Vector2(0.0, 16.0), line2, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.82, 0.25, 0.90))


func _draw_order_preview() -> void:
	var selected: Array[SquadronAnchor] = get_selected_squadrons()
	if selected.is_empty():
		return

	var shift_held: bool = Input.is_key_pressed(KEY_SHIFT)
	var lock_active: bool = is_selection_lock_facing_active(selected)
	var preview_facing: float = _resolve_order_facing(selected, _drag_start_world, _drag_current_world, shift_held)
	var destinations: Dictionary = compute_multi_squadron_targets(
		_drag_start_world,
		preview_facing,
		selected
	)

	var cyan_solid: Color = Color(0.0, 0.92, 1.0, 0.90)
	var cyan_fill: Color = Color(0.0, 0.92, 1.0, 0.14)
	var cyan_curve: Color = Color(0.0, 0.85, 1.0, 0.58)
	var ghost_fill: Color = Color(0.0, 0.88, 1.0, 0.18)
	var ghost_line: Color = Color(0.0, 0.94, 1.0, 0.58)
	var flagship_ghost_fill: Color = Color(1.0, 0.80, 0.14, 0.22)
	var flagship_ghost_line: Color = Color(1.0, 0.84, 0.20, 0.85)

	var bow_dir: Vector2 = Vector2.RIGHT.rotated(preview_facing)
	var starboard_dir: Vector2 = Vector2(-bow_dir.y, bow_dir.x)

	if selected.size() >= 2:
		var group_path: PackedVector2Array = GroupAnchor.sample_group_path(
			selected,
			_drag_start_world,
			preview_facing,
			36,
			shift_held
		)
		if group_path.size() >= 2:
			var local_grp_path: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in group_path:
				local_grp_path.append(to_local(pt))
			draw_polyline(local_grp_path, Color(0.25, 0.96, 1.0, 0.72), 2.5, true)

	for sq: SquadronAnchor in selected:
		var dest_world: Vector2 = destinations[sq.squadron_id] as Vector2
		var dest_local: Vector2 = to_local(dest_world)

		var world_path: PackedVector2Array = sq.sample_predicted_path(dest_world, preview_facing, 36, shift_held)
		if world_path.size() >= 2:
			var local_path: PackedVector2Array = PackedVector2Array()
			for pt: Vector2 in world_path:
				local_path.append(to_local(pt))
			var path_col: Color = cyan_curve if selected.size() == 1 else Color(0.0, 0.82, 1.0, 0.28)
			draw_polyline(local_path, path_col, 2.0 if selected.size() == 1 else 1.4, true)

		var ghosts: Array[Dictionary] = sq.get_preview_ship_ghosts(dest_world, preview_facing)
		_draw_ship_ghost_list(ghosts, ghost_fill, ghost_line, flagship_ghost_fill, flagship_ghost_line)

		draw_circle(dest_local, 15.0, cyan_fill)
		draw_arc(dest_local, 15.0, 0.0, TAU, 28, cyan_solid, 1.8, true)
		var arrow_end: Vector2 = dest_local + bow_dir * 48.0
		draw_line(dest_local, arrow_end, cyan_solid, 2.0, true)
		draw_line(arrow_end, arrow_end - bow_dir * 12.0 + starboard_dir * 6.5, cyan_solid, 2.0, true)
		draw_line(arrow_end, arrow_end - bow_dir * 12.0 - starboard_dir * 6.5, cyan_solid, 2.0, true)

	var start_local: Vector2 = to_local(_drag_start_world)
	var current_local: Vector2 = to_local(_drag_current_world)
	if lock_active:
		var lock_tgt: Node2D = null
		for sq: SquadronAnchor in selected:
			if sq.lock_target != null and is_instance_valid(sq.lock_target):
				lock_tgt = sq.lock_target
				break
		if lock_tgt != null:
			_draw_dashed_segment(start_local, to_local(lock_tgt.global_position), Color(1.0, 0.76, 0.24, 0.72), 1.8, 10.0, 7.0)
	elif start_local.distance_to(current_local) >= min_facing_drag_distance:
		draw_line(start_local, current_local, Color(0.4, 0.96, 1.0, 0.7), 1.8, true)
