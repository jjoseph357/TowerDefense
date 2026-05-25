@tool
extends Node
## Terrain painting tool for the Level Editor plugin.
## Brush-based painting on a TileMapLayer using Godot's Terrain system.

var editor_plugin: EditorPlugin
var active: bool = false

## Current terrain type being painted.
var current_terrain: int = 0

## Brush size in tiles (1 = single tile, 3 = 3x3, etc.).
var brush_size: int = 1

## Whether the mouse button is held down for continuous painting.
var _painting: bool = false

## Grid size for tile snapping (should match GameConfig.TILE_SIZE).
var grid_size: int = 32

## Terrain type definitions for display.
const TERRAIN_NAMES: PackedStringArray = ["Grass", "Stone", "Water", "Dirt", "Path Stone"]
const TERRAIN_COLORS: Array = [
	Color(0.3, 0.7, 0.2, 0.4),   # Grass — green
	Color(0.5, 0.5, 0.5, 0.4),   # Stone — gray
	Color(0.2, 0.4, 0.8, 0.4),   # Water — blue
	Color(0.6, 0.4, 0.2, 0.4),   # Dirt — brown
	Color(0.7, 0.65, 0.5, 0.4),  # Path Stone — tan
]

const BRUSH_PREVIEW_COLOR := Color(1, 1, 1, 0.3)


func set_active(is_active: bool) -> void:
	active = is_active
	_painting = false


func handle_input(event: InputEvent) -> bool:
	if not active:
		return false

	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_painting = true
				_paint_at_position(mb.position)
				return true
			else:
				_painting = false
				return true

	elif event is InputEventMouseMotion:
		if _painting:
			_paint_at_position(event.position)
			return true
		# Always redraw overlay to update brush preview position.
		editor_plugin.update_overlays()
	return false


func _paint_at_position(viewport_pos: Vector2) -> void:
	var root := editor_plugin.get_edited_scene_root()
	if not root:
		return
	var tilemap := _get_tilemap_layer(root)
	if not tilemap:
		return

	var transform := root.get_viewport_transform() * root.get_canvas_transform()
	var canvas_pos := transform.affine_inverse() * viewport_pos

	# Convert canvas position to tile coordinates.
	var tile_pos := Vector2i(
		int(canvas_pos.x) / grid_size,
		int(canvas_pos.y) / grid_size
	)

	# Paint brush area.
	var half := brush_size / 2
	for dx in range(-half, half + 1):
		for dy in range(-half, half + 1):
			var target := tile_pos + Vector2i(dx, dy)
			# Bounds check.
			if target.x >= 0 and target.x < 20 and target.y >= 0 and target.y < 15:
				_set_terrain_cell(tilemap, target, current_terrain)

	editor_plugin.update_overlays()


func _set_terrain_cell(tilemap: TileMapLayer, cell: Vector2i, terrain_id: int) -> void:
	# Use terrain-based painting if a terrain set is configured.
	# Falls back to direct atlas coordinate painting for placeholder tiles.
	var tileset := tilemap.tile_set
	if not tileset:
		return
	# Set the cell using the source atlas. Each terrain type maps to an atlas coordinate.
	# For placeholders: terrain_id maps to atlas_coords (terrain_id, 0) in source 0.
	tilemap.set_cell(cell, 0, Vector2i(terrain_id, 0))


func _get_tilemap_layer(root: Node) -> TileMapLayer:
	# Find existing TileMapLayer or create one.
	for child in root.get_children():
		if child is TileMapLayer:
			return child

	# Create a new TileMapLayer with a placeholder tileset.
	var tilemap := TileMapLayer.new()
	tilemap.name = "TerrainLayer"

	# Create a placeholder tileset programmatically.
	var tileset := _create_placeholder_tileset()
	tilemap.tile_set = tileset
	root.add_child(tilemap)
	tilemap.owner = root
	return tilemap


func _create_placeholder_tileset() -> TileSet:
	var tileset := TileSet.new()
	tileset.tile_size = Vector2i(grid_size, grid_size)

	# Create an atlas source with colored placeholder tiles.
	# We generate a simple image with colored squares for each terrain type.
	var atlas_width := TERRAIN_NAMES.size()
	var img := Image.create(grid_size * atlas_width, grid_size, false, Image.FORMAT_RGBA8)

	for i in atlas_width:
		var color := TERRAIN_COLORS[i]
		color.a = 1.0  # Full opacity for the actual tiles.
		for x in range(i * grid_size, (i + 1) * grid_size):
			for y in range(grid_size):
				img.set_pixel(x, y, color)
				# Add a subtle border.
				if x == i * grid_size or x == (i + 1) * grid_size - 1 or y == 0 or y == grid_size - 1:
					img.set_pixel(x, y, color.darkened(0.3))

	var texture := ImageTexture.create_from_image(img)
	var source := TileSetAtlasSource.new()
	source.texture = texture
	source.texture_region_size = Vector2i(grid_size, grid_size)

	# Create tiles for each terrain type.
	for i in atlas_width:
		source.create_tile(Vector2i(i, 0))

	tileset.add_source(source, 0)

	# Set up terrain sets for auto-tiling.
	tileset.add_terrain_set(0)
	tileset.set_terrain_set_mode(0, TileSet.TERRAIN_MODE_MATCH_CORNERS_AND_SIDES)
	for i in atlas_width:
		tileset.add_terrain(0, i)
		tileset.set_terrain_name(0, i, TERRAIN_NAMES[i])
		var tc := TERRAIN_COLORS[i]
		tc.a = 1.0
		tileset.set_terrain_color(0, i, tc)

	return tileset


func draw_overlay(viewport_control: Control) -> void:
	if not active or not editor_plugin.get_edited_scene_root():
		return

	# Draw brush preview at mouse position.
	var mouse_pos := viewport_control.get_local_mouse_position()
	var transform := editor_plugin.get_edited_scene_root().get_viewport_transform() * editor_plugin.get_edited_scene_root().get_canvas_transform()
	var canvas_pos := transform.affine_inverse() * mouse_pos

	var tile_x := int(canvas_pos.x) / grid_size
	var tile_y := int(canvas_pos.y) / grid_size
	var half := brush_size / 2

	for dx in range(-half, half + 1):
		for dy in range(-half, half + 1):
			var cell_canvas := Vector2((tile_x + dx) * grid_size, (tile_y + dy) * grid_size)
			var screen_pos := transform * cell_canvas
			var screen_size := transform.basis_xform(Vector2(grid_size, grid_size))
			var color := TERRAIN_COLORS[current_terrain] if current_terrain < TERRAIN_COLORS.size() else BRUSH_PREVIEW_COLOR
			color.a = 0.4
			viewport_control.draw_rect(Rect2(screen_pos, screen_size), color, true)
			viewport_control.draw_rect(Rect2(screen_pos, screen_size), Color(1, 1, 1, 0.5), false, 1.0)

	# Draw terrain label.
	var label_text := TERRAIN_NAMES[current_terrain] if current_terrain < TERRAIN_NAMES.size() else "Unknown"
	viewport_control.draw_string(
		ThemeDB.fallback_font,
		mouse_pos + Vector2(15, -10),
		label_text,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		12,
		Color(1, 1, 1, 0.8)
	)


func on_dock_action(action: String, data: Variant = null) -> void:
	match action:
		"set_terrain":
			current_terrain = data as int
		"set_brush_size":
			brush_size = data as int
		"set_grid_size":
			grid_size = data as int
