extends Control

signal monster_drafted(monster: MonsterData)

const MONSTERS_DIR = "res://resources/monsters/"

var available_monsters: Array[MonsterData] = []
var offered_monsters: Array[MonsterData] = []

@onready var container: HBoxContainer = $Panel/VBoxContainer/HBoxContainer

func _ready() -> void:
	available_monsters = RunState.global_monsters_pool.duplicate()
	visible = false

func show_reward() -> void:
	# Pick 3 random monsters
	offered_monsters.clear()
	
	for child in container.get_children():
		child.queue_free()
		
	if available_monsters.is_empty():
		return
		
	for i in range(3):
		var monster = available_monsters.pick_random()
		offered_monsters.append(monster)
		
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(120, 160)
		
		var cap = RunState.get_placement_cap(monster)
		
		if cap == 0:
			btn.text = "NEW!\n" + monster.display_name + "\nCost: " + str(monster.placement_cost)
		else:
			btn.text = "UP CAP!\n" + monster.display_name + "\nCost: " + str(monster.placement_cost) + "\nCap: " + str(cap) + "->" + str(cap+1)
			
		btn.pressed.connect(_on_monster_selected.bind(monster))
		container.add_child(btn)
		
	visible = true

func _on_monster_selected(monster: MonsterData) -> void:
	RunState.draft_monster(monster)
	monster_drafted.emit(monster)
	visible = false
