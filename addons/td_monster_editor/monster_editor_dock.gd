@tool
extends Control
## Monster Editor dock — provides a split panel with a monster list on the left
## and an edit form on the right. Also includes an upgrade editor tab.

var editor_plugin: EditorPlugin

const MONSTER_DIR := "res://resources/monsters/"
const UPGRADE_DIR := "res://resources/upgrades/"

const SPECIES_OPTIONS := ["slime", "goblin", "orc", "dragonewt", "wolf", "dwarf", "kijin", "demon"]
const ELEMENT_OPTIONS := ["none", "fire", "water", "wind", "earth", "lightning", "shadow", "holy"]
const ATTACK_TYPE_OPTIONS := ["projectile", "melee", "aoe", "support"]

# Currently loaded resources.
var _monster_list: Array[MonsterData] = []
var _upgrade_list: Array[UpgradeData] = []
var _selected_monster: MonsterData
var _selected_upgrade: UpgradeData

# Current tab: "monsters" or "upgrades".
var _current_tab: String = "monsters"

# UI elements.
var _tab_bar: TabBar
var _monster_item_list: ItemList
var _upgrade_item_list: ItemList

# Monster form controls.
var _m_id: LineEdit
var _m_name: LineEdit
var _m_species: OptionButton
var _m_variant: LineEdit
var _m_hp: SpinBox
var _m_damage: SpinBox
var _m_attack_speed: SpinBox
var _m_range: SpinBox
var _m_attack_type: OptionButton
var _m_element: OptionButton
var _m_placement_cost: SpinBox
var _m_upgrade_cost: SpinBox
var _m_description: TextEdit
var _m_upgrade_pool_list: ItemList

# Upgrade form controls.
var _u_id: LineEdit
var _u_name: LineEdit
var _u_description: TextEdit
var _u_special_effect: LineEdit
var _u_stat_container: VBoxContainer

var _monster_form: Control
var _upgrade_form: Control
var _status: Label
var _validation_label: Label


func _ready() -> void:
	_build_ui()
	_scan_resources()


func _build_ui() -> void:
	var root := VBoxContainer.new()
	root.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	add_child(root)

	# Title + tabs.
	var header := HBoxContainer.new()
	root.add_child(header)

	var title := Label.new()
	title.text = "👹 Monster & Upgrade Editor"
	title.add_theme_font_size_override("font_size", 16)
	header.add_child(title)

	header.add_child(Control.new())  # Spacer.

	_tab_bar = TabBar.new()
	_tab_bar.add_tab("Monsters")
	_tab_bar.add_tab("Upgrades")
	_tab_bar.tab_changed.connect(_on_tab_changed)
	_tab_bar.size_flags_horizontal = SIZE_EXPAND_FILL
	header.add_child(_tab_bar)

	root.add_child(HSeparator.new())

	# Main content: split between list and form.
	var split := HSplitContainer.new()
	split.size_flags_vertical = SIZE_EXPAND_FILL
	split.split_offset = 200
	root.add_child(split)

	# --- Left panel: lists ---
	var left := VBoxContainer.new()
	left.custom_minimum_size.x = 180
	split.add_child(left)

	_monster_item_list = ItemList.new()
	_monster_item_list.size_flags_vertical = SIZE_EXPAND_FILL
	_monster_item_list.item_selected.connect(_on_monster_selected)
	left.add_child(_monster_item_list)

	_upgrade_item_list = ItemList.new()
	_upgrade_item_list.size_flags_vertical = SIZE_EXPAND_FILL
	_upgrade_item_list.item_selected.connect(_on_upgrade_selected)
	_upgrade_item_list.visible = false
	left.add_child(_upgrade_item_list)

	var list_btns := HBoxContainer.new()
	left.add_child(list_btns)

	var new_btn := Button.new()
	new_btn.text = "➕ New"
	new_btn.pressed.connect(_on_new)
	list_btns.add_child(new_btn)

	var dup_btn := Button.new()
	dup_btn.text = "📋 Duplicate"
	dup_btn.pressed.connect(_on_duplicate)
	list_btns.add_child(dup_btn)

	var del_btn := Button.new()
	del_btn.text = "🗑️ Delete"
	del_btn.pressed.connect(_on_delete)
	list_btns.add_child(del_btn)

	# --- Right panel: forms ---
	var right := ScrollContainer.new()
	right.size_flags_horizontal = SIZE_EXPAND_FILL
	right.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	split.add_child(right)

	var forms_container := VBoxContainer.new()
	forms_container.size_flags_horizontal = SIZE_EXPAND_FILL
	right.add_child(forms_container)

	_monster_form = _build_monster_form()
	forms_container.add_child(_monster_form)

	_upgrade_form = _build_upgrade_form()
	_upgrade_form.visible = false
	forms_container.add_child(_upgrade_form)

	# Validation warning.
	_validation_label = Label.new()
	_validation_label.modulate = Color(1, 0.7, 0.2)
	_validation_label.add_theme_font_size_override("font_size", 11)
	root.add_child(_validation_label)

	# Save button + status.
	var bottom := HBoxContainer.new()
	root.add_child(bottom)

	var save_btn := Button.new()
	save_btn.text = "💾 Save"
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


