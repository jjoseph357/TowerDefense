@tool
extends EditorPlugin
## TD Balance Dashboard plugin — Registers the bottom panel dock for
## viewing game economy and balance analysis.

var _dock: Control


func _enter_tree() -> void:
	_dock = preload("res://addons/td_balance_dashboard/dashboard_dock.tscn").instantiate()
	_dock.editor_plugin = self
	add_control_to_bottom_panel(_dock, "Balance Dashboard")


func _exit_tree() -> void:
	if _dock:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()
