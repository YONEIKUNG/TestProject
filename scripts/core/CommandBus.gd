extends Node

## Central command dispatcher for all player tactical orders.
## Keeps input and HUD strictly decoupled from simulation nodes and prepares
## for Host-Authoritative Co-op RPC routing in Milestone 4.

## Multi-instance Co-op routing hook (0 = default local sector battle instance).
var active_battle_id: int = 0

enum FormationType {
	LINE,
	COLUMN,
	WEDGE,
	DISPERSED,
}

enum IntervalType {
	CLOSE,
	COMPACT,
	STANDARD,
	LOOSE,
	INDEPENDENT,
}

enum CompositionType {
	CAPITAL_LEAD,
	CRUISER_LEAD,
	DESTROYER_SCREEN,
	BALANCED,
	CITADEL,
	BULWARK,
}

enum FlagshipPosition {
	FRONT,
	CENTER,
	REAR,
}

signal squadron_move_ordered(squadron_id: int, target_position: Vector2, target_facing: float, queue_order: bool)
signal squadron_formation_ordered(squadron_id: int, formation: FormationType)
signal squadron_rank_ordered(squadron_id: int, rank_delta: int)
signal squadron_interval_ordered(squadron_id: int, interval: IntervalType)
signal squadron_composition_ordered(squadron_id: int, composition: CompositionType)
signal squadron_wait_toggle_ordered(squadron_id: int, wait_enabled: bool)
signal squadron_pass_through_ordered(squadron_id: int, allow_pass_through: bool)
signal squadron_flagship_pos_ordered(squadron_id: int, pos_mode: FlagshipPosition)
signal squadron_speed_limit_ordered(squadron_id: int, speed_ratio: float)
signal squadron_lock_facing_ordered(squadron_id: int, locked: bool)
signal squadron_lock_target_ordered(squadron_id: int, target_node: Node2D)
signal squadron_stop_ordered(squadron_id: int)
signal squadron_nudge_ordered(squadron_id: int, world_delta: Vector2)
signal squadron_rotate_ordered(squadron_id: int, angle_delta_rad: float)
signal group_move_ordered(squadron_ids: Array[int], target_pos: Vector2, target_facing: float, queue_order: bool, preserve_layout: bool)
signal group_unified_formation_ordered(squadron_ids: Array[int], formation: FormationType)
signal wing_order_issued(wing_instance_ids: Array[int], order_type: int, target_pos: Vector2, target_node: Node2D)


func issue_move_order(
	squadron_id: int,
	target_position: Vector2,
	target_facing: float,
	queue_order: bool = false
) -> void:
	squadron_move_ordered.emit(squadron_id, target_position, target_facing, queue_order)


func issue_formation_order(squadron_id: int, formation: FormationType) -> void:
	squadron_formation_ordered.emit(squadron_id, formation)


func issue_rank_order(squadron_id: int, rank_delta: int) -> void:
	squadron_rank_ordered.emit(squadron_id, rank_delta)


func issue_interval_order(squadron_id: int, interval: IntervalType) -> void:
	squadron_interval_ordered.emit(squadron_id, interval)


func issue_composition_order(squadron_id: int, composition: CompositionType) -> void:
	squadron_composition_ordered.emit(squadron_id, composition)


func issue_wait_toggle_order(squadron_id: int, wait_enabled: bool) -> void:
	squadron_wait_toggle_ordered.emit(squadron_id, wait_enabled)


func issue_pass_through_order(squadron_id: int, allow_pass_through: bool) -> void:
	squadron_pass_through_ordered.emit(squadron_id, allow_pass_through)


func issue_flagship_pos_order(squadron_id: int, pos_mode: FlagshipPosition) -> void:
	squadron_flagship_pos_ordered.emit(squadron_id, pos_mode)


func issue_speed_limit_order(squadron_id: int, speed_ratio: float) -> void:
	squadron_speed_limit_ordered.emit(squadron_id, speed_ratio)


func issue_lock_facing_order(squadron_id: int, locked: bool) -> void:
	squadron_lock_facing_ordered.emit(squadron_id, locked)


func issue_lock_target_order(squadron_id: int, target_node: Node2D) -> void:
	squadron_lock_target_ordered.emit(squadron_id, target_node)


func issue_stop_order(squadron_id: int) -> void:
	squadron_stop_ordered.emit(squadron_id)


func issue_nudge_order(squadron_id: int, world_delta: Vector2) -> void:
	squadron_nudge_ordered.emit(squadron_id, world_delta)


func issue_rotate_order(squadron_id: int, angle_delta_rad: float) -> void:
	squadron_rotate_ordered.emit(squadron_id, angle_delta_rad)


func issue_group_move_order(
	squadron_ids: Array[int],
	target_pos: Vector2,
	target_facing: float,
	queue_order: bool = false,
	preserve_layout: bool = false
) -> void:
	group_move_ordered.emit(squadron_ids, target_pos, target_facing, queue_order, preserve_layout)


func issue_group_unified_formation_order(
	squadron_ids: Array[int],
	formation: FormationType
) -> void:
	group_unified_formation_ordered.emit(squadron_ids, formation)


func issue_wing_order(
	wing_instance_ids: Array[int],
	order_type: int,
	target_pos: Vector2 = Vector2.ZERO,
	target_node: Node2D = null
) -> void:
	wing_order_issued.emit(wing_instance_ids, order_type, target_pos, target_node)