func _build_monster_form() -> VBoxContainer:
	var form := VBoxContainer.new()

	# Identity section.
	form.add_child(_section_label("Identity"))
	_m_id = _add_line_edit(form, "ID (unique):")
	_m_name = _add_line_edit(form, "Display Name:")
	_m_species = _add_option(form, "Species:", SPECIES_OPTIONS)
	_m_variant = _add_line_edit(form, "Variant:")
	_m_element = _add_option(form, "Element:", ELEMENT_OPTIONS)

	# Stats section.
	form.add_child(HSeparator.new())
	form.add_child(_section_label("Stats"))
	_m_hp = _add_spinbox(form, "HP:", 1, 10000, 1, 100)
	_m_damage = _add_spinbox(form, "Attack Damage:", 0.1, 1000, 0.1, 10.0)
	_m_attack_speed = _add_spinbox(form, "Attack Speed (per sec):", 0.1, 20, 0.1, 1.0)
	_m_range = _add_spinbox(form, "Range (pixels):", 16, 640, 8, 96)

	# Combat section.
	form.add_child(HSeparator.new())
	form.add_child(_section_label("Combat"))
	_m_attack_type = _add_option(form, "Attack Type:", ATTACK_TYPE_OPTIONS)

	# Economy section.
	form.add_child(HSeparator.new())
	form.add_child(_section_label("Economy"))
	_m_placement_cost = _add_spinbox(form, "Placement Cost:", 1, 2000, 5, 50)
	_m_upgrade_cost = _add_spinbox(form, "Upgrade Cost Base:", 1, 1000, 5, 40)

	# Description.
	form.add_child(HSeparator.new())
	form.add_child(_section_label("Description"))
	_m_description = TextEdit.new()
	_m_description.custom_minimum_size.y = 60
	_m_description.placeholder_text = "Monster ability description..."
	form.add_child(_m_description)

	# Upgrade pool.
	form.add_child(HSeparator.new())
	form.add_child(_section_label("Upgrade Pool"))

	var pool_help := Label.new()
	pool_help.text = "Select upgrades from the list below to add to this monster's pool."
	pool_help.add_theme_font_size_override("font_size", 11)
	pool_help.modulate.a = 0.6
	form.add_child(pool_help)

	_m_upgrade_pool_list = ItemList.new()
	_m_upgrade_pool_list.custom_minimum_size.y = 100
	_m_upgrade_pool_list.select_mode = ItemList.SELECT_MULTI
	form.add_child(_m_upgrade_pool_list)

	return form


