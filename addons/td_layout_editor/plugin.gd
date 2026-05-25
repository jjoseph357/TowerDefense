@tool
extends EditorPlugin
## TD Layout Editor plugin — Draw placement zones, spawn/exit markers,
## and decorative elements on level scenes.

var _dock: Control
var _zone_tool: Node


func _enter_tree() -> void:
	_dock = preload("res://addons/td_layout_editor/layout_editor_dock.tscn").instantiate()
	_dock.editor_plugin = self
	add_control_to_bottom_panel(_dock, "Layout Editor")

	_zone_tool = preload("res://addons/td_layout_editor/zone_tool.gd").new()
	_zone_tool.name = "ZoneTool"
	_zone_tool.editor_plugin = self
	add_child(_zone_tool)

	_dock.zone_action.connect(_zone_tool.on_dock_action)
	_zone_tool.zones_updated.connect(_dock.refresh_zone_list)


func _exit_tree() -> void:
	if _zone_tool:
		_zone_tool.queue_free()
	if _dock:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()


func _handles(object: Object) -> bool:
	return object is Node2D


func _forward_canvas_gui_input(event: InputEvent) -> bool:
	if not _dock or not _dock.is_active:
		return false
	return _zone_tool.handle_input(event)


func _forward_canvas_draw_over_viewport(viewport_control: Control) -> void:
	if not _dock or not _dock.is_active:
		return
	_zone_tool.draw_overlay(viewport_control)


func get_edited_scene_root() -> Node:
	return EditorInterface.get_edited_scene_root()


func get_undo_redo() -> EditorUndoRedoManager:
	return get_undo_redo_manager()
