extends PathFollow2D

signal died(gold: int)
signal reached_exit(lives: int)

@export var data: EnemyData

var current_hp: float = 0.0

@onready var hp_bar: ProgressBar = $HPBar
@onready var visual_rect: ColorRect = $Area2D/ColorRect
@onready var attack_range_area: Area2D = $AttackRangeArea
@onready var attack_timer: Timer = $AttackTimer

var current_target: Node2D = null

func _ready() -> void:
	if data:
		current_hp = data.hp
		$Area2D/ColorRect.color = Color.RED if data.is_boss else Color.ORANGE
		# Add a basic label for debug
		$Area2D/Label.text = data.display_name
	else:
		current_hp = 100.0
		
	hp_bar.max_value = data.hp if data else 100.0
	hp_bar.value = current_hp
	
	attack_timer.wait_time = 1.0
	attack_timer.timeout.connect(_on_attack_timer_timeout)


func _physics_process(delta: float) -> void:
	if not data:
		return
		
	if is_instance_valid(current_target) and current_target.has_method("take_damage"):
		return # Stop moving, attacking
	
	# Look for new target
	var targets = attack_range_area.get_overlapping_areas()
	for t in targets:
		var root = t.get_parent()
		if root.is_in_group("monsters") and root.has_method("take_damage"):
			current_target = root
			attack_timer.start()
			return # Found target, stop moving
			
	# If no target, stop timer
	if not attack_timer.is_stopped():
		attack_timer.stop()
		
	progress += data.speed * delta
	
	# Reached end of path
	if progress_ratio >= 1.0:
		reached_exit.emit(data.lives_cost)
		queue_free()


func _on_attack_timer_timeout() -> void:
	if is_instance_valid(current_target) and current_target.has_method("take_damage"):
		current_target.take_damage(data.damage if data else 10.0)
	else:
		current_target = null


func take_damage(amount: float) -> void:
	if not data:
		return
	
	# Very basic damage calculation
	var actual_damage := maxf(1.0, amount - data.armor)
	current_hp -= actual_damage
	hp_bar.value = current_hp
	
	# Hit flash
	var original_color = visual_rect.color
	visual_rect.color = Color(1, 1, 1, 1) # Flash white
	var tween = create_tween()
	tween.tween_property(visual_rect, "color", original_color, 0.1)
	
	if current_hp <= 0:
		died.emit(data.reward_gold)
		queue_free()
