@tool
extends Node
## Zone drawing tool for the Layout Editor plugin.
## Handles rectangular placement zone drawing, spawn/exit marker placement,
## and zone property management.

signal zones_updated

var editor_plugin: EditorPlugin
var active: bool = true

## Current tool mode: "zone", "spawn", "exit", "decoration"
var current_mode: String = "zone"

## Grid size for snapping.
var grid_size: int = 32

## Placement zones stored as Rect2 arrays on the scene root's metadata.
var _zones: Array[Rect2] = []

## Zone type restrictions (parallel array to _zones).
var _zone_types: PackedStringArray = []

## Spawn and exit positions.
var _spawn_points: PackedVector2Array = []
var _exit_points: PackedVector2Array = []

## Zone drawing state.
var _drawing_zone: bool = false
var _zone_start: Vector2
var _zone_current: Vector2

## Dragging state.
var _dragging_index: int = -1
var _dragging_type: String = ""  # "zone", "spawn", "exit"

## Selected zone index.
var selected_zone: int = -1

# Visual config.
const ZONE_COLOR := Color(0.2, 0.8, 0.3, 0.25)
const ZONE_BORDER_COLOR := Color(0.2, 0.8, 0.3, 0.8)
const ZONE_SELECTED_COLOR := Color(0.9, 0.9, 0.2, 0.35)
const SPAWN_COLOR := Color(0.2, 0.6, 1.0, 0.9)
const EXIT_COLOR := Color(1.0, 0.3, 0.3, 0.9)
const MARKER_SIZE := 12.0


func set_active(is_active: bool) -> void:
	active = is_active


func handle_input(event: InputEvent) -> bool:
	if not active:
		return false
	match current_mode:
		"zone":
			return _handle_zone_input(event)
		"spawn":
			return _handle_marker_input(event, _spawn_points, "spawn")
		"exit":
			return _handle_marker_input(event, _exit_points, "exit")
	return false


func _handle_zone_input(event: InputEvent) -> bool:
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return false
	var transform := root.get_viewport_transform() * root.get_canvas_transform()

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var canvas_pos := transform.affine_inverse() * mb.position

		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				# Check if clicking on an existing zone.
				var hit := _hit_test_zone(canvas_pos)
				if hit >= 0:
					selected_zone = hit
					_dragging_index = hit
					_dragging_type = "zone"
					zones_updated.emit()
					editor_plugin.update_overlays()
					return true
				# Start drawing a new zone.
				_drawing_zone = true
				_zone_start = _snap(canvas_pos)
				_zone_current = _zone_start
				editor_plugin.update_overlays()
				return true
			else:
				if _drawing_zone:
					_drawing_zone = false
					var rect := _make_rect(_zone_start, _snap(canvas_pos))
					if rect.size.x >= grid_size and rect.size.y >= grid_size:
						_zones.append(rect)
						_zone_types.append("any")
						selected_zone = _zones.size() - 1
						_save_to_scene()
						zones_updated.emit()
					editor_plugin.update_overlays()
					return true
				_dragging_index = -1
				return false

		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			var hit := _hit_test_zone(canvas_pos)
			if hit >= 0:
				_zones.remove_at(hit)
				_zone_types.remove_at(hit)
				if selected_zone >= _zones.size():
					selected_zone = _zones.size() - 1
				_save_to_scene()
				zones_updated.emit()
				editor_plugin.update_overlays()
				return true

	elif event is InputEventMouseMotion:
		var canvas_pos := transform.affine_inverse() * event.position
		if _drawing_zone:
			_zone_current = _snap(canvas_pos)
			editor_plugin.update_overlays()
			return true

	return false


func _handle_marker_input(event: InputEvent, markers: PackedVector2Array, type: String) -> bool:
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return false
	var transform := root.get_viewport_transform() * root.get_canvas_transform()

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		var canvas_pos := transform.affine_inverse() * mb.position

		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			# Place a marker.
			var snapped := _snap(canvas_pos)
			markers.append(snapped)
			if type == "spawn":
				_spawn_points = markers
			else:
				_exit_points = markers
			_save_to_scene()
			editor_plugin.update_overlays()
			return true

		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			# Remove nearest marker.
			var nearest := _nearest_marker(canvas_pos, markers)
			if nearest >= 0:
				markers.remove_at(nearest)
				if type == "spawn":
					_spawn_points = markers
				else:
					_exit_points = markers
				_save_to_scene()
				editor_plugin.update_overlays()
				return true

	return false


func _snap(pos: Vector2) -> Vector2:
	return Vector2(
		snappedf(pos.x, grid_size),
		snappedf(pos.y, grid_size)
	)


func _make_rect(a: Vector2, b: Vector2) -> Rect2:
	var top_left := Vector2(minf(a.x, b.x), minf(a.y, b.y))
	var bottom_right := Vector2(maxf(a.x, b.x), maxf(a.y, b.y))
	return Rect2(top_left, bottom_right - top_left)


