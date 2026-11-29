# Asset Manifest

Every asset in the repository, its origin and licence. Nothing proprietary from Command & Conquer or any other game is allowed.

| Path | Type | Origin | Licence |
|---|---|---|---|
| assets/branding/icon.svg | Launcher icon 512x512 | Original, hand-written SVG | Project |
| assets/branding/icon_foreground.svg | Adaptive icon foreground | Original | Project |
| assets/branding/icon_background.svg | Adaptive icon background | Original | Project |
| assets/branding/logo.svg | Menu and splash logo | Original | Project |
| Unit, building, rock and supply meshes | Procedural BoxMesh / CylinderMesh / TorusMesh | Generated at runtime by Godot | n/a |
| Terrain | PlaneMesh with flat material | Generated | n/a |
| Fonts | Godot default font | Godot Engine (MIT) | MIT |
| Audio | None yet | - | - |

## Asset rules

- 3D models: original work only, exported as glTF 2.0 with LOD0/LOD1/LOD2 and a combined texture atlas of at most 1024x1024 for Low profile.
- Audio: original recordings or CC0. Add the source URL and licence to this file before committing any file.
- Textures: ETC2/ASTC compressed by the Godot importer for Android; keep source PNGs out of the APK via the export exclude filter when possible.