func _build_upgrade_form() -> VBoxContainer:
	var form := VBoxContainer.new()

	form.add_child(_section_label("Upgrade Identity"))
	_u_id = _add_line_edit(form, "ID (unique):")
	_u_name = _add_line_edit(form, "Display Name:")

	form.add_child(HSeparator.new())
	form.add_child(_section_label("Description"))
	_u_description = TextEdit.new()
	_u_description.custom_minimum_size.y = 60
	_u_description.placeholder_text = "What this upgrade does..."
	form.add_child(_u_description)

	form.add_child(HSeparator.new())
	form.add_child(_section_label("Stat Modifiers"))
	var mod_help := Label.new()
	mod_help.text = "Multipliers applied to monster stats (e.g. 1.5 = +50%)."
	mod_help.add_theme_font_size_override("font_size", 11)
	mod_help.modulate.a = 0.6
	form.add_child(mod_help)

	_u_stat_container = VBoxContainer.new()
	form.add_child(_u_stat_container)

	var add_mod_btn := Button.new()
	add_mod_btn.text = "➕ Add Modifier"
	add_mod_btn.pressed.connect(_on_add_stat_modifier)
	form.add_child(add_mod_btn)

	form.add_child(HSeparator.new())
	form.add_child(_section_label("Special Effect"))
	_u_special_effect = _add_line_edit(form, "Effect Name:")

	return form


# --- Helpers for building form controls ---

func _section_label(text: String) -> Label:
	var lbl := Label.new()
	lbl.text = text
	lbl.add_theme_font_size_override("font_size", 14)
	return lbl


func _add_line_edit(parent: Control, label_text: String) -> LineEdit:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size.x = 140
	row.add_child(lbl)
	var edit := LineEdit.new()
	edit.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(edit)
	return edit


func _add_option(parent: Control, label_text: String, options: Array) -> OptionButton:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size.x = 140
	row.add_child(lbl)
	var opt := OptionButton.new()
	for o in options:
		opt.add_item(o)
	opt.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(opt)
	return opt


func _add_spinbox(parent: Control, label_text: String, min_val: float, max_val: float, step: float, default: float) -> SpinBox:
	var row := HBoxContainer.new()
	parent.add_child(row)
	var lbl := Label.new()
	lbl.text = label_text
	lbl.custom_minimum_size.x = 140
	row.add_child(lbl)
	var spin := SpinBox.new()
	spin.min_value = min_val
	spin.max_value = max_val
	spin.step = step
	spin.value = default
	spin.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(spin)
	return spin


# --- Resource scanning ---

func _scan_resources() -> void:
	_monster_list.clear()
	_upgrade_list.clear()
	_scan_dir(MONSTER_DIR, _monster_list)
	_scan_dir(UPGRADE_DIR, _upgrade_list)
	_refresh_lists()
	_status.text = "Loaded %d monsters, %d upgrades" % [_monster_list.size(), _upgrade_list.size()]
	_validate()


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


func _refresh_lists() -> void:
	_monster_item_list.clear()
	for m: MonsterData in _monster_list:
		var label := "%s (%s %s)" % [m.display_name if m.display_name else m.id, m.species, m.variant]
		_monster_item_list.add_item(label)

	_upgrade_item_list.clear()
	for u: UpgradeData in _upgrade_list:
		_upgrade_item_list.add_item(u.display_name if u.display_name else str(u.id))

	# Also refresh the upgrade pool list in the monster form.
	_refresh_upgrade_pool_list()


func _refresh_upgrade_pool_list() -> void:
	_m_upgrade_pool_list.clear()
	for u: UpgradeData in _upgrade_list:
		_m_upgrade_pool_list.add_item(u.display_name if u.display_name else str(u.id))
	# Select items that are in the current monster's pool.
	if _selected_monster:
		for i in _upgrade_list.size():
			if _upgrade_list[i] in _selected_monster.upgrade_pool:
				_m_upgrade_pool_list.select(i, false)


# --- Tab switching ---

func _on_tab_changed(tab: int) -> void:
	_current_tab = "monsters" if tab == 0 else "upgrades"
	_monster_item_list.visible = _current_tab == "monsters"
	_upgrade_item_list.visible = _current_tab == "upgrades"
	_monster_form.visible = _current_tab == "monsters"
	_upgrade_form.visible = _current_tab == "upgrades"


# --- Selection ---

func _on_monster_selected(index: int) -> void:
	if index >= 0 and index < _monster_list.size():
		_selected_monster = _monster_list[index]
		_load_monster_into_form(_selected_monster)


func _on_upgrade_selected(index: int) -> void:
	if index >= 0 and index < _upgrade_list.size():
		_selected_upgrade = _upgrade_list[index]
		_load_upgrade_into_form(_selected_upgrade)


