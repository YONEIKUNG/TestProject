class_name FleetSetupPopup
extends CanvasLayer

## Milestone 1.7e-hotfix F5 Pre-Battle Fleet Setup Popup:
## - Layer 25 (above TacticalHUD and MainMenu), full-screen dim backdrop blocking map & ESC input.
## - Opens automatically on F5 (skipped when running --headless so tests remain non-blocking),
##   pausing SimulationClock until the player configures 1-10 temporary Squadrons and clicks Confirm.
## - Starts at 1 Squadron by default, with 1-click "Load Default (3 SQ)" and "Refresh Ships"
##   auto-discovering both built-in and custom ShipData (.tres) files from ShipDataRegistry.

signal setup_confirmed(specs: Array[Dictionary])
signal popup_toggled(is_open: bool)

const MIN_SQUADRONS: int = 1
const MAX_SQUADRONS: int = 10
const DEFAULT_QTY_TEXT: String = "6"

@onready var root_control: Control = $RootControl
@onready var sq_dec_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqDecButton
@onready var sq_count_label: Label = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqCountLabel
@onready var sq_inc_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/SqIncButton
@onready var load_default_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/LoadDefaultButton
@onready var refresh_ships_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/HeaderBar/RefreshShipsButton
@onready var cards_row: HBoxContainer = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/CardsScroll/CardsRow
@onready var exit_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar/ExitButton
@onready var confirm_button: Button = $RootControl/CenterBox/PopupPanel/PopupMargin/PopupVBox/ActionBar/ConfirmButton

var _sector: BattleSector = null
var _tactical_hud: TacticalHUD = null
var _is_open: bool = false
var _available_ships: Array[ShipData] = []
var _card_models: Array[Dictionary] = [] # { "name": String, "rows": Array[{ "ship_index": int, "qty_text": String }] }
var _card_ui_refs: Array[Dictionary] = [] # { "panel": PanelContainer, "name_edit": LineEdit, "total_label": Label, "row_options": Array[OptionButton], "row_qty_edits": Array[LineEdit] }

var _style_card: StyleBoxFlat = null
var _style_confirm: StyleBoxFlat = null
var _style_exit: StyleBoxFlat = null


func _ready() -> void:
	_build_accent_styles()
	confirm_button.add_theme_stylebox_override("normal", _style_confirm)
	confirm_button.add_theme_stylebox_override("hover", _style_confirm)
	confirm_button.add_theme_stylebox_override("pressed", _style_confirm)
	confirm_button.add_theme_color_override("font_color", Color(0.84, 0.99, 1.0, 1.0))

	exit_button.add_theme_stylebox_override("normal", _style_exit)
	exit_button.add_theme_stylebox_override("hover", _style_exit)
	exit_button.add_theme_stylebox_override("pressed", _style_exit)
	exit_button.add_theme_color_override("font_color", Color(1.0, 0.86, 0.86, 1.0))

	sq_dec_button.pressed.connect(decrement_squadron_count)
	sq_inc_button.pressed.connect(increment_squadron_count)
	load_default_button.pressed.connect(load_default_3_squadrons)
	refresh_ships_button.pressed.connect(refresh_available_ships)
	exit_button.pressed.connect(click_exit)
	confirm_button.pressed.connect(confirm_setup)

	_available_ships = ShipDataRegistry.get_all_ship_datas()
	_reset_models_to_single_squadron()
	root_control.visible = false
	_is_open = false


func setup(sector: BattleSector, hud: TacticalHUD) -> void:
	_sector = sector
	_tactical_hud = hud


func is_popup_open() -> bool:
	return _is_open


func _input(event: InputEvent) -> void:
	if not _is_open:
		return
	# Block ESC MainMenu and Pause hotkeys while Pre-Battle Fleet Setup Popup is active.
	if event.is_action_pressed("toggle_main_menu") or event.is_action_pressed("toggle_pause"):
		get_viewport().set_input_as_handled()


