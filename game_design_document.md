# Tensura Tower Defense — Game Design Document

> A roguelike tower defense game built in Godot 4.6, inspired by Bloons TD's core loop and the monster roster of *That Time I Got Reincarnated as a Slime*.

---

## 1. Core Concept

**Genre:** Roguelike Tower Defense  
**Engine:** Godot 4.6.3 (GDScript, 2D)  
**Perspective:** Top-down 2D  

The player leads a party of named monsters from the Jura Tempest Federation through an **adventure of escalating levels**. Instead of fixed tower loadouts, the player starts each run by **choosing 3 of 9 available monsters**, then grows their roster after each round by selecting new recruits. Towers (monsters) can be permanently destroyed by enemy attacks, introducing real stakes and strategic depth.

---

## 2. Game Loop

```
┌─────────────────────────────────────────────────────────┐
│                      RUN START                          │
│  Player chooses 3 of 9 monsters from the starting pool  │
└──────────────────────┬──────────────────────────────────┘
                       ▼
┌─────────────────────────────────────────────────────────┐
│                    LEVEL SELECT                         │
│  Adventure map showing available levels (linear/branch) │
└──────────────────────┬──────────────────────────────────┘
                       ▼
┌─────────────────────────────────────────────────────────┐
│                 LEVEL START                              │
│  See the map, place monsters from your roster (costs $) │
│  Each monster has a placement cost                      │
└──────────────────────┬──────────────────────────────────┘
                       ▼
┌─────────────────────────────────────────────────────────┐
│              ROUND (within a level)                     │
│  Enemies spawn along the path from a pool              │
│  Monsters attack enemies; enemies can attack monsters   │
│  If a monster's HP reaches 0, it is PERMANENTLY LOST   │
│  Player earns gold for kills                           │
│  Between rounds: can place/reposition, buy upgrades     │
└──────────────────────┬──────────────────────────────────┘
					   ▼
┌─────────────────────────────────────────────────────────┐
│              ROUND COMPLETE                              │
│  Reward: Choose 1 of 3 random monsters to add to roster │
│  Gold reward for next level                             │
└──────────────────────┬──────────────────────────────────┘
					   ▼
┌─────────────────────────────────────────────────────────┐
│              LEVEL COMPLETE (all rounds beaten)          │
│  Bonus rewards, proceed to next level on adventure map  │
└──────────────────────┬──────────────────────────────────┘
					   ▼
		   (Repeat until final boss or party wipe)
```

---

## 3. Monster Roster (Towers)

Each monster belongs to a **species** with a **role archetype**. All monsters have base stats and a unique attack style.

### 3.1 Base Monster Stats

| Stat | Description |
|------|-------------|
| **HP** | Health points. If reduced to 0, monster is permanently destroyed for the run. |
| **Attack Damage** | Base damage per attack. |
| **Attack Speed** | Attacks per second. |
| **Range** | Attack radius (in tiles/pixels). |
| **Attack Type** | `Projectile`, `Melee`, `AoE`, `Support` |
| **Placement Cost** | Gold cost to place on the map. |
| **Upgrade Cost Base** | Starting cost for upgrades; increases per upgrade purchased. |
| **Element** | `None`, `Fire`, `Water`, `Wind`, `Earth`, `Lightning`, `Shadow`, `Holy` |

### 3.2 Monster Species & Variants

#### Slimes
Versatile, cheap, elemental specialists. Low HP, low cost, high variety.

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Water Slime** | Water | Projectile | Slow | Attacks slow enemies by 20% |
| **Fire Slime** | Fire | AoE | Area Damage | Leaves burning ground dealing DoT |
| **Earth Slime** | Earth | Melee | Tank | High HP for a slime, blocks path briefly |
| **Wind Slime** | Wind | Projectile | Speed | Very high attack speed, low damage |
| **Lightning Slime** | Lightning | Projectile | Chain | Attacks chain to 2 nearby enemies |
| **Poison Slime** | None | AoE | DoT | Applies poison (% HP damage over time) |
| **Heal Slime** | Holy | Support | Healer | Heals nearby monsters instead of attacking |

#### Goblins (Hobgoblins)
Cheap, fast to deploy. Glass cannons or agile scouts.

