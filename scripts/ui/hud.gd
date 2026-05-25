extends CanvasLayer

@export var level_manager: Node
@export var placement_manager: Node

@onready var gold_label := $Panel/HBoxContainer/GoldLabel
@onready var lives_label := $Panel/HBoxContainer/LivesLabel
@onready var round_label := $Panel/HBoxContainer/RoundLabel
@onready var start_round_btn := $Panel/HBoxContainer/StartRoundBtn
@onready var monster_btn_container := $BottomPanel/HBoxContainer

var _monster_buttons: Dictionary = {}

func _ready() -> void:
	if level_manager:
		level_manager.gold_changed.connect(_on_gold_changed)
		level_manager.lives_changed.connect(_on_lives_changed)
		level_manager.round_started.connect(_on_round_started)
		level_manager.round_ended.connect(_on_round_ended)
		level_manager.game_over.connect(_on_game_over)
		level_manager.level_won.connect(_on_level_won)
		
		# Initial update
		_on_gold_changed(level_manager.current_gold)
		_on_lives_changed(level_manager.current_lives)
	
	start_round_btn.pressed.connect(_on_start_round_pressed)
	
	RunState.roster_changed.connect(_update_monster_buttons)
	_update_monster_buttons()

func _update_monster_buttons() -> void:
	for child in monster_btn_container.get_children():
		child.queue_free()
	_monster_buttons.clear()
	
	for monster in RunState.current_roster:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(150, 40)
		btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		
		var placed = RunState.get_placed_count(monster)
		var cap = RunState.get_placement_cap(monster)
		
		btn.text = "%s (%dg)\n[%d/%d Placed]" % [monster.display_name, monster.placement_cost, placed, cap]
		btn.pressed.connect(_on_monster_selected.bind(monster))
		
		if level_manager:
			btn.disabled = level_manager.current_gold < monster.placement_cost or placed >= cap
			
		monster_btn_container.add_child(btn)
		_monster_buttons[monster] = btn

func _on_gold_changed(amount: int) -> void:
	gold_label.text = "Gold: %d" % amount
	_update_monster_buttons()

func _on_lives_changed(amount: int) -> void:
	lives_label.text = "Lives: %d" % amount

func _on_round_started(round_num: int) -> void:
	round_label.text = "Round: %d" % round_num
	start_round_btn.disabled = true

func _on_round_ended() -> void:
	start_round_btn.disabled = false

func _on_game_over() -> void:
	round_label.text = "GAME OVER"
	start_round_btn.disabled = true

func _on_level_won() -> void:
	round_label.text = "LEVEL COMPLETE"
	start_round_btn.disabled = true

func _on_start_round_pressed() -> void:
	if level_manager:
		level_manager.start_next_round()

func _on_monster_selected(data: MonsterData) -> void:
	if placement_manager:
		placement_manager.select_monster(data)