func open_popup(reset_to_single_squadron: bool = true) -> void:
	_available_ships = ShipDataRegistry.get_all_ship_datas()
	if reset_to_single_squadron or _card_models.is_empty():
		_reset_models_to_single_squadron()
	else:
		_sanitize_card_models()

	if _tactical_hud != null:
		_tactical_hud.close_all_submenus()
		_tactical_hud.close_air_wing_panel()

	SimulationClock.set_time_scale(SimulationClock.SPEED_PAUSE)
	_is_open = true
	root_control.visible = true
	_rebuild_cards_ui()
	popup_toggled.emit(true)


func close_popup() -> void:
	if not _is_open:
		return
	_is_open = false
	root_control.visible = false
	popup_toggled.emit(false)


func click_exit() -> void:
	get_tree().quit()


func get_squadron_count() -> int:
	return _card_models.size()


func set_squadron_count(target_count: int) -> void:
	var clamped: int = clampi(target_count, MIN_SQUADRONS, MAX_SQUADRONS)
	while _card_models.size() < clamped:
		var next_idx: int = _card_models.size() + 1
		_card_models.append(_make_default_card_model("SQ-%d" % next_idx, 0, DEFAULT_QTY_TEXT))
	while _card_models.size() > clamped:
		_card_models.pop_back()
	_rebuild_cards_ui()


func increment_squadron_count() -> void:
	set_squadron_count(_card_models.size() + 1)


func decrement_squadron_count() -> void:
	set_squadron_count(_card_models.size() - 1)


func refresh_available_ships() -> void:
	# Preserve currently selected ship paths across refresh where possible.
	var prev_paths: Array[Array] = []
	for model: Dictionary in _card_models:
		var row_paths: Array[String] = []
		var rows: Array = model["rows"] as Array
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			var s_idx: int = int(r["ship_index"])
			var p: String = (
				_available_ships[s_idx].resource_path
				if s_idx >= 0 and s_idx < _available_ships.size()
				else ""
			)
			row_paths.append(p)
		prev_paths.append(row_paths)

	_available_ships = ShipDataRegistry.get_all_ship_datas()

	for c_idx: int in range(_card_models.size()):
		var rows: Array = _card_models[c_idx]["rows"] as Array
		var row_paths: Array = prev_paths[c_idx]
		for r_idx: int in range(rows.size()):
			var r: Dictionary = rows[r_idx] as Dictionary
			var wanted_path: String = str(row_paths[r_idx]) if r_idx < row_paths.size() else ""
			var new_idx: int = 0
			if not wanted_path.is_empty():
				for s_i: int in range(_available_ships.size()):
					if _available_ships[s_i].resource_path == wanted_path:
						new_idx = s_i
						break
			r["ship_index"] = new_idx

	_rebuild_cards_ui()


func load_default_3_squadrons() -> void:
	_available_ships = ShipDataRegistry.get_all_ship_datas()
	var default_specs: Array[Dictionary] = ShipDataRegistry.build_default_3_squadron_specs()
	_card_models.clear()
	for spec: Dictionary in default_specs:
		var rows: Array[Dictionary] = []
		var entries: Array = spec["entries"] as Array
		for e_item: Variant in entries:
			var entry: Dictionary = e_item as Dictionary
			var sd: ShipData = entry["ship_data"] as ShipData
			var qty: int = maxi(int(entry["quantity"]), 1)
			var ship_idx: int = ShipDataRegistry.find_ship_index_by_data(_available_ships, sd)
			rows.append({
				"ship_index": ship_idx,
				"qty_text": str(qty),
			})
		if rows.is_empty():
			rows.append({"ship_index": 0, "qty_text": DEFAULT_QTY_TEXT})
		_card_models.append({
			"name": str(spec["name"]),
			"rows": rows,
			"spawn_pos": spec.get("spawn_pos", Vector2.INF),
		})
	_rebuild_cards_ui()


