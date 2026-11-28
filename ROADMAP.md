# Roadmap

Each phase ends with an APK from CI and a manual test pass on a Redmi 9A class device.

| Phase | Scope | Status |
|---|---|---|
| 1 | Project init, Godot Compatibility renderer, Android presets, CI, main menu, camera, terrain, touch controls | Done in 0.1.0 |
| 2 | Unit system, selection, A* movement, combat, health and destruction | Done in 0.1.0 (placeholder art) |
| 3 | Building placement, construction, economy, production, power | Done in 0.1.0; Defense Tower auto-fire and placement preview ghost pending |
| 3b | Data-driven unit/building resources, three faction rosters, faction-specific starting bonuses | Next |
| 4 | AI expansion and base layouts, map browser with 20 maps, fog of war, minimap attack pings | Planned |
| 5 | Campaign framework, 30 mission scripts, briefings, progression save | Planned |
| 5b | Generals Challenge with 9 commanders | Planned |
| 6 | Technology tree, commander abilities, superweapons, mid-match save/load, map editor, replays | Planned |
| 7 | Audio (original), 3D art pass with LODs, particle budget per profile, APK signing, device test report | Planned |

## Immediate next tasks

1. Defense Tower automatic targeting.
2. Placement ghost that turns red when blocked.
3. Unit and building definitions as `Resource` files.
4. Faction select in Skirmish with three rosters.
5. Second and third maps (snow, urban) through a map resource.
6. Fog of war via per-cell visibility array.

## Acceptance criteria tracking (from the brief)

| # | Criterion | 0.1.0 |
|---|---|---|
| 1 | App installs | CI APK, pending device confirmation |
| 2 | Opens without crashing | Pending device confirmation |
| 3 | Main menu works | Yes |
| 4 | Three factions playable | No (one roster) |
| 5 | Units move and attack | Yes |
| 6 | Buildings constructed | Yes |
| 7 | Resources collected | Yes |
| 8 | Units produced | Yes |
| 9 | AI builds and attacks | Yes |
| 10 | Skirmish completes | Yes |
| 11 | Map selection | No (one map) |
| 12 | 30 missions | No |
| 13 | Save/load | Settings and profile only |
| 14 | Touch controls | Yes |
| 15 | Graphics settings | Yes (profile) |
| 16 | Audio settings | Sliders work; no audio assets yet |
| 17 | APK builds | CI workflow in place |
| 18 | Low-end tested honestly | Pending |
