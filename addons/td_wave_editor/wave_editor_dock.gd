@tool
extends Control
## Wave Editor dock — table-based editor for configuring rounds per level.
## Shows a level selector, round table with inline editing, enemy pool pickers,
## and a visual timeline preview.

var editor_plugin: EditorPlugin

const LEVEL_DIR := "res://resources/levels/"
const ENEMY_DIR := "res://resources/enemies/"

var _level_list: Array[LevelData] = []
var _enemy_list: Array[EnemyData] = []
var _selected_level: LevelData
var _selected_round_index: int = -1

# UI references.
var _level_option: OptionButton
var _round_container: VBoxContainer
var _timeline_bar: Control
var _boss_pool_list: ItemList
var _status: Label
var _validation_label: Label
var _level_id: LineEdit
var _level_name: LineEdit
var _level_difficulty: SpinBox
var _level_gold: SpinBox


func _ready() -> void:
	_build_ui()
	_scan_resources()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(root)

	# Header.
	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "🌊 Wave / Round Editor"
	title.add_theme_font_size_override("font_size", 16)
	header.add_child(title)

	# Level selector.
	root.add_child(HSeparator.new())
	var level_bar := HBoxContainer.new()
	root.add_child(level_bar)

	var level_label := Label.new()
	level_label.text = "Level:"
	level_bar.add_child(level_label)

	_level_option = OptionButton.new()
	_level_option.size_flags_horizontal = SIZE_EXPAND_FILL
	_level_option.item_selected.connect(_on_level_selected)
	level_bar.add_child(_level_option)

	var new_level_btn := Button.new()
	new_level_btn.text = "➕ New Level"
	new_level_btn.pressed.connect(_on_new_level)
	level_bar.add_child(new_level_btn)

	# Level properties.
	var props := HBoxContainer.new()
	root.add_child(props)

	_level_id = _add_line_edit_h(props, "ID:", 80)
	_level_name = _add_line_edit_h(props, "Name:", 120)

	var diff_lbl := Label.new()
	diff_lbl.text = "  Difficulty:"
	props.add_child(diff_lbl)
	_level_difficulty = SpinBox.new()
	_level_difficulty.min_value = 1
	_level_difficulty.max_value = 5
	_level_difficulty.value = 1
	props.add_child(_level_difficulty)

	var gold_lbl := Label.new()
	gold_lbl.text = "  Start Gold:"
	props.add_child(gold_lbl)
	_level_gold = SpinBox.new()
	_level_gold.min_value = 0
	_level_gold.max_value = 9999
	_level_gold.step = 25
	_level_gold.value = 200
	props.add_child(_level_gold)

	root.add_child(HSeparator.new())

	# Main content: split between rounds and boss pool.
	var split := HSplitContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	split.split_offset = -180
	root.add_child(split)

	# Rounds table (left side).
	var rounds_panel := VBoxContainer.new()
	rounds_panel.size_flags_horizontal = SIZE_EXPAND_FILL
	split.add_child(rounds_panel)

	var rounds_header := HBoxContainer.new()
	rounds_panel.add_child(rounds_header)

	var rounds_title := Label.new()
	rounds_title.text = "Rounds"
	rounds_title.add_theme_font_size_override("font_size", 14)
	rounds_header.add_child(rounds_title)

	rounds_header.add_child(Control.new())  # Spacer.

	var add_round_btn := Button.new()
	add_round_btn.text = "➕ Add Round"
	add_round_btn.pressed.connect(_on_add_round)
	rounds_header.add_child(add_round_btn)

	var add5_btn := Button.new()
	add5_btn.text = "➕ Add 5 Rounds"
	add5_btn.pressed.connect(_on_add_5_rounds)
	rounds_header.add_child(add5_btn)

	var del_round_btn := Button.new()
	del_round_btn.text = "🗑️ Delete Last"
	del_round_btn.pressed.connect(_on_delete_last_round)
	rounds_header.add_child(del_round_btn)

	# Scrollable round list.
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rounds_panel.add_child(scroll)

	_round_container = VBoxContainer.new()
	_round_container.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(_round_container)

	# Timeline preview.
	var timeline_label := Label.new()
	timeline_label.text = "Timeline Preview"
	timeline_label.add_theme_font_size_override("font_size", 12)
	rounds_panel.add_child(timeline_label)

	_timeline_bar = Control.new()
	_timeline_bar.custom_minimum_size.y = 30
	_timeline_bar.draw.connect(_draw_timeline)
	rounds_panel.add_child(_timeline_bar)

	# Boss pool (right side).
	var boss_panel := VBoxContainer.new()
	boss_panel.custom_minimum_size.x = 160
	split.add_child(boss_panel)

	var boss_title := Label.new()
	boss_title.text = "Boss Pool"
	boss_title.add_theme_font_size_override("font_size", 14)
	boss_panel.add_child(boss_title)

	var boss_help := Label.new()
	boss_help.text = "Select bosses available\nfor boss rounds."
	boss_help.add_theme_font_size_override("font_size", 11)
	boss_help.modulate.a = 0.6
	boss_panel.add_child(boss_help)

	_boss_pool_list = ItemList.new()
	_boss_pool_list.size_flags_vertical = SIZE_EXPAND_FILL
	_boss_pool_list.select_mode = ItemList.SELECT_MULTI
	boss_panel.add_child(_boss_pool_list)

	# Validation + controls.
	_validation_label = Label.new()
	_validation_label.modulate = Color(1, 0.7, 0.2)
	_validation_label.add_theme_font_size_override("font_size", 11)
	root.add_child(_validation_label)

	var bottom := HBoxContainer.new()
	root.add_child(bottom)

	var save_btn := Button.new()
	save_btn.text = "💾 Save Level"
	save_btn.pressed.connect(_on_save)
	bottom.add_child(save_btn)

	var refresh_btn := Button.new()
	refresh_btn.text = "🔄 Refresh"
	refresh_btn.pressed.connect(_scan_resources)
	bottom.add_child(refresh_btn)

	_status = Label.new()
	_status.text = "Ready"
	_status.modulate.a = 0.5
	_status.add_theme_font_size_override("font_size", 11)
	_status.size_flags_horizontal = SIZE_EXPAND_FILL
	bottom.add_child(_status)


