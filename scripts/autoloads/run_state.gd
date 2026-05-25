extends Node

## RunState Autoload (Singleton)
## Manages the state of the current roguelike run, including roster and placement caps.

signal roster_changed
signal gold_changed(amount: int)
signal lives_changed(amount: int)

var current_roster: Array[MonsterData] = []
var roster_counts: Dictionary = {} # Dictionary[MonsterData, int] - the draft count / placement cap
var placed_counts: Dictionary = {} # Dictionary[MonsterData, int] - how many are currently placed

var global_upgrades_pool: Array[UpgradeData] = []
var global_monsters_pool: Array[MonsterData] = []

var current_gold: int = 0:
	set(value):
		current_gold = value
		gold_changed.emit(current_gold)

var current_lives: int = 0:
	set(value):
		current_lives = max(0, value)
		lives_changed.emit(current_lives)

var current_level_index: int = 0
var current_level_data: LevelData = null

func _ready() -> void:
	_load_all_upgrades()
	_load_all_monsters()

func _load_all_monsters() -> void:
	var dir = DirAccess.open("res://resources/monsters/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load("res://resources/monsters/" + file_name) as MonsterData
				if res:
					global_monsters_pool.append(res)
			file_name = dir.get_next()

func _load_all_upgrades() -> void:
	var dir = DirAccess.open("res://resources/upgrades/")
	if dir:
		dir.list_dir_begin()
		var file_name = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with(".tres"):
				var res = load("res://resources/upgrades/" + file_name) as UpgradeData
				if res:
					global_upgrades_pool.append(res)
			file_name = dir.get_next()

func start_run(starting_gold: int = 200, starting_lives: int = 20) -> void:
	current_roster.clear()
	roster_counts.clear()
	placed_counts.clear()
	current_gold = starting_gold
	current_lives = starting_lives
	current_level_index = 0
	current_level_data = null
	roster_changed.emit()

func draft_monster(monster: MonsterData) -> void:
	if roster_counts.has(monster):
		roster_counts[monster] += 1
	else:
		roster_counts[monster] = 1
		current_roster.append(monster)
	roster_changed.emit()

func get_placement_cap(monster: MonsterData) -> int:
	return roster_counts.get(monster, 0)

func get_placed_count(monster: MonsterData) -> int:
	return placed_counts.get(monster, 0)

func can_place_monster(monster: MonsterData) -> bool:
	return get_placed_count(monster) < get_placement_cap(monster)

func place_monster(monster: MonsterData) -> void:
	if placed_counts.has(monster):
		placed_counts[monster] += 1
	else:
		placed_counts[monster] = 1
	roster_changed.emit()

func remove_placed_monster(monster: MonsterData) -> void:
	# Decrement placed count
	if placed_counts.has(monster):
		placed_counts[monster] = max(0, placed_counts[monster] - 1)
		
	# Decrement roster count (the cap) to simulate permadeath
	if roster_counts.has(monster):
		roster_counts[monster] = max(0, roster_counts[monster] - 1)
		if roster_counts[monster] == 0:
			roster_counts.erase(monster)
			current_roster.erase(monster)
			
	roster_changed.emit()
