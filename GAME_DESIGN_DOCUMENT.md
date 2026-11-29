# Game Design Document - G.I FRONTLINE: GLOBAL DOMINION

## Status and vision

The target is an offline, PC-style base-building RTS for Android, using original factions, names, art and audio. The current repository is an **unverified source vertical slice**, not the complete game and not yet an accepted playable build. Current numerical designs below describe the code as written; runtime balance has not been measured.

## Current core loop

1. Harvesters collect **Supply** from finite piles and return it to a Command Center as **Credits**.
2. Credits purchase buildings and units. Completed buildings add or consume **Power**.
3. Negative power multiplies newly queued production time by 1.8.
4. Production buildings train units; combat units attack enemy units and buildings.
5. Destroying the enemy Command Center triggers victory; losing the player Command Center triggers defeat.

## Factions: design targets

The vertical-slice source currently uses one shared roster. These are future faction targets, not implemented factions.

### Western Alliance

Expensive precision units and a strong air force. Planned signatures: Stealth Bomber and Drone Recon Aircraft.

### Eastern Empire

Heavy armour, large formations, artillery and static defence. Planned signatures: Heavy Assault Tank and Nuclear Facility.

### Liberation Front

Cheap mobile units, ambushes and tunnel logistics, with different power rules. Planned signatures: Quad Cannon and Chemical Weapons Facility.

The complete roster in the master brief will be converted into original data resources under `data/factions/` as units are implemented and tested.

## Units currently coded

| Unit | HP | Speed | Damage | Range | Reload | Cost | Produced at |
|---|---:|---:|---:|---:|---:|---:|---|
| Rifleman | 100 | 6.2 | 12 | 8 | 0.75 s | 100 | Barracks |
| Missile Soldier | 120 | 5.4 | 28 | 12 | 1.8 s | 180 | Barracks |
| Main Battle Tank | 440 | 4.5 | 48 | 12 | 1.7 s | 600 | War Factory |
| Harvester | 280 | 4.0 | 0 | 0 | n/a | 700 | War Factory |

These use placeholder box meshes and have not completed runtime acceptance testing.

## Buildings currently coded

| Building | HP | Power | Cost | Build time | Coded role |
|---|---:|---:|---:|---:|---|
| Command Center | 1600 | +20 | Start | n/a | Supply drop-off and construction-radius anchor |
| Power Plant | 700 | +60 | 500 | 8 s | Power generation |
| Barracks | 800 | -10 | 400 | 7 s | Infantry production |
| War Factory | 1200 | -20 | 1200 | 14 s | Vehicle production |
| Defense Tower | 900 | -15 | 650 | 9 s | Powered auto-targeting; 30 damage, 16 range, 1.1 s reload |

## Economy and limits

- Starting credits: 3000 per side.
- Generated map: seven supply piles with 5000 supply each.
- Harvester capacity: 100; coded loading delay: 1.5 seconds.
- Unit cap by quality profile: 28 / 40 / 60 / 80.
- Values are provisional until measured matches produce balance data.

## Modes

| Mode | Current source | Target |
|---|---|---|
| Skirmish | One generated battlefield, one shared roster, five AI timing levels | Faction, map, teams, resources and victory options |
| Campaign | Status panel only | 30 distinct missions, 10 per faction |
| Generals Challenge | Status panel only | Original commanders and boss battles |
| Custom Battle | Not separate | Full rule editor |
| Map Editor | Status panel only | Terrain, objects, resources, starts and custom-map save/load |
| Replays | Status panel only | Deterministic command recording and playback |

## Controls currently coded

| Gesture | Intended action |
|---|---|
| Tap player unit/building | Select |
| Drag | Box-select player units |
| Tap ground with units selected | Formation move |
| Tap enemy | Attack |
| Long-press ground | Attack-move |
| Two-finger drag | Pan camera |
| Pinch | Zoom |
| Two-finger twist | Rotate |
| Tap minimap | Move camera target |
| ALL button | Select all player combat units |
| Android Back in battle | Toggle pause |

All touch behaviour requires physical-device verification.

## AI currently coded

The AI uses the same credit, power and unit-cap queries as the player-facing systems. Difficulty changes think intervals from 5.5 seconds on Easy to 1.0 second on Insane and changes production-time multipliers. Its current build logic adds power when low, then a War Factory, then up to two Defense Towers. This is a small vertical-slice opponent, not the final adaptive RTS AI.

## Visual direction

Dark olive and gunmetal with gold accents and teal HUD glass. Current colour-coded boxes are placeholders only: blue-grey for player forces, red-brown for enemies and gold for harvesters and supply.
