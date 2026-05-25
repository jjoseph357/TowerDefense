@tool
extends Control
## Balance Dashboard dock — Read-only analysis tool.
## Displays data tables for monsters and enemies, showing calculated DPS,
## economy flows, and difficulty curves.

var editor_plugin: EditorPlugin

const MONSTER_DIR := "res://resources/monsters/"
const ENEMY_DIR := "res://resources/enemies/"
const LEVEL_DIR := "res://resources/levels/"

var _monster_list: Array[MonsterData] = []
var _enemy_list: Array[EnemyData] = []
var _level_list: Array[LevelData] = []

# UI References
var _monster_tree: Tree
var _enemy_tree: Tree
var _level_tree: Tree
var _status_label: Label


func _ready() -> void:
	_build_ui()
	# Scan resources after a tiny delay so the UI is ready.
	call_deferred("_scan_and_refresh")


func _build_ui() -> void:
	var root_vbox := VBoxContainer.new()
	root_vbox.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(root_vbox)

	# Header
	var header := HBoxContainer.new()
	root_vbox.add_child(header)

	var title := Label.new()
	title.text = "⚖️ Balance Dashboard"
	title.add_theme_font_size_override("font_size", 16)
	header.add_child(title)

	header.add_child(Control.new()) # Spacer

	var refresh_btn := Button.new()
	refresh_btn.text = "🔄 Refresh Data"
	refresh_btn.pressed.connect(_scan_and_refresh)
	header.add_child(refresh_btn)

	root_vbox.add_child(HSeparator.new())

	# Tabs
	var tab_container := TabContainer.new()
	tab_container.size_flags_vertical = SIZE_EXPAND_FILL
	root_vbox.add_child(tab_container)

	# --- Monsters Tab ---
	var m_panel := VBoxContainer.new()
	m_panel.name = "Monsters (Towers)"
	tab_container.add_child(m_panel)

	_monster_tree = Tree.new()
	_monster_tree.size_flags_vertical = SIZE_EXPAND_FILL
	_monster_tree.columns = 7
	_monster_tree.set_column_title(0, "Name")
	_monster_tree.set_column_title(1, "Cost")
	_monster_tree.set_column_title(2, "DPS")
	_monster_tree.set_column_title(3, "DPS / 100g")
	_monster_tree.set_column_title(4, "HP / 100g")
	_monster_tree.set_column_title(5, "Range")
	_monster_tree.set_column_title(6, "Type")
	_monster_tree.column_titles_visible = true
	_monster_tree.hide_root = true
	m_panel.add_child(_monster_tree)

	# --- Enemies Tab ---
	var e_panel := VBoxContainer.new()
	e_panel.name = "Enemies"
	tab_container.add_child(e_panel)

	_enemy_tree = Tree.new()
	_enemy_tree.size_flags_vertical = SIZE_EXPAND_FILL
	_enemy_tree.columns = 7
	_enemy_tree.set_column_title(0, "Name")
	_enemy_tree.set_column_title(1, "HP")
	_enemy_tree.set_column_title(2, "Speed")
	_enemy_tree.set_column_title(3, "Armor")
	_enemy_tree.set_column_title(4, "Reward")
	_enemy_tree.set_column_title(5, "HP/Reward Ratio")
	_enemy_tree.set_column_title(6, "Is Boss")
	_enemy_tree.column_titles_visible = true
	_enemy_tree.hide_root = true
	e_panel.add_child(_enemy_tree)

	# --- Levels Tab ---
	var l_panel := VBoxContainer.new()
	l_panel.name = "Level Economy"
	tab_container.add_child(l_panel)

	_level_tree = Tree.new()
	_level_tree.size_flags_vertical = SIZE_EXPAND_FILL
	_level_tree.columns = 5
	_level_tree.set_column_title(0, "Level")
	_level_tree.set_column_title(1, "Start Gold")
	_level_tree.set_column_title(2, "Total HP")
	_level_tree.set_column_title(3, "Total Reward")
	_level_tree.set_column_title(4, "Rounds")
	_level_tree.column_titles_visible = true
	_level_tree.hide_root = true
	l_panel.add_child(_level_tree)

	root_vbox.add_child(HSeparator.new())

	_status_label = Label.new()
	_status_label.text = "Ready"
	_status_label.modulate.a = 0.5
	_status_label.add_theme_font_size_override("font_size", 11)
	root_vbox.add_child(_status_label)


