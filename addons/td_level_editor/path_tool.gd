@tool
extends Node
## Path drawing tool for the Level Editor plugin.
## Handles click-to-place waypoints, Bézier curve handle editing,
## and multi-path management on the currently edited level scene.

signal paths_updated

var editor_plugin: EditorPlugin
var active: bool = false

## Currently selected path index (-1 = none).
var selected_path_index: int = -1

## Currently dragged point index (-1 = none).
var _dragging_point: int = -1

## Whether we're dragging an in-handle (true) or out-handle (false).
var _dragging_handle_in: bool = false
var _dragging_handle: bool = false

## Whether grid snapping is enabled.
var snap_to_grid: bool = true

## Grid snap size in pixels.
var grid_size: int = 32

## All path curves for the current level.
var _path_curves: Array[Curve2D] = []

# Visual config.
const PATH_COLOR := Color(1.0, 0.4, 0.1, 0.9)
const PATH_INACTIVE_COLOR := Color(0.6, 0.6, 0.6, 0.5)
const POINT_COLOR := Color(1.0, 1.0, 1.0, 1.0)
const POINT_SELECTED_COLOR := Color(1.0, 0.8, 0.0, 1.0)
const HANDLE_COLOR := Color(0.3, 0.7, 1.0, 0.8)
const POINT_RADIUS := 6.0
const HANDLE_RADIUS := 4.0
const PATH_WIDTH := 3.0


func set_active(is_active: bool) -> void:
	active = is_active
	if active:
		_load_paths_from_scene()


func _load_paths_from_scene() -> void:
	_path_curves.clear()
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return
	# Find all Path2D children — each is an enemy path.
	for child in root.get_children():
		if child is Path2D and child.curve:
			_path_curves.append(child.curve)
	paths_updated.emit()


func _get_or_create_path2d(index: int) -> Path2D:
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return null
	var path_nodes: Array[Path2D] = []
	for child in root.get_children():
		if child is Path2D:
			path_nodes.append(child)
	while path_nodes.size() <= index:
		var new_path := Path2D.new()
		new_path.name = "EnemyPath_%d" % (path_nodes.size() + 1)
		new_path.curve = Curve2D.new()
		root.add_child(new_path)
		new_path.owner = root
		path_nodes.append(new_path)
		_path_curves.append(new_path.curve)
	return path_nodes[index]


func _snap(pos: Vector2) -> Vector2:
	if not snap_to_grid:
		return pos
	return Vector2(
		snappedf(pos.x, grid_size),
		snappedf(pos.y, grid_size)
	)


func handle_input(event: InputEvent) -> bool:
	if not active:
		return false

	if event is InputEventMouseButton:
		return _handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		return _handle_mouse_motion(event)
	return false


