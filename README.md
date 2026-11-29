# G.I FRONTLINE: GLOBAL DOMINION

A mobile-first 3D real-time strategy game for Android.

**Brand:** G.I · Powered by I KO KO  
**Package:** `com.ikoko.frontline`  
**Engine:** Godot 4.5 (GL Compatibility renderer, GDScript)  
**Targets:** armeabi-v7a and arm64-v8a; design target is Android 10+. The APKs are built from Godot's prebuilt export template, so the manifest minimum SDK is the template default rather than a pinned 29 (see `BUILD_ANDROID.md`).

## Current status: unverified vertical-slice source

The repository now contains source code for an RTS vertical slice, but it has **not yet passed CI, produced a verified APK, or been tested on a physical Android device**. The entries below mean “implemented in source”, not “confirmed working”. Do not merge or describe this build as playable until the latest Android APK workflow is green and the manual checks in `TESTING.md` are recorded.

| System | Implementation state | Verification state |
|---|---|---|
| Main menu | 12 connected buttons; Skirmish and Settings have source implementations; unfinished modes show status panels | Not run-tested |
| Skirmish battle | One generated map, AI opponent, five difficulty values, win/lose code | Not run-tested |
| Units | Rifleman, Missile Soldier, Main Battle Tank, Harvester using placeholder procedural meshes | Not run-tested |
| Buildings | Command Center, Power Plant, Barracks, War Factory, Defense Tower; construction, queues, power and tower auto-fire are coded | Not run-tested |
| Economy | Harvester supply loop and finite supply piles are coded | Not run-tested |
| Pathfinding | 80x80 A* grid with obstacle marking is coded | Not run-tested |
| AI | Build, train and attack logic is coded | Not run-tested |
| Touch controls | Selection, orders, camera gestures and minimap navigation are coded | No phone test |
| HUD and settings | HUD, pause, result panels, quality profiles and persisted settings are coded | Not run-tested |
| Android CI | ARMv7 and ARM64 export workflow, smoke tests, APK integrity checks and diagnostic-log upload are configured | Awaiting a green workflow run |

Not implemented yet: campaign missions, Generals Challenge, map editor, technology trees, superweapons, replays, mid-match save/load, audio assets, production 3D assets and three distinct faction rosters. See `ROADMAP.md`.

## Build without a PC

1. Push a commit to a pull request targeting `main`, or manually run **Android APK** in the Actions tab.
2. Confirm that **Validate project and export APKs** is green. A red run is not an APK release.
3. Download `GI-Frontline-Android-<sha>` from the run’s Artifacts section.
4. Verify the APK against `SHA256SUMS.txt`.
5. Install `GI-Frontline-armv7-debug.apk` on a 32-bit Android userspace or `GI-Frontline-arm64-debug.apk` on a 64-bit Android userspace.
6. Execute the manual matrix in `TESTING.md`; record the device, Android version, ABI, FPS and failures.

If CI fails, the workflow posts the log tails as a comment on the pull request and uploads `GI-Frontline-CI-logs-<sha>`. Full instructions are in `BUILD_ANDROID.md`.

## Documents

- `GAME_DESIGN_DOCUMENT.md` - current mechanics and faction targets
- `ARCHITECTURE.md` - engine choice, module layout and performance budget
- `ROADMAP.md` - phased plan and acceptance tracking
- `ASSET_MANIFEST.md` - asset origins and licences
- `BUILD_ANDROID.md` - CI, local export and signing
- `TESTING.md` - automated checks and physical-device matrix

## Asset policy

The repository contains original code, SVG branding and procedural placeholder geometry. It does not contain Command & Conquer assets, and proprietary assets must not be added.
