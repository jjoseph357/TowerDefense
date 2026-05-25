@tool
extends EditorPlugin
## TD Wave Editor plugin — Registers the bottom panel dock for round/wave configuration.

var _dock: Control


func _enter_tree() -> void:
	_dock = preload("res://addons/td_wave_editor/wave_editor_dock.tscn").instantiate()
	_dock.editor_plugin = self
	add_control_to_bottom_panel(_dock, "Wave Editor")


func _exit_tree() -> void:
	if _dock:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()
