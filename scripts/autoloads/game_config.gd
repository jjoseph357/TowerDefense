extends Node
## Global game configuration constants.
## Modify tile size and map dimensions here — all tools and game systems read from this.

## Tile size in pixels (width and height). Affects grid snapping, placement, rendering.
const TILE_SIZE: int = 16

## Maximum map dimensions in tiles.
const MAP_WIDTH: int = 40
const MAP_HEIGHT: int = 30

## Map dimensions in pixels (derived).
const MAP_PIXEL_WIDTH: int = TILE_SIZE * MAP_WIDTH
const MAP_PIXEL_HEIGHT: int = TILE_SIZE * MAP_HEIGHT

## Element types used across monsters and enemies.
enum Element { NONE, FIRE, WATER, WIND, EARTH, LIGHTNING, SHADOW, HOLY }

## Attack types for monsters.
enum AttackType { PROJECTILE, MELEE, AOE, SUPPORT }

## Monster species.
enum Species { SLIME, GOBLIN, ORC, DRAGONEWT, WOLF, DWARF, KIJIN, DEMON }
