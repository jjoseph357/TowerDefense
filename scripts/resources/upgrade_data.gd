@tool
class_name UpgradeData
extends Resource
## Data definition for a single upgrade that can be applied to a monster.

## Unique identifier for this upgrade.
@export var id: StringName = &""

## Display name shown in UI.
@export var display_name: String = ""

## Description of what this upgrade does.
@export_multiline var description: String = ""

## Icon displayed in upgrade selection UI.
@export var icon: Texture2D

## Stat multipliers applied when this upgrade is active.
## Keys are stat names (e.g. "attack_damage", "hp", "attack_speed", "range_radius").
## Values are multipliers (1.5 = +50%, 0.8 = -20%).
@export var stat_modifiers: Dictionary = {}

## Name of the special effect script/behavior to trigger.
## Empty string means no special effect, only stat modifiers.
@export var special_effect: StringName = &""

## Parameters passed to the special effect behavior.
@export var special_params: Dictionary = {}
