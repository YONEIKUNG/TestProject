@tool
class_name ObjectDesignerDock
extends Control

## Modular Editor Dock built directly from DesignerCategorySpec entries.
## Active tabs (Ships, Obstacles) list [DEFAULT] and [CUSTOM] resources and open any
## selected item straight in Godot's native Inspector so ## tooltips, sliders, color pickers,
## and sprite pickers work natively with zero custom form duplication.

@onready var category_tabs: TabContainer = $Margin/MainVBox/CategoryTabs
@onready var status_label: Label = $Margin/MainVBox/StatusLabel

var edit_resource_callback: Callable = Callable()
var filesystem_scan_callback: Callable = Callable()

var _categories: Array[DesignerCategorySpec] = []
var _tab_states: Dictionary = {} # String category_id -> Dictionary of UI controls & cached items


func _ready() -> void:
	rebuild_tabs()


func rebuild_tabs() -> void:
	if category_tabs == null:
		return
	for child: Node in category_tabs.get_children():
		child.queue_free()
	_tab_states.clear()

	_categories = DesignerCategorySpec.build_default_categories()
	for spec: DesignerCategorySpec in _categories:
		if spec.is_implemented:
			_build_active_category_tab(spec)
		else:
			_build_placeholder_category_tab(spec)


func refresh_all_categories() -> void:
	for spec: DesignerCategorySpec in _categories:
		if spec.is_implemented:
			refresh_category(spec.category_id)


func refresh_category(category_id: String, select_path: String = "") -> void:
	if not _tab_states.has(category_id):
		return
	var state: Dictionary = _tab_states[category_id]
	var spec: DesignerCategorySpec = state["spec"] as DesignerCategorySpec
	var list_ctrl: ItemList = state["item_list"] as ItemList
	var items: Array[Dictionary] = spec.list_items()
	state["items"] = items

	list_ctrl.clear()
	var idx_to_select: int = -1
	for i: int in range(items.size()):
		var item: Dictionary = items[i]
		var prefix: String = "[DEFAULT] " if bool(item["is_default"]) else "[CUSTOM]  "
		list_ctrl.add_item(prefix + str(item["label"]))
		list_ctrl.set_item_tooltip(i, str(item["path"]))
		if not select_path.is_empty() and str(item["path"]) == select_path:
			idx_to_select = i

	if idx_to_select >= 0:
		list_ctrl.select(idx_to_select)
		_on_item_selected(idx_to_select, category_id, false)
	elif items.size() > 0:
		list_ctrl.select(0)
		_update_button_states(category_id)
	else:
		_update_button_states(category_id)


func _build_active_category_tab(spec: DesignerCategorySpec) -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = spec.display_name
	root.add_theme_constant_override("separation", 6)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = spec.description
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(desc_lbl)

	var row1: HBoxContainer = HBoxContainer.new()
	row1.add_theme_constant_override("separation", 4)
	root.add_child(row1)

	var new_btn: Button = Button.new()
	new_btn.text = "+ New Custom %s" % spec.resource_class_label
	new_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	new_btn.pressed.connect(_on_new_pressed.bind(spec.category_id))
	row1.add_child(new_btn)

	var dup_btn: Button = Button.new()
	dup_btn.text = "Duplicate Selected"
	dup_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dup_btn.pressed.connect(_on_duplicate_pressed.bind(spec.category_id))
	row1.add_child(dup_btn)

	var row2: HBoxContainer = HBoxContainer.new()
	row2.add_theme_constant_override("separation", 4)
	root.add_child(row2)

	var save_btn: Button = Button.new()
	save_btn.text = "Save Selected"
	save_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	save_btn.pressed.connect(_on_save_pressed.bind(spec.category_id))
	row2.add_child(save_btn)

	var del_btn: Button = Button.new()
	del_btn.text = "Delete Custom"
	del_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	del_btn.pressed.connect(_on_delete_pressed.bind(spec.category_id))
	row2.add_child(del_btn)

	var row3: HBoxContainer = HBoxContainer.new()
	row3.add_theme_constant_override("separation", 4)
	root.add_child(row3)

	var reset_btn: Button = Button.new()
	reset_btn.text = "Reset Default %s" % spec.resource_class_label
	reset_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_btn.pressed.connect(_on_reset_default_pressed.bind(spec.category_id))
	row3.add_child(reset_btn)

	var refresh_btn: Button = Button.new()
	refresh_btn.text = "Refresh"
	refresh_btn.pressed.connect(refresh_category.bind(spec.category_id, ""))
	row3.add_child(refresh_btn)

	var item_list: ItemList = ItemList.new()
	item_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	item_list.custom_minimum_size = Vector2(0.0, 160.0)
	item_list.item_selected.connect(
		func(idx: int) -> void:
			_on_item_selected(idx, spec.category_id, true)
	)
	root.add_child(item_list)

	category_tabs.add_child(root)
	_tab_states[spec.category_id] = {
		"spec": spec,
		"item_list": item_list,
		"dup_btn": dup_btn,
		"save_btn": save_btn,
		"del_btn": del_btn,
		"reset_btn": reset_btn,
		"items": [],
	}
	refresh_category(spec.category_id)