func set_card_name(card_idx: int, sq_name: String) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	_card_models[card_idx]["name"] = sq_name
	if card_idx < _card_ui_refs.size():
		var name_edit: LineEdit = _card_ui_refs[card_idx]["name_edit"] as LineEdit
		if name_edit != null and is_instance_valid(name_edit) and name_edit.text != sq_name:
			name_edit.text = sq_name


func add_ship_row_to_card(card_idx: int, ship_idx: int = 0, qty: int = 4) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	var safe_ship_idx: int = clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0))
	rows.append({
		"ship_index": safe_ship_idx,
		"qty_text": str(maxi(qty, 1)),
	})
	_rebuild_cards_ui()


func remove_ship_row_from_card(card_idx: int, row_idx: int) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	if rows.size() <= 1 or row_idx < 0 or row_idx >= rows.size():
		return
	rows.remove_at(row_idx)
	_rebuild_cards_ui()


func set_card_row(card_idx: int, row_idx: int, ship_idx: int, qty_text: String) -> void:
	if card_idx < 0 or card_idx >= _card_models.size():
		return
	var rows: Array = _card_models[card_idx]["rows"] as Array
	if row_idx < 0 or row_idx >= rows.size():
		return
	var safe_ship_idx: int = clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0))
	var r: Dictionary = rows[row_idx] as Dictionary
	r["ship_index"] = safe_ship_idx
	r["qty_text"] = qty_text

	if card_idx < _card_ui_refs.size():
		var refs: Dictionary = _card_ui_refs[card_idx]
		var opts: Array = refs["row_options"] as Array
		var edits: Array = refs["row_qty_edits"] as Array
		if row_idx < opts.size():
			var opt: OptionButton = opts[row_idx] as OptionButton
			if opt != null and is_instance_valid(opt) and safe_ship_idx < opt.item_count:
				opt.select(safe_ship_idx)
		if row_idx < edits.size():
			var edit: LineEdit = edits[row_idx] as LineEdit
			if edit != null and is_instance_valid(edit) and edit.text != qty_text:
				edit.text = qty_text
	_refresh_card_footer(card_idx)


func get_card_total_ships(card_idx: int) -> int:
	if card_idx < 0 or card_idx >= _card_models.size():
		return 0
	var total: int = 0
	var rows: Array = _card_models[card_idx]["rows"] as Array
	for r_item: Variant in rows:
		var r: Dictionary = r_item as Dictionary
		total += _parse_positive_int(str(r["qty_text"]))
	return total


func get_card_total_label_text(card_idx: int) -> String:
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return ""
	var lbl: Label = _card_ui_refs[card_idx]["total_label"] as Label
	if lbl == null or not is_instance_valid(lbl):
		return ""
	return lbl.text


func get_dropdown_ship_names(card_idx: int = 0) -> Array[String]:
	var names: Array[String] = []
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return names
	var opts: Array = _card_ui_refs[card_idx]["row_options"] as Array
	if opts.is_empty():
		return names
	var opt: OptionButton = opts[0] as OptionButton
	if opt == null or not is_instance_valid(opt):
		return names
	for i: int in range(opt.item_count):
		names.append(opt.get_item_text(i))
	return names


func build_setup_specs() -> Array[Dictionary]:
	if _available_ships.is_empty():
		_available_ships = ShipDataRegistry.get_all_ship_datas()
	var fallback_ship: ShipData = _available_ships[0] if not _available_ships.is_empty() else null

	var specs: Array[Dictionary] = []
	for i: int in range(_card_models.size()):
		var model: Dictionary = _card_models[i]
		var raw_name: String = str(model["name"]).strip_edges()
		var sq_name: String = raw_name if not raw_name.is_empty() else ("SQ-%d" % (i + 1))

		var entries: Array[Dictionary] = []
		var rows: Array = model["rows"] as Array
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			var qty: int = _parse_positive_int(str(r["qty_text"]))
			if qty <= 0:
				continue
			var s_idx: int = clampi(int(r["ship_index"]), 0, maxi(_available_ships.size() - 1, 0))
			var sd: ShipData = _available_ships[s_idx] if s_idx < _available_ships.size() else fallback_ship
			if sd != null:
				entries.append({
					"ship_data": sd,
					"quantity": qty,
				})

		# Prevent empty 0-ship Squadron launch gracefully (default to 1 Destroyer).
		if entries.is_empty() and fallback_ship != null:
			entries.append({
				"ship_data": fallback_ship,
				"quantity": 1,
			})

		var spec: Dictionary = {
			"name": sq_name,
			"entries": entries,
		}
		if model.has("spawn_pos") and (model["spawn_pos"] as Vector2) != Vector2.INF:
			spec["spawn_pos"] = model["spawn_pos"] as Vector2
		specs.append(spec)

	return specs