func _scan_and_refresh() -> void:
	_monster_list.clear()
	_enemy_list.clear()
	_level_list.clear()

	_scan_dir(MONSTER_DIR, _monster_list)
	_scan_dir(ENEMY_DIR, _enemy_list)
	_scan_dir(LEVEL_DIR, _level_list)

	_populate_monster_tree()
	_populate_enemy_tree()
	_populate_level_tree()

	_status_label.text = "Loaded %d monsters, %d enemies, %d levels." % [
		_monster_list.size(), _enemy_list.size(), _level_list.size()
	]


func _scan_dir(dir_path: String, target_array: Array) -> void:
	if not DirAccess.dir_exists_absolute(dir_path):
		return
	var dir := DirAccess.open(dir_path)
	if not dir:
		return
	dir.list_dir_begin()
	var file_name := dir.get_next()
	while file_name != "":
		if file_name.ends_with(".tres") or file_name.ends_with(".res"):
			var res := ResourceLoader.load(dir_path + file_name)
			if res:
				target_array.append(res)
		file_name = dir.get_next()
	dir.list_dir_end()


func _populate_monster_tree() -> void:
	_monster_tree.clear()
	var root := _monster_tree.create_item()

	for m: MonsterData in _monster_list:
		var item := _monster_tree.create_item(root)
		item.set_text(0, m.display_name if m.display_name else str(m.id))
		item.set_text(1, str(m.placement_cost))

		var dps := m.attack_damage * m.attack_speed
		item.set_text(2, "%.1f" % dps)

		var cost_factor := maxf(1.0, float(m.placement_cost)) / 100.0
		var dps_per_100 := dps / cost_factor
		item.set_text(3, "%.1f" % dps_per_100)

		# Color code efficiency (arbitrary threshold for demonstration)
		if dps_per_100 > 30.0:
			item.set_custom_color(3, Color.GREEN)
		elif dps_per_100 < 5.0:
			item.set_custom_color(3, Color.RED)

		var hp_per_100 := float(m.hp) / cost_factor
		item.set_text(4, "%.1f" % hp_per_100)
		if hp_per_100 > 500.0:
			item.set_custom_color(4, Color.GREEN)

		item.set_text(5, str(m.range_radius))
		item.set_text(6, m.attack_type)


func _populate_enemy_tree() -> void:
	_enemy_tree.clear()
	var root := _enemy_tree.create_item()

	for e: EnemyData in _enemy_list:
		var item := _enemy_tree.create_item(root)
		item.set_text(0, e.display_name if e.display_name else str(e.id))
		item.set_text(1, str(e.hp))
		item.set_text(2, str(e.speed))
		item.set_text(3, str(e.armor))
		item.set_text(4, str(e.reward_gold))

		var ratio := float(e.hp) / maxf(1.0, float(e.reward_gold))
		item.set_text(5, "%.1f" % ratio)

		if ratio > 50.0:
			item.set_custom_color(5, Color.RED) # Player has to deal 50+ damage per 1 gold
		elif ratio < 5.0:
			item.set_custom_color(5, Color.GREEN) # Very lucrative enemy

		item.set_text(6, "Yes" if e.is_boss else "No")
		if e.is_boss:
			item.set_custom_color(6, Color.RED)


func _populate_level_tree() -> void:
	_level_tree.clear()
	var root := _level_tree.create_item()

	for l: LevelData in _level_list:
		var item := _level_tree.create_item(root)
		item.set_text(0, l.display_name if l.display_name else str(l.id))
		item.set_text(1, str(l.starting_gold))

		var total_hp := 0
		var total_reward := 0

		# Calculate approximate HP and reward for the level
		for rd in l.rounds:
			if rd.enemy_pool.size() > 0:
				# Average stats of the pool
				var avg_hp := 0.0
				var avg_rew := 0.0
				for e in rd.enemy_pool:
					avg_hp += e.hp
					avg_rew += e.reward_gold
				avg_hp /= float(rd.enemy_pool.size())
				avg_rew /= float(rd.enemy_pool.size())

				var avg_count := (rd.spawn_count_min + rd.spawn_count_max) / 2.0
				total_hp += int(avg_hp * avg_count)
				total_reward += int(avg_rew * avg_count)

			# Boss stats
			if rd.has_boss and l.boss_pool.size() > 0:
				var avg_b_hp := 0.0
				var avg_b_rew := 0.0
				for b in l.boss_pool:
					avg_b_hp += b.hp
					avg_b_rew += b.reward_gold
				total_hp += int(avg_b_hp / l.boss_pool.size())
				total_reward += int(avg_b_rew / l.boss_pool.size())

		item.set_text(2, str(total_hp))
		item.set_text(3, str(total_reward))
		item.set_text(4, str(l.rounds.size()))
