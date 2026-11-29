# Roadmap

A phase is complete only after its source is implemented, CI exports both debug APKs, and the relevant manual tests pass on the required hardware. Source code alone is not a completed phase.

| Phase | Scope | Status |
|---|---|---|
| 1 | Project init, Compatibility renderer, Android presets, CI, main menu, camera, terrain, touch controls | Implemented in source; CI green (both debug APKs export); device acceptance pending |
| 2 | Unit system, selection, A* movement, combat, health and destruction | Implemented in source with placeholder art; runtime acceptance pending |
| 3 | Building placement, construction, economy, production, power and Defense Tower auto-fire | Implemented in source except placement-preview ghost; runtime acceptance pending |
| 3b | Data-driven resources, three faction rosters and faction-specific mechanics | Next gameplay milestone |
| 4 | AI expansion, map browser with 20 maps, fog of war, minimap attack pings | Planned |
| 5 | Campaign framework, 30 distinct mission scripts, briefings and progression save | Planned |
| 5b | Generals Challenge with original commanders | Planned |
| 6 | Technology tree, abilities, superweapons, mid-match save/load, map editor and replays | Planned |
| 7 | Original audio, production 3D art with LODs, effects budgets, signing and device report | Planned |

## CI history

| Date (UTC) | Branch commit | Result | Notes |
|---|---|---|---|
| 2026-11-29 01:52 | `1de7358` (run 46213086887) | Green | First successful run. Import, two headless scene starts, ARMv7 and ARM64 debug APK export, ZIP integrity and `lib/<abi>/` checks all passed. ARMv7 APK SHA-256 `69f63758...e8f3b91`, ARM64 `91156eff...40c0546`. |
| 2026-11-29 01:50 | `5991974` | Red | Android export refused: `rendering/textures/vram_compression/import_etc2_astc` was not enabled. |
| 2026-11-29 01:18 | `f94f375` | Red | Export refused: `gradle_build/min_sdk` override is only allowed with Gradle builds. |
| 2026-11-29 01:16 | `9ecf4e0` | Red | `default_bus_layout.tres` header missing `type="AudioBusLayout"`; SVG boot splash unsupported. |
| 2026-11-28 | earlier commits | Red | Export templates not found in the runner home directory. |

## Immediate next tasks

1. Install the ARMv7 APK from run 46213086887 on a Redmi 9A-class 32-bit userspace device and run all tests in `TESTING.md`.
2. Fix runtime defects found by that pass before merging PR #1.
3. Make the headless smoke tests print a startup marker from each scene so CI proves the scene actually ran, not only that Godot started.
4. Add a placement preview that turns red when blocked.
5. Move unit and building definitions into data resources.
6. Add faction selection and three distinct starting rosters.
7. Add snow and urban map resources, then expand to 20 genuinely distinct maps.
8. Add cell-based fog of war.

## Acceptance criteria tracking

“No pass recorded” means the code may exist but has not been demonstrated by CI or a manual test.

| # | Criterion | Evidence status |
|---|---|---|
| 1 | App installs | APK exists (run 46213086887); no device install recorded |
| 2 | Opens without crashing | No device pass recorded |
| 3 | Main menu works | Source implemented; no runtime pass recorded |
| 4 | Three factions playable | Not implemented |
| 5 | Units move and attack | Source implemented; no runtime pass recorded |
| 6 | Buildings constructed | Source implemented; no runtime pass recorded |
| 7 | Resources collected | Source implemented; no runtime pass recorded |
| 8 | Units produced | Source implemented; no runtime pass recorded |
| 9 | AI builds and attacks | Source implemented; no runtime pass recorded |
| 10 | Skirmish completes | Source implemented; no runtime pass recorded |
| 11 | Map selection | Not implemented; one generated map only |
| 12 | 30 missions | Not implemented |
| 13 | Save/load | Settings and profile persistence only; mid-match save/load not implemented |
| 14 | Touch controls | Source implemented; no physical-device pass recorded |
| 15 | Graphics settings | FPS cap and 3D scale source implemented; no device pass recorded |
| 16 | Audio settings | Sliders implemented; no audio assets and no runtime pass |
| 17 | APK builds | PASS in CI: ARMv7 and ARM64 debug APKs exported, signed with the debug key and verified (run 46213086887) |
| 18 | Low-end compatibility | No physical-device measurements recorded |
