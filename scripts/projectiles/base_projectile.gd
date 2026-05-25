extends Area2D

@export var speed: float = 300.0
@export var damage: float = 10.0

var target: Node2D = null

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	area_entered.connect(_on_area_entered)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		queue_free()
		return
	
	var dir := global_position.direction_to(target.global_position)
	global_position += dir * speed * delta
	rotation = dir.angle()


func _on_body_entered(body: Node2D) -> void:
	if body == target:
		_hit_target()


func _on_area_entered(area: Area2D) -> void:
	# Enemies are Area2D in this setup
	if area == target:
		_hit_target()


func _hit_target() -> void:
	if target.has_method("take_damage"):
		target.take_damage(damage)
	queue_free()
