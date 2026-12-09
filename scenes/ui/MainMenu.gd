class_name MainMenu
extends CanvasLayer

## Milestone 1.7e ESC Main Menu & Temporary Session-Only Keybinding Panel:
## - Layer 20 (above TacticalHUD), MOUSE_FILTER_STOP dim backdrop blocking map input while open.
## - Opening saves pre-menu pause state, pauses SimulationClock, and closes open HUD submenus.
## - Closing (ESC or Resume) restores pre-menu SimulationClock speed (1x/3x) unless already paused.
## - Temporary Keybinding Panel captures default InputMap events in memory on startup (NO user:// save)
##   and provides live rebinding + 1-click Default reset.

signal menu_toggled(is_open: bool)
signal keybinding_changed(action_name: String)

static var REBINDABLE_ACTIONS: Array[Dictionary] = [
	{"action": "cam_up", "label": "Camera Up"},
	{"action": "cam_down", "label": "Camera Down"},
	{"action": "cam_left", "label": "Camera Left"},
	{"action": "cam_right", "label": "Camera Right"},
	{"action": "tactical_overlay_hold", "label": "Tactical Overlay"},
	{"action": "toggle_pause", "label": "Pause / Resume"},
	{"action": "stop_selected", "label": "Stop Selected"},
	{"action": "focus_selected", "label": "Focus Camera on Selected"},
	{"action": "toggle_lock_facing", "label": "Toggle Lock Facing"},
	{"action": "formation_rank_inc", "label": "Increase Ranks"},
	{"action": "formation_rank_dec", "label": "Decrease Ranks"},
]

@onready var root_control: Control = $RootControl
@onready var main_vbox: VBoxContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox
@onready var resume_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/ResumeButton
@onready var keybinding_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/KeybindingButton
@onready var exit_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/MainVBox/ExitButton

@onready var keybinding_vbox: VBoxContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox
@onready var keybind_grid: GridContainer = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindGrid
@onready var default_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter/DefaultButton
@onready var back_button: Button = $RootControl/CenterBox/MenuPanel/MenuMargin/KeybindingVBox/KeybindFooter/BackButton

var _tactical_hud: TacticalHUD = null
var _fleet_setup_popup: FleetSetupPopup = null
var _is_open: bool = false
var _was_paused_before_menu: bool = false
var _pre_menu_time_scale: float = SimulationClock.SPEED_NORMAL
var _listening_action: String = ""
var _default_bindings: Dictionary = {} # String action_name -> Array[InputEvent]
var _action_buttons: Dictionary = {} # String action_name -> Button


func _ready() -> void:
	_capture_default_bindings()
	_build_keybinding_rows()

	resume_button.pressed.connect(click_resume)
	keybinding_button.pressed.connect(show_keybinding_panel)
	exit_button.pressed.connect(click_exit)
	default_button.pressed.connect(reset_to_default_bindings)
	back_button.pressed.connect(show_main_panel)

	_enforce_no_focus_recursive(root_control)
	root_control.visible = false
	main_vbox.visible = true
	keybinding_vbox.visible = false
	_is_open = false


func setup(hud: TacticalHUD, fleet_popup: FleetSetupPopup = null) -> void:
	_tactical_hud = hud
	_fleet_setup_popup = fleet_popup


func is_menu_open() -> bool:
	return _is_open


func is_listening_for_key() -> bool:
	return not _listening_action.is_empty()


func _input(event: InputEvent) -> void:
	if _fleet_setup_popup != null and _fleet_setup_popup.is_popup_open():
		return
	if _is_open and not _listening_action.is_empty():
		if event is InputEventKey:
			var key_ev: InputEventKey = event as InputEventKey
			if key_ev.pressed and not key_ev.echo:
				if key_ev.keycode == KEY_ESCAPE or key_ev.physical_keycode == KEY_ESCAPE:
					_cancel_key_listening()
				else:
					var resolved_code: Key = key_ev.keycode if key_ev.keycode != KEY_NONE else key_ev.physical_keycode
					rebind_action_to_keycode(_listening_action, resolved_code)
					_listening_action = ""
					_refresh_keybinding_labels()
				get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("toggle_main_menu"):
		if _is_open:
			close_menu()
		else:
			open_menu()
		get_viewport().set_input_as_handled()


func open_menu() -> void:
	if _is_open:
		return
	_was_paused_before_menu = SimulationClock.is_paused()
	_pre_menu_time_scale = SimulationClock.current_time_scale
	if not _was_paused_before_menu:
		SimulationClock.set_time_scale(SimulationClock.SPEED_PAUSE)
	if _tactical_hud != null:
		_tactical_hud.close_all_submenus()
		_tactical_hud.close_air_wing_panel()

	_is_open = true
	_listening_action = ""
	root_control.visible = true
	show_main_panel()
	menu_toggled.emit(true)