| Variant | Attack Type | Role | Special |
|---------|-------------|------|---------|
| **Goblin Warrior (Strong)** | Melee | Bruiser | High damage, moderate HP, short range |
| **Goblin Rider (Agile)** | Projectile | Scout | Long range, can reposition for free once per round |

#### Orcs (High Orcs)
Tanky, moderate damage. Diverse specializations.

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Fire Orc** | Fire | Melee | Bruiser | Attacks deal AoE fire splash |
| **Stealth Orc** | Shadow | Melee | Assassin | Can't be targeted by enemies; attacks deal 2x to bosses |
| **Brute Orc** | None | Melee | Tank | Highest HP in game; taunts enemies to attack it |
| **Cleric Orc** | Holy | Support | Healer | Heals all monsters in range; buffs their defense |

#### Dragonewts
Mid-tier. Strong ranged attackers with elemental breath.

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Dragonewt (Fire)** | Fire | Projectile | DPS | Breath attack pierces through enemies in a line |
| **Dragonewt (Water)** | Water | Projectile | Control | Freezes enemies in place for 1s on hit |

#### Wolves
Fast, pack-oriented. Bonuses when multiple wolves are placed.

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Shadow Wolf** | Shadow | Melee | Assassin | Invisible until attacking; +50% crit chance |
| **Storm Wolf** | Lightning | Melee | AoE | Lightning strikes hit all enemies in range every 3s |

#### Dwarves
Support/utility. Buff other monsters, build traps.

| Variant | Attack Type | Role | Special |
|---------|-------------|------|---------|
| **Dwarf Smith** | Support | Buffer | +15% attack damage to all monsters in range |
| **Dwarf Engineer** | Projectile | Trapper | Places spike traps on the path (limited uses, refreshes each round) |

#### Kijin (Oni) — Rare/Powerful
High cost, high power. Limited availability (late-game recruits).

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Benimaru** | Fire | AoE | Commander | Massive AoE; +10% damage to all fire monsters nearby |
| **Shion** | None | Melee | Berserker | Damage increases as her HP decreases |
| **Souei** | Shadow | Projectile | Assassin | Throws thread traps; enemies caught take 3x damage from all sources |

#### Demons — Ultra Rare
Extremely powerful. Only offered as rewards from boss rounds.

| Variant | Element | Attack Type | Role | Special |
|---------|---------|-------------|------|---------|
| **Diablo** | Shadow | AoE | Annihilator | Periodically casts "Death Blessing" — instant-kills non-boss enemies in range |

---

## 4. Upgrade System

### 4.1 How Upgrades Work

- Each monster, when placed, is offered **3 random upgrades** from its species' upgrade pool.
- Upgrades are purchased with gold during the **between-rounds phase**.
- **Upgrade cost** starts at the monster's `Upgrade Cost Base` and increases by a fixed multiplier each time an upgrade is purchased for that specific monster instance.
  - Formula: `cost = base_cost * (1 + 0.5 * upgrades_purchased)`
- A monster can purchase **at most 3 upgrades** (one per slot).
- Upgrades are **permanent** for that monster instance (for the duration of the run, unless the monster is destroyed).

### 4.2 Upgrade Pool Examples

Each species has ~10-15 upgrades; 3 are randomly selected per placement.

#### Example: Fire Slime Upgrade Pool
| Upgrade | Effect |
|---------|--------|
| Inferno | +50% AoE radius |
| Scorched Earth | Burning ground lasts 3x longer |
| Eruption | Every 10th attack creates an explosion dealing 5x damage |
| Heat Aura | Enemies near the slime take passive fire damage |
| Molten Core | +30% attack damage, -10% attack speed |
| Fire Wall | Creates a wall of fire across the path every 15s |
| Ember Shot | Adds a ranged projectile attack in addition to AoE |
| Blazing Speed | +40% attack speed |
| Phoenix Heart | Revives once when destroyed (1 HP) |
| Magma Armor | +100% HP, reduces incoming damage by 20% |

