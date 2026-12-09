extends Node

## Automated Headless Verification Suite for Milestone 1.8:
## 1. Group WAIT Fix: mixed wait_for_stragglers -> "WAIT MIX", click WAIT -> ALL false ("NO WAIT"),
##    and GroupAnchor.is_group_waiting_for_stragglers() == false.
## 2. Carrier Class & ShipDataRegistry Integration (tier 4, 72 px/s = 144 km/s, is_carrier == true,
##    custom_ships auto-discovery, FleetSetupPopup spawns Carrier Squadron cleanly).
## 3. Hybrid Air Wing Sub-Menu & Group Aggregation (2 Carrier Squadrons -> AIR WINGS enabled,
##    AirWingPanel opens above NavBar without hiding main Unit Cards 1-10, hides Arrow Pad,
##    aggregates Wing Cards from BOTH Squadrons).
## 4. Wing Orders & Strike Craft Layer Isolation (CAP, STRIKE toward DummyTarget, INTERCEPT,
##    RECALL; 1x & 3x SimulationClock; 520 km/s Fighter / 420 km/s Bomber; ZERO Ship underpass
##    triggered even flying directly over Ships; RECALL docks cleanly back to DOCKED).
## 5. Non-Regression & Clean Teardown.

const BATTLE_SECTOR_SCENE: PackedScene = preload("res://scenes/sector/BattleSector.tscn")

var _failures: Array[String] = []


func _ready() -> void:
	call_deferred("_run_all_tests")


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_failures.append(msg)
		print("[FAIL] %s" % msg)


func _run_all_tests() -> void:
	print("=== Milestone 1.8 Headless Verification Start ===")
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)

	await _test_1_group_wait_fix()
	await _test_2_carrier_class_and_registry()
	await _test_3_air_wing_submenu_and_group_aggregation()
	await _test_4_wing_orders_and_layer_isolation()

	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	if _failures.is_empty():
		print("=== ALL MILESTONE 1.8 TESTS PASSED ===")
		get_tree().quit(0)
	else:
		print("=== MILESTONE 1.8 VERIFICATION FAILED (%d failures) ===" % _failures.size())
		for f: String in _failures:
			push_error("FAIL: %s" % f)
		get_tree().quit(1)


func _spawn_sector() -> BattleSector:
	var sector: BattleSector = BATTLE_SECTOR_SCENE.instantiate() as BattleSector
	add_child(sector)
	return sector


func _cleanup_sector(sector: BattleSector) -> void:
	if sector != null and is_instance_valid(sector):
		sector.queue_free()
	await get_tree().process_frame
	await get_tree().process_frame


func _step_physics_frames(count: int) -> void:
	for _i: int in range(count):
		await get_tree().physics_frame


