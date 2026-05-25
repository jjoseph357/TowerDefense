@tool
extends Control
## Bottom panel dock UI for the Layout Editor plugin.
## Provides mode switching (Placement Zone, Spawn, Exit),
## lists zones with their types, and allows modifying zone metadata.

signal zone_action(action: String, data: Variant)

var editor_plugin: EditorPlugin

var is_active: bool = true
var current_mode: String = "zone"

# UI references
var _mode_zone_btn: Button
var _mode_spawn_btn: Button
var _mode_exit_btn: Button
var _zone_list: ItemList
var _zone_type_option: OptionButton
var _status_label: Label


func _ready() -> void:
	_build_ui()
	# Load initial state from scene slightly after ready.
	call_deferred("zone_action", "emit", "load", null)


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(root_vbox)

	var title := Label.new()
	title.text = "🏗️ Level Layout Editor"
	title.add_theme_font_size_override("font_size", 16)
	root_vbox.add_child(title)

	# Mode toggle buttons.
	var mode_bar := HBoxContainer.new()
	root_vbox.add_child(mode_bar)

	_mode_zone_btn = Button.new()
	_mode_zone_btn.text = "🟩 Placement Zones"
	_mode_zone_btn.toggle_mode = true
	_mode_zone_btn.button_pressed = true
	_mode_zone_btn.pressed.connect(_on_zone_mode)
	_mode_zone_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	mode_bar.add_child(_mode_zone_btn)

	_mode_spawn_btn = Button.new()
	_mode_spawn_btn.text = "🔵 Spawn Markers"
	_mode_spawn_btn.toggle_mode = true
	_mode_spawn_btn.pressed.connect(_on_spawn_mode)
	_mode_spawn_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	mode_bar.add_child(_mode_spawn_btn)

	_mode_exit_btn = Button.new()
	_mode_exit_btn.text = "🔴 Exit Markers"
	_mode_exit_btn.toggle_mode = true
	_mode_exit_btn.pressed.connect(_on_exit_mode)
	_mode_exit_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	mode_bar.add_child(_mode_exit_btn)

	root_vbox.add_child(HSeparator.new())

	# Main content split.
	var split := HSplitContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	root_vbox.add_child(split)

	# Left panel (List).
	var left := VBoxContainer.new()
	left.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(left)

	var list_title := Label.new()
	list_title.text = "Placement Zones"
	left.add_child(list_title)

	_zone_list = ItemList.new()
	_zone_list.size_flags_vertical = SIZE_EXPAND_FILL
	_zone_list.item_selected.connect(_on_zone_selected)
	left.add_child(_zone_list)

	# Right panel (Properties/Help).
	var right := VBoxContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(right)

	var prop_title := Label.new()
	prop_title.text = "Zone Properties"
	right.add_child(prop_title)

	var type_row := HBoxContainer.new()
	right.add_child(type_row)

	var type_lbl := Label.new()
	type_lbl.text = "Allowed Type:"
	type_row.add_child(type_lbl)

	_zone_type_option = OptionButton.new()
	_zone_type_option.add_item("any", 0)
	_zone_type_option.add_item("water_only", 1)
	_zone_type_option.add_item("land_only", 2)
	_zone_type_option.add_item("high_ground", 3)
	_zone_type_option.item_selected.connect(_on_zone_type_changed)
	_zone_type_option.disabled = true
	type_row.add_child(_zone_type_option)

	right.add_child(HSeparator.new())

	var help_lbl := Label.new()
	help_lbl.text = "Controls:\n- Left-click & drag: Draw Zone\n- Right-click: Delete Zone/Marker\n- Left-click: Place Marker"
	help_lbl.add_theme_font_size_override("font_size", 12)
	help_lbl.modulate.a = 0.6
	right.add_child(help_lbl)

	root_vbox.add_child(HSeparator.new())

	_status_label = Label.new()
	_status_label.text = "Ready"
	_status_label.modulate.a = 0.5
	_status_label.add_theme_font_size_override("font_size", 11)
	root_vbox.add_child(_status_label)


func _update_mode_ui() -> void:
	_mode_zone_btn.button_pressed = current_mode == "zone"
	_mode_spawn_btn.button_pressed = current_mode == "spawn"
	_mode_exit_btn.button_pressed = current_mode == "exit"


func _on_zone_mode() -> void:
	current_mode = "zone"
	_update_mode_ui()
	zone_action.emit("set_mode", "zone")
	_status_label.text = "Zone Mode: Drag to draw rectangular placement zones."


func _on_spawn_mode() -> void:
	current_mode = "spawn"
	_update_mode_ui()
	zone_action.emit("set_mode", "spawn")
	_status_label.text = "Spawn Mode: Click to place enemy spawn points."


func _on_exit_mode() -> void:
	current_mode = "exit"
	_update_mode_ui()
	zone_action.emit("set_mode", "exit")
	_status_label.text = "Exit Mode: Click to place map exit points."


func refresh_zone_list() -> void:
	_zone_list.clear()
	_zone_type_option.disabled = true
	if not editor_plugin:
		return
	var zone_tool_node: Node = null
	for child in editor_plugin.get_children():
		if child.name == "ZoneTool":
			zone_tool_node = child
			break
	if not zone_tool_node:
		return

	var count: int = zone_tool_node.get_zone_count()
	for i in count:
		var info: Dictionary = zone_tool_node.get_zone_info(i)
		var r: Rect2 = info.get("rect", Rect2())
		var t: String = info.get("type", "any")
		_zone_list.add_item("Zone %d [%s] (%.0fx%.0f)" % [i + 1, t, r.size.x, r.size.y])


func _on_zone_selected(index: int) -> void:
	if not editor_plugin:
		return
	var zone_tool_node: Node = null
	for child in editor_plugin.get_children():
		if child.name == "ZoneTool":
			zone_tool_node = child
			break
	if not zone_tool_node:
		return

	var info: Dictionary = zone_tool_node.get_zone_info(index)
	var t: String = info.get("type", "any")

	_zone_type_option.disabled = false
	for i in _zone_type_option.item_count:
		if _zone_type_option.get_item_text(i) == t:
			_zone_type_option.selected = i
			break


func _on_zone_type_changed(index: int) -> void:
	var selected := _zone_list.get_selected_items()
	if selected.size() > 0:
		var z_idx := selected[0]
		var type_str := _zone_type_option.get_item_text(index)
		zone_action.emit("set_zone_type", {"index": z_idx, "type": type_str})
		# Immediate UI refresh to show new name
		var info: Dictionary = editor_plugin.get_node("ZoneTool").get_zone_info(z_idx)
		var r: Rect2 = info.get("rect", Rect2())
		_zone_list.set_item_text(z_idx, "Zone %d [%s] (%.0fx%.0f)" % [z_idx + 1, type_str, r.size.x, r.size.y])
