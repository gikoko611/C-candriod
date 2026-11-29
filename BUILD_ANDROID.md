# Building the Android APK

No APK should be called verified until the workflow is green, its checksum matches and it installs on a target device.

## A. GitHub Actions: no local PC required

`.github/workflows/android-build.yml` runs for `main`, `feature/**`, pull requests to `main`, and manual dispatches. It uses Godot 4.5.2 and performs these gates:

1. Copy the container’s Godot editor configuration and `4.5.2.stable` export templates into the Actions home directory.
2. Import the project and reject GDScript parse/load errors.
3. Start the main-menu and battlefield scenes for a few headless frames.
4. Export separate ARMv7 and ARM64 debug APKs.
5. Require each APK to exceed 1 MB and pass ZIP integrity testing.
6. Generate `SHA256SUMS.txt`.
7. Upload diagnostic logs even if a later gate fails.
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

## D. ABI policy

- Keep ARMv7 and ARM64 as separate presets and artifacts.
- Do not add a native dependency unless its binary exists for every preset that includes it.
- The minimum Android SDK is 29, matching Android 10.
- A successful ARM64 build is not evidence that the ARMv7 build works.
