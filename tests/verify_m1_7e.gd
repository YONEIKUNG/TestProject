extends Node

## Milestone 1.7e Automated Headless Verification Suite:
## 1. TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile (deadband + 4-5 Hz latch)
## 2. Relative-Velocity Intra-Squadron Lookahead, Wide-Arc Obstacle Detour & Group Queue-Tail Preview
## 3. Pre-F5 Inspector Squadron Setup Config (ShipGroupEntry, SquadronSetupConfig, 1..10 spawn)
## 4. Main Menu (ESC + Pause from 3x) & Temporary Keybinding (rebind + Default reset + Resume)
## 5. Custom UI Theme & SpriteHitboxGenerator (alpha polygon + cache hit + ShipUnit HullSprite switch)
## 6. Non-Regression & Clean Headless Boot (all HUD buttons FOCUS_NONE, zero leaks)

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")
const TACTICAL_THEME_PATH: String = "res://assets/themes/tactical_ui_theme.tres"
const STEP_DT: float = 1.0 / 60.0

var _failures: Array[String] = []


func _ready() -> void:
	print("=== Milestone 1.7e Headless Verification Start ===")
	await get_tree().process_frame

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	SpriteHitboxGenerator.clear_cache()

	await _test_1_tactical_units_and_smoothed_profile()
	await _test_2_relative_lookahead_wide_arc_and_group_tail()
	await _test_3_pre_f5_inspector_squadron_setup()
	await _test_4_main_menu_and_temporary_keybinding()
	await _test_5_custom_theme_and_sprite_hitbox()
	await _test_6_non_regression_and_clean_boot()

	SimulationClock.reset_coop_state()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	SpriteHitboxGenerator.clear_cache()

	if _failures.is_empty():
		print("=== ALL MILESTONE 1.7e TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.7e VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for msg: String in _failures:
			push_error("FAIL: " + msg)
		get_tree().quit(1)


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] " + msg)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_sector(sector: BattleSector, duration_sec: float) -> void:
	var steps: int = maxi(int(round(duration_sec / STEP_DT)), 1)
	for _i: int in range(steps):
		sector._physics_process(STEP_DT)
		for dt: DummyTarget in sector.get_dummy_targets():
			dt._physics_process(STEP_DT)
		for grp: GroupAnchor in sector.group_anchors:
			if is_instance_valid(grp):
				grp._physics_process(STEP_DT)
		for sq: SquadronAnchor in sector.squadrons:
			if is_instance_valid(sq):
				sq._physics_process(STEP_DT)
				for ship: ShipUnit in sq.ships:
					if is_instance_valid(ship):
						ship._physics_process(STEP_DT)


func _snap_squadron_to_slots(sq: SquadronAnchor) -> void:
	sq._broadcast_slots(Vector2.ZERO, 0.0, true)


