# Building the Android APK

## A. GitHub Actions (no PC required)

The workflow `.github/workflows/android-build.yml` runs on every push to `main` or any `feature/**` branch, on pull requests and manually.

It uses the public `barichello/godot-ci:4.5.2` container, which already bundles Godot 4.5.2, export templates, OpenJDK 17, the Android SDK and a debug keystore.

Steps performed:

1. Import the project headlessly and fail if any GDScript parse error is found.
2. Export `Android ARMv7 Debug` to `build/android/GI-Frontline-armv7-debug.apk`.
3. Export `Android ARM64 Debug` to `build/android/GI-Frontline-arm64-debug.apk`.
4. If signing secrets exist, export release APKs too.
5. Write `SHA256SUMS.txt` and upload everything as one artifact.

### Download and install

1. GitHub -> Actions -> latest **Android APK** run -> Artifacts.
2. Download the zip, extract on the phone.
3. Settings -> Security -> allow installs from your file manager or browser.
4. Install the APK that matches the phone:
   - Redmi 9A and other 32-bit phones: `GI-Frontline-armv7-debug.apk`
   - Most phones since 2019: `GI-Frontline-arm64-debug.apk`
5. Launch **G.I Frontline**.

### Release signing (optional)

Create a keystore once on any machine with Java:

```bash
keytool -genkeypair -v -keystore frontline-release.keystore -alias frontline -keyalg RSA -keysize 2048 -validity 10000
base64 -w 0 frontline-release.keystore > keystore.b64
```

Add repository secrets:

| Secret | Value |
|---|---|
| ANDROID_RELEASE_KEYSTORE_BASE64 | contents of keystore.b64 |
| ANDROID_RELEASE_KEY_ALIAS | frontline |
| ANDROID_RELEASE_KEY_PASSWORD | the password you chose |

The next run will also produce `*-release.apk` files.

## B. Local export

1. Install Godot 4.5.2 (standard build), OpenJDK 17 and the Android SDK (platform-tools 35+, build-tools 35, platform 35, NDK 28.1 when using Gradle builds).
2. Editor Settings -> Export -> Android: set Java SDK path and Android SDK path.
3. Project -> Export -> choose a preset -> Export Project.

Command line:

```bash
godot --headless --path . --export-debug "Android ARMv7 Debug" build/android/GI-Frontline-armv7-debug.apk
```

## C. ABI policy

- The ARMv7 preset must never include a dependency without an armeabi-v7a binary. CI builds the two ABIs as separate APKs so a 64-bit-only library can never break the 32-bit build silently.
- `minSdk` is 29 (Android 10) as required by the brief.
