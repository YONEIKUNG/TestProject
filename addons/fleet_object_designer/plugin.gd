@tool
extends EditorPlugin

## Fleet Object Designer EditorPlugin:
## Mounts the modular ObjectDesignerDock into Godot's left dock area so users can create,
## duplicate, save, delete, and factory-reset ShipData & ObstacleData resources directly
## using Godot's native Inspector (with full ## tooltips and live km/s previews).

const DOCK_SCENE: PackedScene = preload("res://addons/fleet_object_designer/object_designer_dock.tscn")

var _dock: ObjectDesignerDock = null


func _enter_tree() -> void:
	_dock = DOCK_SCENE.instantiate() as ObjectDesignerDock
	if _dock == null:
		return
	_dock.edit_resource_callback = _edit_resource_in_inspector
	_dock.filesystem_scan_callback = _scan_filesystem
	add_control_to_dock(DOCK_SLOT_LEFT_BR, _dock)


func _exit_tree() -> void:
	if _dock != null and is_instance_valid(_dock):
		remove_control_from_docks(_dock)
		_dock.queue_free()
		_dock = null


func _edit_resource_in_inspector(res: Resource) -> void:
	if res != null:
		EditorInterface.edit_resource(res)


func _scan_filesystem() -> void:
	var fs: EditorFileSystem = EditorInterface.get_resource_filesystem()
	if fs != null:
		fs.scan()
