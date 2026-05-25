@tool
extends EditorPlugin
## TD Monster Editor plugin — Registers the bottom panel dock for creating
## and editing MonsterData and UpgradeData resources.

var _dock: Control


func _enter_tree() -> void:
	_dock = preload("res://addons/td_monster_editor/monster_editor_dock.tscn").instantiate()
	_dock.editor_plugin = self
	add_control_to_bottom_panel(_dock, "Monster Editor")


func _exit_tree() -> void:
	if _dock:
		remove_control_from_bottom_panel(_dock)
		_dock.queue_free()
