# TD Monster Editor — Usage Guide

## Overview
The **TD Monster Editor** is a Godot editor plugin for creating and editing **MonsterData** (towers) and **UpgradeData** resources through a rich form-based interface.

## Enabling the Plugin
1. Go to **Project → Project Settings → Plugins**
2. Find **"TD Monster Editor"** and click **Enable**
3. The "Monster Editor" tab appears in the **bottom panel**

## Monster Editing

### Creating a Monster
1. Open the Monster Editor dock
2. Ensure the **"Monsters"** tab is selected
3. Click **"➕ New"** to create a blank monster
4. Fill in the form fields:
   - **ID**: Unique identifier (e.g., `fire_slime`, `brute_orc`)
   - **Display Name**: Shown in-game (e.g., "Fire Slime")
   - **Species**: Select from dropdown (slime, goblin, orc, etc.)
   - **Variant**: Sub-type name (e.g., "fire", "stealth")
   - **Element**: Elemental affinity for damage calculations
   - **HP, Damage, Attack Speed, Range**: Core combat stats
   - **Attack Type**: projectile, melee, aoe, or support
   - **Placement Cost**: Gold to place on the map
   - **Upgrade Cost Base**: Starting cost for upgrades
   - **Description**: Flavor text and ability description
5. Click **"💾 Save"** to write to `res://resources/monsters/<id>.tres`

### Assigning Upgrades
1. Create upgrades first (see below)
2. In the monster form, scroll to "Upgrade Pool"
3. **Multi-select** upgrades from the list (Ctrl+click)
4. Save the monster — selected upgrades are stored in its pool

### Duplicating / Deleting
- **📋 Duplicate**: Creates a copy of the selected monster with "_copy" suffix
- **🗑️ Delete**: Removes the monster and its .tres file

## Upgrade Editing

### Creating an Upgrade
1. Switch to the **"Upgrades"** tab
2. Click **"➕ New"**
3. Fill in:
   - **ID**: Unique identifier (e.g., `inferno`, `iron_skin`)
   - **Display Name**: Shown in upgrade selection UI
   - **Description**: What the upgrade does
   - **Stat Modifiers**: Click "Add Modifier" → select stat → set multiplier
     - `1.5` = +50% to that stat
     - `0.8` = -20% to that stat
   - **Special Effect**: Name of a special behavior script (optional)
4. Click **"💾 Save"** to write to `res://resources/upgrades/<id>.tres`

## Data Validation
The editor shows **warnings** (⚠) at the bottom for potential issues:
- Monster with no upgrades in its pool
- Missing display names
- Upgrades with no modifiers and no special effect

Warnings are informational — they do not block saving.

## File Locations
- Monsters: `res://resources/monsters/<id>.tres`
- Upgrades: `res://resources/upgrades/<id>.tres`