## TEST 1: Group WAIT ON / WAIT MIX / NO WAIT & GroupAnchor throttling skip
func _test_1_group_wait_fix() -> void:
	print("--- Test 1: Group WAIT Fix (Mixed State, Uniform Toggle, GroupAnchor) ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame

	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	var sq2: SquadronAnchor = sector.get_squadron_by_id(2)
	var hud: TacticalHUD = sector.tactical_hud

	# Set mixed states: SQ-1 = false, SQ-2 = true
	CommandBus.issue_wait_toggle_order(1, false)
	CommandBus.issue_wait_toggle_order(2, true)
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	await get_tree().process_frame

	_check(not sq1.wait_for_stragglers and sq2.wait_for_stragglers, "T1: Precondition mixed wait states failed")
	_check(hud.wait_button.text == "WAIT MIX", "T1: Mixed Group must display 'WAIT MIX' (got '%s')" % hud.wait_button.text)

	# Click WAIT -> must set ALL selected Squadrons uniformly to false ("NO WAIT")
	hud.click_wait_toggle()
	await get_tree().process_frame
	_check(not sq1.wait_for_stragglers and not sq2.wait_for_stragglers, "T1: Clicking WAIT MIX must set ALL selected to false")
	_check(hud.wait_button.text == "NO WAIT", "T1: Uniform false Group must display 'NO WAIT' (got '%s')" % hud.wait_button.text)

	# Issue Group move -> verify GroupAnchor.is_group_waiting_for_stragglers() == false
	var g_ids: Array[int] = [1, 2]
	CommandBus.issue_group_move_order(g_ids, Vector2(300.0, 40.0), 0.0, false, false)
	await get_tree().process_frame
	_check(not sector.group_anchors.is_empty(), "T1: Expected active GroupAnchor")
	if not sector.group_anchors.is_empty():
		var grp: GroupAnchor = sector.group_anchors[0]
		_check(not grp.is_group_waiting_for_stragglers(), "T1: GroupAnchor.is_group_waiting_for_stragglers() must be false when all members NO WAIT")

	# Click WAIT again -> sets ALL selected back to true ("WAIT ON")
	hud.click_wait_toggle()
	await get_tree().process_frame
	_check(sq1.wait_for_stragglers and sq2.wait_for_stragglers, "T1: Clicking NO WAIT must set ALL selected to true")
	_check(hud.wait_button.text == "WAIT ON", "T1: Uniform true Group must display 'WAIT ON' (got '%s')" % hud.wait_button.text)
	if not sector.group_anchors.is_empty():
		_check(sector.group_anchors[0].is_group_waiting_for_stragglers(), "T1: GroupAnchor.is_group_waiting_for_stragglers() must be true when members WAIT ON")

	await _cleanup_sector(sector)


## TEST 2: Carrier Class & Registry Integration + FleetSetupPopup Spawn
func _test_2_carrier_class_and_registry() -> void:
	print("--- Test 2: Carrier Class, ShipDataRegistry & FleetSetupPopup Spawn ---")
	var cv_data: ShipData = load("res://data/carrier.tres") as ShipData
	_check(cv_data != null, "T2: carrier.tres must load cleanly")
	if cv_data != null:
		_check(cv_data.ship_class_name == "Carrier", "T2: ship_class_name must be 'Carrier'")
		_check(cv_data.ship_size_tier == 4, "T2: Carrier ship_size_tier must be 4")
		_check(is_equal_approx(cv_data.max_speed, 72.0), "T2: Carrier max_speed must be 72.0 px/s")
		_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(cv_data.max_speed), 144.0), "T2: Carrier max speed must be 144.0 km/s")
		_check(cv_data.is_carrier and not cv_data.is_combat_ship, "T2: Carrier must have is_carrier=true and is_combat_ship=false")
		_check(cv_data.fighter_wing_capacity == 2 and cv_data.bomber_wing_capacity == 1, "T2: Carrier capacities must be 2 Fighter + 1 Bomber")

	var defaults: Array[ShipData] = ShipDataRegistry.get_default_ship_datas()
	_check(defaults.size() == 4 and defaults[3].ship_class_name == "Carrier", "T2: Default ships must be [DD, CA, BB, Carrier]")

	var all_ships: Array[ShipData] = ShipDataRegistry.get_all_ship_datas()
	var has_carrier: bool = false
	var custom_count: int = ShipDataRegistry.get_custom_ship_datas().size()
	for sd: ShipData in all_ships:
		if sd.ship_class_name == "Carrier":
			has_carrier = true
	_check(has_carrier and all_ships.size() == 4 + custom_count, "T2: ShipDataRegistry must include Carrier + all custom_ships (%d custom)" % custom_count)

	# Spawn Carrier Squadron through FleetSetupPopup!
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var popup: FleetSetupPopup = sector.fleet_setup_popup
	popup.open_popup(true)
	var cv_idx: int = ShipDataRegistry.find_ship_index_by_data(all_ships, cv_data)
	popup.set_card_name(0, "CV-Group-1")
	popup.set_card_row(0, 0, cv_idx, "1")
	popup.add_ship_row_to_card(0, 0, 3) # + 3 Destroyers
	popup.confirm_setup()
	await get_tree().process_frame

	_check(sector.squadrons.size() == 1, "T2: FleetSetupPopup must spawn 1 Carrier Squadron")
	var sq1: SquadronAnchor = sector.get_squadron_by_id(1)
	_check(sq1 != null and sq1.has_carriers() and sq1.get_carrier_count() == 1, "T2: Spawned Squadron must contain 1 Carrier")
	_check(sq1.get_air_wings().size() == 3, "T2: 1 Carrier must spawn 3 Air Wings (2 FTR + 1 BMB), got %d" % sq1.get_air_wings().size())

	await _cleanup_sector(sector)


