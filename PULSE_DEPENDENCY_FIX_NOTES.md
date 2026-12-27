# PULSE Profile Media Editor — Dependency Compatibility Fix v1

## Purpose
Resolve the Pub dependency conflict introduced by `image_cropper: ^13.0.0` with the project's pinned `material_ui: 1.2.0` and Flutter/Dart baseline.

## Changes
- Pin `material_ui` to `1.2.0` (the PULSE baseline recorded before the media editor patch).
- Change `image_cropper` from `^13.0.0` to `^12.2.1`, which is compatible with the project's Dart 3.12.2 baseline and does not require the newer `material_ui ^1.6.0` web implementation selected by image_cropper 13.
- Remove `freeStyleCropEnabled`, an option introduced in image_cropper 13. The cropper continues to use a fixed aspect ratio (`lockAspectRatio: true`) and its regular image pan/zoom controls.

## Apply
Extract this patch into the project root, then run:

```powershell
flutter pub get
 dart format lib/features/profile/data/profile_media_image_service.dart
flutter analyze
flutter test
```

Do not restore or delete `pubspec.lock` manually. `flutter pub get` should regenerate it using the compatible package graph.

## Scope
This patch changes only `pubspec.yaml` and `lib/features/profile/data/profile_media_image_service.dart`. It does not modify the database, transactions, balances, wallet data, or Android manifest.

## Verification
The ZIP contents and expected text replacements were validated during patch creation. Flutter commands must be run in the user's local project because the Flutter SDK and exact local lockfile are not available in this patch-building environment.