## TEST 1: TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile
func _test_1_tactical_units_and_smoothed_profile() -> void:
	print("--- Test 1: TacticalUnits Scale (Option 2) & Smoothed km/s Unit Profile ---")
	_check(is_equal_approx(TacticalUnits.KM_PER_PIXEL, 2.0), "T1: KM_PER_PIXEL must equal 2.0")
	_check(is_equal_approx(TacticalUnits.PIXELS_PER_KM, 0.5), "T1: PIXELS_PER_KM must equal 0.5")
	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(160.0), 320.0), "T1: Destroyer 160 px/s must equal 320.0 km/s")
	_check(is_equal_approx(TacticalUnits.km_per_sec_to_px_per_sec(240.0), 120.0), "T1: Cruiser 240 km/s must equal 120.0 px/s")
	_check(TacticalUnits.format_speed_km_s(128.0) == "256.0 km/s", "T1: format_speed_km_s(128) expected '256.0 km/s'")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	_check(is_equal_approx(sector.grid_extent, 4800.0), "T1: BattleSector.grid_extent must be 4800.0 (got %.1f)" % sector.grid_extent)
	_check(is_equal_approx(sector.grid_spacing, 250.0), "T1: BattleSector.grid_spacing must be 250.0 (got %.1f)" % sector.grid_spacing)

	var hud: TacticalHUD = sector.tactical_hud
	sector.select_squadron_by_click(1, false)
	hud.refresh_all()
	_check(hud.profile_speed_label.text.ends_with("km/s"), "T1: Unit Profile speed label must display 'km/s' (got '%s')" % hud.profile_speed_label.text)

	# Verify deadband + smoothing suppresses minor < 1.5 km/s jitter.
	hud.reset_profile_speed_smoothing()
	var latched: String = hud.update_profile_speed_readout(100.0, 0.0, true) # 200.0 km/s
	_check(latched == "AVG SPEED: 200.0 km/s", "T1: initial speed latch expected 'AVG SPEED: 200.0 km/s', got '%s'" % latched)
	var after_jitter: String = hud.update_profile_speed_readout(100.4, 0.25, false) # +0.8 km/s (< 1.5 km/s deadband)
	_check(after_jitter == latched, "T1: < 1.5 km/s jitter must NOT flicker displayed speed (got '%s')" % after_jitter)
	var after_large_step: String = latched
	for _k: int in range(6):
		after_large_step = hud.update_profile_speed_readout(120.0, 0.25, false) # 240.0 km/s
	_check(after_large_step != latched and after_large_step.ends_with("km/s"), "T1: sustained large speed shift must update readout")
	var zero_snap: String = hud.update_profile_speed_readout(0.2, 0.0, true) # 0.4 km/s -> 0.0 km/s
	_check(zero_snap == "AVG SPEED: 0.0 km/s", "T1: sub-1.0 km/s speed must snap to 'AVG SPEED: 0.0 km/s', got '%s'" % zero_snap)

	await _cleanup_sector(sector)


## TEST 2: Relative-Velocity Intra-Squadron Lookahead, Wide-Arc Obstacle Detour & Group Queue-Tail Preview
func _test_2_relative_lookahead_wide_arc_and_group_tail() -> void:
	print("--- Test 2: Relative-Velocity Lookahead, Wide-Arc Detour & Group Queue-Tail ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	for existing: SquadronAnchor in sector.squadrons:
		existing.global_position = Vector2(-2800.0 + float(existing.squadron_id) * 600.0, -2400.0)
		_snap_squadron_to_slots(existing)

	# 2a. Mixed Squadron (1 BB + 4 DD) in CLOSE interval advancing straight at equal cruise velocity -> zero false dives!
	var sq_mix: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 1, Vector2(-600.0, -1400.0))
	CommandBus.issue_interval_order(sq_mix.squadron_id, CommandBus.IntervalType.CLOSE)
	_snap_squadron_to_slots(sq_mix)
	sector.rebuild_spatial_grid()

	CommandBus.issue_move_order(sq_mix.squadron_id, Vector2(600.0, -1400.0), 0.0)
	var any_false_dive: bool = false
	for _step: int in range(180): # 3.0s straight cruise
		_step_sector(sector, STEP_DT)
		for ship: ShipUnit in sq_mix.ships:
			if ship.is_intra_squadron_underpassing:
				any_false_dive = true
				break
		if any_false_dive:
			break
	_check(not any_false_dive, "T2a: mixed BB+DD in CLOSE advancing at equal velocity must NOT false-dive")

	# 2b. Wide-Arc Obstacle Detour across ObstacleCircle & ObstacleSquare (Pass-Through OFF).
	var sq_detour: SquadronAnchor = sector.add_sandbox_squadron(4, 0, 0, Vector2(180.0, 380.0))
	sq_detour.rotation = 0.0
	_snap_squadron_to_slots(sq_detour)
	CommandBus.issue_pass_through_order(sq_detour.squadron_id, false)

	var obs_circle: SectorObstacle = sector.get_node("ObstacleCircle") as SectorObstacle
	var obs_square: SectorObstacle = sector.get_node("ObstacleSquare") as SectorObstacle

	var circle_path: PackedVector2Array = sq_detour.sample_predicted_path(Vector2(920.0, 380.0), 0.0, 48)
	_check(_verify_wide_arc_path(circle_path, obs_circle, "T2b-circle"), "T2b: ObstacleCircle detour path must clear obstacle smoothly as a wide arc")

	sq_detour.global_position = Vector2(180.0, -320.0)
	var square_path: PackedVector2Array = sq_detour.sample_predicted_path(Vector2(960.0, -320.0), 0.0, 48)
	_check(_verify_wide_arc_path(square_path, obs_square, "T2b-square"), "T2b: ObstacleSquare detour path must clear obstacle smoothly as a wide arc")

	# 2c. Group Shift+Right-Click preview from queue tail.
	var g1: SquadronAnchor = sector.get_squadron_by_id(1)
	var g2: SquadronAnchor = sector.get_squadron_by_id(2)
	g1.global_position = Vector2(-1800.0, 1200.0)
	g2.global_position = Vector2(-1800.0, 1500.0)
	_snap_squadron_to_slots(g1)
	_snap_squadron_to_slots(g2)

	var grp_ids: Array[int] = [1, 2]
	var leg1_dest: Vector2 = Vector2(-1100.0, 1350.0)
	CommandBus.issue_group_move_order(grp_ids, leg1_dest, 0.0, false, false)

	var grp_list: Array[SquadronAnchor] = [g1, g2]
	var preview_from_live: PackedVector2Array = GroupAnchor.sample_group_path(grp_list, Vector2(-600.0, 1650.0), 0.0, 24, false)
	var preview_from_tail: PackedVector2Array = GroupAnchor.sample_group_path(grp_list, Vector2(-600.0, 1650.0), 0.0, 24, true)
	_check(preview_from_live.size() >= 2 and preview_from_tail.size() >= 2, "T2c: Group preview paths must be non-empty")
	if preview_from_live.size() >= 2 and preview_from_tail.size() >= 2:
		_check(preview_from_tail[0].distance_to(leg1_dest) < 40.0, "T2c: Group queue-tail preview must start near leg1 destination (dist=%.1f)" % preview_from_tail[0].distance_to(leg1_dest))
		_check(preview_from_tail[0].distance_to(preview_from_live[0]) > 400.0, "T2c: Queue-tail preview origin must differ from live centroid")

	await _cleanup_sector(sector)