func _hit_test_zone(pos: Vector2) -> int:
	for i in range(_zones.size() - 1, -1, -1):
		if _zones[i].has_point(pos):
			return i
	return -1


func _nearest_marker(pos: Vector2, markers: PackedVector2Array) -> int:
	var best := -1
	var best_dist := MARKER_SIZE * 3.0
	for i in markers.size():
		var d := pos.distance_to(markers[i])
		if d < best_dist:
			best_dist = d
			best = i
	return best


func draw_overlay(viewport_control: Control) -> void:
	if not active or not editor_plugin.get_edited_scene_root():
		return
	var transform := editor_plugin.get_edited_scene_root().get_viewport_transform() * editor_plugin.get_edited_scene_root().get_canvas_transform()

	# Draw zones.
	for i in _zones.size():
		var rect := _zones[i]
		var screen_pos := transform * rect.position
		var screen_size := transform.basis_xform(rect.size)
		var screen_rect := Rect2(screen_pos, screen_size)
		var fill_color := ZONE_SELECTED_COLOR if i == selected_zone else ZONE_COLOR
		viewport_control.draw_rect(screen_rect, fill_color, true)
		viewport_control.draw_rect(screen_rect, ZONE_BORDER_COLOR, false, 2.0)

		# Zone label.
		var label := "Zone %d" % (i + 1)
		if i < _zone_types.size():
			label += " (%s)" % _zone_types[i]
		viewport_control.draw_string(
			ThemeDB.fallback_font,
			screen_pos + Vector2(4, 14),
			label,
			HORIZONTAL_ALIGNMENT_LEFT,
			-1,
			11,
			ZONE_BORDER_COLOR
		)

	# Draw zone being drawn.
	if _drawing_zone:
		var rect := _make_rect(_zone_start, _zone_current)
		var screen_pos := transform * rect.position
		var screen_size := transform.basis_xform(rect.size)
		viewport_control.draw_rect(Rect2(screen_pos, screen_size), ZONE_COLOR, true)
		viewport_control.draw_rect(Rect2(screen_pos, screen_size), Color(1, 1, 1, 0.8), false, 1.0)

	# Draw spawn markers.
	for pt in _spawn_points:
		var sp := transform * pt
		viewport_control.draw_circle(sp, MARKER_SIZE, SPAWN_COLOR)
		viewport_control.draw_string(ThemeDB.fallback_font, sp + Vector2(-4, 5), "S", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

	# Draw exit markers.
	for pt in _exit_points:
		var sp := transform * pt
		viewport_control.draw_circle(sp, MARKER_SIZE, EXIT_COLOR)
		viewport_control.draw_string(ThemeDB.fallback_font, sp + Vector2(-4, 5), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)


func _load_from_scene() -> void:
	_zones.clear()
	_zone_types.clear()
	_spawn_points.clear()
	_exit_points.clear()
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return
	if root.has_meta("placement_zones"):
		var raw: Array = root.get_meta("placement_zones")
		for r in raw:
			_zones.append(r as Rect2)
	if root.has_meta("zone_types"):
		_zone_types = root.get_meta("zone_types") as PackedStringArray
	if root.has_meta("spawn_points"):
		_spawn_points = root.get_meta("spawn_points") as PackedVector2Array
	if root.has_meta("exit_points"):
		_exit_points = root.get_meta("exit_points") as PackedVector2Array
	# Pad zone types if mismatched.
	while _zone_types.size() < _zones.size():
		_zone_types.append("any")
	zones_updated.emit()


func _save_to_scene() -> void:
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return
	var zone_array: Array = []
	for z in _zones:
		zone_array.append(z)
	root.set_meta("placement_zones", zone_array)
	root.set_meta("zone_types", _zone_types)
	root.set_meta("spawn_points", _spawn_points)
	root.set_meta("exit_points", _exit_points)


func on_dock_action(action: String, data: Variant = null) -> void:
	match action:
		"set_mode":
			current_mode = data as String
		"set_grid_size":
			grid_size = data as int
		"load":
			_load_from_scene()
		"set_zone_type":
			if data is Dictionary and data.has("index") and data.has("type"):
				var idx: int = data["index"]
				if idx >= 0 and idx < _zone_types.size():
					_zone_types[idx] = data["type"]
					_save_to_scene()
					editor_plugin.update_overlays()


func get_zone_count() -> int:
	return _zones.size()


func get_zone_info(index: int) -> Dictionary:
	if index >= 0 and index < _zones.size():
		return {
			"rect": _zones[index],
			"type": _zone_types[index] if index < _zone_types.size() else "any"
		}
	return {}


func get_spawn_count() -> int:
	return _spawn_points.size()


func get_exit_count() -> int:
	return _exit_points.size()
