@tool
class_name EnemyData
extends Resource
## Data definition for an enemy type.

## Unique identifier for this enemy.
@export var id: StringName = &""

## Display name shown in UI.
@export var display_name: String = ""

## Base health points.
@export var hp: int = 100

## Movement speed in pixels per second along the path.
@export var speed: float = 60.0

## Flat damage reduction from all attacks.
@export var armor: float = 0.0

## Percentage reduction of elemental damage (0.0 to 1.0).
@export_range(0.0, 1.0) var magic_resist: float = 0.0

## Damage dealt to monsters when this enemy attacks them.
@export var damage: float = 10.0

## Range at which this enemy can attack towers (0 = adjacent/blocking only).
@export var attack_range: float = 0.0

## Gold rewarded to the player on kill.
@export var reward_gold: int = 10

## Lives lost if this enemy reaches the exit.
@export var lives_cost: int = 1

## Whether this enemy is a boss (appears at end of boss rounds).
@export var is_boss: bool = false

## Whether this enemy flies (can only be hit by ranged towers).
@export var is_flying: bool = false

## Scene to instantiate for this enemy in-game.
@export var scene: PackedScene

## Icon displayed in UI/editor.
@export var icon: Texture2D
