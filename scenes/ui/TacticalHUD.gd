class_name TacticalHUD
extends CanvasLayer

## Milestone 1.7b Full Tactical HUD:
## 1. Centered 2-Row Navigation Bar (scale 0.85, preserving elevated bottom margin):
##    - Top Row (Command Bar): STOP, FORMATION, INTERVAL, COMPOSITION, FLAGSHIP, RANKS, WAIT, PASS
##    - Centered Horizontal Sub-Menus directly above Formation / Interval / Composition / Flagship
##    - Bottom Row: Unit Cards (up to 10 Squadrons, stroke selection highlight, [1]..[0] hotkey badges)
## 2. Fine-Control Arrow Pad (horizontally centered just above Navigation Bar)
## 3. Bottom-Left Speed (25/50/75/100%) & LOCK FACING Panel
## 4. Top-Right Collapsible Sandbox Config Panel (Templates, -1/+1 counts, live Underpass Scale)
## CRITICAL: ALL interactive buttons use focus_mode = FOCUS_NONE and mouse_filter = MOUSE_FILTER_STOP.

static var SPEED_STEPS: PackedFloat32Array = PackedFloat32Array([0.25, 0.50, 0.75, 1.0])
const PROFILE_SPEED_UPDATE_INTERVAL: float = 0.22
const PROFILE_SPEED_DEADBAND_KMS: float = 1.5

@onready var root_control: Control = $RootControl
@onready var nav_bar_panel: PanelContainer = $RootControl/NavBarPanel
@onready var stop_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/StopButton
@onready var formation_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/FormationButton
@onready var interval_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/IntervalButton
@onready var composition_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/CompositionButton
@onready var flagship_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/FlagshipButton
@onready var rank_dec_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankDecButton
@onready var rank_label: Label = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankLabel
@onready var rank_inc_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/RanksBox/RankIncButton
@onready var wait_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/WaitButton
@onready var pass_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/PassButton
@onready var time_pause_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimePauseButton
@onready var time_normal_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimeNormalButton
@onready var time_fast_button: Button = $RootControl/NavBarPanel/NavMargin/NavVBox/CommandRow/TimeControlBox/TimeFastButton
@onready var unit_cards_container: HBoxContainer = $RootControl/NavBarPanel/NavMargin/NavVBox/UnitCardsRow

@onready var submenu_panel: PanelContainer = $RootControl/SubMenuPanel
@onready var submenu_row: HBoxContainer = $RootControl/SubMenuPanel/SubMenuMargin/SubMenuRow

@onready var arrow_pad_panel: PanelContainer = $RootControl/ArrowPadPanel
@onready var rot_port_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/RotPortButton
@onready var nudge_up_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeUpButton
@onready var rot_stbd_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/RotStbdButton
@onready var nudge_port_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgePortButton
@onready var nudge_down_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeDownButton
@onready var nudge_stbd_button: Button = $RootControl/ArrowPadPanel/ArrowMargin/ArrowGrid/NudgeStbdButton

@onready var speed_panel: PanelContainer = $RootControl/SpeedPanel
@onready var speed_dec_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedDecButton
@onready var speed_label: Label = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedLabel
@onready var speed_inc_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/SpeedRow/SpeedIncButton
@onready var lock_facing_button: Button = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/LockFacingButton
@onready var lock_status_label: Label = $RootControl/SpeedPanel/SpeedMargin/SpeedVBox/LockStatusLabel

@onready var unit_profile_panel: PanelContainer = $RootControl/UnitProfilePanel
@onready var profile_header_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileHeaderLabel
@onready var profile_speed_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileSpeedLabel
@onready var profile_roster_label: Label = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/ProfileRosterLabel
## Reserved invisible placeholder for future M2 combat metrics (Heat, Weapons, Evasion).
@onready var future_combat_metrics_container: VBoxContainer = $RootControl/UnitProfilePanel/ProfileMargin/ProfileVBox/FutureCombatMetricsContainer

@onready var config_toggle_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigToggleButton
@onready var config_panel: PanelContainer = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel
@onready var fleet_setup_popup_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow/FleetSetupPopupBtn
@onready var reset_default_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/FleetSetupRow/ResetDefaultBtn
@onready var sq_count_label: Label = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/SqCountLabel
@onready var add_sq_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/AddSqButton
@onready var remove_sq_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SquadronCountRow/RemoveSqButton
@onready var target_sq_option: OptionButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TargetSqRow/TargetSqOption

@onready var tpl_destroyer_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplDestroyerBtn
@onready var tpl_cruiser_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplCruiserBtn
@onready var tpl_battleship_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplBattleshipBtn
@onready var tpl_mixed_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TemplateGrid/TplMixedBtn

@onready var dd_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DdDecBtn
@onready var destroyer_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DestroyerSpin
@onready var dd_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DestroyerRow/DdIncBtn
@onready var ca_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CaDecBtn
@onready var cruiser_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CruiserSpin
@onready var ca_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/CruiserRow/CaIncBtn
@onready var bb_dec_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BbDecBtn
@onready var battleship_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BattleshipSpin
@onready var bb_inc_btn: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/BattleshipRow/BbIncBtn
@onready var apply_roster_button: Button = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/ApplyRosterButton

