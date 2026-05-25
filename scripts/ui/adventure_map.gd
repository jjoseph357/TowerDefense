extends Control

@onready var container = $VBoxContainer/LevelList

var all_levels: Array[LevelData] = []

func _ready() -> void:
	_load_levels()
	_build_ui()

func _load_levels() -> void:
	var dir = DirAccess.open("res://resources/levels/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load("res://resources/levels/" + file_name) as LevelData
				if res:
					all_levels.append(res)
			file_name = dir.get_next()
	
	# Sort levels by filename (e.g. level_1, level_2)
	all_levels.sort_custom(func(a, b): return a.resource_path < b.resource_path)

func _build_ui() -> void:
	for child in container.get_children():
		child.queue_free()
		
	var current_idx = RunState.current_level_index
	
	for i in range(all_levels.size()):
		var level_data = all_levels[i]
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(300, 60)
		btn.text = "Level %d: %s" % [(i + 1), level_data.display_name]
		
		if i > current_idx:
			btn.disabled = true
			btn.text += " (LOCKED)"
		else:
			if i < current_idx:
				btn.text += " (CLEARED)"
			btn.pressed.connect(_on_level_selected.bind(level_data))
			
		container.add_child(btn)

func _on_level_selected(level_data: LevelData) -> void:
	# Determine which level we actually clicked and load its scene
	if level_data.level_scene and not level_data.level_scene.is_empty():
		RunState.current_level_data = level_data
		get_tree().change_scene_to_file(level_data.level_scene)
	else:
		push_error("LevelData has no level_scene assigned!")
