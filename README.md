# G.I FRONTLINE: GLOBAL DOMINION

A mobile-first 3D real-time strategy game for Android.

**Brand:** G.I · Powered by I KO KO
**Package:** `com.ikoko.frontline`
**Engine:** Godot 4.5 (GL Compatibility renderer, GDScript)
**Targets:** armeabi-v7a and arm64-v8a, Android 10+ (minSdk 29)

## Current status: Vertical Slice 0.1.0

This repository contains a real, playable RTS core, not a mockup:

| System | State |
|---|---|
| Main menu (12 buttons) | All buttons respond. Skirmish and Settings are fully functional; the others show an honest status panel until their phase ships. |
| Skirmish battle | One complete match on the "Scorched Divide" map against AI, 5 difficulty levels, win/lose conditions. |
| Units | Rifleman, Missile Soldier, Main Battle Tank, Harvester (placeholder procedural meshes). |
| Buildings | Command Center, Power Plant, Barracks, War Factory, Defense Tower with construction timers, production queues and power. |
| Economy | Harvesters collect supply from finite supply piles and return it to the Command Center. Power shortage slows production 1.8x. |
| Pathfinding | 80x80 A* grid with obstacle marking for rocks and buildings. |
| AI | Builds Power/War Factory/Towers, trains counter units, attacks nearest targets, think interval scales with difficulty. |
| Touch controls | Tap select, drag box select, tap to move, long-press attack-move, two-finger pan/pinch zoom/twist rotate, minimap tap. |
| HUD | Credits, power, timer, objective, minimap, selection panel, production and construction buttons, pause, result screen. |
| Settings | Low/Medium/High/Ultra profile (FPS cap, 3D resolution scale, unit cap), volume sliders, saved to `user://settings.cfg`. |
| Profile | Match statistics stored locally. |
| CI | GitHub Actions exports ARMv7 and ARM64 debug APKs on every push. |

Not implemented yet (see `ROADMAP.md`): campaign missions, Generals Challenge, map editor, technology trees, superweapons, replays, save/load mid-match, audio assets, 3D art assets, three distinct factions.

## Build without a PC

1. Push to `main` or open a pull request.
2. Open the **Actions** tab, select the latest **Android APK** run.
3. Download the `GI-Frontline-Android-<sha>` artifact. It contains both APKs, logs and `SHA256SUMS.txt`.
4. Install `GI-Frontline-armv7-debug.apk` on 32-bit devices (Redmi 9A) or `GI-Frontline-arm64-debug.apk` on 64-bit devices.

Full instructions: `BUILD_ANDROID.md`.

## Documents

- `GAME_DESIGN_DOCUMENT.md` - factions, units, economy, modes
- `ARCHITECTURE.md` - engine choice, module layout, performance budget
- `ROADMAP.md` - phased plan with acceptance criteria
- `ASSET_MANIFEST.md` - every asset, its origin and licence
- `BUILD_ANDROID.md` - CI, local export, signing
- `TESTING.md` - manual test matrix and device checklist

## Licence of assets

All code, SVG branding and procedural geometry are original. No Command & Conquer assets are included or may be added.