func _load_monster_into_form(m: MonsterData) -> void:
	_m_id.text = str(m.id)
	_m_name.text = m.display_name
	_m_species.selected = SPECIES_OPTIONS.find(m.species)
	_m_variant.text = m.variant
	_m_element.selected = ELEMENT_OPTIONS.find(m.element)
	_m_hp.value = m.hp
	_m_damage.value = m.attack_damage
	_m_attack_speed.value = m.attack_speed
	_m_range.value = m.range_radius
	_m_attack_type.selected = ATTACK_TYPE_OPTIONS.find(m.attack_type)
	_m_placement_cost.value = m.placement_cost
	_m_upgrade_cost.value = m.upgrade_cost_base
	_m_description.text = m.description
	_refresh_upgrade_pool_list()


func _load_upgrade_into_form(u: UpgradeData) -> void:
	_u_id.text = str(u.id)
	_u_name.text = u.display_name
	_u_description.text = u.description
	_u_special_effect.text = str(u.special_effect)
	# Rebuild stat modifier rows.
	_clear_stat_modifiers()
	for key in u.stat_modifiers:
		_add_stat_modifier_row(key, u.stat_modifiers[key])


# --- Save ---

func _save_monster_from_form(m: MonsterData) -> void:
	m.id = StringName(_m_id.text)
	m.display_name = _m_name.text
	m.species = SPECIES_OPTIONS[_m_species.selected]
	m.variant = _m_variant.text
	m.element = ELEMENT_OPTIONS[_m_element.selected]
	m.hp = int(_m_hp.value)
	m.attack_damage = _m_damage.value
	m.attack_speed = _m_attack_speed.value
	m.range_radius = _m_range.value
	m.attack_type = ATTACK_TYPE_OPTIONS[_m_attack_type.selected]
	m.placement_cost = int(_m_placement_cost.value)
	m.upgrade_cost_base = int(_m_upgrade_cost.value)
	m.description = _m_description.text

	# Collect selected upgrades from the pool list.
	m.upgrade_pool.clear()
	var selected := _m_upgrade_pool_list.get_selected_items()
	for idx in selected:
		if idx < _upgrade_list.size():
			m.upgrade_pool.append(_upgrade_list[idx])


func _save_upgrade_from_form(u: UpgradeData) -> void:
	u.id = StringName(_u_id.text)
	u.display_name = _u_name.text
	u.description = _u_description.text
	u.special_effect = StringName(_u_special_effect.text)
	u.stat_modifiers = _collect_stat_modifiers()


func _on_save() -> void:
	if _current_tab == "monsters" and _selected_monster:
		_save_monster_from_form(_selected_monster)
		var path := MONSTER_DIR + str(_selected_monster.id) + ".tres"
		ResourceSaver.save(_selected_monster, path)
		_status.text = "Saved: " + path
	elif _current_tab == "upgrades" and _selected_upgrade:
		_save_upgrade_from_form(_selected_upgrade)
		var path := UPGRADE_DIR + str(_selected_upgrade.id) + ".tres"
		ResourceSaver.save(_selected_upgrade, path)
		_status.text = "Saved: " + path
	_refresh_lists()
	_validate()


# --- New / Duplicate / Delete ---

func _on_new() -> void:
	if _current_tab == "monsters":
		var m := MonsterData.new()
		m.id = StringName("new_monster_%d" % _monster_list.size())
		m.display_name = "New Monster"
		_monster_list.append(m)
		_selected_monster = m
		_refresh_lists()
		_load_monster_into_form(m)
		_monster_item_list.select(_monster_list.size() - 1)
		_status.text = "New monster created (unsaved)"
	else:
		var u := UpgradeData.new()
		u.id = StringName("new_upgrade_%d" % _upgrade_list.size())
		u.display_name = "New Upgrade"
		_upgrade_list.append(u)
		_selected_upgrade = u
		_refresh_lists()
		_load_upgrade_into_form(u)
		_upgrade_item_list.select(_upgrade_list.size() - 1)
		_status.text = "New upgrade created (unsaved)"


