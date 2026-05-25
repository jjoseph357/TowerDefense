extends Control

signal upgrade_purchased(upgrade: UpgradeData, monster: Node2D)

@onready var container := $Panel/VBoxContainer/HBoxContainer
@onready var title_label := $Panel/VBoxContainer/TitleLabel
@onready var close_btn := $Panel/VBoxContainer/CloseButton

var current_monster: Node2D = null

func _ready() -> void:
	visible = false
	close_btn.pressed.connect(func(): visible = false)

func show_for_monster(monster: Node2D) -> void:
	current_monster = monster
	title_label.text = "Upgrading: " + monster.data.display_name
	
	for child in container.get_children():
		child.queue_free()
		
	var base_cost = monster.data.upgrade_cost_base
	var applied_count = monster.applied_upgrades.size()
	
	for i in range(3):
		var vbox = VBoxContainer.new()
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(160, 200)
		
		if i < monster.offered_upgrades.size():
			var upg = monster.offered_upgrades[i]
			
			if monster.applied_upgrades.has(upg):
				btn.text = "PURCHASED\n" + upg.display_name
				btn.disabled = true
			else:
				var cost = int(base_cost * (1.0 + 0.5 * applied_count))
				btn.text = "%s\n\nCost: %dg\n\n%s" % [upg.display_name, cost, upg.description]
				btn.pressed.connect(_on_upgrade_pressed.bind(upg, cost))
				
				# Disable if not enough gold
				if RunState.current_gold < cost:
					btn.disabled = true
		else:
			btn.text = "Empty Slot"
			btn.disabled = true
			
		vbox.add_child(btn)
		container.add_child(vbox)
		
	visible = true

func _on_upgrade_pressed(upgrade: UpgradeData, cost: int) -> void:
	if RunState.current_gold >= cost:
		RunState.current_gold -= cost
		current_monster.applied_upgrades.append(upgrade)
		upgrade_purchased.emit(upgrade, current_monster)
		# Refresh the UI to reflect new costs and purchased state
		show_for_monster(current_monster)
