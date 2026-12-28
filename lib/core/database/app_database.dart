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
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'pulse_database'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 10;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      // Create default wallet for new users.
      await into(
        wallets,
      ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      await into(appProfiles).insert(const AppProfilesCompanion(id: Value(1)));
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
    },

    // Enable SQLite foreign key enforcement.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
