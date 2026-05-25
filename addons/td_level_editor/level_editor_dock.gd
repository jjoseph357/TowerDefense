@tool
extends Control
## Bottom panel dock UI for the Level Editor plugin.
## Provides mode switching (Path/Terrain), path management, terrain brush controls,
## and grid snap settings.

signal mode_changed(mode: String)
signal path_action(action: String, data: Variant)
signal terrain_action(action: String, data: Variant)

var editor_plugin: EditorPlugin

## Whether the editor is active (dock is visible and a level scene is open).
var is_active: bool = true

## Current editing mode: "path" or "terrain".
var current_mode: String = "path"

# UI references (built in _ready).
var _mode_path_btn: Button
var _mode_terrain_btn: Button
var _path_panel: VBoxContainer
var _terrain_panel: VBoxContainer
var _path_list: ItemList
var _snap_check: CheckBox
var _grid_spin: SpinBox
var _brush_spin: SpinBox
var _terrain_option: OptionButton
var _status_label: Label


func _ready() -> void:
	_build_ui()
	_update_mode_ui()


func _build_ui() -> void:
	# Root layout.
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(root_vbox)

	# Title bar.
	var title := Label.new()
	title.text = "🗺️ Level Editor"
	title.add_theme_font_size_override("font_size", 16)
	root_vbox.add_child(title)

	# Mode toggle buttons.
	var mode_bar := HBoxContainer.new()
	root_vbox.add_child(mode_bar)

	_mode_path_btn = Button.new()
	_mode_path_btn.text = "✏️ Path Mode"
	_mode_path_btn.toggle_mode = true
	_mode_path_btn.button_pressed = true
	_mode_path_btn.pressed.connect(_on_path_mode)
	_mode_path_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	mode_bar.add_child(_mode_path_btn)

	_mode_terrain_btn = Button.new()
	_mode_terrain_btn.text = "🎨 Terrain Mode"
	_mode_terrain_btn.toggle_mode = true
	_mode_terrain_btn.pressed.connect(_on_terrain_mode)
	_mode_terrain_btn.size_flags_horizontal = SIZE_EXPAND_FILL
	mode_bar.add_child(_mode_terrain_btn)

	# Separator.
	root_vbox.add_child(HSeparator.new())

	# Content area (HBoxContainer with panels side by side).
	var content := HBoxContainer.new()
	content.size_flags_vertical = SIZE_EXPAND_FILL
	root_vbox.add_child(content)

	# --- Path Panel ---
	_path_panel = VBoxContainer.new()
	_path_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	content.add_child(_path_panel)

	var path_title := Label.new()
	path_title.text = "Enemy Paths"
	_path_panel.add_child(path_title)

	_path_list = ItemList.new()
	_path_list.custom_minimum_size.y = 80
	_path_list.size_flags_vertical = SIZE_EXPAND_FILL
	_path_list.item_selected.connect(_on_path_selected)
	_path_panel.add_child(_path_list)

	var path_btns := HBoxContainer.new()
	_path_panel.add_child(path_btns)

	var add_path_btn := Button.new()
	add_path_btn.text = "➕ Add Path"
	add_path_btn.pressed.connect(_on_add_path)
	path_btns.add_child(add_path_btn)

	var del_path_btn := Button.new()
	del_path_btn.text = "🗑️ Delete Path"
	del_path_btn.pressed.connect(_on_delete_path)
	path_btns.add_child(del_path_btn)

	var path_help := Label.new()
	path_help.text = "Left-click: Add point | Right-click: Delete point\nDrag: Move point | Drag handle: Curve\nShift+drag handle: Asymmetric curve"
	path_help.add_theme_font_size_override("font_size", 11)
	path_help.modulate.a = 0.6
	_path_panel.add_child(path_help)

	# --- Terrain Panel ---
	_terrain_panel = VBoxContainer.new()
	_terrain_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	_terrain_panel.visible = false
	content.add_child(_terrain_panel)

	var terrain_title := Label.new()
	terrain_title.text = "Terrain Brush"
	_terrain_panel.add_child(terrain_title)

	_terrain_option = OptionButton.new()
	_terrain_option.add_item("🟩 Grass", 0)
	_terrain_option.add_item("⬜ Stone", 1)
	_terrain_option.add_item("🟦 Water", 2)
	_terrain_option.add_item("🟫 Dirt", 3)
	_terrain_option.add_item("🔳 Path Stone", 4)
	_terrain_option.item_selected.connect(_on_terrain_selected)
	_terrain_panel.add_child(_terrain_option)

	var brush_label := Label.new()
	brush_label.text = "Brush Size (tiles):"
	_terrain_panel.add_child(brush_label)

	_brush_spin = SpinBox.new()
	_brush_spin.min_value = 1
	_brush_spin.max_value = 9
	_brush_spin.step = 2  # Odd numbers only for centered brush.
	_brush_spin.value = 1
	_brush_spin.value_changed.connect(_on_brush_size_changed)
	_terrain_panel.add_child(_brush_spin)

	var terrain_help := Label.new()
	terrain_help.text = "Left-click/drag: Paint terrain\nBrush preview shown on canvas"
	terrain_help.add_theme_font_size_override("font_size", 11)
	terrain_help.modulate.a = 0.6
	_terrain_panel.add_child(terrain_help)

	# --- Shared Settings ---
	root_vbox.add_child(HSeparator.new())
	var settings := HBoxContainer.new()
	root_vbox.add_child(settings)

	_snap_check = CheckBox.new()
	_snap_check.text = "Snap to Grid"
	_snap_check.button_pressed = true
	_snap_check.toggled.connect(_on_snap_toggled)
	settings.add_child(_snap_check)

	var grid_label := Label.new()
	grid_label.text = "  Grid:"
	settings.add_child(grid_label)

	_grid_spin = SpinBox.new()
	_grid_spin.min_value = 8
	_grid_spin.max_value = 128
	_grid_spin.step = 8
	_grid_spin.value = 32
	_grid_spin.value_changed.connect(_on_grid_size_changed)
	settings.add_child(_grid_spin)

	# Status.
	_status_label = Label.new()
	_status_label.text = "Ready"
	_status_label.modulate.a = 0.5
	_status_label.add_theme_font_size_override("font_size", 11)
	root_vbox.add_child(_status_label)


