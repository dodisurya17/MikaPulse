# PULSE code structure

PULSE uses a feature-first structure. New work should remain inside the feature it belongs to instead of being grouped by file type across the whole application.

```text
docs/
  ARCHITECTURE.md       Architecture & performance boundaries
  patch_notes/          Historical patch & dependency notes
tools/                  PowerShell helper scripts (migration & source backup)
lib/
  app/                  App bootstrap, GoRouter, PulseShell & nav chrome, 6x10 theme engine
  core/                 Shared infrastructure (Drift SQLite v16, financial math, notifications, refresh)
  features/
    activity/           Unified activity timeline across transactions, loans, and repayments
    backup/             Cloud (Google Drive) & encrypted local backup with shared PulseBackupCodec & media snapshot
    budget/             Monthly budget feature
    dashboard/          Dashboard screen composer and isolated summary widgets
    demon_court/        Gamification (EXP ledger, ranks, quests, achievements, streaks, cosmetics)
    insights/           Reports and financial health calculations
    loans/              Personal loans, partial/full repayments, and loan reminders
    mika_corner/        Offline Mika daily companion content & notification plan
    my_bike/            Motorcycle Ride & Maintenance Tracker (authoritative weekly odometer checkpoints + supplementary GPS reconciliation)
    notifications/      In-app notifications & local reminder settings
    profile/            Profile, media personalization, and Appearance (6 themes x 10 interface styles)
    savings/            Dedicated Savings Wallets, Savings Goals, and income-based reminders
    transactions/       Transactions & Activity screen
    wallets/            Wallets and wallet-to-wallet transfers
  shared/               UI primitives reused by multiple features
```

## Boundaries

- `app/` coordinates the app; it should not contain feature-specific business rules.
- `core/` is for infrastructure used by multiple features, not feature-specific widgets.
- `features/<name>/data/` owns repositories, providers, and persistence coordination.
- `features/<name>/domain/` owns calculations and business rules that can be tested without UI.
- `features/<name>/application/` owns platform/external services (backup, GPS tracker, local reminder schedulers).
- `features/<name>/presentation/pages/` composes a screen; keep large visual sections in `presentation/widgets/`.
- `shared/` is reserved for components that genuinely serve more than one feature.
- `my_bike/` is strictly isolated from financial ledgers (`transactions`, `wallets`, `transfers`, `loans`, `savings_*`) and treats manual odometer checkpoints as the sole authoritative mileage source while GPS rides remain optional and supplementary.

## Performance rules

1. Keep local UI state in the smallest widget that owns it. For example, hiding the total balance rebuilds only `TotalBalanceCard`, not the whole dashboard.
2. Use `const` widgets where possible and avoid moving database or aggregate work into `build()` methods.
3. Keep image assets close to their intended display size. Use compressed WebP for photographic UI backgrounds and decode images near their rendered pixel width.
4. Do not load the full transaction list again from inside individual dashboard sections. Reuse feature providers and keep calculations in providers or domain services.
5. Keep Drift schema migrations additive and non-destructive using idempotent guards (`_createTableIfMissing`, `_addColumnIfMissing`).
6. Keep GPS tracking strictly opt-in with explicit stream disposal; never activate GPS or request location permission during manual odometer updates or reminders.
