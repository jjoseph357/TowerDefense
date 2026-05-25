import os

monsters = [
    # Slimes
    ("fire_slime", "Fire Slime", "slime", "fire", 100, 10.0, 1.0, 96.0, "aoe", "fire", 50, 40, "AoE burn damage."),
    ("water_slime", "Water Slime", "slime", "water", 100, 8.0, 1.0, 96.0, "aoe", "water", 50, 40, "AoE freeze/slow."),
    ("wind_slime", "Wind Slime", "slime", "wind", 80, 5.0, 2.0, 96.0, "aoe", "wind", 50, 40, "High attack speed, pushes enemies back."),
    ("earth_slime", "Earth Slime", "slime", "earth", 200, 5.0, 0.5, 96.0, "aoe", "earth", 50, 40, "High HP, acts as a wall."),
    ("lightning_slime", "Lightning Slime", "slime", "lightning", 80, 15.0, 1.0, 96.0, "aoe", "lightning", 50, 40, "Chain lightning bounces."),
    ("holy_slime", "Holy Slime", "slime", "holy", 100, 5.0, 1.0, 96.0, "support", "holy", 60, 50, "Heals adjacent allies."),
    ("shadow_slime", "Shadow Slime", "slime", "shadow", 80, 25.0, 1.0, 64.0, "melee", "shadow", 70, 50, "High damage, ignores armor."),
    ("poison_slime", "Poison Slime", "slime", "poison", 100, 5.0, 1.0, 96.0, "aoe", "none", 50, 40, "Applies stacking poison DoT."),

    # Goblins
    ("goblin_warrior", "Goblin Warrior", "goblin", "warrior", 150, 15.0, 1.0, 32.0, "melee", "none", 40, 30, "Basic melee bruiser."),
    ("goblin_rider", "Goblin Rider", "goblin", "rider", 100, 10.0, 1.5, 128.0, "projectile", "none", 60, 40, "Fast movement, attacks while moving."),
    ("goblin_shaman", "Goblin Shaman", "goblin", "shaman", 80, 12.0, 1.0, 128.0, "projectile", "none", 60, 40, "Ranged magic damage, slows enemies."),
    ("goblin_assassin", "Goblin Assassin", "goblin", "assassin", 80, 30.0, 2.0, 32.0, "melee", "none", 70, 50, "High burst melee damage, stealth."),
    ("goblin_archer", "Goblin Archer", "goblin", "archer", 80, 10.0, 1.5, 192.0, "projectile", "none", 50, 40, "Long-range physical damage."),
    ("goblin_shieldbearer", "Goblin Shieldbearer", "goblin", "shieldbearer", 200, 5.0, 0.5, 32.0, "melee", "none", 50, 40, "Low damage, high block chance."),

    # Orcs
    ("fire_orc", "Fire Orc", "orc", "fire", 250, 20.0, 1.0, 48.0, "melee", "fire", 80, 60, "Melee cleave with fire damage."),
    ("stealth_orc", "Stealth Orc", "orc", "stealth", 150, 40.0, 1.5, 48.0, "melee", "shadow", 100, 80, "Untargetable, high single-target damage."),
    ("brute_orc", "Brute Orc", "orc", "brute", 400, 15.0, 0.8, 48.0, "melee", "none", 120, 80, "Massive HP, taunts enemies."),
    ("cleric_orc", "Cleric Orc", "orc", "cleric", 150, 0.0, 1.0, 128.0, "support", "holy", 90, 70, "AoE healing for towers."),
    ("ice_orc", "Ice Orc", "orc", "ice", 250, 15.0, 1.0, 48.0, "melee", "water", 90, 70, "Slows enemies on hit."),
    ("earth_orc", "Earth Orc", "orc", "earth", 300, 10.0, 0.8, 48.0, "melee", "earth", 100, 80, "Creates temporary stone walls."),
    ("berserker_orc", "Berserker Orc", "orc", "berserker", 200, 25.0, 1.0, 48.0, "melee", "none", 110, 80, "Attacks faster the lower its HP gets."),

    # Dragonewts
    ("dragonewt_fire", "Dragonewt (Fire)", "dragonewt", "fire", 150, 25.0, 1.0, 160.0, "projectile", "fire", 100, 80, "Line-piercing fire breath."),
    ("dragonewt_water", "Dragonewt (Water)", "dragonewt", "water", 150, 20.0, 1.0, 160.0, "projectile", "water", 100, 80, "Freezing projectiles."),
    ("dragonewt_lightning", "Dragonewt (Lightning)", "dragonewt", "lightning", 150, 30.0, 1.0, 160.0, "projectile", "lightning", 120, 90, "High damage, stuns on hit."),
    ("dragonewt_earth", "Dragonewt (Earth)", "dragonewt", "earth", 200, 40.0, 0.5, 160.0, "projectile", "earth", 110, 80, "Hurls boulders with small AoE splash."),
    ("dragonewt_poison", "Dragonewt (Poison)", "dragonewt", "poison", 150, 15.0, 1.5, 160.0, "projectile", "none", 100, 80, "Corrosive breath that reduces enemy armor."),

    # Wolves
    ("shadow_wolf", "Shadow Wolf", "wolf", "shadow", 120, 30.0, 2.0, 48.0, "melee", "shadow", 80, 60, "Invisibility, critical hits."),
    ("storm_wolf", "Storm Wolf", "wolf", "storm", 120, 20.0, 1.5, 128.0, "aoe", "lightning", 90, 70, "Chain lightning AoE."),
    ("frost_wolf", "Frost Wolf", "wolf", "frost", 150, 15.0, 1.5, 48.0, "melee", "water", 80, 60, "Chills enemies in an aura."),
    ("inferno_wolf", "Inferno Wolf", "wolf", "inferno", 120, 25.0, 1.5, 48.0, "melee", "fire", 80, 60, "Leaves a trail of fire."),
    ("earth_wolf", "Earth Wolf", "wolf", "earth", 200, 15.0, 1.0, 48.0, "melee", "earth", 80, 60, "High armor, stuns enemies with physical bites."),

    # Dwarves
    ("dwarf_smith", "Dwarf Smith", "dwarf", "smith", 200, 10.0, 1.0, 128.0, "support", "none", 70, 50, "Buffs nearby towers' attack damage."),
    ("dwarf_engineer", "Dwarf Engineer", "dwarf", "engineer", 150, 15.0, 1.0, 128.0, "projectile", "none", 80, 60, "Places traps on the path."),
    ("dwarf_gunner", "Dwarf Gunner", "dwarf", "gunner", 100, 50.0, 0.5, 300.0, "projectile", "none", 100, 80, "Very long-range sniper."),
    ("dwarf_miner", "Dwarf Miner", "dwarf", "miner", 150, 5.0, 1.0, 64.0, "support", "none", 100, 80, "Generates gold every round."),
    ("dwarf_cannoneer", "Dwarf Cannoneer", "dwarf", "cannoneer", 200, 100.0, 0.2, 200.0, "projectile", "none", 150, 100, "Massive AoE explosive damage, very slow."),

    # Kijin
    ("benimaru", "Benimaru", "kijin", "fire", 300, 80.0, 1.0, 192.0, "aoe", "fire", 200, 150, "Massive Fire AoE, buffs Fire allies."),
    ("shion", "Shion", "kijin", "berserker", 400, 100.0, 1.0, 64.0, "melee", "none", 200, 150, "Damage increases as her HP decreases."),
    ("souei", "Souei", "kijin", "shadow", 200, 60.0, 2.0, 192.0, "projectile", "shadow", 200, 150, "Shadow traps, makes enemies vulnerable to 3x damage."),
    ("hakurou", "Hakurou", "kijin", "wind", 200, 40.0, 4.0, 64.0, "melee", "wind", 200, 150, "Incredibly fast melee attacks, ignores armor."),
    ("kurobe", "Kurobe", "kijin", "earth", 500, 20.0, 1.0, 128.0, "support", "earth", 200, 150, "Drastically buffs allied defenses and heals."),
    ("shuna", "Shuna", "kijin", "holy", 200, 0.0, 1.0, 192.0, "support", "holy", 200, 150, "Massive AoE healing and enemy debuffs."),

    # Demons
    ("diablo", "Diablo", "demon", "shadow", 400, 150.0, 1.0, 256.0, "aoe", "shadow", 300, 200, "Shadow AoE, instant-kills low HP enemies."),
    ("ultima", "Ultima", "demon", "poison", 300, 100.0, 1.5, 256.0, "aoe", "none", 300, 200, "Applies lethal DoT that spreads on death."),
    ("testarossa", "Testarossa", "demon", "fire", 300, 200.0, 0.5, 400.0, "aoe", "fire", 300, 200, "Massive map-wide explosive magic."),
    ("carrera", "Carrera", "demon", "lightning", 300, 300.0, 0.3, 400.0, "projectile", "lightning", 300, 200, "Single-target nuke (Judgement)."),
    ("guy_crimson", "Guy Crimson", "demon", "fire", 500, 250.0, 1.0, 256.0, "aoe", "fire", 400, 300, "Ultimate stats, manipulates enemy paths/speeds."),

    # Fairies
    ("light_fairy", "Light Fairy", "fairy", "holy", 80, 5.0, 1.0, 128.0, "support", "holy", 70, 50, "Buffs allied attack speed."),
    ("dark_fairy", "Dark Fairy", "fairy", "shadow", 80, 15.0, 1.0, 128.0, "support", "shadow", 70, 50, "Curses enemies to take more damage."),
    ("nature_fairy", "Nature Fairy", "fairy", "earth", 80, 5.0, 1.0, 128.0, "support", "earth", 70, 50, "Periodic AoE healing."),

    # Harpies
    ("wind_harpy", "Wind Harpy", "harpy", "wind", 100, 15.0, 2.5, 160.0, "projectile", "wind", 80, 60, "Rapid fire wind projectiles."),
    ("storm_harpy", "Storm Harpy", "harpy", "lightning", 100, 25.0, 1.0, 160.0, "aoe", "lightning", 90, 70, "Lightning AoE, stuns enemies."),

    # Druids
    ("bear_druid", "Bear Druid", "druid", "earth", 250, 30.0, 0.8, 64.0, "melee", "earth", 100, 80, "Creates a massive slow zone."),
    ("owl_druid", "Owl Druid", "druid", "wind", 120, 40.0, 1.0, 256.0, "projectile", "wind", 90, 70, "Incredibly long range vision and snipe."),

    # Beasts
    ("shadow_panther", "Shadow Panther", "beast", "shadow", 150, 50.0, 1.5, 48.0, "melee", "shadow", 110, 80, "High burst damage, stealth."),
    ("lion_king", "Lion King", "beast", "fire", 300, 40.0, 1.0, 128.0, "melee", "fire", 150, 100, "Buffs nearby beasts and wolves."),
    ("venom_snake", "Venom Snake", "beast", "poison", 120, 20.0, 1.5, 128.0, "projectile", "none", 90, 70, "Attacks bounce, spreading DoT."),

    # Golems
    ("stone_golem", "Stone Golem", "golem", "earth", 600, 40.0, 0.3, 48.0, "melee", "earth", 120, 100, "Practically invincible HP, extremely slow attacks."),
    ("iron_golem", "Iron Golem", "golem", "earth", 500, 30.0, 0.5, 48.0, "melee", "earth", 150, 120, "Reflects physical damage back to attackers."),
    ("crystal_golem", "Crystal Golem", "golem", "holy", 400, 80.0, 0.5, 192.0, "projectile", "holy", 180, 130, "Shoots a slow but powerful laser.")
]