func _update_mode_ui() -> void:
	_mode_path_btn.button_pressed = current_mode == "path"
	_mode_terrain_btn.button_pressed = current_mode == "terrain"
	_path_panel.visible = current_mode == "path"
	_terrain_panel.visible = current_mode == "terrain"


func _on_path_mode() -> void:
	current_mode = "path"
	_update_mode_ui()
	mode_changed.emit("path")
	_status_label.text = "Path Mode — Click to add waypoints"


func _on_terrain_mode() -> void:
	current_mode = "terrain"
	_update_mode_ui()
	mode_changed.emit("terrain")
	_status_label.text = "Terrain Mode — Click/drag to paint"


func _on_add_path() -> void:
	path_action.emit("new_path", null)
	_status_label.text = "New path added. Click on canvas to add waypoints."


func _on_delete_path() -> void:
	var selected := _path_list.get_selected_items()
	if selected.size() > 0:
		path_action.emit("delete_path", selected[0])
		_status_label.text = "Path deleted."


func _on_path_selected(index: int) -> void:
	path_action.emit("select_path", index)


func _on_terrain_selected(index: int) -> void:
	terrain_action.emit("set_terrain", index)


func _on_brush_size_changed(value: float) -> void:
	terrain_action.emit("set_brush_size", int(value))


func _on_snap_toggled(enabled: bool) -> void:
	path_action.emit("set_snap", enabled)


func _on_grid_size_changed(value: float) -> void:
	var grid_val := int(value)
	path_action.emit("set_grid_size", grid_val)
	terrain_action.emit("set_grid_size", grid_val)


func refresh_path_list() -> void:
	_path_list.clear()
	if not editor_plugin:
		return
	var path_tool_node: Node = null
	for child in editor_plugin.get_children():
		if child.name == "PathTool":
			path_tool_node = child
			break
	if not path_tool_node:
		return
	var count: int = path_tool_node.get_path_count()
	for i in count:
		var points: int = path_tool_node.get_path_point_count(i)
		_path_list.add_item("Path %d (%d points)" % [i + 1, points])