func confirm_setup() -> void:
	var specs: Array[Dictionary] = build_setup_specs()
	if _sector != null:
		_sector.spawn_from_setup_specs(specs)
	close_popup()
	SimulationClock.set_time_scale(SimulationClock.SPEED_NORMAL)
	setup_confirmed.emit(specs)


func _reset_models_to_single_squadron() -> void:
	_card_models.clear()
	_card_models.append(_make_default_card_model("SQ-1", 0, DEFAULT_QTY_TEXT))


func _make_default_card_model(sq_name: String, ship_idx: int, qty_text: String) -> Dictionary:
	var rows: Array[Dictionary] = [
		{
			"ship_index": clampi(ship_idx, 0, maxi(_available_ships.size() - 1, 0)),
			"qty_text": qty_text,
		}
	]
	return {
		"name": sq_name,
		"rows": rows,
	}


func _sanitize_card_models() -> void:
	var max_idx: int = maxi(_available_ships.size() - 1, 0)
	for model: Dictionary in _card_models:
		var rows: Array = model["rows"] as Array
		if rows.is_empty():
			rows.append({"ship_index": 0, "qty_text": DEFAULT_QTY_TEXT})
		for r_item: Variant in rows:
			var r: Dictionary = r_item as Dictionary
			r["ship_index"] = clampi(int(r["ship_index"]), 0, max_idx)