func _add_line_edit_h(parent: Control, label_text: String, min_width: float) -> LineEdit:
	var lbl := Label.new()
	lbl.text = label_text
	parent.add_child(lbl)
	var edit := LineEdit.new()
	edit.custom_minimum_size.x = min_width
	parent.add_child(edit)
	return edit


# --- Resource scanning ---

func _scan_resources() -> void:
	_level_list.clear()
	_enemy_list.clear()
	_scan_dir(LEVEL_DIR, _level_list)
	_scan_dir(ENEMY_DIR, _enemy_list)
	_refresh_level_dropdown()
	_refresh_boss_pool_list()
	_status.text = "Loaded %d levels, %d enemies" % [_level_list.size(), _enemy_list.size()]


func _scan_dir(dir_path: String, target_array: Array) -> void:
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


func _refresh_level_dropdown() -> void:
	_level_option.clear()
	for l: LevelData in _level_list:
		_level_option.add_item(l.display_name if l.display_name else str(l.id))


func _refresh_boss_pool_list() -> void:
	_boss_pool_list.clear()
	for e: EnemyData in _enemy_list:
		if e.is_boss:
			_boss_pool_list.add_item(e.display_name if e.display_name else str(e.id))
	# Select bosses currently in the level's pool.
	if _selected_level:
		var boss_enemies := _enemy_list.filter(func(e: EnemyData): return e.is_boss)
		for i in boss_enemies.size():
			if boss_enemies[i] in _selected_level.boss_pool:
				_boss_pool_list.select(i, false)


# --- Level selection ---

func _on_level_selected(index: int) -> void:
	if index >= 0 and index < _level_list.size():
		_selected_level = _level_list[index]
		_load_level(_selected_level)


func _load_level(level: LevelData) -> void:
	_level_id.text = str(level.id)
	_level_name.text = level.display_name
	_level_difficulty.value = level.difficulty
	_level_gold.value = level.starting_gold
	_rebuild_round_rows()
	_refresh_boss_pool_list()
	_validate()


# --- Round rows ---