func close_menu() -> void:
	if not _is_open:
		return
	_listening_action = ""
	_is_open = false
	root_control.visible = false
	if not _was_paused_before_menu:
		var restore_scale: float = (
			_pre_menu_time_scale
			if _pre_menu_time_scale > 0.0001
			else SimulationClock.SPEED_NORMAL
		)
		SimulationClock.set_time_scale(restore_scale)
	menu_toggled.emit(false)


func click_resume() -> void:
	close_menu()


func click_exit() -> void:
	get_tree().quit()


func show_main_panel() -> void:
	_cancel_key_listening()
	main_vbox.visible = true
	keybinding_vbox.visible = false


func show_keybinding_panel() -> void:
	_cancel_key_listening()
	main_vbox.visible = false
	keybinding_vbox.visible = true
	_refresh_keybinding_labels()


func begin_key_listening(action_name: String) -> void:
	_listening_action = action_name
	_refresh_keybinding_labels()


func _cancel_key_listening() -> void:
	if not _listening_action.is_empty():
		_listening_action = ""
		_refresh_keybinding_labels()


func rebind_action_to_keycode(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name) or keycode == KEY_NONE:
		return
	InputMap.action_erase_events(action_name)
	var new_ev: InputEventKey = InputEventKey.new()
	new_ev.keycode = keycode
	new_ev.physical_keycode = keycode
	InputMap.action_add_event(action_name, new_ev)
	_refresh_keybinding_labels()
	keybinding_changed.emit(action_name)


func reset_to_default_bindings() -> void:
	_cancel_key_listening()
	for action_key: Variant in _default_bindings.keys():
		var action_name: String = str(action_key)
		if not InputMap.has_action(action_name):
			continue
		InputMap.action_erase_events(action_name)
		var defaults: Array = _default_bindings[action_key] as Array
		for item: Variant in defaults:
			var ev: InputEvent = item as InputEvent
			if ev != null:
				InputMap.action_add_event(action_name, ev.duplicate())
		keybinding_changed.emit(action_name)
	_refresh_keybinding_labels()


func get_action_binding_text(action_name: String) -> String:
	if not InputMap.has_action(action_name):
		return "Unbound"
	var events: Array[InputEvent] = InputMap.action_get_events(action_name)
	if events.is_empty():
		return "Unbound"
	var ev: InputEvent = events[0]
	if ev is InputEventKey:
		var kev: InputEventKey = ev as InputEventKey
		var code: Key = kev.keycode if kev.keycode != KEY_NONE else kev.physical_keycode
		return OS.get_keycode_string(code)
	return ev.as_text()


func _capture_default_bindings() -> void:
	_default_bindings.clear()
	for spec: Dictionary in REBINDABLE_ACTIONS:
		var action_name: String = str(spec["action"])
		if not InputMap.has_action(action_name):
			continue
		var copies: Array[InputEvent] = []
		for ev: InputEvent in InputMap.action_get_events(action_name):
			if ev != null:
				copies.append(ev.duplicate())
		_default_bindings[action_name] = copies


func _build_keybinding_rows() -> void:
	for child: Node in keybind_grid.get_children():
		child.queue_free()
	_action_buttons.clear()

	for spec: Dictionary in REBINDABLE_ACTIONS:
		var action_name: String = str(spec["action"])
		var nice_label: String = str(spec["label"])

		var lbl: Label = Label.new()
		lbl.text = nice_label
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		keybind_grid.add_child(lbl)

		var btn: Button = Button.new()
		btn.custom_minimum_size = Vector2(148.0, 32.0)
		btn.focus_mode = Control.FOCUS_NONE
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		btn.text = get_action_binding_text(action_name)
		btn.pressed.connect(begin_key_listening.bind(action_name))
		keybind_grid.add_child(btn)
		_action_buttons[action_name] = btn


func _refresh_keybinding_labels() -> void:
	for action_key: Variant in _action_buttons.keys():
		var action_name: String = str(action_key)
		var btn: Button = _action_buttons[action_key] as Button
		if btn == null or not is_instance_valid(btn):
			continue
		if _listening_action == action_name:
			btn.text = "Press any key..."
		else:
			btn.text = get_action_binding_text(action_name)


func _enforce_no_focus_recursive(node: Node) -> void:
	if node is BaseButton:
		(node as BaseButton).focus_mode = Control.FOCUS_NONE
	for child: Node in node.get_children():
		_enforce_no_focus_recursive(child)
