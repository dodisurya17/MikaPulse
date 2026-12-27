PULSE Dashboard Architecture Refactor - v1

Included changes
- Split Dashboard screen sections into presentation/widgets files.
- Convert DashboardPage to a ConsumerWidget and move balance visibility state into TotalBalanceCard.
- Set Total Balance to hidden by default; tapping the eye reveals the amount.
- Use the supplied photo as the Total Balance background in compressed WebP format.
- Make the balance mask dots smaller than the visible amount text.
- Replace the broad Mika asset-folder declaration with explicit assets currently referenced by the app.
- Add a widget test for default-hidden and show-balance behavior.
- Add docs/ARCHITECTURE.md describing project boundaries and performance rules.

No database schema, database records, transaction logic, wallet calculations, or backup data were changed.

Validation performed in the build environment
- pubspec.yaml parses successfully.
- All declared asset paths exist.
- All relative Dart imports resolve.
- Delimiter scan passes for changed Dart files.

Flutter SDK was not installed in the build environment, so flutter analyze and flutter test could not be run here. Run those checks after applying the patch.