func _handle_mouse_button(event: InputEventMouseButton) -> bool:
	var mb := event as InputEventMouseButton
	# Transform viewport position to canvas position.
	var transform := editor_plugin.get_edited_scene_root().get_viewport_transform() * editor_plugin.get_edited_scene_root().get_canvas_transform()
	var canvas_pos := transform.affine_inverse() * mb.position

	if mb.button_index == MOUSE_BUTTON_LEFT:
		if mb.pressed:
			# Check if clicking near an existing point to drag it.
			var hit := _hit_test_point(canvas_pos)
			if hit.x >= 0:
				_dragging_point = hit.y
				selected_path_index = hit.x
				# Check if near a handle instead.
				var handle_hit := _hit_test_handle(canvas_pos)
				if handle_hit.x >= 0:
					_dragging_handle = true
					_dragging_handle_in = handle_hit.z > 0
					_dragging_point = handle_hit.y
					selected_path_index = handle_hit.x
				editor_plugin.update_overlays()
				return true
			else:
				# Add a new point to the selected path.
				if selected_path_index >= 0 and selected_path_index < _path_curves.size():
					var snapped := _snap(canvas_pos)
					var undo_redo := editor_plugin.get_undo_redo()
					var curve := _path_curves[selected_path_index]
					undo_redo.create_action("Add Path Point")
					undo_redo.add_do_method(curve, "add_point", snapped)
					undo_redo.add_undo_method(curve, "remove_point", curve.point_count)
					undo_redo.commit_action()
					editor_plugin.update_overlays()
					return true
		else:
			# Release drag.
			if _dragging_point >= 0:
				_dragging_point = -1
				_dragging_handle = false
				editor_plugin.update_overlays()
				return true

	elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
		# Right-click near a point to delete it.
		var hit := _hit_test_point(canvas_pos)
		if hit.x >= 0 and hit.x < _path_curves.size():
			var curve := _path_curves[hit.x]
			if curve.point_count > 0:
				var undo_redo := editor_plugin.get_undo_redo()
				var pt_pos := curve.get_point_position(hit.y)
				var pt_in := curve.get_point_in(hit.y)
				var pt_out := curve.get_point_out(hit.y)
				undo_redo.create_action("Remove Path Point")
				undo_redo.add_do_method(curve, "remove_point", hit.y)
				undo_redo.add_undo_method(curve, "add_point", pt_pos, pt_in, pt_out, hit.y)
				undo_redo.commit_action()
				editor_plugin.update_overlays()
				return true
	return false


func _handle_mouse_motion(event: InputEventMouseMotion) -> bool:
	if _dragging_point < 0:
		return false
	var transform := editor_plugin.get_edited_scene_root().get_viewport_transform() * editor_plugin.get_edited_scene_root().get_canvas_transform()
	var canvas_pos := transform.affine_inverse() * event.position
	var snapped := _snap(canvas_pos)

	if selected_path_index >= 0 and selected_path_index < _path_curves.size():
		var curve := _path_curves[selected_path_index]
		if _dragging_point < curve.point_count:
			if _dragging_handle:
				# Drag Bézier handle.
				var point_pos := curve.get_point_position(_dragging_point)
				var offset := canvas_pos - point_pos  # Don't snap handles.
				if _dragging_handle_in:
					curve.set_point_in(_dragging_point, offset)
				else:
					curve.set_point_out(_dragging_point, offset)
					# Mirror the in-handle if Shift is NOT held.
					if not event.shift_pressed:
						curve.set_point_in(_dragging_point, -offset)
			else:
				# Drag the point itself.
				curve.set_point_position(_dragging_point, snapped)
			editor_plugin.update_overlays()
			return true
	return false


## Hit-test: returns Vector2i(path_index, point_index) or Vector2i(-1, -1).
func _hit_test_point(canvas_pos: Vector2) -> Vector2i:
	var threshold := POINT_RADIUS * 3.0
	for pi in _path_curves.size():
		var curve := _path_curves[pi]
		for i in curve.point_count:
			if canvas_pos.distance_to(curve.get_point_position(i)) < threshold:
				return Vector2i(pi, i)
	return Vector2i(-1, -1)


## Hit-test handles: returns Vector3i(path_index, point_index, is_in_handle) or Vector3i(-1,-1,0).
func _hit_test_handle(canvas_pos: Vector2) -> Vector3i:
	var threshold := HANDLE_RADIUS * 3.0
	for pi in _path_curves.size():
		var curve := _path_curves[pi]
		for i in curve.point_count:
			var pt := curve.get_point_position(i)
			var handle_in := pt + curve.get_point_in(i)
			var handle_out := pt + curve.get_point_out(i)
			if canvas_pos.distance_to(handle_in) < threshold:
				return Vector3i(pi, i, 1)
			if canvas_pos.distance_to(handle_out) < threshold:
				return Vector3i(pi, i, 0)
	return Vector3i(-1, -1, 0)