@onready var underpass_scale_slider: HSlider = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow/UnderpassScaleSlider
@onready var underpass_scale_label: Label = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/UnderpassScaleRow/UnderpassScaleLabel
@onready var straggler_timeout_spin: SpinBox = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/TimeoutRow/StragglerTimeoutSpin
@onready var same_class_underpass_check: CheckButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/SameClassUnderpassCheck
@onready var dummy_patrol_check: CheckButton = $RootControl/SandboxConfigAnchor/ConfigVBox/ConfigPanel/ConfigMargin/ConfigRows/DummyPatrolCheck

var _sector: BattleSector = null
var _card_buttons: Dictionary = {}
var _open_submenu_id: String = ""

var _style_card_normal: StyleBoxFlat = null
var _style_card_selected: StyleBoxFlat = null
var _style_active_cyan: StyleBoxFlat = null
var _style_muted_amber: StyleBoxFlat = null
var _style_stop_red: StyleBoxFlat = null

var _profile_speed_timer: float = 0.0
var _smoothed_profile_speed_kms: float = 0.0
var _displayed_profile_speed_kms: float = 0.0
var _profile_speed_initialized: bool = false


func _ready() -> void:
	_build_styles()
	_apply_panel_and_button_styles()

	nav_bar_panel.scale = Vector2(0.85, 0.85)
	arrow_pad_panel.scale = Vector2(0.85, 0.85)
	speed_panel.scale = Vector2(0.85, 0.85)
	unit_profile_panel.scale = Vector2(0.85, 0.85)
	submenu_panel.scale = Vector2(0.85, 0.85)

	submenu_panel.visible = false
	config_panel.visible = false
	config_toggle_button.text = "Config [v]"

	nav_bar_panel.resized.connect(_update_nav_pivots)
	arrow_pad_panel.resized.connect(_update_nav_pivots)
	speed_panel.resized.connect(_update_nav_pivots)
	unit_profile_panel.resized.connect(_update_nav_pivots)
	submenu_panel.resized.connect(_update_nav_pivots)

	stop_button.pressed.connect(click_stop)
	formation_button.pressed.connect(func() -> void: toggle_submenu("formation", formation_button))
	interval_button.pressed.connect(func() -> void: toggle_submenu("interval", interval_button))
	composition_button.pressed.connect(func() -> void: toggle_submenu("composition", composition_button))
	flagship_button.pressed.connect(func() -> void: toggle_submenu("flagship", flagship_button))
	rank_dec_button.pressed.connect(click_rank_dec)
	rank_inc_button.pressed.connect(click_rank_inc)
	wait_button.pressed.connect(click_wait_toggle)
	pass_button.pressed.connect(click_pass_through_toggle)
	time_pause_button.pressed.connect(click_time_pause)
	time_normal_button.pressed.connect(click_time_normal)
	time_fast_button.pressed.connect(click_time_fast)

	if not SimulationClock.time_scale_changed.is_connected(_on_time_scale_changed):
		SimulationClock.time_scale_changed.connect(_on_time_scale_changed)

	_wire_arrow_pad_hold_button(nudge_up_button, Vector2(1.0, 0.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_down_button, Vector2(-1.0, 0.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_port_button, Vector2(0.0, -1.0), 0.0)
	_wire_arrow_pad_hold_button(nudge_stbd_button, Vector2(0.0, 1.0), 0.0)
	_wire_arrow_pad_hold_button(rot_port_button, Vector2.ZERO, -1.0)
	_wire_arrow_pad_hold_button(rot_stbd_button, Vector2.ZERO, 1.0)

	speed_dec_button.pressed.connect(click_speed_dec)
	speed_inc_button.pressed.connect(click_speed_inc)
	lock_facing_button.pressed.connect(click_lock_facing_toggle)

	config_toggle_button.pressed.connect(_on_config_toggle_pressed)
	fleet_setup_popup_button.pressed.connect(_on_fleet_setup_popup_pressed)
	reset_default_button.pressed.connect(_on_reset_default_pressed)
	add_sq_button.pressed.connect(_on_add_sq_pressed)
	remove_sq_button.pressed.connect(_on_remove_sq_pressed)
	target_sq_option.item_selected.connect(_on_target_sq_selected)

	tpl_destroyer_btn.pressed.connect(func() -> void: _apply_template(8, 0, 0))
	tpl_cruiser_btn.pressed.connect(func() -> void: _apply_template(0, 4, 0))
	tpl_battleship_btn.pressed.connect(func() -> void: _apply_template(0, 0, 2))
	tpl_mixed_btn.pressed.connect(func() -> void: _apply_template(5, 2, 1))

	dd_dec_btn.pressed.connect(func() -> void: destroyer_spin.value = maxf(0.0, destroyer_spin.value - 1.0))
	dd_inc_btn.pressed.connect(func() -> void: destroyer_spin.value = minf(30.0, destroyer_spin.value + 1.0))
	ca_dec_btn.pressed.connect(func() -> void: cruiser_spin.value = maxf(0.0, cruiser_spin.value - 1.0))
	ca_inc_btn.pressed.connect(func() -> void: cruiser_spin.value = minf(20.0, cruiser_spin.value + 1.0))
	bb_dec_btn.pressed.connect(func() -> void: battleship_spin.value = maxf(0.0, battleship_spin.value - 1.0))
	bb_inc_btn.pressed.connect(func() -> void: battleship_spin.value = minf(15.0, battleship_spin.value + 1.0))

	apply_roster_button.pressed.connect(_on_apply_roster_pressed)
	underpass_scale_slider.value_changed.connect(_on_underpass_scale_changed)
	straggler_timeout_spin.value_changed.connect(_on_straggler_timeout_changed)
	same_class_underpass_check.toggled.connect(_on_same_class_underpass_toggled)
	dummy_patrol_check.toggled.connect(_on_dummy_patrol_toggled)

	_enforce_no_focus_recursive(root_control)
	_refresh_time_controls()
	call_deferred("_update_nav_pivots")


func _exit_tree() -> void:
	if SimulationClock.time_scale_changed.is_connected(_on_time_scale_changed):
		SimulationClock.time_scale_changed.disconnect(_on_time_scale_changed)


func _process(delta: float) -> void:
	if _sector != null:
		_refresh_unit_profile_panel(delta, false)


func setup(sector: BattleSector) -> void:
	_sector = sector
	if _sector == null:
		return

	if not _sector.selection_changed.is_connected(_on_selection_changed):
		_sector.selection_changed.connect(_on_selection_changed)
	if not _sector.squadrons_changed.is_connected(_on_squadrons_changed):
		_sector.squadrons_changed.connect(_on_squadrons_changed)
	if not _sector.hotkeys_changed.is_connected(_on_hotkeys_changed):
		_sector.hotkeys_changed.connect(_on_hotkeys_changed)

	_connect_squadron_signals()
	_rebuild_unit_cards()
	_rebuild_config_dropdown()
	refresh_all()


func refresh_all() -> void:
	_refresh_unit_cards()
	_refresh_order_controls()
	_refresh_speed_panel()
	_refresh_time_controls()
	_refresh_unit_profile_panel(0.0, true)
	_refresh_config_panel_state()
	call_deferred("_update_nav_pivots")


func get_open_submenu_id() -> String:
	return _open_submenu_id


func close_all_submenus() -> void:
	_open_submenu_id = ""
	if submenu_panel != null:
		submenu_panel.visible = false
	if arrow_pad_panel != null:
		arrow_pad_panel.visible = true


func toggle_submenu(menu_id: String, anchor_btn: Button) -> void:
	if _open_submenu_id == menu_id and submenu_panel.visible:
		close_all_submenus()
		return

	close_all_submenus()
	if _sector != null:
		_sector.end_arrow_pad_hold(false)
	_open_submenu_id = menu_id
	_populate_submenu(menu_id)
	submenu_panel.visible = true
	if arrow_pad_panel != null:
		arrow_pad_panel.visible = false
	_position_submenu_above(anchor_btn)
	call_deferred("_position_submenu_above", anchor_btn)


func _wire_arrow_pad_hold_button(btn: Button, local_dir: Vector2, rot_sign: float) -> void:
	btn.button_down.connect(func() -> void: begin_arrow_hold(local_dir, rot_sign))
	btn.button_up.connect(func() -> void: end_arrow_hold(true))
	btn.mouse_exited.connect(func() -> void: end_arrow_hold(false))


func begin_arrow_hold(local_dir: Vector2, rot_sign: float) -> void:
	close_all_submenus()
	if _sector != null:
		_sector.begin_arrow_pad_hold(local_dir, rot_sign)


func end_arrow_hold(apply_tap_completion: bool = true) -> void:
	if _sector != null:
		_sector.end_arrow_pad_hold(apply_tap_completion)


func click_unit_card(squadron_id: int, shift_held: bool = false) -> void:
	close_all_submenus()
	if _sector == null:
		return
	_sector.select_squadron_by_click(squadron_id, shift_held)


func click_stop() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_stop_order(sq.squadron_id)


func click_rank_dec() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, -1)


func click_rank_inc() -> void:
	close_all_submenus()
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_rank_order(sq.squadron_id, 1)


func click_wait_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var next_wait: bool = not selected[0].wait_for_stragglers
	for sq: SquadronAnchor in selected:
		CommandBus.issue_wait_toggle_order(sq.squadron_id, next_wait)


func click_pass_through_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var next_pt: bool = not selected[0].allow_pass_through
	for sq: SquadronAnchor in selected:
		CommandBus.issue_pass_through_order(sq.squadron_id, next_pt)


func click_nudge_advance() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(1.0, 0.0))