func _verify_wide_arc_path(pts: PackedVector2Array, obs: SectorObstacle, label: String) -> bool:
	if pts.size() < 6:
		return false
	var any_inside: bool = false
	var max_turn_rad: float = 0.0
	for i: int in range(pts.size()):
		if obs.is_point_inside(pts[i], 20.0):
			any_inside = true
	for i: int in range(1, pts.size() - 1):
		var v1: Vector2 = pts[i] - pts[i - 1]
		var v2: Vector2 = pts[i + 1] - pts[i]
		if v1.length_squared() > 4.0 and v2.length_squared() > 4.0:
			max_turn_rad = maxf(max_turn_rad, absf(v1.angle_to(v2)))
	if any_inside:
		print("[WARN] %s: path penetrated obstacle interior" % label)
		return false
	if max_turn_rad > deg_to_rad(42.0):
		print("[WARN] %s: sharp kink detected (max step turn = %.1f deg)" % [label, rad_to_deg(max_turn_rad)])
		return false
	return true


## TEST 3: Pre-F5 Inspector Squadron Setup Config
func _test_3_pre_f5_inspector_squadron_setup() -> void:
	print("--- Test 3: Pre-F5 Inspector Squadron Setup Config ---")
	var e_bb: ShipGroupEntry = ShipGroupEntry.new()
	e_bb.ship_class = ShipGroupEntry.ShipClassPreset.BATTLESHIP
	e_bb.quantity = 1
	var e_ca: ShipGroupEntry = ShipGroupEntry.new()
	e_ca.ship_class = ShipGroupEntry.ShipClassPreset.CRUISER
	e_ca.quantity = 2
	var e_dd: ShipGroupEntry = ShipGroupEntry.new()
	e_dd.ship_class = ShipGroupEntry.ShipClassPreset.DESTROYER
	e_dd.quantity = 5

	var cfg: SquadronSetupConfig = SquadronSetupConfig.new()
	cfg.squadron_name = "TF-Alpha"
	cfg.spawn_position = Vector2(-420.0, -200.0)
	var groups: Array[ShipGroupEntry] = [e_bb, e_ca, e_dd]
	cfg.ship_groups = groups

	_check(cfg.get_total_ship_count() == 8, "T3: SquadronSetupConfig total count expected 8, got %d" % cfg.get_total_ship_count())
	_check(cfg.roster_summary.contains("Total: 8 Ships") and cfg.roster_summary.contains("1 Battleship") and cfg.roster_summary.contains("2 Cruiser") and cfg.roster_summary.contains("5 Destroyer"), "T3: roster_summary mismatch ('%s')" % cfg.roster_summary)
	var built: Array[ShipData] = cfg.build_ship_roster()
	_check(built.size() == 8, "T3: build_ship_roster() expected 8 entries, got %d" % built.size())

	# Verify BattleSector spawns cleanly from squadron_configs and clamps 1..10.
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	_check(sector.squadrons.size() == 3, "T3: default BattleSector.tscn inspector setup must spawn 3 Squadrons (got %d)" % sector.squadrons.size())
	_check(sector.get_squadron_by_id(1).get_alive_ship_count() == 12, "T3: SQ-1 must have 12 Destroyers")
	_check(sector.get_squadron_by_id(2).get_alive_ship_count() == 8, "T3: SQ-2 must have 8 ships (1 BB + 1 CA + 6 DD)")
	_check(sector.get_squadron_by_id(3).get_alive_ship_count() == 6, "T3: SQ-3 must have 6 Destroyers")

	# Test clamping initial_squadron_count up to 10 (15 -> clamped to 10) and applying setup cleanly.
	sector.initial_squadron_count = 15
	_check(sector.initial_squadron_count == 10 and sector.squadron_configs.size() == 10, "T3: initial_squadron_count must clamp at 10")
	sector.apply_inspector_squadron_setup()
	sector._discover_squadrons()
	_check(sector.squadrons.size() == 10, "T3: apply_inspector_squadron_setup() must spawn 10 Squadrons with zero duplicates")

	await _cleanup_sector(sector)


