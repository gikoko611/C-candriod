# Game Design Document - G.I FRONTLINE: GLOBAL DOMINION

## Vision

A PC-style base-building RTS for Android phones, playable offline, inspired by the strategic depth of classic combined-arms RTS games. Original factions, names, art and audio. Touch controls that feel like a desktop RTS, not a tap-to-deploy mobile game.

## Core loop

1. Harvesters collect **Supply** from finite piles and return it to the Command Center as **Credits**.
2. Credits buy buildings; buildings consume or produce **Power**. Negative power slows every production queue by 1.8x.
3. Buildings train units. Units fight. Destroy the enemy Command Center to win; lose yours and the mission fails.

## Factions (design targets)

The vertical slice uses one shared roster. Faction rosters below are the target for Phase 3b.

### Western Alliance
Expensive, precise, air-dominant. Starting advantage: faster build times. Signature: Stealth Bomber, Drone Recon.

### Eastern Empire
Cheap heavy armour, large armies, strong static defence. Starting advantage: +20% building HP. Signature: Heavy Assault Tank, Nuclear Facility.

### Liberation Front
Guerrilla warfare, tunnel networks, cheap fast units, no power requirement. Starting advantage: Tunnel Network transport. Signature: Quad Cannon, Chemical Weapons Facility.

Full unit and building lists are in the master brief and will be migrated to data resources under `data/factions/` as they are implemented.

## Units implemented in 0.1.0

| Unit | HP | Speed | Damage | Range | Reload | Cost | Built at |
|---|---|---|---|---|---|---|---|
| Rifleman | 100 | 6.2 | 12 | 8 | 0.75 s | 100 | Barracks |
| Missile Soldier | 120 | 5.4 | 28 | 12 | 1.8 s | 180 | Barracks |
| Main Battle Tank | 440 | 4.5 | 48 | 12 | 1.7 s | 600 | War Factory |
| Harvester | 280 | 4.0 | 0 | 0 | n/a | 700 | War Factory |

## Buildings implemented in 0.1.0

| Building | HP | Power | Cost | Build time | Role |
|---|---|---|---|---|---|
| Command Center | 1600 | +20 | start | n/a | Supply drop-off, build radius 34 m |
| Power Plant | 700 | +60 | 500 | 8 s | Power |
| Barracks | 800 | -10 | 400 | 7 s | Infantry |
| War Factory | 1200 | -20 | 1200 | 14 s | Vehicles |
| Defense Tower | 900 | -15 | 650 | 9 s | Static defence (auto-fire arrives in Phase 3) |

## Economy numbers

- Starting credits: 3000 per side.
- Supply piles: 7 on the map, 5000 each. Harvester cargo 100 per trip, 1.5 s load time.
- Unit cap by quality profile: 28 / 40 / 60 / 80.

## Game modes

| Mode | 0.1.0 | Target |
|---|---|---|
| Skirmish | Playable, 5 difficulties | Faction, map, team, resource and victory options |
| Campaign | Status panel | 30 missions, 10 per faction, scripted events |
| Generals Challenge | Status panel | 9 original commanders, boss battles |
| Custom Battle | Folded into Skirmish | Full rule editor |
| Map Editor | Status panel | Terrain, objects, start positions, save/load |
| Replays | Status panel | Deterministic command replay |

## Controls

| Gesture | Action |
|---|---|
| Tap unit | Select |
| Drag | Box select |
| Tap ground | Move selected |
| Tap enemy | Attack |
| Long press ground | Attack-move |
| Two-finger drag | Pan camera |
| Pinch | Zoom |
| Two-finger twist | Rotate |
| Tap minimap | Jump camera |
| ALL button | Select all combat units |

## AI design

The AI shares the player's economy rules. Difficulty changes think interval (5.5 s Easy to 1.0 s Insane) and production time multiplier (1.35x Easy to 0.58x Insane). Build order: Power when power < 10, then War Factory, then two Defense Towers. Unit choice: tanks when outnumbered or on Hard+, otherwise Missile Soldiers.

## Visual direction

Dark olive and gunmetal palette, gold accents (#d9b45b), teal HUD glass. Placeholder geometry is colour-coded: blue-grey player, red-brown enemy, gold harvesters and supply.