func click_nudge_fallback() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(-1.0, 0.0))


func click_nudge_port() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(0.0, -1.0))


func click_nudge_starboard() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_nudge(Vector2(0.0, 1.0))


func click_rotate_port() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_rotate(-_sector.arrow_pad_rotate_deg)


func click_rotate_starboard() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.issue_selected_rotate(_sector.arrow_pad_rotate_deg)


func click_speed_dec() -> void:
	close_all_submenus()
	_step_speed_limit(-1)


func click_speed_inc() -> void:
	close_all_submenus()
	_step_speed_limit(1)


func click_lock_facing_toggle() -> void:
	close_all_submenus()
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return
	var next_lock: bool = not selected[0].lock_facing
	for sq: SquadronAnchor in selected:
		CommandBus.issue_lock_facing_order(sq.squadron_id, next_lock)


func click_time_pause() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_PAUSE)


func click_time_normal() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_NORMAL)


func click_time_fast() -> void:
	close_all_submenus()
	SimulationClock.request_time_scale(SimulationClock.host_peer_id, SimulationClock.SPEED_FAST)


func _step_speed_limit(step_delta: int) -> void:
	if _sector == null:
		return
	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	if selected.is_empty():
		return

	var cur_ratio: float = selected[0].speed_limit_ratio
	var best_idx: int = SPEED_STEPS.size() - 1
	var best_diff: float = INF
	for i: int in range(SPEED_STEPS.size()):
		var diff: float = absf(SPEED_STEPS[i] - cur_ratio)
		if diff < best_diff:
			best_diff = diff
			best_idx = i

	var next_idx: int = clampi(best_idx + step_delta, 0, SPEED_STEPS.size() - 1)
	var next_ratio: float = SPEED_STEPS[next_idx]
	for sq: SquadronAnchor in selected:
		CommandBus.issue_speed_limit_order(sq.squadron_id, next_ratio)