## TEST 4: Main Menu (ESC + Pause) & Temporary Keybinding + Default Reset
func _test_4_main_menu_and_temporary_keybinding() -> void:
	print("--- Test 4: Main Menu (ESC + Pause) & Temporary Keybinding ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var menu: MainMenu = sector.main_menu
	_check(menu != null, "T4: MainMenu must be instantiated inside BattleSector.tscn")
	if menu == null:
		await _cleanup_sector(sector)
		return

	_check(not menu.is_menu_open(), "T4: MainMenu must start closed")

	# Open MainMenu while at 3.0x -> pauses SimulationClock!
	menu.open_menu()
	_check(menu.is_menu_open(), "T4: MainMenu must be open")
	_check(SimulationClock.is_paused(), "T4: opening MainMenu must pause SimulationClock")

	# Rebind toggle_pause -> KEY_F9 and verify InputMap live.
	menu.show_keybinding_panel()
	menu.rebind_action_to_keycode("toggle_pause", KEY_F9)
	var f9_ev: InputEventKey = InputEventKey.new()
	f9_ev.keycode = KEY_F9
	f9_ev.physical_keycode = KEY_F9
	_check(InputMap.action_has_event("toggle_pause", f9_ev), "T4: rebinding toggle_pause to KEY_F9 must update InputMap")

	# Click Default -> restores toggle_pause back to KEY_P!
	menu.reset_to_default_bindings()
	var p_ev: InputEventKey = InputEventKey.new()
	p_ev.keycode = KEY_P
	p_ev.physical_keycode = KEY_P
	_check(not InputMap.action_has_event("toggle_pause", f9_ev), "T4: Default reset must clear temporary KEY_F9 binding")
	_check(menu.get_action_binding_text("toggle_pause").to_upper() == "P", "T4: Default reset must restore toggle_pause to P (got '%s')" % menu.get_action_binding_text("toggle_pause"))

	# Resume -> closes menu and restores 3.0x speed!
	menu.click_resume()
	_check(not menu.is_menu_open(), "T4: Resume must close MainMenu")
	_check(is_equal_approx(SimulationClock.current_time_scale, SimulationClock.SPEED_FAST), "T4: Resume must restore pre-menu 3.0x speed (got %.1f)" % SimulationClock.current_time_scale)

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	await _cleanup_sector(sector)


## TEST 5: Custom UI Theme & SpriteHitboxGenerator
func _test_5_custom_theme_and_sprite_hitbox() -> void:
	print("--- Test 5: Custom UI Theme & SpriteHitboxGenerator ---")
	var loaded_theme: Theme = ResourceLoader.load(TACTICAL_THEME_PATH) as Theme
	_check(loaded_theme != null, "T5: tactical_ui_theme.tres must load cleanly")

	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	_check(sector.tactical_hud.root_control.theme != null, "T5: TacticalHUD RootControl must have Theme assigned")
	_check(sector.main_menu.root_control.theme != null, "T5: MainMenu RootControl must have Theme assigned")

	# Build an in-memory 64x32 transparent-bordered diamond/arrow sprite ImageTexture.
	var img: Image = Image.create(64, 32, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.0, 0.0, 0.0, 0.0))
	for y: int in range(6, 26):
		var dy: float = absf(float(y) - 16.0) / 10.0
		var x_min: int = int(round(10.0 + dy * 18.0))
		var x_max: int = int(round(58.0 - dy * 24.0))
		for x: int in range(x_min, maxi(x_min, x_max)):
			img.set_pixel(x, y, Color(0.8, 0.9, 1.0, 1.0))

	var tex: ImageTexture = ImageTexture.create_from_image(img)
	SpriteHitboxGenerator.clear_cache()
	_check(not SpriteHitboxGenerator.has_cached(tex, 2.0), "T5: cache must start empty for new texture")

	var poly1: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(tex, 2.0)
	_check(poly1.size() >= 3, "T5: generated simplified polygon must have >= 3 vertices (got %d)" % poly1.size())
	_check(SpriteHitboxGenerator.has_cached(tex, 2.0), "T5: polygon must be cached after first generation")

	var bound_r: float = SpriteHitboxGenerator.compute_bounding_radius(poly1)
	_check(bound_r > 12.0 and bound_r < 38.0, "T5: polygon bounding radius should match centered opaque sprite bounds (got %.1f)" % bound_r)

	var poly2: PackedVector2Array = SpriteHitboxGenerator.generate_hitbox_polygon(tex, 2.0)
	_check(poly2.size() == poly1.size(), "T5: cached second call must return identical polygon")

	# Assign hull_sprite to a ShipData copy on a ShipUnit and verify HullSprite + active_hitbox_polygon switch cleanly.
	var ship: ShipUnit = sector.get_squadron_by_id(1).ships[0]
	var sprite_data: ShipData = ship.ship_data.duplicate() as ShipData
	sprite_data.hull_sprite = tex
	sprite_data.hitbox_epsilon = 2.0
	ship.ship_data = sprite_data
	ship.apply_ship_data_visuals()

	_check(ship.hull_sprite_node.visible and ship.hull_sprite_node.texture == tex, "T5: ShipUnit must display HullSprite when hull_sprite is set")
	_check(not ship.hull_polygon.visible and not ship.bridge_polygon.visible, "T5: ShipUnit must hide fallback polygons when hull_sprite is set")
	_check(ship.active_hitbox_polygon.size() == poly1.size(), "T5: ShipUnit active_hitbox_polygon must match generated sprite hitbox")

	await _cleanup_sector(sector)


