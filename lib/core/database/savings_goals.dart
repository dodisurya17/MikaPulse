import 'package:drift/drift.dart';

import 'wallets.dart';

@DataClassName('SavingsGoalEntry')
@TableIndex(name: 'idx_savings_goals_wallet', columns: {#fundingWalletId})
@TableIndex(name: 'idx_savings_goals_archived', columns: {#isArchived})
@TableIndex(name: 'idx_savings_goals_deleted', columns: {#isDeleted})
class SavingsGoals extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 80)();

  /// Target amount in Rupiah (> 0).
  IntColumn get targetAmount => integer()();

  @ReferenceName('fundedSavingsGoals')
  IntColumn get fundingWalletId => integer().references(Wallets, #id)();

  DateTimeColumn get targetDate => dateTime().nullable()();

  TextColumn get description => text().nullable()();

  /// Whether new ordinary income recorded to [fundingWalletId] triggers a
  /// contextual savings suggestion for this goal.
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Percentage of new income suggested to save (> 0 and <= 100).
  RealColumn get contributionPercentage =>
      real().withDefault(const Constant(10.0))();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// Soft-delete flag so deleting a goal releases its internal allocation back
  /// to unallocated savings without losing historical financial records.
  BoolColumn get isDeleted => boolean().withDefault(const Constant(false))();

  DateTimeColumn get deletedAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