#### Example: Brute Orc Upgrade Pool
| Upgrade | Effect |
|---------|--------|
| Iron Skin | +50% HP |
| War Cry | Taunt range doubled |
| Counterattack | Reflects 30% of damage taken back to attacker |
| Regeneration | Heals 2% max HP per second |
| Shield Wall | Reduces all damage taken by 40% |
| Ground Slam | Every 5th attack stuns all enemies in melee range for 1s |
| Vengeful Strike | +100% damage when below 30% HP |
| Fortify | Cannot be displaced or knocked back |
| Last Stand | When HP drops below 10%, becomes invulnerable for 3s (once per level) |
| Rallying Presence | All adjacent monsters gain +10% HP |

---

## 5. Enemy System

### 5.1 Enemy Base Stats

| Stat | Description |
|------|-------------|
| **HP** | Health points |
| **Speed** | Movement speed along the path |
| **Armor** | Flat damage reduction |
| **Magic Resist** | % reduction of elemental damage |
| **Damage** | Damage dealt to monsters when attacking them |
| **Attack Range** | Distance at which enemy can attack a tower (0 = only if adjacent/blocking) |
| **Reward** | Gold earned on kill |

### 5.2 Enemy Types

| Enemy | HP | Speed | Armor | Special |
|-------|-----|-------|-------|---------|
| **Goblin Raider** | Low | Fast | None | Basic fast enemy |
| **Orc Soldier** | Medium | Medium | Medium | Tanky basic enemy |
| **Skeleton** | Low | Slow | None | Splits into 2 Bone Fragments on death |
| **Dire Wolf** | Medium | Very Fast | None | Attacks nearby towers while passing |
| **Shield Knight** | High | Slow | Very High | Immune to projectiles from the front |
| **Dark Mage** | Low | Medium | None | Casts spells that damage towers from range |
| **Giant Spider** | Medium | Fast | Low | Webs a tower, disabling it for 3s |
| **Troll** | Very High | Slow | Medium | Regenerates HP over time |
| **Wyvern** | Medium | Fast | Low | Flies — can only be hit by ranged towers |
| **Golem** | Extreme | Very Slow | Extreme | Immune to elemental damage; physical only |
| **Phantom** | Low | Medium | None | Invisible until within 2 tiles of a tower |

### 5.3 Boss Enemies

Bosses appear at the final round of each level. They are drawn randomly from the level's boss pool.

| Boss | HP | Special Mechanics |
|------|-----|-------------------|
| **Charybdis** | Massive | Summons water pillars that disable towers in a line; regenerates |
| **Orc Disaster (Geld)** | Massive | Devours the first tower it reaches, healing to full; very slow |
| **Demon Lord Clayman** | High | Spawns puppet enemies every 10s; takes 50% less damage from AoE |
| **Milim (Berserk)** | Extreme | Destroys all towers in a 3-tile radius on entry; immune to CC |
| **Black Serpent** | High | Splits into 3 smaller serpents at 50% HP |

---

## 6. Level & Round Structure

### 6.1 Level Definition

Each level consists of:
- A **map** with one or more enemy paths (defined via the Level Editor tool)
- A **terrain layout** (grass, stone, water, etc.)
- A set of **valid tower placement zones**
- A **round list** (5-15 rounds per level)
- A **difficulty tier** (1-5 stars)

### 6.2 Round Definition