func _rebuild_cards_ui() -> void:
	if cards_row == null:
		return
	for child: Node in cards_row.get_children():
		child.queue_free()
	_card_ui_refs.clear()

	sq_count_label.text = "Squadrons: %d / %d" % [_card_models.size(), MAX_SQUADRONS]
	sq_dec_button.disabled = _card_models.size() <= MIN_SQUADRONS
	sq_inc_button.disabled = _card_models.size() >= MAX_SQUADRONS

	for c_idx: int in range(_card_models.size()):
		var model: Dictionary = _card_models[c_idx]
		var card_panel: PanelContainer = PanelContainer.new()
		card_panel.name = "SetupCard_%d" % (c_idx + 1)
		card_panel.custom_minimum_size = Vector2(286.0, 336.0)
		card_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		card_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		card_panel.add_theme_stylebox_override("panel", _style_card)

		var margin: MarginContainer = MarginContainer.new()
		margin.mouse_filter = Control.MOUSE_FILTER_STOP
		margin.add_theme_constant_override("margin_left", 10)
		margin.add_theme_constant_override("margin_top", 10)
		margin.add_theme_constant_override("margin_right", 10)
		margin.add_theme_constant_override("margin_bottom", 10)
		card_panel.add_child(margin)

		var vbox: VBoxContainer = VBoxContainer.new()
		vbox.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_theme_constant_override("separation", 8)
		margin.add_child(vbox)

		# 1. Squadron Name Input
		var hdr_row: HBoxContainer = HBoxContainer.new()
		hdr_row.mouse_filter = Control.MOUSE_FILTER_STOP
		hdr_row.add_theme_constant_override("separation", 6)
		vbox.add_child(hdr_row)

		var badge: Label = Label.new()
		badge.text = "#%d" % (c_idx + 1)
		badge.add_theme_color_override("font_color", Color(0.32, 0.94, 1.0, 1.0))
		badge.mouse_filter = Control.MOUSE_FILTER_STOP
		hdr_row.add_child(badge)

		var name_edit: LineEdit = LineEdit.new()
		name_edit.text = str(model["name"])
		name_edit.placeholder_text = "SQ-%d" % (c_idx + 1)
		name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_edit.mouse_filter = Control.MOUSE_FILTER_STOP
		name_edit.text_changed.connect(
			func(new_text: String) -> void:
				_card_models[c_idx]["name"] = new_text
		)
		hdr_row.add_child(name_edit)

		var top_sep: HSeparator = HSeparator.new()
		top_sep.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(top_sep)

		# Column labels
		var col_hdr: HBoxContainer = HBoxContainer.new()
		col_hdr.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_theme_constant_override("separation", 6)
		vbox.add_child(col_hdr)

		var type_lbl: Label = Label.new()
		type_lbl.text = "Ship Type"
		type_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		type_lbl.add_theme_color_override("font_color", Color(0.66, 0.76, 0.86, 1.0))
		type_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_child(type_lbl)

		var qty_lbl: Label = Label.new()
		qty_lbl.text = "Qty"
		qty_lbl.custom_minimum_size = Vector2(58.0, 0.0)
		qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		qty_lbl.add_theme_color_override("font_color", Color(0.66, 0.76, 0.86, 1.0))
		qty_lbl.mouse_filter = Control.MOUSE_FILTER_STOP
		col_hdr.add_child(qty_lbl)

		# 2. Ship Composition Rows (inside vertical ScrollContainer for mixed classes)
		var rows_scroll: ScrollContainer = ScrollContainer.new()
		rows_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rows_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		rows_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(rows_scroll)

		var rows_box: VBoxContainer = VBoxContainer.new()
		rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		rows_box.mouse_filter = Control.MOUSE_FILTER_STOP
		rows_box.add_theme_constant_override("separation", 6)
		rows_scroll.add_child(rows_box)

		var row_options: Array[OptionButton] = []
		var row_qty_edits: Array[LineEdit] = []
		var rows: Array = model["rows"] as Array

		for r_idx: int in range(rows.size()):
			var r_dict: Dictionary = rows[r_idx] as Dictionary
			var row_hbox: HBoxContainer = HBoxContainer.new()
			row_hbox.mouse_filter = Control.MOUSE_FILTER_STOP
			row_hbox.add_theme_constant_override("separation", 6)
			rows_box.add_child(row_hbox)

			var ship_opt: OptionButton = OptionButton.new()
			ship_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			ship_opt.custom_minimum_size = Vector2(142.0, 30.0)
			ship_opt.focus_mode = Control.FOCUS_NONE
			ship_opt.mouse_filter = Control.MOUSE_FILTER_STOP
			for s_i: int in range(_available_ships.size()):
				ship_opt.add_item(ShipDataRegistry.get_ship_display_label(_available_ships[s_i]), s_i)
			var cur_ship_idx: int = clampi(int(r_dict["ship_index"]), 0, maxi(ship_opt.item_count - 1, 0))
			if ship_opt.item_count > 0:
				ship_opt.select(cur_ship_idx)
			ship_opt.item_selected.connect(
				func(selected_idx: int) -> void:
					var m_rows: Array = _card_models[c_idx]["rows"] as Array
					if r_idx < m_rows.size():
						(m_rows[r_idx] as Dictionary)["ship_index"] = selected_idx
			)
			row_hbox.add_child(ship_opt)
			row_options.append(ship_opt)

			var qty_edit: LineEdit = LineEdit.new()
			qty_edit.custom_minimum_size = Vector2(56.0, 30.0)
			qty_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
			qty_edit.placeholder_text = "0"
			qty_edit.text = str(r_dict["qty_text"])
			qty_edit.mouse_filter = Control.MOUSE_FILTER_STOP
			qty_edit.text_changed.connect(
				func(new_txt: String) -> void:
					var m_rows: Array = _card_models[c_idx]["rows"] as Array
					if r_idx < m_rows.size():
						(m_rows[r_idx] as Dictionary)["qty_text"] = new_txt
					_refresh_card_footer(c_idx)
			)
			row_hbox.add_child(qty_edit)
			row_qty_edits.append(qty_edit)

			if rows.size() > 1:
				var del_btn: Button = Button.new()
				del_btn.text = "x"
				del_btn.custom_minimum_size = Vector2(26.0, 30.0)
				del_btn.tooltip_text = "Remove this ship type row"
				del_btn.focus_mode = Control.FOCUS_NONE
				del_btn.mouse_filter = Control.MOUSE_FILTER_STOP
				del_btn.pressed.connect(remove_ship_row_from_card.bind(c_idx, r_idx))
				row_hbox.add_child(del_btn)

		var add_row_btn: Button = Button.new()
		add_row_btn.text = "+ Add Type"
		add_row_btn.custom_minimum_size = Vector2(0.0, 28.0)
		add_row_btn.tooltip_text = "Mix another Ship class into this Squadron"
		add_row_btn.focus_mode = Control.FOCUS_NONE
		add_row_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		add_row_btn.pressed.connect(add_ship_row_to_card.bind(c_idx, 0, 2))
		rows_box.add_child(add_row_btn)

		# 3. Card Footer: Live Total Ships Readout
		var bot_sep: HSeparator = HSeparator.new()
		bot_sep.mouse_filter = Control.MOUSE_FILTER_STOP
		vbox.add_child(bot_sep)

		var total_label: Label = Label.new()
		total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		total_label.mouse_filter = Control.MOUSE_FILTER_STOP
		total_label.add_theme_font_size_override("font_size", 15)
		total_label.add_theme_color_override("font_color", Color(0.95, 0.84, 0.32, 1.0))
		vbox.add_child(total_label)

		cards_row.add_child(card_panel)
		_card_ui_refs.append({
			"panel": card_panel,
			"name_edit": name_edit,
			"total_label": total_label,
			"row_options": row_options,
			"row_qty_edits": row_qty_edits,
		})
		_refresh_card_footer(c_idx)


