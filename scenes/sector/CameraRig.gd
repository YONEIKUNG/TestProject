class_name CameraRig
extends Camera2D

## Smooth top-down tactical camera with zoom-scaled WASD panning
## and mouse-wheel zooming.

@export var pan_speed: float = 700.0
@export var zoom_factor: float = 1.15
@export var min_zoom: float = 0.25
@export var max_zoom: float = 1.8
@export var pan_smoothing: float = 12.0
@export var zoom_smoothing: float = 12.0

var _target_position: Vector2 = Vector2.ZERO
var _target_zoom: float = 1.0


func _ready() -> void:
	_target_position = global_position
	_target_zoom = clampf(zoom.x, min_zoom, max_zoom)
	zoom = Vector2(_target_zoom, _target_zoom)


func focus_world_position(world_pos: Vector2) -> void:
	_target_position = world_pos


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("zoom_in"):
		_target_zoom = clampf(_target_zoom * zoom_factor, min_zoom, max_zoom)
	elif event.is_action_pressed("zoom_out"):
		_target_zoom = clampf(_target_zoom / zoom_factor, min_zoom, max_zoom)


func _process(delta: float) -> void:
	var input_dir: Vector2 = Input.get_vector("cam_left", "cam_right", "cam_up", "cam_down")
	if input_dir != Vector2.ZERO:
		var zoom_scale: float = 1.0 / maxf(zoom.x, min_zoom)
		_target_position += input_dir * pan_speed * zoom_scale * delta

	var pan_weight: float = 1.0 - exp(-pan_smoothing * delta)
	global_position = global_position.lerp(_target_position, pan_weight)

	var zoom_weight: float = 1.0 - exp(-zoom_smoothing * delta)
	var smoothed_zoom: float = lerpf(zoom.x, _target_zoom, zoom_weight)
	zoom = Vector2(smoothed_zoom, smoothed_zoom)