func draw_overlay(viewport_control: Control) -> void:
	if not active or not editor_plugin.get_edited_scene_root():
		return
	var transform := editor_plugin.get_edited_scene_root().get_viewport_transform() * editor_plugin.get_edited_scene_root().get_canvas_transform()

	# Draw grid.
	_draw_grid(viewport_control, transform)

	# Draw all paths.
	for pi in _path_curves.size():
		var curve := _path_curves[pi]
		var is_selected := pi == selected_path_index
		var color := PATH_COLOR if is_selected else PATH_INACTIVE_COLOR

		# Draw the baked curve as a polyline.
		if curve.point_count >= 2:
			var baked := curve.get_baked_points()
			var transformed: PackedVector2Array = []
			for pt in baked:
				transformed.append(transform * pt)
			if transformed.size() >= 2:
				viewport_control.draw_polyline(transformed, color, PATH_WIDTH)

		# Draw points and handles.
		for i in curve.point_count:
			var pt := transform * curve.get_point_position(i)
			var pt_color := POINT_SELECTED_COLOR if (is_selected and i == _dragging_point) else POINT_COLOR
			viewport_control.draw_circle(pt, POINT_RADIUS, pt_color)

			if is_selected:
				# Draw Bézier handles.
				var handle_in := transform * (curve.get_point_position(i) + curve.get_point_in(i))
				var handle_out := transform * (curve.get_point_position(i) + curve.get_point_out(i))
				viewport_control.draw_line(pt, handle_in, HANDLE_COLOR, 1.0)
				viewport_control.draw_line(pt, handle_out, HANDLE_COLOR, 1.0)
				viewport_control.draw_circle(handle_in, HANDLE_RADIUS, HANDLE_COLOR)
				viewport_control.draw_circle(handle_out, HANDLE_RADIUS, HANDLE_COLOR)

		# Draw path number label.
		if curve.point_count > 0:
			var label_pos := transform * curve.get_point_position(0) + Vector2(-15, -15)
			viewport_control.draw_string(
				ThemeDB.fallback_font,
				label_pos,
				"P%d" % (pi + 1),
				HORIZONTAL_ALIGNMENT_LEFT,
				-1,
				14,
				color
			)


func _draw_grid(viewport_control: Control, transform: Transform2D) -> void:
	var grid_color := Color(1, 1, 1, 0.08)
	var map_w: int = grid_size * 20  # Use constants from GameConfig if available.
	var map_h: int = grid_size * 15
	for x in range(0, map_w + 1, grid_size):
		var from := transform * Vector2(x, 0)
		var to := transform * Vector2(x, map_h)
		viewport_control.draw_line(from, to, grid_color, 1.0)
	for y in range(0, map_h + 1, grid_size):
		var from := transform * Vector2(0, y)
		var to := transform * Vector2(map_w, y)
		viewport_control.draw_line(from, to, grid_color, 1.0)


func on_dock_action(action: String, data: Variant = null) -> void:
	match action:
		"new_path":
			var path2d := _get_or_create_path2d(_path_curves.size())
			selected_path_index = _path_curves.size() - 1
			paths_updated.emit()
			editor_plugin.update_overlays()
		"select_path":
			if data is int and data >= 0 and data < _path_curves.size():
				selected_path_index = data
				editor_plugin.update_overlays()
		"delete_path":
			if data is int and data >= 0 and data < _path_curves.size():
				var root := editor_plugin.get_edited_scene_root()
				var idx := 0
				for child in root.get_children():
					if child is Path2D:
						if idx == data:
							child.queue_free()
							break
						idx += 1
				_path_curves.remove_at(data)
				if selected_path_index >= _path_curves.size():
					selected_path_index = _path_curves.size() - 1
				paths_updated.emit()
				editor_plugin.update_overlays()
		"set_snap":
			snap_to_grid = data as bool
		"set_grid_size":
			grid_size = data as int


func get_path_count() -> int:
	return _path_curves.size()


func get_path_point_count(index: int) -> int:
	if index >= 0 and index < _path_curves.size():
		return _path_curves[index].point_count
	return 0