func _refresh_card_footer(card_idx: int) -> void:
	if card_idx < 0 or card_idx >= _card_ui_refs.size():
		return
	var total: int = get_card_total_ships(card_idx)
	var lbl: Label = _card_ui_refs[card_idx]["total_label"] as Label
	if lbl == null or not is_instance_valid(lbl):
		return
	lbl.text = "Total: %d Ships" % total
	if total <= 0:
		lbl.add_theme_color_override("font_color", Color(1.0, 0.38, 0.35, 1.0))
	else:
		lbl.add_theme_color_override("font_color", Color(0.95, 0.84, 0.32, 1.0))


func _parse_positive_int(raw: String) -> int:
	var trimmed: String = raw.strip_edges()
	if trimmed.is_empty():
		return 0
	var digits: String = ""
	for i: int in range(trimmed.length()):
		var ch: String = trimmed.substr(i, 1)
		if ch >= "0" and ch <= "9":
			digits += ch
	if digits.is_empty():
		return 0
	return clampi(int(digits), 0, 60)


func _build_accent_styles() -> void:
	_style_card = StyleBoxFlat.new()
	_style_card.bg_color = Color(0.06, 0.09, 0.14, 0.96)
	_style_card.border_color = Color(0.24, 0.42, 0.56, 0.90)
	_style_card.set_border_width_all(2)
	_style_card.set_corner_radius_all(6)

	_style_confirm = StyleBoxFlat.new()
	_style_confirm.bg_color = Color(0.06, 0.26, 0.34, 0.98)
	_style_confirm.border_color = Color(0.0, 0.94, 1.0, 1.0)
	_style_confirm.set_border_width_all(2)
	_style_confirm.set_corner_radius_all(5)

	_style_exit = StyleBoxFlat.new()
	_style_exit.bg_color = Color(0.28, 0.10, 0.12, 0.96)
	_style_exit.border_color = Color(0.92, 0.36, 0.36, 0.95)
	_style_exit.set_border_width_all(2)
	_style_exit.set_corner_radius_all(5)
