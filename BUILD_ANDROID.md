# Building the Android APK

No APK should be called verified until the workflow is green, its checksum matches and it installs on a target device.

## A. GitHub Actions: no local PC required

`.github/workflows/android-build.yml` runs for pushes to `main`, pull requests targeting `main`, and manual dispatches. It uses Godot 4.5.2 and performs these gates:

1. Copy the container’s Godot editor configuration and `4.5.2.stable` export templates into the Actions home directory.
2. Import the project (two passes) and reject GDScript parse/load errors.
3. Start the main-menu and battlefield scenes for a few headless frames.
4. Export separate ARMv7 and ARM64 debug APKs.
5. Require each APK to exceed 1 MB, pass ZIP integrity testing and contain the expected `lib/<abi>/` directory.
6. Generate `SHA256SUMS.txt`.
7. Upload diagnostic logs even if a later gate fails, and post the log tails as a pull-request comment.
8. Upload APK artifacts only after all required gates pass.

### Download, verify and install

1. Open GitHub → Actions → **Android APK** → latest run.
2. Confirm **Validate project and export APKs** is green.
3. Download `GI-Frontline-Android-<sha>`. If the run is red, download `GI-Frontline-CI-logs-<sha>` instead and do not treat it as a release.
4. Extract the successful artifact and verify it:

```bash
cd build/android
sha256sum -c SHA256SUMS.txt
```

5. Enable installation from the chosen browser or file manager on the phone.
6. Install the matching debug APK:
   - 32-bit Android userspace, including the stated Redmi 9A target: `GI-Frontline-armv7-debug.apk`
   - 64-bit Android userspace: `GI-Frontline-arm64-debug.apk`
7. Run the complete matrix in `TESTING.md` and record results against the exact commit SHA.

## B. Optional release signing

Release signing is configured as an optional CI path but remains unverified. Create a keystore on a trusted machine:

```bash
keytool -genkeypair -v -keystore frontline-release.keystore -alias frontline -keyalg RSA -keysize 2048 -validity 10000
base64 -w 0 frontline-release.keystore > keystore.b64
```

Add these repository secrets:

| Secret | Value |
|---|---|
| `ANDROID_RELEASE_KEYSTORE_BASE64` | Contents of `keystore.b64` |
| `ANDROID_RELEASE_KEY_ALIAS` | `frontline` |
| `ANDROID_RELEASE_KEY_PASSWORD` | Keystore/key password |

Do not upload the keystore or its password to the repository. Treat the first signed export as a test until installation and signature checks pass.

## C. Local export

1. Install Godot 4.5.2 standard, its 4.5.2 export templates, OpenJDK 17 and an Android SDK supported by Godot 4.5.2.
2. In Godot Editor Settings → Export → Android, configure Java SDK and Android SDK paths.
3. Import the project once and resolve every script/load error.
4. Run one preset from the command line:

```bash
mkdir -p build/android
godot --headless --path . --export-debug "Android ARMv7 Debug" build/android/GI-Frontline-armv7-debug.apk
```

5. Test the APK archive before transferring it:

```bash
unzip -t build/android/GI-Frontline-armv7-debug.apk
```

## D. ABI and SDK policy

- Keep ARMv7 and ARM64 as separate presets and artifacts.
- Do not add a native dependency unless its binary exists for every preset that includes it.
- The design target is Android 10 and newer. The presets do not use a Gradle build, and Godot only allows the minimum SDK to be overridden when Gradle build is enabled, so the APK manifest carries the minimum SDK of Godot's prebuilt template. The APK may therefore install on Android versions older than 10; those versions are not a supported target and are not tested. Pinning minSdk 29 requires switching the presets to a Gradle build.
- `rendering/textures/vram_compression/import_etc2_astc` must stay enabled in `project.godot`; Godot refuses to export for Android without it.
- A successful ARM64 build is not evidence that the ARMv7 build works.
