# Architecture

## Engine decision

**Godot 4.5, GL Compatibility renderer, GDScript.**

Evaluated options from the master brief:

| Option | Verdict |
|---|---|
| Godot 4 (Compatibility renderer) | Chosen. Ships official armeabi-v7a and arm64-v8a export templates, runs on OpenGL ES 3.0 which the PowerVR GE8320 in the Redmi 9A supports, exports headlessly in CI with no PC. |
| Native C++ + OpenGL ES | Rejected for now. Months of engine work before any gameplay; the brief prioritises a playable RTS. |
| SDL rendering | Rejected. 2D-oriented; a 3D RTS would need a custom renderer on top. |
| Vulkan (Godot Mobile renderer) | Rejected as default. The GE8320 Vulkan driver on Android 10 is unreliable; Forward Mobile is an optional later profile for ARM64 devices only. |

Rules enforced:

- `renderer/rendering_method.mobile="gl_compatibility"` in `project.godot`.
- No GDExtension or native library is allowed unless it ships an armeabi-v7a binary.
- Physics ticks at 30 Hz to halve simulation cost on the Helio G25.

## Module layout

```
project.godot              engine settings, autoloads, input map
export_presets.cfg         Android ARMv7 and ARM64 presets
scenes/
  main_menu.tscn           12-button menu, skirmish setup, settings
  battlefield.tscn         terrain, camera rig, HUD, AI node
  entities/unit.tscn       CharacterBody3D unit prefab
  entities/building.tscn   StaticBody3D building prefab
  entities/supply_node.tscn finite resource pile
scripts/
  core/game_state.gd       autoload: settings, profile, scene flow
  world/battlefield.gd     match controller: spawning, economy, input, HUD, victory
  world/grid_pathfinder.gd AStarGrid2D wrapper, world<->cell mapping
  world/rts_camera.gd      pan, pinch zoom, twist rotate, edge scroll
  entities/rts_unit.gd     unit state machine: idle/moving/attacking/harvesting
  entities/rts_building.gd construction, production queue, power
  entities/supply_node.gd  extractable resource
  ai/rts_ai.gd             difficulty-scaled opponent
  ui/selection_box.gd      drag rectangle
  ui/minimap.gd            minimap drawing and tap-to-navigate
assets/branding/           original SVG logo and launcher icons
.github/workflows/         Android APK CI
```

## Data flow

1. `GameState` (autoload) holds the chosen difficulty and quality profile and switches scenes.
2. `battlefield.gd` is the single authority for credits, power, unit cap and win state. Entities call back into it through the `battlefield` group (`find_path`, `add_credits`, `spawn_unit`).
3. Units never touch the HUD. The HUD reads the battlefield each frame (`_refresh_hud`).
4. The AI only uses public battlefield queries (`get_units`, `get_buildings`, `queue_unit_from_building`, `ai_construct`), so it cannot cheat beyond what the player can do, apart from production speed multipliers per difficulty.

## Collision layers

| Layer | Use |
|---|---|
| 1 | Terrain (raycast target for move orders) |
| 2 | Units |
| 3 | Buildings |
| 4 | Supply piles |

## Touch input model

A single press is classified in `battlefield.gd`:

- Release within 14 px and before 0.45 s: **tap** (select / move / attack / place building).
- Movement beyond 14 px: **drag box** selection.
- Held 0.45 s without moving: **long press** = attack-move (or cancel placement).
- Second finger down: cancels the press and hands control to the camera rig (pan, pinch, rotate).

Mouse is mapped to the same model for desktop testing (right click = long press).

## Performance budget (Redmi 9A target)

| Item | Low profile |
|---|---|
| Frame cap | 30 FPS |
| 3D resolution scale | 0.75 |
| Unit cap per team | 28 |
| Shadows | Off |
| Physics tick | 30 Hz |
| Pathfinding | AStarGrid2D 80x80, re-path at most every 0.75 s per unit |

Medium/High/Ultra raise the frame cap, scale and unit cap (40/60/80). Shadows and particle budgets will be attached to the profile once art assets exist.

## Planned extensions

- Data-driven unit and building definitions (`.tres` resources) replacing the dictionaries in `battlefield.gd`.
- Faction resource that lists its units, buildings and tech.
- Command recorder for replays and deterministic save/load.
- Map resource (heightmap + object list) consumed by both the battlefield and the editor.
