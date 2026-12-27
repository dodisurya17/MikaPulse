# PULSE code structure

PULSE uses a feature-first structure. New work should remain inside the feature it belongs to instead of being grouped by file type across the whole application.

```text
lib/
  app/                  App bootstrap, routing, shell, and theme
  core/                 Shared infrastructure (database, notifications, platform services)
  features/
    dashboard/
      data/             Providers and data composition for dashboard summaries
      domain/           Dashboard-only business rules and value objects
      presentation/
        pages/          Screen-level composition and navigation
        widgets/        Small reusable dashboard sections and cards
    transactions/       Transaction feature
    wallets/            Wallets and transfers feature
    budget/             Budget feature
    insights/           Reports and financial calculations
    mika_corner/        Offline Mika content and companion card
  shared/               UI primitives reused by multiple features
```

## Boundaries

- `app/` coordinates the app; it should not contain feature-specific business rules.
- `core/` is for infrastructure used by multiple features, not dashboard-specific widgets.
- `features/<name>/data/` owns repositories, providers, and persistence coordination.
- `features/<name>/domain/` owns calculations and business rules that can be tested without UI.
- `features/<name>/presentation/pages/` composes a screen; keep large visual sections in `presentation/widgets/`.
- `shared/` is reserved for components that genuinely serve more than one feature.

## Performance rules

1. Keep local UI state in the smallest widget that owns it. For example, hiding the total balance should rebuild only `TotalBalanceCard`, not the whole dashboard.
2. Use `const` widgets where possible and avoid moving database or aggregate work into `build()` methods.
3. Keep image assets close to their intended display size. Use compressed WebP for photographic UI backgrounds and decode images near their rendered pixel width.
4. Do not load the full transaction list again from inside individual dashboard sections. Reuse the feature providers and keep calculations in providers or domain services.
5. Avoid broad refactors of the Drift schema or database lifecycle for presentation-only changes.
6. Profile before optimizing. Moving code between files improves maintenance, but it does not automatically make runtime execution faster.

## Current dashboard refactor scope

- `DashboardPage` is a screen composer; header, month selector, balance card, charts, category summary, budget section, and recent transactions live in separate dashboard widgets.
- `DashboardPage` no longer owns local UI state.
- Total Balance visibility state is isolated inside `TotalBalanceCard`, so tapping the eye does not rebuild the entire dashboard.
- Reusable summary and transaction row components are separated into the dashboard widget layer.
- The photo background is stored as compressed WebP and decoded at an appropriate display width.
- The app asset list is explicit; legacy source images and animation files that are not referenced by Dart code are no longer bundled as Flutter assets.

This is an incremental refactor. Other large screens should be split in separate, test-backed changes rather than moving every file at once.
