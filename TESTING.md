# Testing

## Automated (CI)

- Headless import with GDScript parse check.
- Two APK exports; the job fails if either file is missing or empty.

## Manual test matrix

Run on at least: Redmi 9A (ARMv7, Android 10, 3 GB) and one ARM64 phone.

| # | Test | Expected |
|---|---|---|
| 1 | Install APK | Installs, icon shows G.I emblem |
| 2 | Launch | Splash, then main menu in landscape, no crash within 60 s |
| 3 | Press every menu button | Each opens a panel; Back returns; Exit closes the app |
| 4 | Settings -> Low -> Save | Returning to menu keeps Low selected after restart |
| 5 | Skirmish -> Normal -> Deploy | Battlefield loads, camera over player base |
| 6 | Tap a Rifleman | Selection ring and label appear; panel shows 1x Rifleman |
| 7 | Drag a box over the squad | All units selected; panel shows counts |
| 8 | Tap ground | Units path around rocks and stop in formation |
| 9 | Long-press ground near enemies | Units engage nearest enemy |
| 10 | Tap Command Center -> Build Barracks -> tap ground near base | Credits drop by 400, building grows over 7 s |
| 11 | Tap Barracks -> Rifleman | Credits drop by 100, unit spawns at the building after 3 s |
| 12 | Watch Harvester | Travels to supply, returns, credits increase by 100 |
| 13 | Build 4 Barracks with no Power Plant | Power turns red, queues run slower |
| 14 | Two-finger drag, pinch, twist | Camera pans, zooms, rotates; never leaves map |
| 15 | Tap minimap | Camera jumps |
| 16 | Pause | Simulation halts; Resume continues; Quit returns to menu |
| 17 | Destroy enemy Command Center | Result panel with stats; Profile updates |
| 18 | Lose Command Center | Mission Failed panel |
| 19 | Press Android back in battle | Pause panel (planned; currently no action) |
| 20 | Background app and return | Game resumes without crash |

## Performance log template

| Device | ABI | Profile | Avg FPS menu | Avg FPS 20 units | Avg FPS 50 units | Load time | RAM |
|---|---|---|---|---|---|---|---|
| Redmi 9A | armv7 | Low | | | | | |

## Known issues in 0.1.0

- Defense Tower does not fire yet.
- No placement ghost; blocked placements only show a message.
- Android back button is not yet mapped to pause.
- No audio assets, so volume sliders have nothing to play.
- Enemy units are visible everywhere (no fog of war).
- Unit collision avoidance is basic; large groups can jostle.