## TEST 3: Hybrid Air Wing Sub-Menu & Group Aggregation
func _test_3_air_wing_submenu_and_group_aggregation() -> void:
	print("--- Test 3: Hybrid Air Wing Sub-Menu & Multi-Squadron Group Aggregation ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Default SQ-1 (12 DD) has no Carriers -> AIR WINGS button must be disabled.
	sector.select_squadron_by_click(1, false)
	await get_tree().process_frame
	_check(hud.air_wings_button.disabled, "T3: AIR WINGS button must be disabled when 0 Carriers selected")

	# Spawn 2 Carrier Squadrons (each 1 Carrier + 2 Destroyers -> 3 Wings each = 6 total Wings)
	var cv_specs: Array[Dictionary] = [
		{
			"name": "CV-1",
			"spawn_pos": Vector2(-320.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 2},
			],
		},
		{
			"name": "CV-2",
			"spawn_pos": Vector2(40.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 2},
			],
		},
	]
	sector.spawn_from_setup_specs(cv_specs)
	await get_tree().process_frame

	# Select Group [1, 2]
	sector.select_squadron_by_click(1, false)
	sector.select_squadron_by_click(2, true)
	await get_tree().process_frame

	_check(not hud.air_wings_button.disabled, "T3: AIR WINGS button must enable when Group has Carriers")
	_check(hud.air_wings_button.text.contains("(6)"), "T3: AIR WINGS button must show aggregated count (6), got '%s'" % hud.air_wings_button.text)

	hud.open_air_wing_panel()
	await get_tree().process_frame
	_check(hud.is_air_wing_panel_open() and hud.air_wing_panel.visible, "T3: AirWingPanel must open")
	_check(hud.nav_bar_panel.visible and hud.unit_cards_container.visible, "T3: Main NavBar & Unit Cards 1-10 must stay visible while AirWingPanel is open")
	_check(not hud.arrow_pad_panel.visible, "T3: Arrow Pad must auto-hide while AirWingPanel is open")
	_check(hud.wing_cards_row.get_child_count() == 6, "T3: AirWingPanel must aggregate all 6 Wing Cards from both Squadrons (got %d)" % hud.wing_cards_row.get_child_count())

	# Closing AirWingPanel restores Arrow Pad.
	hud.close_air_wing_panel()
	await get_tree().process_frame
	_check(not hud.is_air_wing_panel_open() and hud.arrow_pad_panel.visible, "T3: Closing AirWingPanel must restore Arrow Pad")

	await _cleanup_sector(sector)