## TEST 6: Non-Regression & Clean Headless Boot
func _test_6_non_regression_and_clean_boot() -> void:
	print("--- Test 6: Non-Regression & Clean Boot ---")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var hud: TacticalHUD = sector.tactical_hud
	_check(is_equal_approx(hud.nav_bar_panel.scale.x, 0.85), "T6: NavBarPanel scale must remain 0.85")
	_check(is_equal_approx(hud.nav_bar_panel.offset_bottom, -56.0), "T6: NavBarPanel elevated bottom margin must remain -56.0")

	var bad_focus_buttons: Array[String] = []
	_collect_bad_focus_buttons(hud.root_control, bad_focus_buttons)
	_check(bad_focus_buttons.is_empty(), "T6: all TacticalHUD buttons must have FOCUS_NONE (found: %s)" % ", ".join(bad_focus_buttons))

	_step_sector(sector, 15.0 * STEP_DT)
	await _cleanup_sector(sector)


func _collect_bad_focus_buttons(node: Node, out_names: Array[String]) -> void:
	if node is BaseButton:
		var btn: BaseButton = node as BaseButton
		if btn.focus_mode != Control.FOCUS_NONE:
			out_names.append(btn.name)
	for child: Node in node.get_children():
		_collect_bad_focus_buttons(child, out_names)
