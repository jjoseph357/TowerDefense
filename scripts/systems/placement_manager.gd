extends Node

@export var level_manager: Node

var selected_monster_data: MonsterData = null
var placement_preview: ColorRect

func _ready() -> void:
	placement_preview = ColorRect.new()
	placement_preview.size = Vector2(GameConfig.TILE_SIZE, GameConfig.TILE_SIZE)
	placement_preview.color = Color(1, 1, 1, 0.5)
	placement_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placement_preview.visible = false
	add_child(placement_preview)


func select_monster(monster_data: MonsterData) -> void:
	selected_monster_data = monster_data
	placement_preview.visible = true


func deselect_monster() -> void:
	selected_monster_data = null
	placement_preview.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not selected_monster_data:
		return
		
	if event is InputEventMouseMotion:
		var pos := get_viewport().get_mouse_position()
		var snapped := Vector2(
			snappedf(pos.x - GameConfig.TILE_SIZE / 2.0, GameConfig.TILE_SIZE),
			snappedf(pos.y - GameConfig.TILE_SIZE / 2.0, GameConfig.TILE_SIZE)
		)
		placement_preview.position = snapped
		
		# Simple preview color logic based on zones (stubbed for now)
		if level_manager and level_manager.current_gold >= selected_monster_data.placement_cost:
			placement_preview.color = Color(0, 1, 0, 0.5)
		else:
			placement_preview.color = Color(1, 0, 0, 0.5)
			
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_attempt_placement()
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
		deselect_monster()


func _attempt_placement() -> void:
	if not selected_monster_data or not level_manager:
		return
		
	if level_manager.current_gold < selected_monster_data.placement_cost:
		print("Not enough gold!")
		return
		
	if not RunState.can_place_monster(selected_monster_data):
		print("Placement limit reached!")
		return
		
	# Check placement zones here (stubbed, assuming valid for now)
	var is_valid := true
	
	if is_valid:
		level_manager.current_gold -= selected_monster_data.placement_cost
		
		var monster_scene: PackedScene = selected_monster_data.scene
		var instance = monster_scene.instantiate()
		instance.data = selected_monster_data
		
		# Center on the preview tile
		instance.global_position = placement_preview.position + Vector2(GameConfig.TILE_SIZE / 2.0, GameConfig.TILE_SIZE / 2.0)
		
		# Add to level
		get_parent().add_child(instance)
		
		# Connect upgrade panel
		var upgrade_panel = get_parent().get_node_or_null("UpgradePanelCanvas/UpgradePanel")
		if upgrade_panel:
			instance.monster_clicked.connect(upgrade_panel.show_for_monster)
		
		RunState.place_monster(selected_monster_data)
		
		deselect_monster()
