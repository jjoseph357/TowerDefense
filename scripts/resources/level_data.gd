@tool
class_name LevelData
extends Resource
## Data definition for a complete level (map + rounds + rules).

## Unique identifier for this level.
@export var id: StringName = &""

## Display name shown on the adventure map.
@export var display_name: String = ""

## Difficulty rating (1-5 stars).
@export_range(1, 5) var difficulty: int = 1

## Ordered list of rounds in this level.
@export var rounds: Array[RoundData] = []

## Pool of bosses that can appear on boss rounds in this level.
@export var boss_pool: Array[EnemyData] = []

## The scene file path containing the level's map (paths, terrain, layout).
@export_file("*.tscn") var level_scene: String = ""

## Gold the player starts with at the beginning of this level.
@export var starting_gold: int = 200

## Enemy path curves. Supports multiple paths per level.
## Each Curve2D defines one enemy route from spawn to exit.
@export var paths: Array[Curve2D] = []

## Rectangular zones where monsters can be placed (in pixel coordinates).
@export var placement_zones: Array[Rect2] = []
