import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'transactions.dart';
import 'budgets.dart';
import 'wallets.dart';
import 'transfers.dart';
// Legacy Mika memory/conversation tables remain in the schema so existing
// installs and backups keep their historical data after AI chat is removed.
import 'mika_memories.dart';
import 'mika_conversations.dart';
import 'mika_conversation_messages.dart';
import 'app_notifications.dart';
import 'app_profiles.dart';
import 'loans.dart';
import 'loan_repayments.dart';
import 'savings_goals.dart';
import 'savings_movements.dart';
import 'savings_income_reminder_events.dart';
import 'exp_ledger.dart';
import 'monthly_income_exp_buckets.dart';
import 'demon_court_badge_unlocks.dart';
import 'demon_court_backfill_runs.dart';
import 'demon_court_quest_records.dart';
import 'demon_court_achievements.dart';
import 'demon_court_streak_days.dart';
import 'demon_court_streak_state.dart';
import 'demon_court_profile_cosmetics.dart';
import 'bike_profiles.dart';
import 'bike_odometer_checkpoints.dart';
import 'bike_gps_rides.dart';
import 'bike_maintenance_schedules.dart';
import 'bike_maintenance_logs.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Transactions,
    Budgets,
    Wallets,
    Transfers,
    MikaMemories,
    MikaConversations,
    MikaConversationMessages,
    AppNotifications,
    AppProfiles,
    Loans,
    LoanRepayments,
    SavingsGoals,
    SavingsMovements,
    SavingsIncomeReminderEvents,
    ExpLedger,
    MonthlyIncomeExpBuckets,
    DemonCourtBadgeUnlocks,
    DemonCourtBackfillRuns,
    DemonCourtQuestRecords,
    DemonCourtAchievements,
    DemonCourtStreakDays,
    DemonCourtStreakState,
    DemonCourtProfileCosmetics,
    BikeProfiles,
    BikeOdometerCheckpoints,
    BikeGpsRides,
    BikeMaintenanceSchedules,
    BikeMaintenanceLogs,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'pulse_database'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 16;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      // Create default wallet for new users.
      await into(
        wallets,
      ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      await into(appProfiles).insert(const AppProfilesCompanion(id: Value(1)));
      final now = DateTime.now();
      await into(demonCourtBadgeUnlocks).insert(
        DemonCourtBadgeUnlocksCompanion.insert(
          rankLevel: const Value(1),
          rankSlug: 'imp',
          unlockedAt: now,
          unlockedAtExp: const Value(0),
          popupShownAt: Value(now),
        ),
        mode: InsertMode.insertOrIgnore,
      );
    },

    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(budgets);
      }

      if (from < 3) {
        await m.createTable(wallets);
        await m.addColumn(transactions, transactions.walletId);

        final cashWalletId = await into(
          wallets,
        ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));

        await (update(transactions)..where((t) => t.walletId.isNull())).write(
          TransactionsCompanion(walletId: Value(cashWalletId)),
        );
      }

      if (from < 4) {
        await m.createTable(transfers);
      }

      if (from < 5) {
        await m.createTable(mikaMemories);
      }

      if (from < 6) {
        await m.createTable(mikaConversations);
        await m.createTable(mikaConversationMessages);
      }

      if (from < 7) {
        await m.createTable(appNotifications);
        await m.createTable(appProfiles);
        await into(
          appProfiles,
        ).insert(const AppProfilesCompanion(id: Value(1)));
      }

      if (from < 8) {
        // Idempotent, non-destructive index creation to accelerate history,
        // wallet, budget, and notification queries without touching existing rows.
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transactions_date '
          'ON transactions (transaction_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transactions_wallet '
          'ON transactions (wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transactions_type_category_date '
          'ON transactions (type, category, transaction_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_budgets_month '
          'ON budgets (budget_month)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transfers_date '
          'ON transfers (transfer_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transfers_source '
          'ON transfers (source_wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transfers_destination '
          'ON transfers (destination_wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_notifications_created '
          'ON app_notifications (created_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_notifications_dedup '
          'ON app_notifications (deduplication_key)',
        );
      }

      if (from < 9) {
        // Additive, non-destructive migration for outgoing personal loans and
        // partial/full repayment history.
        await m.createTable(loans);
        await m.createTable(loanRepayments);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loans_date ON loans (loan_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loans_wallet '
          'ON loans (source_wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loans_due_date ON loans (due_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loan_repayments_loan '
          'ON loan_repayments (loan_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loan_repayments_wallet '
          'ON loan_repayments (destination_wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_loan_repayments_date '
          'ON loan_repayments (repayment_date)',
        );
      }

      if (from < 10) {
        // Additive, non-destructive migration for Savings Goals, internal
        // contribution/withdrawal subledger, and idempotent income reminders.
        await m.createTable(savingsGoals);
        await m.createTable(savingsMovements);
        await m.createTable(savingsIncomeReminderEvents);
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_goals_wallet '
          'ON savings_goals (funding_wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_goals_archived '
          'ON savings_goals (is_archived)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_movements_goal '
          'ON savings_movements (goal_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_movements_wallet '
          'ON savings_movements (wallet_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_movements_date '
          'ON savings_movements (movement_date)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_movements_income '
          'ON savings_movements (linked_income_transaction_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_income_reminders_tx '
          'ON savings_income_reminder_events (income_transaction_id)',
        );
      }

      if (from < 11) {
        // Additive, non-destructive migration for Dedicated Savings Wallets &
        // real wallet-to-wallet savings transfers.
        // Guard against fresh databases upgraded from < 4 or < 10 where newly
        // created tables already contain the v11 columns.
        await _addColumnIfMissing(
          tableName: 'wallets',
          columnName: 'is_savings_wallet',
          alterAction: () => m.addColumn(wallets, wallets.isSavingsWallet),
        );
        await _addColumnIfMissing(
          tableName: 'transfers',
          columnName: 'kind',
          alterAction: () => m.addColumn(transfers, transfers.kind),
        );
        await _addColumnIfMissing(
          tableName: 'transfers',
          columnName: 'savings_goal_id',
          alterAction: () => m.addColumn(transfers, transfers.savingsGoalId),
        );
        await _addColumnIfMissing(
          tableName: 'transfers',
          columnName: 'linked_income_transaction_id',
          alterAction: () =>
              m.addColumn(transfers, transfers.linkedIncomeTransactionId),
        );
        await _addColumnIfMissing(
          tableName: 'transfers',
          columnName: 'is_voided',
          alterAction: () => m.addColumn(transfers, transfers.isVoided),
        );
        await _addColumnIfMissing(
          tableName: 'savings_movements',
          columnName: 'transfer_id',
          alterAction: () =>
              m.addColumn(savingsMovements, savingsMovements.transferId),
        );
        await _addColumnIfMissing(
          tableName: 'savings_movements',
          columnName: 'is_legacy_virtual',
          alterAction: () =>
              m.addColumn(savingsMovements, savingsMovements.isLegacyVirtual),
        );

        // Preserve any pre-v11 virtual savings records without fabricating
        // fake wallet transfers.
        if (from == 10) {
          await customStatement(
            'UPDATE savings_movements SET is_legacy_virtual = 1 '
            'WHERE transfer_id IS NULL',
          );
        }

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transfers_kind ON transfers (kind)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transfers_savings_goal '
          'ON transfers (savings_goal_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_movements_transfer '
          'ON savings_movements (transfer_id)',
        );
      }

      if (from < 12) {
        // Additive, non-destructive soft-delete support for Savings Goals so
        // deleting a goal releases its allocation to unallocated savings while
        // preserving full audit history.
        await _addColumnIfMissing(
          tableName: 'savings_goals',
          columnName: 'is_deleted',
          alterAction: () => m.addColumn(savingsGoals, savingsGoals.isDeleted),
        );
        await _addColumnIfMissing(
          tableName: 'savings_goals',
          columnName: 'deleted_at',
          alterAction: () => m.addColumn(savingsGoals, savingsGoals.deletedAt),
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_savings_goals_deleted '
          'ON savings_goals (is_deleted)',
        );
      }

      if (from < 13) {
        // Additive, non-destructive migration for Demon Court gamification:
        // authoritative EXP ledger, monthly progressive income buckets,
        // persistent badge unlock history, and immutable income reward_month.
        await _addColumnIfMissing(
          tableName: 'transactions',
          columnName: 'reward_month',
          alterAction: () =>
              m.addColumn(transactions, transactions.rewardMonth),
        );
        await _createTableIfMissing(
          tableName: 'exp_ledger',
          createAction: () => m.createTable(expLedger),
        );
        await _createTableIfMissing(
          tableName: 'monthly_income_exp_buckets',
          createAction: () => m.createTable(monthlyIncomeExpBuckets),
        );
        await _createTableIfMissing(
          tableName: 'demon_court_badge_unlocks',
          createAction: () => m.createTable(demonCourtBadgeUnlocks),
        );

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_transactions_reward_month '
          'ON transactions (type, reward_month)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_exp_ledger_created '
          'ON exp_ledger (created_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_exp_ledger_month '
          'ON exp_ledger (reward_month)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_exp_ledger_source '
          'ON exp_ledger (source_event_type, source_record_id)',
        );

        // Seed initial rank 1 (Imp) as unlocked without triggering a popup.
        final now = DateTime.now();
        await into(demonCourtBadgeUnlocks).insert(
          DemonCourtBadgeUnlocksCompanion.insert(
            rankLevel: const Value(1),
            rankSlug: 'imp',
            unlockedAt: now,
            unlockedAtExp: const Value(0),
            popupShownAt: Value(now),
          ),
          mode: InsertMode.insertOrIgnore,
        );
      }

      if (from < 14) {
        // Additive, non-destructive table tracking one-time historical EXP
        // backfill completion and catch-up dialog acknowledgement.
        await _createTableIfMissing(
          tableName: 'demon_court_backfill_runs',
          createAction: () => m.createTable(demonCourtBackfillRuns),
        );
      }

      if (from < 15) {
        // Additive, non-destructive tables for Demon Court Quests,
        // Achievement Collection, Financial Streaks, and Profile Cosmetics.
        await _createTableIfMissing(
          tableName: 'demon_court_quest_records',
          createAction: () => m.createTable(demonCourtQuestRecords),
        );
        await _createTableIfMissing(
          tableName: 'demon_court_achievements',
          createAction: () => m.createTable(demonCourtAchievements),
        );
        await _createTableIfMissing(
          tableName: 'demon_court_streak_days',
          createAction: () => m.createTable(demonCourtStreakDays),
        );
        await _createTableIfMissing(
          tableName: 'demon_court_streak_state',
          createAction: () => m.createTable(demonCourtStreakState),
        );
        await _createTableIfMissing(
          tableName: 'demon_court_profile_cosmetics',
          createAction: () => m.createTable(demonCourtProfileCosmetics),
        );

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_dc_quests_period '
          'ON demon_court_quest_records (period_type, period_key)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_dc_quests_completed '
          'ON demon_court_quest_records (completed_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_dc_achievements_category '
          'ON demon_court_achievements (category)',
        );
      }

      if (from < 16) {
        // Additive, non-destructive tables for My Bike Ride & Maintenance
        // Tracker with authoritative weekly manual odometer checkpoints and
        // supplementary GPS ride reconciliation.
        await _createTableIfMissing(
          tableName: 'bike_profiles',
          createAction: () => m.createTable(bikeProfiles),
        );
        await _createTableIfMissing(
          tableName: 'bike_odometer_checkpoints',
          createAction: () => m.createTable(bikeOdometerCheckpoints),
        );
        await _createTableIfMissing(
          tableName: 'bike_gps_rides',
          createAction: () => m.createTable(bikeGpsRides),
        );
        await _createTableIfMissing(
          tableName: 'bike_maintenance_schedules',
          createAction: () => m.createTable(bikeMaintenanceSchedules),
        );
        await _createTableIfMissing(
          tableName: 'bike_maintenance_logs',
          createAction: () => m.createTable(bikeMaintenanceLogs),
        );

        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_checkpoints_bike '
          'ON bike_odometer_checkpoints (bike_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_checkpoints_reading_at '
          'ON bike_odometer_checkpoints (reading_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_checkpoints_source '
          'ON bike_odometer_checkpoints (source)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_gps_rides_bike '
          'ON bike_gps_rides (bike_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_gps_rides_started_at '
          'ON bike_gps_rides (started_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_gps_rides_ended_at '
          'ON bike_gps_rides (ended_at)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_maint_schedules_bike '
          'ON bike_maintenance_schedules (bike_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_maint_schedules_archived '
          'ON bike_maintenance_schedules (is_archived)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_maint_logs_schedule '
          'ON bike_maintenance_logs (schedule_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_maint_logs_bike '
          'ON bike_maintenance_logs (bike_id)',
        );
        await customStatement(
          'CREATE INDEX IF NOT EXISTS idx_bike_maint_logs_date '
          'ON bike_maintenance_logs (service_date)',
        );
      }
    },

    // Enable SQLite foreign key enforcement.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  Future<void> _addColumnIfMissing({
    required String tableName,
    required String columnName,
    required Future<void> Function() alterAction,
  }) async {
    final columns = await customSelect('PRAGMA table_info($tableName)').get();
    final exists = columns.any((row) => row.read<String>('name') == columnName);
    if (!exists) {
      await alterAction();
    }
  }

  Future<void> _createTableIfMissing({
    required String tableName,
    required Future<void> Function() createAction,
  }) async {
    final rows = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name = ?",
      variables: [Variable.withString(tableName)],
    ).get();
    if (rows.isEmpty) {
      await createAction();
    }
  }
}