func _on_duplicate() -> void:
	if _current_tab == "monsters" and _selected_monster:
		var dup := _selected_monster.duplicate(true) as MonsterData
		dup.id = StringName(str(_selected_monster.id) + "_copy")
		dup.display_name = _selected_monster.display_name + " (Copy)"
		_monster_list.append(dup)
		_selected_monster = dup
		_refresh_lists()
		_load_monster_into_form(dup)
		_status.text = "Duplicated monster (unsaved)"
	elif _current_tab == "upgrades" and _selected_upgrade:
		var dup := _selected_upgrade.duplicate(true) as UpgradeData
		dup.id = StringName(str(_selected_upgrade.id) + "_copy")
		dup.display_name = _selected_upgrade.display_name + " (Copy)"
		_upgrade_list.append(dup)
		_selected_upgrade = dup
		_refresh_lists()
		_load_upgrade_into_form(dup)
		_status.text = "Duplicated upgrade (unsaved)"


func _on_delete() -> void:
	if _current_tab == "monsters":
		var selected := _monster_item_list.get_selected_items()
		if selected.size() > 0 and selected[0] < _monster_list.size():
			var m := _monster_list[selected[0]]
			_monster_list.remove_at(selected[0])
			# Delete the .tres file if it exists.
			var path := MONSTER_DIR + str(m.id) + ".tres"
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
			_selected_monster = null
			_refresh_lists()
			_status.text = "Deleted monster: " + str(m.id)
	else:
		var selected := _upgrade_item_list.get_selected_items()
		if selected.size() > 0 and selected[0] < _upgrade_list.size():
			var u := _upgrade_list[selected[0]]
			_upgrade_list.remove_at(selected[0])
			var path := UPGRADE_DIR + str(u.id) + ".tres"
			if FileAccess.file_exists(path):
				DirAccess.remove_absolute(path)
			_selected_upgrade = null
			_refresh_lists()
			_status.text = "Deleted upgrade: " + str(u.id)


# --- Stat modifier editor ---

func _on_add_stat_modifier() -> void:
	_add_stat_modifier_row("hp", 1.0)


func _add_stat_modifier_row(stat_name: String, value: float) -> void:
	var row := HBoxContainer.new()
	_u_stat_container.add_child(row)

	var stat_opt := OptionButton.new()
	var stat_names := ["hp", "attack_damage", "attack_speed", "range_radius"]
	for s in stat_names:
		stat_opt.add_item(s)
	var idx := stat_names.find(stat_name)
	if idx >= 0:
		stat_opt.selected = idx
	stat_opt.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(stat_opt)

	var val_spin := SpinBox.new()
	val_spin.min_value = 0.01
	val_spin.max_value = 100.0
	val_spin.step = 0.05
	val_spin.value = value
	val_spin.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(val_spin)

	var del_btn := Button.new()
	del_btn.text = "✕"
	del_btn.pressed.connect(func(): row.queue_free())
	row.add_child(del_btn)


func _clear_stat_modifiers() -> void:
	for child in _u_stat_container.get_children():
		child.queue_free()


func _collect_stat_modifiers() -> Dictionary:
	var result := {}
	for row in _u_stat_container.get_children():
		if row is HBoxContainer and row.get_child_count() >= 2:
			var opt := row.get_child(0) as OptionButton
			var spin := row.get_child(1) as SpinBox
			if opt and spin:
				result[opt.get_item_text(opt.selected)] = spin.value
	return result


# --- Validation (warn, don't enforce) ---

func _validate() -> void:
	var warnings: PackedStringArray = []
	for m: MonsterData in _monster_list:
		if m.upgrade_pool.size() == 0:
			warnings.append("⚠ %s has no upgrades in its pool" % m.display_name)
		if m.display_name.is_empty():
			warnings.append("⚠ Monster '%s' has no display name" % str(m.id))
		if m.hp <= 0:
			warnings.append("⚠ %s has 0 or negative HP" % str(m.id))

	for u: UpgradeData in _upgrade_list:
		if u.display_name.is_empty():
			warnings.append("⚠ Upgrade '%s' has no display name" % str(u.id))
		if u.stat_modifiers.is_empty() and u.special_effect == &"":
			warnings.append("⚠ Upgrade '%s' has no modifiers and no special effect" % u.display_name)

	if warnings.size() > 0:
		_validation_label.text = "\n".join(warnings)
	else:
		_validation_label.text = "✅ All data valid"
