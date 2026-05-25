# TD Wave Editor — Usage Guide

## Overview
The **TD Wave Editor** is a Godot editor plugin for configuring the rounds/waves within each level. Define which enemies appear, how many spawn, their spawn timing, and which rounds are boss rounds.

## Enabling the Plugin
1. Go to **Project → Project Settings → Plugins**
2. Find **"TD Wave Editor"** and click **Enable**
3. The "Wave Editor" tab appears in the **bottom panel**

## Creating a Level's Wave Configuration

### Step 1: Select or Create a Level
- Use the **Level dropdown** at the top to select an existing LevelData resource
- Or click **"➕ New Level"** to create one
- Fill in: ID, Name, Difficulty (1-5 stars), Starting Gold

### Step 2: Add Rounds
- Click **"➕ Add Round"** to add a single round
- Click **"➕ Add 5 Rounds"** to batch-add rounds
- Click **"🗑️ Delete Last"** to remove the last round

### Step 3: Configure Each Round
Each round row has these columns:

| Column | Description |
|--------|-------------|
| **#** | Round number (auto-incremented) |
| **Enemy Pool** | Click to open a popup and select which enemy types can spawn |
| **Min** | Minimum number of enemies to spawn |
| **Max** | Maximum number of enemies to spawn |
| **Interval** | Seconds between each enemy spawn |
| **Boss?** | Check to make this a boss round |

### Step 4: Set Enemy Pool
1. Click the "Enemy Pool" button on a round row
2. A popup appears listing all EnemyData resources from `res://resources/enemies/`
3. **Multi-select** (Ctrl+click) the enemy types for this round
4. Click OK — the pool is saved

### Step 5: Configure Boss Pool
- In the right panel, **multi-select** which bosses are available for this level
- Only enemies marked as `is_boss = true` appear here
- When a round has "Boss?" checked, one boss from this pool spawns at the end

### Step 6: Save
- Click **"💾 Save Level"** to write to `res://resources/levels/<id>.tres`

## Timeline Preview
The colored bar at the bottom shows a visual overview of all rounds:
- **Blue bars**: Normal rounds (brighter = more enemies)
- **Red bars**: Boss rounds
- Width is equal per round

## Validation Warnings
The editor warns about:
- Rounds with no enemies in their pool
- Min spawn count greater than max
- Boss rounds with no boss pool set on the level

## Prerequisites
- Create **EnemyData** resources in `res://resources/enemies/` first (using the Monster Editor or manually)
- Mark boss enemies with `is_boss = true`

## File Locations
- Levels: `res://resources/levels/<id>.tres`
