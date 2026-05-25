extends Node2D

signal monster_clicked(monster_node)

@export var data: MonsterData

var current_hp: float = 0.0

var offered_upgrades: Array[UpgradeData] = []
var applied_upgrades: Array[UpgradeData] = []

@onready var hp_bar: ProgressBar = $HPBar
@onready var visual_rect: ColorRect = $ColorRect

@onready var attack_timer := $AttackTimer
@onready var range_area := $RangeArea
@onready var range_shape := $RangeArea/CollisionShape2D
@onready var hitbox_area := $HitboxArea

const PROJECTILE_SCENE = preload("res://scenes/projectiles/base_projectile.tscn")

func _ready() -> void:
	if data:
		# Set up base stats initially
		current_hp = data.hp
		hp_bar.max_value = data.hp
		hp_bar.value = current_hp
		
		# Set up visuals
		$ColorRect.color = Color.AQUA if data.species == "slime" else Color.GREEN
		$Label.text = data.display_name
		
		attack_timer.timeout.connect(_on_attack_timer_timeout)
		attack_timer.start()
		
		# Assign 3 random upgrades
		_assign_random_upgrades()
		
		# Connect input event for clicking
		hitbox_area.input_event.connect(_on_hitbox_input_event)
		
		update_stats()

func update_stats() -> void:
	if not data:
		return
		
	var actual_range = data.range_radius
	var actual_attack_speed = data.attack_speed
	var actual_max_hp = float(data.hp)
	
	for upg in applied_upgrades:
		if upg.stat_modifiers.has("range_radius"):
			actual_range *= upg.stat_modifiers["range_radius"]
		if upg.stat_modifiers.has("attack_speed"):
			actual_attack_speed *= upg.stat_modifiers["attack_speed"]
		if upg.stat_modifiers.has("hp"):
			actual_max_hp *= upg.stat_modifiers["hp"]
			
	# Apply range
	var circle := CircleShape2D.new()
	circle.radius = actual_range
	range_shape.shape = circle
	
	# Apply attack speed
	attack_timer.wait_time = 1.0 / maxf(0.1, actual_attack_speed)
	
	# Apply HP (increase current HP by the same ratio so they don't die instantly)
	var old_max = hp_bar.max_value
	hp_bar.max_value = actual_max_hp
	if old_max > 0:
		current_hp *= (actual_max_hp / old_max)
	hp_bar.value = current_hp


func _assign_random_upgrades() -> void:
	# If monster has a specific pool, use it; otherwise use global pool
	var pool = data.upgrade_pool if data.upgrade_pool.size() > 0 else RunState.global_upgrades_pool
	if pool.is_empty():
		return
		
	var pool_copy = pool.duplicate()
	pool_copy.shuffle()
	
	for i in range(min(3, pool_copy.size())):
		offered_upgrades.append(pool_copy[i])

func _on_hitbox_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		monster_clicked.emit(self)


func _on_attack_timer_timeout() -> void:
	if not data:
		return
		
	var target = _get_best_target()
	if target:
		_attack(target)


func _get_best_target() -> Node2D:
	var enemies: Array[Area2D] = range_area.get_overlapping_areas()
	var best_target: Node2D = null
	var max_progress: float = -1.0
	
	for area in enemies:
		# The Area2D is a child of the PathFollow2D (the actual enemy)
		var enemy_root = area.get_parent()
		if enemy_root is PathFollow2D and enemy_root.is_in_group("enemies"):
			# Targeting strategy: furthest along the path
			if enemy_root.progress > max_progress:
				max_progress = enemy_root.progress
				best_target = enemy_root
				
	return best_target


func _attack(target: Node2D) -> void:
	# Calculate actual damage based on applied upgrades
	var actual_damage = data.attack_damage
	for upg in applied_upgrades:
		if upg.stat_modifiers.has("attack_damage"):
			actual_damage *= upg.stat_modifiers["attack_damage"]

	if data.attack_type == "projectile":
		var proj = PROJECTILE_SCENE.instantiate()
		proj.global_position = global_position
		proj.target = target
		proj.damage = actual_damage
		# Add to level to avoid following the tower's transform
		get_tree().current_scene.add_child(proj)
	elif data.attack_type == "melee":
		# Instant damage
		if target.has_method("take_damage"):
			target.take_damage(actual_damage)


func take_damage(amount: float) -> void:
	if not data:
		return
		
	current_hp -= amount
	hp_bar.value = current_hp
	
	# Hit flash
	var original_color = visual_rect.color
	visual_rect.color = Color(1, 1, 1, 1) # Flash white
	var tween = create_tween()
	tween.tween_property(visual_rect, "color", original_color, 0.1)
	
	if current_hp <= 0:
		RunState.remove_placed_monster(data)
		queue_free()
