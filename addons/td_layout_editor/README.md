# TD Layout Editor — Usage Guide

## Overview
The **TD Layout Editor** allows you to designate playable areas on a tower defense map. You define where towers can be built (Placement Zones), where enemies spawn, and where they exit.

## Enabling the Plugin
1. Go to **Project → Project Settings → Plugins**
2. Find **"TD Layout Editor"** and click **Enable**
3. Open any level scene (`res://scenes/levels/*.tscn`). The "Layout Editor" tab appears in the bottom panel.

## Placement Zones Mode (🟩)
Use this mode to define areas where the player is allowed to place monsters/towers.

### Drawing Zones
1. Click **"🟩 Placement Zones"**
2. **Left-click and drag** on the 2D canvas to draw a rectangular zone.
3. Zones snap to the grid automatically.
4. **Right-click** inside a zone to delete it.

### Setting Zone Properties
Some monsters might only be placeable in water, or only on high ground.
1. Select a zone from the **Placement Zones** list in the dock.
2. Under **Zone Properties**, change the **"Allowed Type"**:
   - `any`: Default. Any monster can be placed here.
   - `water_only`: Only water-element monsters can be placed here.
   - `land_only`: Non-water monsters only.
   - `high_ground`: Special zones (perhaps granting range bonuses).
3. The type is saved as metadata on the level scene.

## Spawn & Exit Marker Modes (🔵/🔴)
Use these modes to define logical start and end points for the level.

### Placing Markers
1. Click **"🔵 Spawn Markers"** or **"🔴 Exit Markers"**
2. **Left-click** on the canvas to place a marker.
3. **Right-click** near a marker to delete it.
4. Spawn markers are blue circles with "S". Exit markers are red circles with "E".

## Data Storage
All layout data is stored as **Metadata** on the root node of your level scene. 
When the game runs, the `LevelData` resource loads this scene, and game systems read the metadata from the scene root to determine valid placement and pathing.

- `placement_zones`: Array[Rect2]
- `zone_types`: PackedStringArray
- `spawn_points`: PackedVector2Array
- `exit_points`: PackedVector2Array
