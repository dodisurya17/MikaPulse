# PULSE Material UI + Localization Migration V2

This V2 corrects the previous migration script's Windows CRLF matching bug. The prior script required a `debugShowCheckedModeBanner` line with no carriage return; a normal CRLF file could therefore fail a dry run even when that line existed.

## Requirements
- Run from the Flutter project root (`myfinance`).
- `material_ui` must already be a direct dependency in `pubspec.yaml`.
- `lib/app/app.dart` must contain the previous `DefaultMaterialLocalizations` + `DefaultWidgetsLocalizations` block, or already contain `GlobalMaterialLocalizations.delegates`.
- If `MaterialApp` already has a custom `builder`, the script stops without changing files. Merge the compatibility bridge manually rather than overwriting a custom builder.

## Run
```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\PULSE_MaterialUI_Localization_Migration_v2\MIGRATE_PULSE_MATERIAL_UI.ps1 -DryRun
.\PULSE_MaterialUI_Localization_Migration_v2\MIGRATE_PULSE_MATERIAL_UI.ps1
```

The script changes imports under `lib`, `test`, and `integration_test` from `package:flutter/material.dart` to `package:material_ui/material_ui.dart`, replaces the legacy localization delegate block with `GlobalMaterialLocalizations.delegates`, and inserts `MaterialUiCompatibilityBridge` into `MaterialApp.router.builder` when no custom builder exists.

Before writing, it prepares and validates all changes in memory. It creates a timestamped backup under `.patch-backups` and does not touch `pubspec.yaml`, `pubspec.lock`, database files, Drift-generated files, or user data.

After success:
```powershell
dart format lib test
flutter analyze
flutter test
```

Do not build or install until analyzer and tests are reviewed.