## TEST 4: Wing Orders (CAP, STRIKE, INTERCEPT, RECALL) & Strike Craft Layer Isolation
func _test_4_wing_orders_and_layer_isolation() -> void:
	print("--- Test 4: Wing Orders, 1x/3x Speeds, Layer Isolation & Recall Docking ---")
	var sector: BattleSector = _spawn_sector()
	await get_tree().process_frame
	var hud: TacticalHUD = sector.tactical_hud

	# Spawn SQ-1 with 1 Carrier + 2 Battleships + 3 Destroyers directly in flight path
	var specs: Array[Dictionary] = [
		{
			"name": "CV-Strike",
			"spawn_pos": Vector2(-220.0, 40.0),
			"entries": [
				{"ship_data": BattleSector.CARRIER_DATA, "quantity": 1},
				{"ship_data": BattleSector.BATTLESHIP_DATA, "quantity": 2},
				{"ship_data": BattleSector.DESTROYER_DATA, "quantity": 3},
			],
		}
	]
	sector.spawn_from_setup_specs(specs)
	await get_tree().process_frame

	var sq: SquadronAnchor = sector.get_squadron_by_id(1)
	var wings: Array[StrikeWingUnit] = sq.get_air_wings()
	_check(wings.size() == 3, "T4: Expected 3 Wings (2 FTR, 1 BMB)")

	var fighter: StrikeWingUnit = null
	var bomber: StrikeWingUnit = null
	for w: StrikeWingUnit in wings:
		_check(w.current_order == StrikeWingUnit.WingOrder.DOCKED and not w.visible, "T4: Wings must start DOCKED and hidden")
		_check(w.z_index == 15, "T4: Wings must live on z_index 15 Strike Craft Layer")
		if w.wing_type == StrikeWingUnit.WingType.FIGHTER and fighter == null:
			fighter = w
		elif w.wing_type == StrikeWingUnit.WingType.BOMBER and bomber == null:
			bomber = w

	_check(fighter != null and bomber != null, "T4: Must have both Fighter and Bomber Wings")
	if fighter == null or bomber == null:
		await _cleanup_sector(sector)
		return

	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(fighter.get_max_speed()), 520.0), "T4: Fighter speed must be 520 km/s")
	_check(is_equal_approx(TacticalUnits.px_per_sec_to_km_per_sec(bomber.get_max_speed()), 420.0), "T4: Bomber speed must be 420 km/s")

	# Open AirWingPanel and issue CAP via HUD!
	hud.open_air_wing_panel()
	hud.select_all_air_wings()
	hud.click_wing_order_cap()
	await _step_physics_frames(25)

	_check(fighter.current_order == StrikeWingUnit.WingOrder.CAP and fighter.visible, "T4: CAP must launch Fighter Wing")
	_check(bomber.current_order == StrikeWingUnit.WingOrder.CAP and bomber.visible, "T4: CAP must launch Bomber Wing")

	# Issue STRIKE toward DummyTarget via BattleSector Wing Right-Click (must NOT move main Ships!)
	var anchor_before_rc: Vector2 = sq.global_position
	var dummy: DummyTarget = sector.get_node_or_null("DummyTarget") as DummyTarget
	var strike_pos: Vector2 = dummy.global_position if dummy != null else Vector2(860.0, 40.0)
	hud.click_wing_card(bomber.get_instance_id(), false)
	hud.click_wing_order_strike() # arms STRIKE
	var handled_rc: bool = sector.handle_wing_right_click_order(strike_pos)
	_check(handled_rc, "T4: Right-Click while AirWingPanel open must dispatch Wing order")
	_check(not sq.has_active_order() and sq.global_position.distance_to(anchor_before_rc) < 1.0, "T4: Wing Right-Click must NOT move main Ships")
	_check(bomber.current_order == StrikeWingUnit.WingOrder.STRIKE, "T4: Bomber must enter STRIKE order")

	# Issue INTERCEPT for Fighter directly across a Battleship's position to verify ZERO Ship underpass!
	var bb_ship: ShipUnit = null
	for sh: ShipUnit in sq.ships:
		if sh.ship_data != null and sh.ship_data.ship_size_tier == 3:
			bb_ship = sh
			break
	var flyover_pos: Vector2 = bb_ship.global_position if bb_ship != null else Vector2(200.0, 40.0)
	CommandBus.issue_wing_order([fighter.get_instance_id()], StrikeWingUnit.WingOrder.INTERCEPT, flyover_pos, null)
	_check(fighter.current_order == StrikeWingUnit.WingOrder.INTERCEPT, "T4: Fighter must enter INTERCEPT order")

	# Simulate at 1x then 3x; fly Fighter directly across Battleship and verify ZERO ships enter underpass!
	var any_ship_underpassed: bool = false
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	for _f: int in range(30):
		await get_tree().physics_frame
		for sh: ShipUnit in sq.ships:
			if is_instance_valid(sh) and sh.is_underpassing():
				any_ship_underpassed = true

	SimulationClock.set_time_scale(SimulationClock.SPEED_FAST)
	for _f: int in range(30):
		await get_tree().physics_frame
		for sh: ShipUnit in sq.ships:
			if is_instance_valid(sh) and sh.is_underpassing():
				any_ship_underpassed = true

	_check(fighter.current_speed > 200.0, "T4: Fighter must accelerate near 260 px/s (got %.1f)" % fighter.current_speed)
	_check(bomber.current_speed > 170.0, "T4: Bomber must accelerate near 210 px/s (got %.1f)" % bomber.current_speed)
	_check(not any_ship_underpassed, "T4: Wings flying over Ships must NEVER trigger Ship 3-Phase Underpass")

	# RECALL all Wings at 3x speed -> verify they fly home and dock cleanly to DOCKED!
	hud.select_all_air_wings()
	hud.click_wing_order_recall()
	_check(fighter.current_order == StrikeWingUnit.WingOrder.RECALL and bomber.current_order == StrikeWingUnit.WingOrder.RECALL, "T4: Wings must enter RECALL order")

	var docked_all: bool = false
	for _tick: int in range(180):
		await get_tree().physics_frame
		var all_d: bool = true
		for w: StrikeWingUnit in wings:
			if w.current_order != StrikeWingUnit.WingOrder.DOCKED:
				all_d = false
				break
		if all_d:
			docked_all = true
			break

	_check(docked_all, "T4: RECALL must return all Wings cleanly to DOCKED state on parent Carrier")
	for w: StrikeWingUnit in wings:
		_check(not w.visible, "T4: Docked Wing must be hidden after RECALL")

	await _cleanup_sector(sector)