func _build_placeholder_category_tab(spec: DesignerCategorySpec) -> void:
	var root: VBoxContainer = VBoxContainer.new()
	root.name = spec.display_name
	root.add_theme_constant_override("separation", 10)

	var title_lbl: Label = Label.new()
	title_lbl.text = "Template Ready — Planned for %s" % spec.planned_milestone
	root.add_child(title_lbl)

	var desc_lbl: Label = Label.new()
	desc_lbl.text = spec.description
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(desc_lbl)

	var hint_lbl: Label = Label.new()
	hint_lbl.text = "Extension pattern: register an active DesignerCategorySpec in addons/fleet_object_designer/designer_category_spec.gd."
	hint_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	root.add_child(hint_lbl)

	category_tabs.add_child(root)


func _get_selected_item(category_id: String) -> Dictionary:
	if not _tab_states.has(category_id):
		return {}
	var state: Dictionary = _tab_states[category_id]
	var list_ctrl: ItemList = state["item_list"] as ItemList
	var items: Array = state["items"] as Array
	var sel: PackedInt32Array = list_ctrl.get_selected_items()
	if sel.is_empty():
		return {}
	var idx: int = sel[0]
	if idx < 0 or idx >= items.size():
		return {}
	return items[idx] as Dictionary


func _update_button_states(category_id: String) -> void:
	if not _tab_states.has(category_id):
		return
	var state: Dictionary = _tab_states[category_id]
	var item: Dictionary = _get_selected_item(category_id)
	var has_item: bool = not item.is_empty()
	var is_def: bool = bool(item.get("is_default", false))

	(state["dup_btn"] as Button).disabled = not has_item
	(state["save_btn"] as Button).disabled = not has_item
	(state["del_btn"] as Button).disabled = (not has_item) or is_def
	(state["reset_btn"] as Button).disabled = (not has_item) or (not is_def)


func _on_item_selected(_idx: int, category_id: String, open_in_inspector: bool) -> void:
	_update_button_states(category_id)
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var res: Resource = item["resource"] as Resource
	if open_in_inspector and res != null and edit_resource_callback.is_valid():
		edit_resource_callback.call(res)
		_set_status("Inspecting %s" % str(item["path"]))


func _on_new_pressed(category_id: String) -> void:
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.create_new_custom_resource()
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(result["path"]))
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _on_duplicate_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.duplicate_resource(str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(result["path"]))
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _on_save_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.save_resource(item["resource"] as Resource, str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, str(item["path"]))


func _on_delete_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var result: Dictionary = spec.delete_custom_resource(str(item["path"]))
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id)


func _on_reset_default_pressed(category_id: String) -> void:
	var item: Dictionary = _get_selected_item(category_id)
	if item.is_empty():
		return
	var spec: DesignerCategorySpec = _tab_states[category_id]["spec"] as DesignerCategorySpec
	var path: String = str(item["path"])
	var result: Dictionary = spec.reset_default_resource(path)
	_set_status(str(result["message"]))
	if bool(result["ok"]):
		_trigger_filesystem_scan()
		refresh_category(category_id, path)
		var res: Resource = result["resource"] as Resource
		if res != null and edit_resource_callback.is_valid():
			edit_resource_callback.call(res)


func _trigger_filesystem_scan() -> void:
	if filesystem_scan_callback.is_valid():
		filesystem_scan_callback.call()


func _set_status(msg: String) -> void:
	if status_label != null:
		status_label.text = msg
