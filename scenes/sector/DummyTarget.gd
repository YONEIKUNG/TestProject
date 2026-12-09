class_name DummyTarget
extends Node2D

## Lightweight hollow-circle target marker for Lock Facing target-tracking verification.
## Registered in group "lockable_targets". Optional slow circular orbit when patrol_enabled == true.

@export var display_name: String = "DUMMY"
@export var radius: float = 34.0
@export var hit_radius: float = 42.0
@export var patrol_enabled: bool = false:
	set(value):
		patrol_enabled = value
@export var patrol_radius: float = 130.0
@export var patrol_angular_speed: float = 0.45

var _home_position: Vector2 = Vector2.ZERO
var _patrol_angle: float = 0.0
var _current_patrol_radius: float = 0.0


func _ready() -> void:
	add_to_group("lockable_targets")
	_home_position = global_position
	queue_redraw()


func _physics_process(delta: float) -> void:
	var sim_delta: float = SimulationClock.get_sim_delta(delta)
	if sim_delta <= 0.0:
		return
	var target_r: float = patrol_radius if patrol_enabled else 0.0
	if patrol_enabled or _current_patrol_radius > 0.05:
		_current_patrol_radius = move_toward(_current_patrol_radius, target_r, 95.0 * sim_delta)
		if patrol_enabled:
			_patrol_angle = wrapf(_patrol_angle + patrol_angular_speed * sim_delta, -PI, PI)
		global_position = _home_position + Vector2(cos(_patrol_angle), sin(_patrol_angle)) * _current_patrol_radius


func set_patrol_enabled(enabled: bool) -> void:
	patrol_enabled = enabled


func reset_to_home() -> void:
	patrol_enabled = false
	_current_patrol_radius = 0.0
	_patrol_angle = 0.0
	global_position = _home_position


func is_point_inside(world_pos: Vector2) -> bool:
	return global_position.distance_to(world_pos) <= hit_radius


func _draw() -> void:
	var outer_col: Color = Color(1.0, 0.80, 0.34, 0.92)
	var inner_col: Color = Color(1.0, 0.94, 0.82, 0.34)
	var cross_col: Color = Color(1.0, 0.84, 0.45, 0.72)

	# Crisp hollow circle outline (no opaque fill).
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 48, outer_col, 2.4, true)
	draw_arc(Vector2.ZERO, maxf(radius - 5.0, 4.0), 0.0, TAU, 36, inner_col, 1.0, true)

	# Subtle center crosshair with small central gap.
	draw_line(Vector2(-11.0, 0.0), Vector2(-3.5, 0.0), cross_col, 1.4, true)
	draw_line(Vector2(3.5, 0.0), Vector2(11.0, 0.0), cross_col, 1.4, true)
	draw_line(Vector2(0.0, -11.0), Vector2(0.0, -3.5), cross_col, 1.4, true)
	draw_line(Vector2(0.0, 3.5), Vector2(0.0, 11.0), cross_col, 1.4, true)

	var font: Font = ThemeDB.fallback_font
	if font != null:
		var text_size: Vector2 = font.get_string_size(display_name, HORIZONTAL_ALIGNMENT_CENTER, -1, 13)
		var label_pos: Vector2 = Vector2(-text_size.x * 0.5, radius + 16.0)
		draw_string(font, label_pos, display_name, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1.0, 0.88, 0.62, 0.92))
