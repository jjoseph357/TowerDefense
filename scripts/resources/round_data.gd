@tool
class_name RoundData
extends Resource
## Data definition for a single round within a level.

## Round number within the level (1-based).
@export var round_number: int = 1

## Pool of enemy types that can spawn this round. Enemies are randomly selected from this pool.
@export var enemy_pool: Array[EnemyData] = []

## Minimum number of enemies to spawn this round.
@export var spawn_count_min: int = 5

## Maximum number of enemies to spawn this round.
@export var spawn_count_max: int = 10

## Seconds between each enemy spawn.
@export var spawn_interval: float = 1.0

## If true, a boss from the level's boss pool spawns at the end of this round.
@export var has_boss: bool = false
