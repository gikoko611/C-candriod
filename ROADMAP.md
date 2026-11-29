# Roadmap

A phase is complete only after its source is implemented, CI exports both debug APKs, and the relevant manual tests pass on the required hardware. Source code alone is not a completed phase.

| Phase | Scope | Status |
|---|---|---|
| 1 | Project init, Compatibility renderer, Android presets, CI, main menu, camera, terrain, touch controls | Implemented in source; CI and device acceptance pending |
| 2 | Unit system, selection, A* movement, combat, health and destruction | Implemented in source with placeholder art; runtime acceptance pending |
| 3 | Building placement, construction, economy, production, power and Defense Tower auto-fire | Implemented in source except placement-preview ghost; runtime acceptance pending |
| 3b | Data-driven resources, three faction rosters and faction-specific mechanics | Next gameplay milestone |
| 4 | AI expansion, map browser with 20 maps, fog of war, minimap attack pings | Planned |
| 5 | Campaign framework, 30 distinct mission scripts, briefings and progression save | Planned |
| 5b | Generals Challenge with original commanders | Planned |
| 6 | Technology tree, abilities, superweapons, mid-match save/load, map editor and replays | Planned |
| 7 | Original audio, production 3D art with LODs, effects budgets, signing and device report | Planned |

## Immediate next tasks

1. Get the Godot import, scene smoke tests and both Android exports green in CI.
2. Install the ARMv7 APK on a Redmi 9A-class 32-bit userspace device and run all tests in `TESTING.md`.
3. Fix runtime defects found by that pass before merging PR #1.
4. Add a placement preview that turns red when blocked.
5. Move unit and building definitions into data resources.
6. Add faction selection and three distinct starting rosters.
7. Add snow and urban map resources, then expand to 20 genuinely distinct maps.
8. Add cell-based fog of war.

## Acceptance criteria tracking

“No pass recorded” means the code may exist but has not been demonstrated by CI or a manual test.

| # | Criterion | Evidence status |
|---|---|---|
| 1 | App installs | No APK/device pass recorded |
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
| 17 | APK builds | Workflow configured; green ARMv7 and ARM64 exports required |
| 18 | Low-end compatibility | No physical-device measurements recorded |