func _rebuild_round_rows() -> void:
	# Clear existing.
	for child in _round_container.get_children():
		child.queue_free()

	if not _selected_level:
		return

	# Column headers.
	var header := HBoxContainer.new()
	_round_container.add_child(header)
	for col_name in ["#", "Enemy Pool", "Min", "Max", "Interval", "Boss?"]:
		var lbl := Label.new()
		lbl.text = col_name
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.custom_minimum_size.x = 60 if col_name != "Enemy Pool" else 200
		header.add_child(lbl)

	# One row per round.
	for i in _selected_level.rounds.size():
		var round_data: RoundData = _selected_level.rounds[i]
		_add_round_row(i, round_data)

	_timeline_bar.queue_redraw()


func _add_round_row(index: int, rd: RoundData) -> void:
	var row := HBoxContainer.new()
	_round_container.add_child(row)

	# Round number.
	var num_label := Label.new()
	num_label.text = str(index + 1)
	num_label.custom_minimum_size.x = 60
	row.add_child(num_label)

	# Enemy pool button (opens picker popup).
	var pool_btn := Button.new()
	var pool_names: PackedStringArray = []
	for e: EnemyData in rd.enemy_pool:
		pool_names.append(e.display_name if e.display_name else str(e.id))
	pool_btn.text = ", ".join(pool_names) if pool_names.size() > 0 else "(click to set)"
	pool_btn.custom_minimum_size.x = 200
	pool_btn.clip_text = true
	pool_btn.pressed.connect(_on_edit_enemy_pool.bind(index))
	row.add_child(pool_btn)

	# Min spawn.
	var min_spin := SpinBox.new()
	min_spin.min_value = 1
	min_spin.max_value = 200
	min_spin.value = rd.spawn_count_min
	min_spin.custom_minimum_size.x = 60
	min_spin.value_changed.connect(func(v: float): rd.spawn_count_min = int(v); _timeline_bar.queue_redraw())
	row.add_child(min_spin)

	# Max spawn.
	var max_spin := SpinBox.new()
	max_spin.min_value = 1
	max_spin.max_value = 200
	max_spin.value = rd.spawn_count_max
	max_spin.custom_minimum_size.x = 60
	max_spin.value_changed.connect(func(v: float): rd.spawn_count_max = int(v); _timeline_bar.queue_redraw())
	row.add_child(max_spin)

	# Spawn interval.
	var interval_spin := SpinBox.new()
	interval_spin.min_value = 0.1
	interval_spin.max_value = 10.0
	interval_spin.step = 0.1
	interval_spin.value = rd.spawn_interval
	interval_spin.custom_minimum_size.x = 60
	interval_spin.value_changed.connect(func(v: float): rd.spawn_interval = v; _timeline_bar.queue_redraw())
	row.add_child(interval_spin)

	# Boss checkbox.
	var boss_check := CheckBox.new()
	boss_check.button_pressed = rd.has_boss
	boss_check.toggled.connect(func(v: bool): rd.has_boss = v; _timeline_bar.queue_redraw())
	row.add_child(boss_check)


func _on_edit_enemy_pool(round_index: int) -> void:
	if not _selected_level or round_index >= _selected_level.rounds.size():
		return
	var rd: RoundData = _selected_level.rounds[round_index]

	# Create a popup dialog with a multi-select list of all enemies.
	var dialog := AcceptDialog.new()
	dialog.title = "Select Enemy Pool — Round %d" % (round_index + 1)
	dialog.size = Vector2i(300, 400)

	var enemy_item_list := ItemList.new()
	enemy_item_list.select_mode = ItemList.SELECT_MULTI
	enemy_item_list.custom_minimum_size = Vector2(280, 350)

	for e: EnemyData in _enemy_list:
		enemy_item_list.add_item(
			"%s (HP:%d SPD:%.0f%s)" % [
				e.display_name if e.display_name else str(e.id),
				e.hp,
				e.speed,
				" ⭐BOSS" if e.is_boss else ""
			]
		)
		# Select if already in pool.
		if e in rd.enemy_pool:
			enemy_item_list.select(enemy_item_list.item_count - 1, false)

	dialog.add_child(enemy_item_list)
	dialog.confirmed.connect(func():
		rd.enemy_pool.clear()
		for idx in enemy_item_list.get_selected_items():
			if idx < _enemy_list.size():
				rd.enemy_pool.append(_enemy_list[idx])
		_rebuild_round_rows()
	)

	add_child(dialog)
	dialog.popup_centered()


