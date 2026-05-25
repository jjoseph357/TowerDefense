# TD Level Editor — Usage Guide

## Overview
The **TD Level Editor** is a Godot editor plugin for creating tower defense level maps. It provides two modes:
- **Path Mode**: Draw enemy paths with straight lines and Bézier curves
- **Terrain Mode**: Paint terrain textures (grass, stone, water, dirt, path stone) on a TileMapLayer

## Enabling the Plugin
1. Open your Godot project
2. Go to **Project → Project Settings → Plugins**
3. Find **"TD Level Editor"** and click **Enable**
4. The "Level Editor" tab appears in the **bottom panel** (next to Output, Debugger, etc.)

## Creating a Level Scene
1. Create a new **2D Scene** (Node2D root)
2. Save it in `res://scenes/levels/` (e.g., `level_01.tscn`)
3. Select the root Node2D — the Level Editor will activate

## Path Mode

### Drawing Paths
1. Click **"✏️ Path Mode"** in the Level Editor dock
2. Click **"➕ Add Path"** to create a new enemy path
3. **Left-click** on the canvas to add waypoints along the path
4. Points snap to the grid by default (toggle with "Snap to Grid" checkbox)

### Editing Paths
- **Drag a point**: Click and drag any waypoint to reposition it
- **Curve a path**: Drag the small blue **Bézier handles** on a point to create curves
- **Asymmetric curves**: Hold **Shift** while dragging a handle to move it independently
- **Delete a point**: **Right-click** on a waypoint to remove it
- **Delete a path**: Select a path in the list, then click **"🗑️ Delete Path"**

### Multiple Paths
Each level supports multiple enemy paths. Click "Add Path" again to create additional routes. Select paths in the list to switch between them.

### Path Visuals
- **Active path**: Orange line with white waypoints
- **Inactive paths**: Gray line
- **Selected point**: Yellow highlight
- **Bézier handles**: Blue circles connected to points

## Terrain Mode

### Painting Terrain
1. Click **"🎨 Terrain Mode"** in the Level Editor dock
2. Select a terrain type from the dropdown (Grass, Stone, Water, Dirt, Path Stone)
3. **Left-click** on the canvas to paint a tile
4. **Click and drag** to paint continuously

### Brush Settings
- **Brush Size**: Set brush size (1, 3, 5, 7, or 9 tiles) using the spinner
- The brush preview shows on the canvas as you move the mouse

### Terrain Types
| Terrain | Color | Typical Use |
|---------|-------|-------------|
| Grass | Green | Default ground, tower placement areas |
| Stone | Gray | Elevated areas, boundaries |
| Water | Blue | Impassable areas, decoration |
| Dirt | Brown | Paths, transitions |
| Path Stone | Tan | Enemy walkways |

## Grid Settings
- **Snap to Grid**: Toggle grid snapping for path points (on by default)
- **Grid Size**: Adjust grid cell size in pixels (default: 32, matching tile size)

## Data Storage
- **Paths** are stored as `Path2D` nodes in the level scene (children of the root Node2D)
- **Terrain** is stored on a `TileMapLayer` node (auto-created if missing)
- All data persists when you save the scene (Ctrl+S)

## Tips
- Draw the enemy path first, then paint terrain around it
- Use "Path Stone" terrain along enemy paths for visual clarity
- Paint "Grass" as the base layer, then paint other terrains on top
- Each Path2D is labeled "P1", "P2", etc. on the canvas for identification