TEMPLATE = """[gd_resource type="Resource" script_class="MonsterData" format=3]

[ext_resource type="Script" uid="uid://cm1u7f34cxt4r" path="res://scripts/resources/monster_data.gd" id="1"]
[ext_resource type="PackedScene" uid="uid://dd8f1b2v1m1j0" path="res://scenes/monsters/base_monster.tscn" id="2"]

[resource]
script = ExtResource("1")
id = &"{id}"
display_name = "{display_name}"
species = "{species}"
variant = "{variant}"
hp = {hp}
attack_damage = {attack_damage}
attack_speed = {attack_speed}
range_radius = {range_radius}
attack_type = "{attack_type}"
element = "{element}"
placement_cost = {placement_cost}
upgrade_cost_base = {upgrade_cost_base}
upgrade_pool = Array[Resource]([])
scene = ExtResource("2")
description = "{description}"
"""

out_dir = "resources/monsters"
if not os.path.exists(out_dir):
    os.makedirs(out_dir)

for m in monsters:
    (uid, display_name, species, variant, hp, attack_damage, attack_speed, 
     range_radius, attack_type, element, placement_cost, upgrade_cost_base, description) = m
    
    content = TEMPLATE.format(
        id=uid,
        display_name=display_name,
        species=species,
        variant=variant,
        hp=hp,
        attack_damage=attack_damage,
        attack_speed=attack_speed,
        range_radius=range_radius,
        attack_type=attack_type,
        element=element,
        placement_cost=placement_cost,
        upgrade_cost_base=upgrade_cost_base,
        description=description
    )
    
    file_path = os.path.join(out_dir, f"{uid}.tres")
    with open(file_path, "w") as f:
        f.write(content)

print(f"Successfully generated {len(monsters)} monster resources in {out_dir}.")
