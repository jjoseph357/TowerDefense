# TD Balance Dashboard — Usage Guide

## Overview
The **TD Balance Dashboard** is a read-only analysis tool that parses your game's data (Monsters, Enemies, and Levels) to calculate derived statistics. This helps you balance the game economy and difficulty curve without manually running spreadsheets.

## Enabling the Plugin
1. Go to **Project → Project Settings → Plugins**
2. Find **"TD Balance Dashboard"** and click **Enable**
3. The "Balance Dashboard" tab appears in the **bottom panel**

## Features

### Monsters (Towers) Tab
Analyzes tower efficiency:
- **DPS:** Calculated Damage Per Second (`Attack Damage * Attack Speed`)
- **DPS / 100g:** How much DPS you get per 100 gold spent on placement. Green means highly cost-efficient damage; Red means low cost-efficiency (usually support/tank towers).
- **HP / 100g:** How much Health you get per 100 gold spent. Green means highly cost-efficient tankiness.

### Enemies Tab
Analyzes enemy threat and reward:
- **HP/Reward Ratio:** How much damage the player needs to deal to earn 1 gold from this enemy.
  - **High Ratio (Red):** Gold-stingy enemies (like tanks or bosses).
  - **Low Ratio (Green):** Lucrative enemies (like treasure goblins or weak swarms).

### Level Economy Tab
Analyzes the entire level's flow from start to finish:
- **Total HP:** Approximates the total enemy health that must be destroyed across all rounds.
- **Total Reward:** Approximates the total gold the player will earn over the course of the level.
- *Note: Calculations use the average stats of the enemies in a round's pool multiplied by the median spawn count.*

## Refreshing Data
The dashboard loads data when it is opened. If you make changes in the Monster Editor or Wave Editor, click the **"🔄 Refresh Data"** button to update the calculations.
