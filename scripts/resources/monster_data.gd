@tool
class_name MonsterData
extends Resource
## Data definition for a placeable monster (tower).

## Unique identifier for this monster.
@export var id: StringName = &""

## Display name shown in UI.
@export var display_name: String = ""

## Species category (slime, goblin, orc, dragonewt, wolf, dwarf, kijin, demon, fairy, harpy, druid, beast, golem).
@export_enum("slime", "goblin", "orc", "dragonewt", "wolf", "dwarf", "kijin", "demon", "fairy", "harpy", "druid", "beast", "golem") var species: String = "slime"

## Variant name within the species (e.g. "fire", "stealth", "strong").
@export var variant: String = ""

## Base health points. If reduced to 0, the monster is permanently destroyed.
@export var hp: int = 100

## Base damage per attack.
@export var attack_damage: float = 10.0

## Attacks per second.
@export var attack_speed: float = 1.0

## Attack radius in pixels.
@export var range_radius: float = 96.0

## How this monster attacks.
@export_enum("projectile", "melee", "aoe", "support") var attack_type: String = "projectile"

## Elemental affinity.
@export_enum("none", "fire", "water", "wind", "earth", "lightning", "shadow", "holy") var element: String = "none"

## Gold cost to place this monster on the map.
@export var placement_cost: int = 50

## Base cost for the first upgrade. Subsequent upgrades scale from this.
@export var upgrade_cost_base: int = 40

## Pool of possible upgrades for this monster. 3 are randomly selected per placement.
@export var upgrade_pool: Array[UpgradeData] = []

## Scene to instantiate for this monster in-game.
@export var scene: PackedScene

## Icon displayed in UI/editor.
@export var icon: Texture2D

## Flavor text / ability description.
@export_multiline var description: String = ""
