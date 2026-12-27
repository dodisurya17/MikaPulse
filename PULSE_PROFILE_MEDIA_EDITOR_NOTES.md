# PULSE Profile Media Editor

## Included changes

- The profile pencil now opens an action sheet with `Change profile photo` and `Edit display name`.
- Profile photos are selected from the gallery, cropped to a square/circle, then copied into PULSE's private app documents folder.
- Profile photo path is stored in `SharedPreferencesAsync`; no Drift table or financial data is changed.
- Profile displays the selected image in the existing profile card, falling back to the initial letter if no photo is selected or the image is unavailable.
- Profile gains a `Personalization` section for the Total Balance card background.
- Total Balance backgrounds are cropped to the card's 2.08:1 aspect ratio, allowing the user to zoom/reposition the photo in the native crop editor.
- Custom background path is stored in `SharedPreferencesAsync` and rendered by the Dashboard's Total Balance card.
- `Use Mika default` removes the custom background and restores the bundled Mika image.
- Old app-owned media files are deleted after a successful preference update; files outside PULSE's private media folder are never deleted.
- The image files are kept in app documents, not in cache, so they survive normal app restarts and cache cleanup.

## Dependencies

Added to `pubspec.yaml`:

- `image_picker: ^1.2.4`
- `image_cropper: ^13.0.0`
- `path_provider: ^2.1.6`

Run `flutter pub get` to resolve and update `pubspec.lock` on the user's Flutter SDK.

## Android setup

`android/app/src/main/AndroidManifest.xml` includes the `com.yalantis.ucrop.UCropActivity` declaration required by `image_cropper`.
The manifest is based on the Android manifest from the PULSE notification audit source and preserves the notification receivers, notification permissions, MainActivity settings, and Flutter embedding metadata.

## Data and backup behavior

- No database schema migration is performed.
- No transaction, wallet, budget, or backup data is changed.
- The photo paths are device-local preferences and the image files are device-local app files.
- The current PULSE Google Drive finance backup exports Drift database tables; it does not automatically upload these profile media files. Cloud synchronization for profile media is not included in this patch.

## Validation

The source ZIP available for this task did not contain Android platform files; the Android manifest was recovered from the separate PULSE notification audit ZIP from the same project. This patch was statically reviewed, but the container does not have Flutter/Dart installed, so `dart format`, `flutter analyze`, `flutter test`, and an Android build have not been run here. Run the provided quality gates after applying the patch.
