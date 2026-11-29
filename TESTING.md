# Testing

No test in this document counts as passed until its result is recorded with a commit SHA, build-run link, device and tester. At the time of this update, CI is green for commit `1de7358` (run 46213086887) but no physical-device pass has been recorded.

## Automated CI gates

The Android workflow must complete all of these gates:

1. Copy the Godot editor settings and `4.5.2.stable` export templates into the GitHub Actions home directory.
2. Import assets headlessly (two passes) and reject GDScript parse/load errors.
3. Start the main-menu scene headlessly for 8 frames.
4. Start the battlefield scene headlessly for 30 frames.
5. Export separate armeabi-v7a and arm64-v8a debug APKs.
6. Require each APK to exceed 1 MB, pass `unzip -t` and contain `lib/<abi>/libgodot_android.so`.
7. Generate SHA-256 checksums.
8. Upload logs even when a later gate fails and post log tails to the pull request.

| Gate | Result for `1de7358` |
|---|---|
| 1 Templates | Pass |
| 2 Import | Pass (only fontconfig warnings, which are harmless in the headless container) |
| 3 Main menu smoke | No script errors; the log contains only the engine banner, so it does not yet prove the scene ran |
| 4 Battlefield smoke | No script errors; same limitation as above |
| 5 Export | Pass: ARMv7 APK 82.7 MB native lib, ARM64 76.0 MB native lib |
| 6 Integrity and ABI | Pass |
| 7 Checksums | ARMv7 `69f63758c3929b24dfc322a441b9bd15d46e5a3bbc90d191a804c6d85e8f3b91`; ARM64 `91156effd19a256878d16a04611e922143006474f56fdcfa69e49c6ae40c0546` |

A green CI run proves import, engine start with each scene and APK archive creation. It does not prove installation, touch behaviour, match completion or low-end performance.

## Manual test matrix

Run the full matrix on a Redmi 9A with 32-bit Android userspace and Android 10, plus one ARM64 Android phone.

| # | Test | Expected result | Recorded result |
|---|---|---|---|
| 1 | Install matching APK | Installs; G.I launcher icon appears | Not tested |
| 2 | Launch | Splash then landscape menu; no crash for 60 seconds | Not tested |
| 3 | Press every menu button | Each opens its implemented panel or honest status panel; Back returns; Exit closes | Not tested |
| 4 | Settings → Low → Save → restart | Low remains selected | Not tested |
| 5 | Skirmish → Normal → Deploy | Battlefield opens over player base | Not tested |
| 6 | Tap a Rifleman | Selection ring/label appears; panel shows Rifleman | Not tested |
| 7 | Drag over the squad | All enclosed player units become selected | Not tested |
| 8 | Tap ground beyond rocks | Units use paths and stop near formation destinations | Not tested |
| 9 | Long-press near enemies | Selected combat units attack nearby enemy targets | Not tested |
| 10 | Build Barracks near Command Center | 400 credits deducted; construction completes near 7 seconds | Not tested |
| 11 | Select Barracks → Rifleman | 100 credits deducted; unit spawns near 3 seconds | Not tested |
| 12 | Observe Harvester loop | It gathers, returns and adds 100 credits per full trip | Not tested |
| 13 | Create negative power | Power turns red and subsequent queue duration is multiplied by 1.8 | Not tested |
| 14 | Put an enemy in tower range | Powered Defense Tower acquires and damages it | Not tested |
| 15 | Two-finger drag, pinch and twist | Camera pans, zooms and rotates within bounds | Not tested |
| 16 | Tap minimap | Camera target moves to tapped map position | Not tested |
| 17 | Pause and Resume | Simulation stops and resumes | Not tested |
| 18 | Press Android Back in battle | Pause panel opens; second Back resumes | Not tested |
| 19 | Destroy enemy Command Center | Mission Accomplished panel and profile update | Not tested |
| 20 | Lose player Command Center | Mission Failed panel appears | Not tested |
| 21 | Background and return | App returns without losing the current match or crashing | Not tested |
| 22 | 20-minute Low-profile battle | No crash, ANR or uncontrolled memory growth | Not tested |

## Performance log

| Commit | Workflow run | Device | Android | ABI | Profile | Avg FPS menu | Avg FPS 20 units | Avg FPS 50 units | Load time | Peak RAM | Tester |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Not recorded | Not recorded | Redmi 9A | 10 | armeabi-v7a | Low | Not tested | Not tested | Not tested | Not tested | Not tested | Not recorded |

## Known limitations and unverified risks

- Headless smoke tests currently print nothing from the scenes themselves; a startup marker should be added so the log proves the scene reached `_ready`.
- No placement-preview ghost; blocked placement only displays a message.
- Defense Tower auto-fire and Android Back pause are implemented in source but remain unverified.
- No fog of war, audio content, campaign, map selector, save/load match state, replays or production art.
- Unit collision avoidance is basic; large groups may jostle.
- Headless smoke tests exercise only startup frames, not full matches.
- Release signing remains untested.
- The APK minimum SDK is the Godot template default, not a pinned 29, because the presets do not use a Gradle build.
