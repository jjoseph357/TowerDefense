@tool
extends EditorPlugin
## TD Level Editor plugin — Registers the bottom panel dock for path drawing
## and terrain painting on tower defense level scenes.

const LevelEditorDock := preload("res://addons/td_level_editor/level_editor_dock.gd")

var _dock: Control
var _path_tool: Node
var _terrain_painter: Node


func _enter_tree() -> void:
	_dock = preload("res://addons/td_level_editor/level_editor_dock.tscn").instantiate()
	_dock.editor_plugin = self
	add_control_to_bottom_panel(_dock, "Level Editor")

	_path_tool = preload("res://addons/td_level_editor/path_tool.gd").new()
	_path_tool.name = "PathTool"
	_path_tool.editor_plugin = self
	add_child(_path_tool)

	_terrain_painter = preload("res://addons/td_level_editor/terrain_painter.gd").new()
	_terrain_painter.name = "TerrainPainter"
	_terrain_painter.editor_plugin = self
	add_child(_terrain_painter)

	# Connect dock signals to tools.
	_dock.mode_changed.connect(_on_mode_changed)
	_dock.path_action.connect(_path_tool.on_dock_action)
	_dock.terrain_action.connect(_terrain_painter.on_dock_action)

	_path_tool.paths_updated.connect(_dock.refresh_path_list)


func _exit_tree() -> void:
	if _path_tool:
		_path_tool.queue_free()
	if _terrain_painter:
		_terrain_painter.queue_free()
	if _dock:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()


func _handles(object: Object) -> bool:
	# Activate when a Node2D-based level scene is selected.
	return object is Node2D


func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not _dock or not _dock.is_active:
		return false
	if _dock.current_mode == "path":
		return _path_tool.handle_input(event)
	elif _dock.current_mode == "terrain":
		return _terrain_painter.handle_input(event)
	return false


func _forward_canvas_draw_over_viewport(viewport_control: Control) -> void:
	if not _dock or not _dock.is_active:
		return
	if _dock.current_mode == "path":
		_path_tool.draw_overlay(viewport_control)
	elif _dock.current_mode == "terrain":
		_terrain_painter.draw_overlay(viewport_control)


func _on_mode_changed(mode: String) -> void:
	_path_tool.set_active(mode == "path")
	_terrain_painter.set_active(mode == "terrain")
	update_overlays()


## Returns the currently edited scene's root node.
func get_edited_scene_root() -> Node:
	return EditorInterface.get_edited_scene_root()


## Returns the EditorUndoRedoManager for undo/redo support.
func get_undo_redo() -> EditorUndoRedoManager:
	return get_undo_redo_manager()
