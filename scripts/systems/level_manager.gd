extends Node

signal gold_changed(new_amount: int)
signal lives_changed(new_amount: int)
signal round_started(round_number: int)
signal round_ended
signal game_over
signal level_won

@export var level_data: LevelData
@export var reward_popup: Node

var current_gold: int = 0:
	set(value):
		current_gold = value
		gold_changed.emit(current_gold)

var current_lives: int = 20:
	set(value):
		current_lives = max(0, value)
		lives_changed.emit(current_lives)
		if current_lives == 0:
			game_over.emit()

var current_round_index: int = -1
var enemies_to_spawn: Array[EnemyData] = []
var active_enemies: int = 0
var spawning: bool = false

@onready var spawn_timer := Timer.new()
@onready var path_node: Path2D = get_parent().get_node_or_null("Path2D")

func _ready() -> void:
	add_child(spawn_timer)
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	
	if RunState.current_level_data:
		level_data = RunState.current_level_data
		
	if level_data:
		current_gold = level_data.starting_gold
	else:
		current_gold = 200
	
	current_lives = 20
	
	level_won.connect(_on_level_won)

func _on_level_won() -> void:
	RunState.current_level_index += 1
	get_tree().change_scene_to_file("res://scenes/ui/adventure_map.tscn")


func start_next_round() -> void:
	if not level_data or current_round_index >= level_data.rounds.size() - 1:
		return
		
	if spawning or active_enemies > 0:
		return
		
	current_round_index += 1
	var rd: RoundData = level_data.rounds[current_round_index]
	
	_build_spawn_queue(rd)
	
	round_started.emit(current_round_index + 1)
	spawning = true
	spawn_timer.wait_time = rd.spawn_interval
	spawn_timer.start()


func _build_spawn_queue(rd: RoundData) -> void:
	enemies_to_spawn.clear()
	if rd.enemy_pool.is_empty():
		return
		
	var count := randi_range(rd.spawn_count_min, rd.spawn_count_max)
	for i in count:
		var enemy_data: EnemyData = rd.enemy_pool.pick_random()
		enemies_to_spawn.append(enemy_data)
		
	if rd.has_boss and not level_data.boss_pool.is_empty():
		enemies_to_spawn.append(level_data.boss_pool.pick_random())


func _on_spawn_timer_timeout() -> void:
	if enemies_to_spawn.is_empty():
		spawning = false
		spawn_timer.stop()
		return
		
	var enemy_data = enemies_to_spawn.pop_front()
	_spawn_enemy(enemy_data)


func _spawn_enemy(enemy_data: EnemyData) -> void:
	if not path_node:
		push_error("No Path2D found to spawn enemies on.")
		return
		
	var enemy_scene: PackedScene = enemy_data.scene
	if not enemy_scene:
		push_error("EnemyData has no scene assigned: " + enemy_data.display_name)
		return
		
	var enemy_instance = enemy_scene.instantiate()
	enemy_instance.data = enemy_data
	
	# Connect signals
	enemy_instance.died.connect(_on_enemy_died)
	enemy_instance.reached_exit.connect(_on_enemy_reached_exit)
	
	path_node.add_child(enemy_instance)
	active_enemies += 1


func _on_enemy_died(reward: int) -> void:
	current_gold += reward
	active_enemies -= 1
	_check_round_end()


func _on_enemy_reached_exit(lives_cost: int) -> void:
	current_lives -= lives_cost
	active_enemies -= 1
	_check_round_end()


func _check_round_end() -> void:
	if not spawning and active_enemies <= 0:
		round_ended.emit()
		
		if current_round_index >= level_data.rounds.size() - 1:
			level_won.emit()
		else:
			if reward_popup and reward_popup.has_method("show_reward"):
				reward_popup.show_reward()