# --- Add / Delete rounds ---

func _on_add_round() -> void:
	if not _selected_level:
		return
	var rd := RoundData.new()
	rd.round_number = _selected_level.rounds.size() + 1
	_selected_level.rounds.append(rd)
	_rebuild_round_rows()


func _on_add_5_rounds() -> void:
	if not _selected_level:
		return
	for _i in 5:
		var rd := RoundData.new()
		rd.round_number = _selected_level.rounds.size() + 1
		_selected_level.rounds.append(rd)
	_rebuild_round_rows()


func _on_delete_last_round() -> void:
	if not _selected_level or _selected_level.rounds.is_empty():
		return
	_selected_level.rounds.pop_back()
	_rebuild_round_rows()


# --- New level ---

func _on_new_level() -> void:
	var level := LevelData.new()
	level.id = StringName("level_%d" % (_level_list.size() + 1))
	level.display_name = "New Level %d" % (_level_list.size() + 1)
	level.difficulty = 1
	level.starting_gold = 200
	_level_list.append(level)
	_refresh_level_dropdown()
	_level_option.selected = _level_list.size() - 1
	_selected_level = level
	_load_level(level)
	_status.text = "New level created (unsaved)"


# --- Save ---

func _on_save() -> void:
	if not _selected_level:
		return
	_selected_level.id = StringName(_level_id.text)
	_selected_level.display_name = _level_name.text
	_selected_level.difficulty = int(_level_difficulty.value)
	_selected_level.starting_gold = int(_level_gold.value)

	# Collect boss pool from selection.
	_selected_level.boss_pool.clear()
	var boss_enemies := _enemy_list.filter(func(e: EnemyData): return e.is_boss)
	for idx in _boss_pool_list.get_selected_items():
		if idx < boss_enemies.size():
			_selected_level.boss_pool.append(boss_enemies[idx])

	# Update round numbers.
	for i in _selected_level.rounds.size():
		_selected_level.rounds[i].round_number = i + 1

	var path := LEVEL_DIR + str(_selected_level.id) + ".tres"
	ResourceSaver.save(_selected_level, path)
	_status.text = "Saved: " + path
	_validate()


# --- Timeline preview ---

func _draw_timeline() -> void:
	if not _selected_level or _selected_level.rounds.is_empty():
		return
	var total_w := _timeline_bar.size.x
	var bar_h := _timeline_bar.size.y
	var round_count := _selected_level.rounds.size()
	var round_w := total_w / round_count

	for i in round_count:
		var rd: RoundData = _selected_level.rounds[i]
		var rect := Rect2(i * round_w + 1, 0, round_w - 2, bar_h)

		# Color by density (avg spawn count).
		var avg := (rd.spawn_count_min + rd.spawn_count_max) / 2.0
		var intensity := clampf(avg / 50.0, 0.1, 1.0)
		var color := Color(intensity, 0.3, 1.0 - intensity, 0.7)
		if rd.has_boss:
			color = Color(1, 0.2, 0.2, 0.9)

		_timeline_bar.draw_rect(rect, color)

		# Round number label.
		_timeline_bar.draw_string(
			ThemeDB.fallback_font,
			Vector2(rect.position.x + 2, bar_h - 4),
			str(i + 1),
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			10,
			Color.WHITE
		)


# --- Validation ---

func _validate() -> void:
	var warnings: PackedStringArray = []
	if _selected_level:
		if _selected_level.rounds.is_empty():
			warnings.append("⚠ Level has no rounds")
		for i in _selected_level.rounds.size():
			var rd: RoundData = _selected_level.rounds[i]
			if rd.enemy_pool.is_empty():
				warnings.append("⚠ Round %d has no enemies in pool" % (i + 1))
			if rd.spawn_count_min > rd.spawn_count_max:
				warnings.append("⚠ Round %d: min spawn > max spawn" % (i + 1))
			if rd.has_boss and _selected_level.boss_pool.is_empty():
				warnings.append("⚠ Round %d is a boss round but level has no boss pool" % (i + 1))

	if warnings.size() > 0:
		_validation_label.text = "\n".join(warnings)
	else:
		_validation_label.text = "✅ All data valid" if _selected_level else ""
