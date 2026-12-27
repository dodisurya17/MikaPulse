# PULSE Total Balance Full-Card Alignment v2

## Clarification addressed

The previous alignment switch changed text alignment inside a 59%-width right-side text panel. That was not the intended behavior.

This patch expands the content region across the full inner width of the Total Balance background card (with the existing 18 px content padding). Left, Center, and Right now refer to that complete card region, not a right-hand sub-panel.

## Changes

- Removes the fixed 59% right-side content zone.
- Applies Left / Center / Right to the full inner card content region:
  - Total balance title
  - Balance amount / masked amount
  - Across wallets footer
- Keeps the eye toggle discoverable at the top-right corner.
- Moves the contrast gradient to follow the selected alignment:
  - Left: darker left side
  - Center: darker center band
  - Right: existing darker right side
- Keeps the existing 18 px internal card padding, image storage, image crop, visibility behavior, SharedPreferences setting, and database untouched.
- Adds a regression assertion that the content region spans the whole inner card width.

## Files

- `lib/features/dashboard/presentation/widgets/total_balance_card.dart`
- `test/features/dashboard/presentation/widgets/total_balance_card_alignment_test.dart`

## Apply

Extract this ZIP in the project root, then run `dart format`, `flutter analyze`, and `flutter test`.
