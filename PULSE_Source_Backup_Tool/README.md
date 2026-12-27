# PULSE Source Backup Tool

This creates a timestamped ZIP snapshot of the current Flutter project source. It is intended to preserve the working PULSE version (UI, Mika's Corner, app features, tests, assets, generated Drift source files, Android configuration, and dependency lockfile) so the project can be recovered without reconstructing changes manually.

## Run it

1. Extract this ZIP into the root of the `myfinance` project. You should get a folder named `PULSE_Source_Backup_Tool`.
2. Open PowerShell in the project root, where `pubspec.yaml` and `lib` are located.
3. Run:

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\PULSE_Source_Backup_Tool\CREATE_PULSE_SOURCE_BACKUP.ps1
```

The script creates a sibling folder named `myfinance-backups` (outside the source project) and writes:

- `PULSE_Source_Backup_YYYYMMDD-HHMMSS.zip`
- matching `.sha256.txt` checksum file

Each run creates a new timestamped archive; it does not overwrite older backups.

## What is included

- `lib`, `test`, `integration_test` and other project source folders
- Assets and UI resources
- Android and other platform project configuration
- `pubspec.yaml` and `pubspec.lock`
- Generated source files checked into the project, including Drift `.g.dart` files
- Local project configuration files

## What is excluded

Build/cache output (`.dart_tool`, `build`, `.gradle`, `Pods`, `ephemeral`), Git metadata, patch staging/backup folders, compiled APK/AAB/IPA files, logs, and temp files. These can be regenerated or are separate recovery artifacts.

## Restore safely

Do **not** extract over the live project immediately. Extract the ZIP into a new folder first, verify `pubspec.yaml`, `lib`, `assets`, `android`, and `lib/core/database` are present, then use that recovered folder as the project or compare it with the current one. Run `flutter pub get`, `flutter analyze`, and `flutter test` after restoring.

## Important security note

The archive can include project secrets or credentials if they are stored in the project (for example `.env`, signing files, or service configuration). Keep it private and encrypted at rest. Do not post it publicly or send it to an untrusted recipient.

This is a **source-code backup**, not a backup of user transaction data stored inside the installed app. Keep the PULSE Google Drive data backup enabled separately.