func _populate_submenu(menu_id: String) -> void:
	for child: Node in submenu_row.get_children():
		child.queue_free()

	match menu_id:
		"formation":
			_add_submenu_option("Line", "Horizontal Line Abreast", func() -> void: _issue_formation(CommandBus.FormationType.LINE))
			_add_submenu_option("Column", "Vertical Depth Column", func() -> void: _issue_formation(CommandBus.FormationType.COLUMN))
			_add_submenu_option("Wedge", "Spearhead Wedge", func() -> void: _issue_formation(CommandBus.FormationType.WEDGE))
			_add_submenu_option("Dispersed", "Organic Scatter (min >= 1.35x avoidance_radius; disables Ranks)", func() -> void: _issue_formation(CommandBus.FormationType.DISPERSED))
		"interval":
			_add_submenu_option("Close", "1.0x Tight Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.CLOSE))
			_add_submenu_option("Compact", "1.3x Compact Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.COMPACT))
			_add_submenu_option("Standard", "1.6x Standard Spacing (Default)", func() -> void: _issue_interval(CommandBus.IntervalType.STANDARD))
			_add_submenu_option("Loose", "2.1x Loose Spacing", func() -> void: _issue_interval(CommandBus.IntervalType.LOOSE))
			_add_submenu_option("Independent", "2.6x Wide Autonomy", func() -> void: _issue_interval(CommandBus.IntervalType.INDEPENDENT))
		"composition":
			_add_submenu_option("Capital Lead", "Battleship -> Cruiser -> Destroyer", func() -> void: _issue_composition(CommandBus.CompositionType.CAPITAL_LEAD))
			_add_submenu_option("Cruiser Lead", "Cruiser -> Destroyer -> Battleship", func() -> void: _issue_composition(CommandBus.CompositionType.CRUISER_LEAD))
			_add_submenu_option("Destroyer Screen", "Destroyer -> Cruiser -> Battleship", func() -> void: _issue_composition(CommandBus.CompositionType.DESTROYER_SCREEN))
			_add_submenu_option("Balanced", "Even combat mix across ranks", func() -> void: _issue_composition(CommandBus.CompositionType.BALANCED))
			_add_submenu_option("Citadel", "Largest ships in protected center", func() -> void: _issue_composition(CommandBus.CompositionType.CITADEL))
			_add_submenu_option("Bulwark", "Highest armor_rating ships in front", func() -> void: _issue_composition(CommandBus.CompositionType.BULWARK))
		"flagship":
			_add_submenu_option("Front", "Place Flagship at Front-Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.FRONT))
			_add_submenu_option("Center", "Place Flagship at Formation Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.CENTER))
			_add_submenu_option("Rear", "Place Flagship at Rear-Center", func() -> void: _issue_flagship_pos(CommandBus.FlagshipPosition.REAR))


func _add_submenu_option(label_text: String, tip: String, callback: Callable) -> void:
	var btn: Button = Button.new()
	btn.text = label_text
	btn.tooltip_text = tip
	btn.custom_minimum_size = Vector2(92.0, 34.0)
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_filter = Control.MOUSE_FILTER_STOP
	btn.pressed.connect(
		func() -> void:
			callback.call()
			close_all_submenus()
	)
	submenu_row.add_child(btn)


func _position_submenu_above(anchor_btn: Button) -> void:
	if anchor_btn == null or not is_instance_valid(anchor_btn) or not submenu_panel.visible:
		return
	submenu_panel.reset_size()
	var btn_rect: Rect2 = anchor_btn.get_global_rect()
	var sub_w: float = submenu_panel.size.x * submenu_panel.scale.x
	var sub_h: float = submenu_panel.size.y * submenu_panel.scale.y
	var target_x: float = btn_rect.position.x + btn_rect.size.x * 0.5 - sub_w * 0.5
	var target_y: float = btn_rect.position.y - sub_h - 8.0
	var vp_size: Vector2 = root_control.size
	if vp_size.x > 100.0:
		target_x = clampf(target_x, 12.0, vp_size.x - sub_w - 12.0)
	submenu_panel.global_position = Vector2(target_x, maxf(12.0, target_y))


func _issue_formation(f: CommandBus.FormationType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_formation_order(sq.squadron_id, f)


func _issue_interval(i: CommandBus.IntervalType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_interval_order(sq.squadron_id, i)


func _issue_composition(c: CommandBus.CompositionType) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_composition_order(sq.squadron_id, c)


func _issue_flagship_pos(p: CommandBus.FlagshipPosition) -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.get_selected_squadrons():
		CommandBus.issue_flagship_pos_order(sq.squadron_id, p)


func _connect_squadron_signals() -> void:
	if _sector == null:
		return
	for sq: SquadronAnchor in _sector.squadrons:
		if not sq.roster_changed.is_connected(_on_squadron_updated):
			sq.roster_changed.connect(_on_squadron_updated)
		if not sq.state_changed.is_connected(_on_squadron_updated):
			sq.state_changed.connect(_on_squadron_updated)


func _rebuild_unit_cards() -> void:
	for child: Node in unit_cards_container.get_children():
		child.queue_free()
	_card_buttons.clear()

	if _sector == null:
		return

	var shown: int = mini(_sector.squadrons.size(), BattleSector.MAX_SQUADRONS)
	for i: int in range(shown):
		var sq: SquadronAnchor = _sector.squadrons[i]
		var card: Button = Button.new()
		card.name = "UnitCard_%d" % sq.squadron_id
		card.custom_minimum_size = Vector2(82.0, 68.0)
		card.mouse_filter = Control.MOUSE_FILTER_STOP
		card.focus_mode = Control.FOCUS_NONE
		card.tooltip_text = "Click to select %s (Shift+Click for Group; Ctrl+1..0 to bind)" % sq.squadron_name
		card.pressed.connect(_on_unit_card_pressed.bind(sq.squadron_id))
		unit_cards_container.add_child(card)
		_card_buttons[sq.squadron_id] = card


func _refresh_unit_cards() -> void:
	if _sector == null:
		return

	for sq: SquadronAnchor in _sector.squadrons:
		if not _card_buttons.has(sq.squadron_id):
			continue
		var card: Button = _card_buttons[sq.squadron_id] as Button
		if card == null or not is_instance_valid(card):
			continue

		var alive_count: int = sq.get_alive_ship_count()
		var badges: Array[int] = _sector.get_custom_hotkey_badges_for_squadron(sq.squadron_id)
		var badge_str: String = ""
		if not badges.is_empty():
			var parts: Array[String] = []
			for b: int in badges:
				parts.append("[%d]" % (0 if b == 10 else b))
			badge_str = " " + "".join(parts)

		card.text = "%s%s\n%d ships" % [sq.squadron_name, badge_str, alive_count]

		var is_sel: bool = _sector.selected_squadron_ids.has(sq.squadron_id)
		var active_style: StyleBoxFlat = _style_card_selected if is_sel else _style_card_normal
		card.add_theme_stylebox_override("normal", active_style)
		card.add_theme_stylebox_override("hover", active_style)
		card.add_theme_stylebox_override("pressed", active_style)
		card.add_theme_color_override(
			"font_color",
			Color(0.90, 0.99, 1.0, 1.0) if is_sel else Color(0.68, 0.76, 0.85, 1.0)
		)


func _refresh_order_controls() -> void:
	if _sector == null:
		return

	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	var has_sel: bool = not selected.is_empty()

	stop_button.disabled = not has_sel
	formation_button.disabled = not has_sel
	interval_button.disabled = not has_sel
	composition_button.disabled = not has_sel
	flagship_button.disabled = not has_sel
	wait_button.disabled = not has_sel
	pass_button.disabled = not has_sel

	for btn: Button in [
		nudge_up_button,
		nudge_down_button,
		nudge_port_button,
		nudge_stbd_button,
		rot_port_button,
		rot_stbd_button,
	]:
		btn.disabled = not has_sel

	if not has_sel:
		formation_button.text = "FORMATION\n-"
		interval_button.text = "INTERVAL\n-"
		composition_button.text = "COMPOSITION\n-"
		flagship_button.text = "FLAGSHIP\n-"
		rank_label.text = "R-"
		rank_dec_button.disabled = true
		rank_inc_button.disabled = true
		wait_button.text = "WAIT ON"
		pass_button.text = "AVOID"
		return

	var primary: SquadronAnchor = selected[0]
	var form_names: Array[String] = ["LINE", "COLUMN", "WEDGE", "DISPERSED"]
	var int_names: Array[String] = ["CLOSE", "COMPACT", "STANDARD", "LOOSE", "INDEP"]
	var comp_names: Array[String] = ["CAPITAL", "CRUISER", "DD SCRN", "BALANCED", "CITADEL", "BULWARK"]
	var fs_names: Array[String] = ["FRONT", "CENTER", "REAR"]

	formation_button.text = "FORMATION\n%s" % form_names[int(primary.current_formation)]
	interval_button.text = "INTERVAL\n%s" % int_names[int(primary.current_interval)]
	composition_button.text = "COMPOSITION\n%s" % comp_names[int(primary.current_composition)]
	flagship_button.text = "FLAGSHIP\n%s" % fs_names[int(primary.flagship_position)]

	var dispersed_active: bool = (primary.current_formation == CommandBus.FormationType.DISPERSED)
	rank_dec_button.disabled = dispersed_active
	rank_inc_button.disabled = dispersed_active
	rank_label.text = "RANKS\n--" if dispersed_active else "RANKS\nR%d" % primary.rank_count

	if primary.wait_for_stragglers:
		wait_button.text = "WAIT ON"
		wait_button.tooltip_text = "Wait for Stragglers: ON (25% floor, Flagship never ignored)"
		wait_button.add_theme_stylebox_override("normal", _style_active_cyan)
		wait_button.add_theme_stylebox_override("hover", _style_active_cyan)
		wait_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		wait_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
	else:
		wait_button.text = "NO WAIT"
		wait_button.tooltip_text = "Wait for Stragglers: OFF (Squadron ignores stragglers)"
		wait_button.add_theme_stylebox_override("normal", _style_muted_amber)
		wait_button.add_theme_stylebox_override("hover", _style_muted_amber)
		wait_button.add_theme_stylebox_override("pressed", _style_muted_amber)
		wait_button.add_theme_color_override("font_color", Color(1.0, 0.80, 0.35, 1.0))

	if primary.allow_pass_through:
		pass_button.text = "PASS ON"
		pass_button.tooltip_text = "Pass-Through ON: Cut straight through passable obstacles (speed penalized per ObstacleData)"
		pass_button.add_theme_stylebox_override("normal", _style_active_cyan)
		pass_button.add_theme_stylebox_override("hover", _style_active_cyan)
		pass_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		pass_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
	else:
		pass_button.text = "AVOID"
		pass_button.tooltip_text = "Pass-Through OFF: Detour smoothly around obstacles"
		_clear_dynamic_button_override(pass_button)


func _refresh_speed_panel() -> void:
	if _sector == null:
		return

	var selected: Array[SquadronAnchor] = _sector.get_selected_squadrons()
	var has_sel: bool = not selected.is_empty()
	speed_dec_button.disabled = not has_sel
	speed_inc_button.disabled = not has_sel
	lock_facing_button.disabled = not has_sel

	if not has_sel:
		speed_label.text = "--%"
		lock_facing_button.text = "LOCK FACING"
		if lock_status_label != null:
			lock_status_label.visible = false
			lock_status_label.text = ""
		return

	var primary: SquadronAnchor = selected[0]
	speed_label.text = "%d%%" % int(round(primary.speed_limit_ratio * 100.0))

	if primary.lock_facing:
		lock_facing_button.text = "LOCK FACING: ON"
		lock_facing_button.add_theme_stylebox_override("normal", _style_active_cyan)
		lock_facing_button.add_theme_stylebox_override("hover", _style_active_cyan)
		lock_facing_button.add_theme_stylebox_override("pressed", _style_active_cyan)
		lock_facing_button.add_theme_color_override("font_color", Color(0.80, 0.98, 1.0, 1.0))
		if lock_status_label != null:
			lock_status_label.visible = true
			var tgt_name: String = primary.get_lock_target_display_name()
			if tgt_name.is_empty():
				lock_status_label.text = "NO TARGET LOCKED"
				lock_status_label.add_theme_color_override("font_color", Color(1.0, 0.28, 0.28, 1.0))
			else:
				lock_status_label.text = "TARGET: %s" % tgt_name.to_upper()
				lock_status_label.add_theme_color_override("font_color", Color(0.28, 0.96, 1.0, 1.0))
	else:
		lock_facing_button.text = "LOCK FACING"
		_clear_dynamic_button_override(lock_facing_button)
		if lock_status_label != null:
			lock_status_label.visible = false
			lock_status_label.text = ""


func _refresh_time_controls() -> void:
	if time_pause_button == null:
		return
	var cur: float = SimulationClock.current_time_scale
	var is_p: bool = is_equal_approx(cur, SimulationClock.SPEED_PAUSE)
	var is_1x: bool = is_equal_approx(cur, SimulationClock.SPEED_NORMAL)
	var is_3x: bool = is_equal_approx(cur, SimulationClock.SPEED_FAST)

	_apply_time_btn_style(time_pause_button, is_p, _style_muted_amber, Color(1.0, 0.82, 0.35, 1.0))
	_apply_time_btn_style(time_normal_button, is_1x, _style_active_cyan, Color(0.80, 0.98, 1.0, 1.0))
	_apply_time_btn_style(time_fast_button, is_3x, _style_active_cyan, Color(0.80, 0.98, 1.0, 1.0))


func _apply_time_btn_style(btn: Button, active: bool, active_style: StyleBoxFlat, active_color: Color) -> void:
	if active:
		btn.add_theme_stylebox_override("normal", active_style)
		btn.add_theme_stylebox_override("hover", active_style)
		btn.add_theme_stylebox_override("pressed", active_style)
		btn.add_theme_color_override("font_color", active_color)
	else:
		_clear_dynamic_button_override(btn)


func _clear_dynamic_button_override(btn: Button) -> void:
	btn.remove_theme_stylebox_override("normal")
	btn.remove_theme_stylebox_override("hover")
	btn.remove_theme_stylebox_override("pressed")
	btn.remove_theme_color_override("font_color")


func reset_profile_speed_smoothing() -> void:
	_profile_speed_initialized = false
	_profile_speed_timer = 0.0
	_smoothed_profile_speed_kms = 0.0
	_displayed_profile_speed_kms = 0.0


func update_profile_speed_readout(
	raw_speed_px_s: float,
	delta: float,
	force_immediate: bool = false
) -> String:
	var raw_kms: float = TacticalUnits.px_per_sec_to_km_per_sec(raw_speed_px_s)
	if not _profile_speed_initialized or force_immediate:
		_smoothed_profile_speed_kms = raw_kms
		_displayed_profile_speed_kms = 0.0 if raw_kms < 1.0 else raw_kms
		_profile_speed_initialized = true
		_profile_speed_timer = 0.0
	else:
		var alpha: float = clampf(1.0 - exp(-6.0 * maxf(delta, 0.0)), 0.0, 1.0)
		_smoothed_profile_speed_kms = lerpf(_smoothed_profile_speed_kms, raw_kms, alpha)
		_profile_speed_timer += maxf(delta, 0.0)
		if _profile_speed_timer >= PROFILE_SPEED_UPDATE_INTERVAL:
			_profile_speed_timer = 0.0
			if _smoothed_profile_speed_kms < 1.0:
				_displayed_profile_speed_kms = 0.0
			elif absf(_smoothed_profile_speed_kms - _displayed_profile_speed_kms) >= PROFILE_SPEED_DEADBAND_KMS:
				_displayed_profile_speed_kms = _smoothed_profile_speed_kms

	var formatted: String = "AVG SPEED: %.1f km/s" % _displayed_profile_speed_kms
	if profile_speed_label != null:
		profile_speed_label.text = formatted
	return formatted


func _refresh_unit_profile_panel(delta: float = 0.0, force_speed_sync: bool = false) -> void:
	if unit_profile_panel == null or _sector == null:
		return
	var summary: Dictionary = _sector.get_selected_combat_summary()
	var sel_count: int = int(summary["selected_count"])
	if sel_count <= 0:
		unit_profile_panel.visible = false
		reset_profile_speed_smoothing()
		return

	unit_profile_panel.visible = true
	profile_header_label.text = str(summary["header"])
	profile_header_label.add_theme_color_override("font_color", Color(0.32, 0.94, 1.0, 1.0))
	update_profile_speed_readout(float(summary["avg_speed"]), delta, force_speed_sync)

	var counts: Dictionary = summary["ship_counts"]
	var ordered_classes: Array[String] = ["Battleship", "Cruiser", "Destroyer"]
	var lines: Array[String] = []
	for cls_name: String in ordered_classes:
		if counts.has(cls_name) and int(counts[cls_name]) > 0:
			lines.append("%s: %d" % [cls_name, int(counts[cls_name])])
	for cls_key: Variant in counts.keys():
		var k_str: String = str(cls_key)
		if not ordered_classes.has(k_str) and int(counts[cls_key]) > 0:
			lines.append("%s: %d" % [k_str, int(counts[cls_key])])
	profile_roster_label.text = "\n".join(lines) if not lines.is_empty() else "No Ships"


func _on_time_scale_changed(_new_scale: float) -> void:
	_refresh_time_controls()


func _rebuild_config_dropdown() -> void:
	if _sector == null:
		return

	var prev_selected_id: int = -1
	if target_sq_option.selected >= 0 and target_sq_option.selected < target_sq_option.item_count:
		prev_selected_id = target_sq_option.get_item_id(target_sq_option.selected)

	target_sq_option.clear()
	var select_idx: int = 0
	for i: int in range(_sector.squadrons.size()):
		var sq: SquadronAnchor = _sector.squadrons[i]
		target_sq_option.add_item(sq.squadron_name, sq.squadron_id)
		if sq.squadron_id == prev_selected_id:
			select_idx = i

	if target_sq_option.item_count > 0:
		target_sq_option.select(select_idx)
		_sync_roster_spinboxes_for_selected_option()


func _refresh_config_panel_state() -> void:
	if _sector == null:
		return

	var count: int = _sector.squadrons.size()
	sq_count_label.text = "Squadrons: %d / %d" % [count, BattleSector.MAX_SQUADRONS]
	add_sq_button.disabled = count >= BattleSector.MAX_SQUADRONS
	remove_sq_button.disabled = count <= BattleSector.MIN_SQUADRONS

	underpass_scale_slider.set_value_no_signal(_sector.global_underpass_scale)
	underpass_scale_label.text = "%.2fx" % _sector.global_underpass_scale
	straggler_timeout_spin.set_value_no_signal(_sector.global_straggler_timeout)
	same_class_underpass_check.set_pressed_no_signal(_sector.global_allow_same_class_underpass)
	if dummy_patrol_check != null:
		dummy_patrol_check.set_pressed_no_signal(_sector.is_dummy_patrol_enabled())


func _sync_roster_spinboxes_for_selected_option() -> void:
	if _sector == null or target_sq_option.selected < 0:
		return
	var sq_id: int = target_sq_option.get_item_id(target_sq_option.selected)
	var sq: SquadronAnchor = _sector.get_squadron_by_id(sq_id)
	if sq == null:
		return
	var counts: Vector3i = sq.get_class_counts()
	destroyer_spin.set_value_no_signal(counts.x)
	cruiser_spin.set_value_no_signal(counts.y)
	battleship_spin.set_value_no_signal(counts.z)


func _apply_template(d_count: int, c_count: int, b_count: int) -> void:
	destroyer_spin.set_value_no_signal(d_count)
	cruiser_spin.set_value_no_signal(c_count)
	battleship_spin.set_value_no_signal(b_count)
	_on_apply_roster_pressed()


func _update_nav_pivots() -> void:
	if nav_bar_panel != null:
		nav_bar_panel.pivot_offset = Vector2(nav_bar_panel.size.x * 0.5, nav_bar_panel.size.y)
	if arrow_pad_panel != null:
		arrow_pad_panel.pivot_offset = Vector2(arrow_pad_panel.size.x * 0.5, arrow_pad_panel.size.y)
	if speed_panel != null:
		speed_panel.pivot_offset = Vector2(0.0, speed_panel.size.y)
	if unit_profile_panel != null:
		unit_profile_panel.pivot_offset = Vector2(unit_profile_panel.size.x, unit_profile_panel.size.y)


func _enforce_no_focus_recursive(node: Node) -> void:
	if node is BaseButton:
		var b: BaseButton = node as BaseButton
		b.focus_mode = Control.FOCUS_NONE
	for child: Node in node.get_children():
		_enforce_no_focus_recursive(child)


func _on_unit_card_pressed(squadron_id: int) -> void:
	click_unit_card(squadron_id, Input.is_key_pressed(KEY_SHIFT))


func _on_selection_changed(_selected_ids: Array[int]) -> void:
	reset_profile_speed_smoothing()
	refresh_all()


func _on_hotkeys_changed() -> void:
	_refresh_unit_cards()


func _on_squadron_updated(_squadron_id: int) -> void:
	refresh_all()
	_sync_roster_spinboxes_for_selected_option()


func _on_squadrons_changed() -> void:
	_connect_squadron_signals()
	_rebuild_unit_cards()
	_rebuild_config_dropdown()
	refresh_all()


func _on_config_toggle_pressed() -> void:
	config_panel.visible = not config_panel.visible
	config_toggle_button.text = "Config [^]" if config_panel.visible else "Config [v]"


func _on_fleet_setup_popup_pressed() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.open_fleet_setup_popup(false)


func _on_reset_default_pressed() -> void:
	close_all_submenus()
	if _sector != null:
		_sector.reset_to_default_squadrons()


func _on_add_sq_pressed() -> void:
	if _sector != null:
		_sector.add_sandbox_squadron(6, 0, 0)


func _on_remove_sq_pressed() -> void:
	if _sector != null:
		_sector.remove_sandbox_squadron()


func _on_target_sq_selected(_index: int) -> void:
	_sync_roster_spinboxes_for_selected_option()


func _on_apply_roster_pressed() -> void:
	if _sector == null or target_sq_option.selected < 0:
		return
	var sq_id: int = target_sq_option.get_item_id(target_sq_option.selected)
	_sector.apply_squadron_roster(
		sq_id,
		int(destroyer_spin.value),
		int(cruiser_spin.value),
		int(battleship_spin.value)
	)


func _on_underpass_scale_changed(value: float) -> void:
	underpass_scale_label.text = "%.2fx" % value
	if _sector != null:
		_sector.set_global_underpass_scale(value)


func _on_straggler_timeout_changed(value: float) -> void:
	if _sector != null:
		_sector.set_global_straggler_timeout(value)


func _on_same_class_underpass_toggled(toggled_on: bool) -> void:
	if _sector != null:
		_sector.set_global_same_class_underpass(toggled_on)


func _on_dummy_patrol_toggled(toggled_on: bool) -> void:
	if _sector != null:
		_sector.set_dummy_patrol_enabled(toggled_on)


func _build_styles() -> void:
	# Dynamic highlight state overrides only; base PanelContainer/Button/Label/Input styles
	# come directly from res://assets/themes/tactical_ui_theme.tres for Theme Editor customization.
	_style_card_normal = StyleBoxFlat.new()
	_style_card_normal.bg_color = Color(0.08, 0.12, 0.18, 0.92)
	_style_card_normal.border_color = Color(0.24, 0.34, 0.46, 0.85)
	_style_card_normal.set_border_width_all(2)
	_style_card_normal.set_corner_radius_all(4)

	_style_card_selected = StyleBoxFlat.new()
	_style_card_selected.bg_color = Color(0.08, 0.22, 0.32, 0.98)
	_style_card_selected.border_color = Color(0.0, 0.94, 1.0, 1.0)
	_style_card_selected.set_border_width_all(3)
	_style_card_selected.set_corner_radius_all(4)

	_style_active_cyan = StyleBoxFlat.new()
	_style_active_cyan.bg_color = Color(0.06, 0.24, 0.32, 0.96)
	_style_active_cyan.border_color = Color(0.0, 0.92, 1.0, 1.0)
	_style_active_cyan.set_border_width_all(2)
	_style_active_cyan.set_corner_radius_all(4)

	_style_muted_amber = StyleBoxFlat.new()
	_style_muted_amber.bg_color = Color(0.24, 0.17, 0.08, 0.94)
	_style_muted_amber.border_color = Color(0.95, 0.68, 0.22, 0.92)
	_style_muted_amber.set_border_width_all(2)
	_style_muted_amber.set_corner_radius_all(4)

	_style_stop_red = StyleBoxFlat.new()
	_style_stop_red.bg_color = Color(0.30, 0.10, 0.12, 0.96)
	_style_stop_red.border_color = Color(0.95, 0.35, 0.35, 0.95)
	_style_stop_red.set_border_width_all(2)
	_style_stop_red.set_corner_radius_all(4)


func _apply_panel_and_button_styles() -> void:
	# Base panel and button visuals inherit from tactical_ui_theme.tres.
	# Apply only the semantic Red accent for STOP.
	stop_button.add_theme_stylebox_override("normal", _style_stop_red)
	stop_button.add_theme_stylebox_override("hover", _style_stop_red)
	stop_button.add_theme_stylebox_override("pressed", _style_stop_red)
	stop_button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86, 1.0))
