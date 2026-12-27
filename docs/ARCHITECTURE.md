# Finance Pulse — Architecture

Finance Pulse is a 100% offline personal finance manager built with Flutter, Riverpod, and Drift (SQLite). It uses a feature-first layout and keeps all financial data on the device.

```text
lib/
  app/                  App bootstrap, routing, lazy tabbed shell, and neumorphic theme
  core/
    database/           Indexed SQLite tables and Drift database lifecycle
    localization/       EN / ID language state provider and AppStrings
    notifications/      Daily Android finance reminders (Finance Pulse)
    utils/              Shared currency & compact size formatters
  features/
    backup/             AES-256-GCM local encrypted backup, restore, and daily scheduler
    budget/             Monthly category budgets and tracking
    dashboard/          Summary provider (single-pass O(N)) and modular dashboard sections
    insights/           Cash-flow charts, spending comparison, and financial health metrics
    notifications/      In-app transaction & budget threshold notifications
    profile/            Modular profile editor, personalization, language toggle, reminders
    transactions/       Activity feed (single-pass filter/group), add/edit & detail sheets
    wallets/            Wallets, memoized name lookup, balances, and inter-wallet transfers
  shared/               Reusable UI primitives (segmented control, rule, toast)
```

## Key design & performance principles

1. **Offline-first & private**: Zero network permissions (`INTERNET` removed from AndroidManifest). Backups are encrypted locally with AES-256-GCM (PBKDF2-HMAC-SHA256) and stored on internal device storage.
2. **Indexed SQLite queries**: Tables declare `@TableIndex` on date, wallet, category, and deduplication columns so history queries and budget checks stay fast as records grow.
3. **Single-pass linear aggregations**: `walletBalancesProvider`, `dashboardSummaryProvider`, and `ActivityPage` compute balances, summaries, and grouped slices in O(N) without secondary sorting or repeated list scans.
4. **Isolated rebuilds & lazy tabs**:
   - `PulseShell` lazily mounts Activity, Insights, and Profile only on first visit.
   - `TotalBalanceCard` isolates visibility state and media preference selectors so toggling the eye or updating profile photos does not rebuild the whole dashboard.
   - `fl_chart` canvases are wrapped in `RepaintBoundary` to keep scrolling smooth.
5. **Bilingual EN / ID**: Database rows store canonical English category keys while the UI renders localized labels dynamically according to `appLanguageProvider`.