Each round defines:
- An **enemy pool** (which enemy types can appear)
- A **spawn count range** (min-max enemies)
- A **spawn interval** (time between spawns)
- A **boss flag** (if true, a boss from the level's boss pool spawns at the end)
- Enemies are **randomly selected** from the pool each round

### 6.3 Adventure Progression

```
Level 1 (Tutorial - Forest Path)
  ├── 5 rounds, 1-star difficulty
  └── Boss pool: [Orc Disaster]

Level 2 (Rocky Pass)
  ├── 7 rounds, 1-star difficulty
  └── Boss pool: [Charybdis, Black Serpent]

Level 3 (Frozen Marshlands)  
  ├── 8 rounds, 2-star difficulty
  └── Boss pool: [Charybdis, Demon Lord Clayman]

Level 4 (Volcanic Ridge)
  ├── 10 rounds, 2-star difficulty
  └── Boss pool: [Orc Disaster, Milim]

...

Level 10 (Demon Lord's Throne)
  ├── 15 rounds, 5-star difficulty
  └── Boss pool: [Milim, Demon Lord Clayman, ALL]
```

### 6.4 Between-Round Phase

After each round (not level), the player:
1. **Receives gold** from enemy kills
2. **Chooses 1 of 3 offered monsters** to add to their roster
3. Can **place/reposition** monsters (repositioning is free between rounds)
4. Can **purchase upgrades** for placed monsters
5. Can **sell** placed monsters (refund 50% of placement cost)

---

## 7. Roguelike Elements

### 7.1 Permadeath
- When a monster's HP reaches 0, it is **permanently removed from the roster** for the rest of the run.
- There is no way to revive destroyed monsters (unless they have the "Phoenix Heart" or similar upgrade).

### 7.2 Run Structure
- A run spans all levels in sequence.
- If the player loses all lives (enemies reaching the end of the path), the run ends.
- **Lives:** Player starts with 20 lives. Each enemy that reaches the end costs 1-5 lives depending on enemy type.

### 7.3 Randomness
- **Monster recruitment offers** are random (3 of remaining unrecruited pool).
- **Upgrade offers** are random (3 of the species' upgrade pool).
- **Enemy spawns** within a round are random from the round's enemy pool.
- **Boss selection** is random from the level's boss pool.

### 7.4 Meta-Progression (Between Runs)
- **Unlock new monsters** by reaching certain levels.
- **Unlock new upgrades** by killing certain enemy types/counts.
- **Achievement-based unlocks** (e.g., "Beat Level 5 without losing a monster").

---

## 8. Economy

| Source | Amount |
|--------|--------|
| Kill basic enemy | 5-15 gold |
| Kill elite enemy | 25-50 gold |
| Kill boss | 100-300 gold |
| Round completion bonus | 20 + (round_number * 5) gold |
| Level completion bonus | 100 + (level_number * 25) gold |

| Cost | Amount |
|------|--------|
| Place Slime | 30-50 gold |
| Place Goblin | 40-60 gold |
| Place Orc | 80-120 gold |
| Place Dragonewt | 100-150 gold |
| Place Wolf | 70-100 gold |
| Place Dwarf | 60-90 gold |
| Place Kijin | 200-300 gold |
| Place Demon | 400-500 gold |
| Upgrade (1st) | Monster's base cost × 1.0 |
| Upgrade (2nd) | Monster's base cost × 1.5 |
| Upgrade (3rd) | Monster's base cost × 2.0 |

---

## 9. Technical Architecture (Godot 4.6)

### 9.1 Project Structure

```
res://
├── addons/                    # Editor plugins (dev tools)
│   ├── level_editor/          # Path drawing + terrain painting
│   ├── monster_editor/        # Monster/tower stat editor
│   ├── wave_editor/           # Round/wave configuration
│   └── balance_dashboard/     # Economy/balance overview
├── resources/                 # Data-driven game data (.tres files)
│   ├── monsters/              # MonsterData resources
│   ├── upgrades/              # UpgradeData resources  
│   ├── enemies/               # EnemyData resources
│   ├── levels/                # LevelData resources
│   └── rounds/                # RoundData resources
├── scenes/                    # Game scenes
│   ├── game/                  # Main game scene
│   ├── ui/                    # HUD, menus, monster select
│   ├── monsters/              # Monster scene templates
│   ├── enemies/               # Enemy scene templates
│   ├── levels/                # Level scenes
│   └── projectiles/           # Projectile scenes
├── scripts/                   # Core game scripts
│   ├── autoloads/             # Singletons (GameManager, RunState)
│   ├── monsters/              # Monster behavior scripts
│   ├── enemies/               # Enemy behavior scripts
│   ├── systems/               # Combat, upgrade, spawning systems
│   └── ui/                    # UI controller scripts
├── art/                       # Sprites, tilesets, animations
│   ├── monsters/
│   ├── enemies/
│   ├── tiles/
│   ├── ui/
│   └── effects/
└── audio/                     # SFX and music
```

### 9.2 Key Custom Resources

```gdscript
# MonsterData.gd
class_name MonsterData extends Resource
@export var id: StringName
@export var display_name: String
@export var species: StringName  # "slime", "orc", "goblin", etc.
@export var variant: String
@export var hp: int
@export var attack_damage: float
@export var attack_speed: float
@export var range_radius: float
@export var attack_type: StringName  # "projectile", "melee", "aoe", "support"
@export var element: StringName
@export var placement_cost: int
@export var upgrade_cost_base: int
@export var upgrade_pool: Array[UpgradeData]
@export var scene: PackedScene
@export var icon: Texture2D
@export var description: String
```

```gdscript
# EnemyData.gd
class_name EnemyData extends Resource
@export var id: StringName
@export var display_name: String
@export var hp: int
@export var speed: float
@export var armor: float
@export var magic_resist: float
@export var damage: float
@export var attack_range: float
@export var reward_gold: int
@export var lives_cost: int
@export var is_boss: bool
@export var is_flying: bool
@export var scene: PackedScene
@export var icon: Texture2D
```

```gdscript
# UpgradeData.gd
class_name UpgradeData extends Resource
@export var id: StringName
@export var display_name: String
@export var description: String
@export var icon: Texture2D
@export var stat_modifiers: Dictionary  # {"attack_damage": 1.5, "range": 1.2}
@export var special_effect: StringName  # Links to a script/behavior
@export var special_params: Dictionary  # Parameters for the special effect
```

```gdscript
# LevelData.gd
class_name LevelData extends Resource
@export var id: StringName
@export var display_name: String
@export var difficulty: int  # 1-5
@export var rounds: Array[RoundData]
@export var boss_pool: Array[EnemyData]
@export var level_scene: PackedScene
@export var starting_gold: int
```

```gdscript
# RoundData.gd
class_name RoundData extends Resource
@export var round_number: int
@export var enemy_pool: Array[EnemyData]
@export var spawn_count_min: int
@export var spawn_count_max: int
@export var spawn_interval: float
@export var has_boss: bool
```

### 9.3 Key Autoloads (Singletons)

| Autoload | Responsibility |
|----------|---------------|
| **GameManager** | Scene transitions, save/load, meta-progression |
| **RunState** | Current run data: roster, gold, lives, current level/round |
| **CombatSystem** | Damage calculation, element interactions, status effects |
| **AudioManager** | SFX and music management |

---

## 10. UI Screens

1. **Main Menu** — New Run, Continue, Settings, Bestiary
2. **Monster Draft** — Choose 3 of 9 starting monsters (with stat previews)
3. **Adventure Map** — Shows level progression, current position
4. **Level/Battle Screen** — The main gameplay; shows map, path, placed monsters, HUD
5. **Between-Round Shop** — Place/reposition monsters, buy upgrades, recruit
6. **Monster Recruit** — Choose 1 of 3 offered monsters after each round
7. **Monster Inspector** — View a placed monster's stats, upgrades, HP
8. **Game Over** — Run summary, unlocks earned
9. **Bestiary** — Browse all discovered monsters, enemies, upgrades

---

## 11. Elemental Interaction Matrix

| Attacker \ Target | Fire | Water | Wind | Earth | Lightning | Shadow | Holy | None |
|---|---|---|---|---|---|---|---|---|
| **Fire** | 0.5x | 0.5x | 1.5x | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x |
| **Water** | 1.5x | 0.5x | 1.0x | 0.5x | 0.5x | 1.0x | 1.0x | 1.0x |
| **Wind** | 0.5x | 1.0x | 0.5x | 1.5x | 1.0x | 1.0x | 1.0x | 1.0x |
| **Earth** | 1.0x | 1.5x | 0.5x | 0.5x | 1.5x | 1.0x | 1.0x | 1.0x |
| **Lightning** | 1.0x | 1.5x | 1.0x | 0.5x | 0.5x | 1.0x | 1.0x | 1.0x |
| **Shadow** | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x | 0.5x | 2.0x | 1.0x |
| **Holy** | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x | 2.0x | 0.5x | 1.0x |
| **None** | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x | 1.0x |

---

## 12. Key Design Principles

1. **Every decision matters.** Limited roster + permadeath = meaningful placement choices.
2. **No two runs are the same.** Randomized recruits, upgrades, and enemy spawns ensure variety.
3. **Risk vs. reward.** Powerful monsters cost more and their loss hurts more.
4. **Synergies reward mastery.** Element combos, pack bonuses (wolves), and support auras encourage thoughtful team building.
5. **Escalating tension.** Each level introduces new enemy types and mechanics, keeping the player adapting.
