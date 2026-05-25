extends Control

const MONSTERS_DIR = "res://resources/monsters/"
const REQUIRED_SELECTIONS = 3

var available_monsters: Array[MonsterData] = []
var selected_monsters: Array[MonsterData] = []

@onready var grid: GridContainer = $CenterContainer/VBoxContainer/GridContainer
@onready var confirm_btn: Button = $CenterContainer/VBoxContainer/ConfirmButton
@onready var status_label: Label = $CenterContainer/VBoxContainer/StatusLabel

func _ready() -> void:
	available_monsters = RunState.global_monsters_pool.duplicate()
	_populate_grid()
	_update_ui()
	confirm_btn.pressed.connect(_on_confirm_pressed)

func _populate_grid() -> void:
	if available_monsters.is_empty():
		return
		
	# Pick 9 random monsters (allowing duplicates)
	for i in range(9):
		var monster = available_monsters.pick_random()
		
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(120, 120)
		btn.text = monster.display_name + "\nCost: " + str(monster.placement_cost)
		
		# We need a way to show selection state visually
		btn.toggle_mode = true
		btn.toggled.connect(func(toggled: bool): _on_monster_toggled(toggled, monster, btn))
		
		grid.add_child(btn)

func _on_monster_toggled(toggled: bool, monster: MonsterData, btn: Button) -> void:
	if toggled:
		if selected_monsters.size() >= REQUIRED_SELECTIONS:
			# Prevent selecting more than required
			btn.button_pressed = false
			return
		selected_monsters.append(monster)
	else:
		selected_monsters.erase(monster)
		
	_update_ui()

func _update_ui() -> void:
	var count = selected_monsters.size()
	status_label.text = "Selected: %d / %d" % [count, REQUIRED_SELECTIONS]
	confirm_btn.disabled = count != REQUIRED_SELECTIONS

func _on_confirm_pressed() -> void:
	if selected_monsters.size() == REQUIRED_SELECTIONS:
		RunState.start_run()
		for m in selected_monsters:
			RunState.draft_monster(m)
		
		get_tree().change_scene_to_file("res://scenes/levels/level_template.tscn")
