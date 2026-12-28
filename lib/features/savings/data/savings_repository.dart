import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/savings_models.dart';

/// Transactional repository managing Savings Goals, internal contribution and
/// withdrawal movements, wallet balance validation, safe reversals/edits, and
/// idempotent income-based savings reminders.
class SavingsRepository {
  SavingsRepository(this._database);

  final AppDatabase _database;

  Stream<List<SavingsGoalEntry>> watchGoals() {
    return (_database.select(_database.savingsGoals)..orderBy([
          (g) => OrderingTerm(expression: g.isArchived, mode: OrderingMode.asc),
          (g) => OrderingTerm(expression: g.createdAt, mode: OrderingMode.desc),
          (g) => OrderingTerm(expression: g.id, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<SavingsMovementEntry>> watchAllMovements() {
    return (_database.select(_database.savingsMovements)..orderBy([
          (m) =>
              OrderingTerm(expression: m.movementDate, mode: OrderingMode.desc),
          (m) => OrderingTerm(expression: m.id, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<SavingsMovementEntry>> watchMovementsForGoal(int goalId) {
    return (_database.select(_database.savingsMovements)
          ..where((m) => m.goalId.equals(goalId))
          ..orderBy([
            (m) => OrderingTerm(
              expression: m.movementDate,
              mode: OrderingMode.desc,
            ),
            (m) => OrderingTerm(expression: m.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Creates a new savings goal linked to one active funding wallet.
  Future<int> createGoal({
    required String name,
    required int targetAmount,
    required int fundingWalletId,
    DateTime? targetDate,
    String? description,
    bool reminderEnabled = true,
    double contributionPercentage =
        SavingsCalculator.defaultContributionPercentage,
  }) async {
    final normalizedName = name.trim();
    _validateGoalFields(
      name: normalizedName,
      targetAmount: targetAmount,
      contributionPercentage: contributionPercentage,
      targetDate: targetDate,
    );

    return _database.transaction(() async {
      await _requireActiveWallet(fundingWalletId);
      final now = DateTime.now();

      return _database
          .into(_database.savingsGoals)
          .insert(
            SavingsGoalsCompanion.insert(
              name: normalizedName,
              targetAmount: targetAmount,
              fundingWalletId: fundingWalletId,
              targetDate: Value(
                targetDate == null
                    ? null
                    : PulseFinancialMath.toLocalTimestamp(targetDate),
              ),
              description: Value(_normalizeOptionalText(description)),
              reminderEnabled: Value(reminderEnabled),
              contributionPercentage: Value(contributionPercentage),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );
    });
  }

  /// Edits an existing savings goal while preserving all movement history.
  Future<void> updateGoal({
    required int goalId,
    required String name,
    required int targetAmount,
    required int fundingWalletId,
    DateTime? targetDate,
    String? description,
    bool? reminderEnabled,
    double? contributionPercentage,
  }) async {
    final normalizedName = name.trim();

    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Savings goal not found.');
      }

      final effectivePercentage =
          contributionPercentage ?? existing.contributionPercentage;
      final effectiveReminder = reminderEnabled ?? existing.reminderEnabled;

      _validateGoalFields(
        name: normalizedName,
        targetAmount: targetAmount,
        contributionPercentage: effectivePercentage,
        targetDate: targetDate,
      );

      if (fundingWalletId != existing.fundingWalletId) {
        await _requireActiveWallet(fundingWalletId);
      } else {
        await _requireExistingWallet(fundingWalletId);
      }

      await (_database.update(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          name: Value(normalizedName),
          targetAmount: Value(targetAmount),
          fundingWalletId: Value(fundingWalletId),
          targetDate: Value(
            targetDate == null
                ? null
                : PulseFinancialMath.toLocalTimestamp(targetDate),
          ),
          description: Value(_normalizeOptionalText(description)),
          reminderEnabled: Value(effectiveReminder),
          contributionPercentage: Value(effectivePercentage),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Updates only the income-based reminder settings for [goalId].
  Future<void> updateReminderSettings({
    required int goalId,
    required bool reminderEnabled,
    required double contributionPercentage,
  }) async {
    _validatePercentage(contributionPercentage);

    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Savings goal not found.');
      }

      await (_database.update(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          reminderEnabled: Value(reminderEnabled),
          contributionPercentage: Value(contributionPercentage),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Archives or reopens a savings goal without deleting any history.
  Future<void> setArchived({
    required int goalId,
    required bool archived,
  }) async {
    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (existing == null) {
        throw StateError('Savings goal not found.');
      }

      if (!archived) {
        await _requireActiveWallet(existing.fundingWalletId);
      }

      await (_database.update(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          isArchived: Value(archived),
          updatedAt: Value(DateTime.now()),
        ),
      );
    });
  }

  /// Atomically allocates [amount] from the goal's funding wallet into the
  /// savings goal subledger. Never counts as an ordinary expense or income.
  ///
  /// When [linkedIncomeTransactionId] is supplied, enforces idempotency via
  /// `savings_income_reminder_events` so duplicate submissions cannot create
  /// duplicate wallet deductions.
  Future<int> contribute({
    required int goalId,
    required int amount,
    DateTime? movementDate,
    String? note,
    int? linkedIncomeTransactionId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Contribution amount must be greater than zero.');
    }

    return _database.transaction(() async {
      final goal = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (goal == null) {
        throw StateError('Savings goal not found.');
      }
      if (goal.isArchived) {
        throw StateError('Cannot contribute to an archived savings goal.');
      }

      if (linkedIncomeTransactionId != null) {
        final existingEvent =
            await (_database.select(_database.savingsIncomeReminderEvents)
                  ..where(
                    (e) =>
                        e.incomeTransactionId.equals(linkedIncomeTransactionId),
                  ))
                .getSingleOrNull();
        if (existingEvent != null) {
          throw StateError(
            'This income savings suggestion has already been processed.',
          );
        }
      }

      await _requireActiveWallet(goal.fundingWalletId);
      final availableBalance = await _computeWalletBalance(
        goal.fundingWalletId,
      );
      if (amount > availableBalance) {
        throw ArgumentError(
          'Insufficient wallet balance (${PulseFormatter.rupiah(availableBalance)} available).',
        );
      }

      final now = DateTime.now();
      final effectiveDate = PulseFinancialMath.toLocalTimestamp(
        movementDate ?? now,
      );

      final movementId = await _database
          .into(_database.savingsMovements)
          .insert(
            SavingsMovementsCompanion.insert(
              goalId: goalId,
              walletId: goal.fundingWalletId,
              type: SavingsMovementType.contribution.storageKey,
              amount: amount,
              movementDate: effectiveDate,
              linkedIncomeTransactionId: Value(linkedIncomeTransactionId),
              note: Value(_normalizeOptionalText(note)),
              createdAt: Value(now),
            ),
          );

      if (linkedIncomeTransactionId != null) {
        await _database
            .into(_database.savingsIncomeReminderEvents)
            .insert(
              SavingsIncomeReminderEventsCompanion.insert(
                incomeTransactionId: linkedIncomeTransactionId,
                outcome: 'contributed',
                savingsMovementId: Value(movementId),
                handledAt: Value(now),
              ),
            );
      }

      await (_database.update(_database.savingsGoals)
            ..where((g) => g.id.equals(goalId)))
          .write(SavingsGoalsCompanion(updatedAt: Value(now)));

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Tabungan ditambah',
              message: '${goal.name} · ${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      return movementId;
    });
  }

  /// Atomically withdraws [amount] from a savings goal back into
  /// [destinationWalletId] (defaults to the goal's funding wallet if omitted).
  /// Never counts as ordinary income.
  Future<int> withdraw({
    required int goalId,
    int? destinationWalletId,
    required int amount,
    DateTime? movementDate,
    String? note,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Withdrawal amount must be greater than zero.');
    }

    return _database.transaction(() async {
      final goal = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (goal == null) {
        throw StateError('Savings goal not found.');
      }

      final targetWalletId = destinationWalletId ?? goal.fundingWalletId;
      await _requireActiveWallet(targetWalletId);

      final currentSaved = await _computeGoalSavedBalance(goalId);
      if (amount > currentSaved) {
        throw ArgumentError(
          'Withdrawal exceeds available savings (${PulseFormatter.rupiah(currentSaved)} saved).',
        );
      }

      final now = DateTime.now();
      final effectiveDate = PulseFinancialMath.toLocalTimestamp(
        movementDate ?? now,
      );

      final movementId = await _database
          .into(_database.savingsMovements)
          .insert(
            SavingsMovementsCompanion.insert(
              goalId: goalId,
              walletId: targetWalletId,
              type: SavingsMovementType.withdrawal.storageKey,
              amount: amount,
              movementDate: effectiveDate,
              note: Value(_normalizeOptionalText(note)),
              createdAt: Value(now),
            ),
          );

      await (_database.update(_database.savingsGoals)
            ..where((g) => g.id.equals(goalId)))
          .write(SavingsGoalsCompanion(updatedAt: Value(now)));

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Tabungan ditarik',
              message: '${goal.name} · ${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      return movementId;
    });
  }

  /// Edits a non-voided contribution or withdrawal while enforcing both goal
  /// balance and wallet balance integrity.
  Future<void> updateMovement({
    required int movementId,
    required int amount,
    required int walletId,
    required DateTime movementDate,
    String? note,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero.');
    }

    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsMovements,
      )..where((m) => m.id.equals(movementId))).getSingleOrNull();
      if (existing == null || existing.isVoided) {
        throw StateError('Savings entry not found.');
      }

      if (walletId != existing.walletId) {
        await _requireActiveWallet(walletId);
      } else {
        await _requireExistingWallet(walletId);
      }

      final movementType = SavingsMovementType.fromStorageKey(existing.type);
      final currentGoalSaved = await _computeGoalSavedBalance(existing.goalId);

      if (movementType == SavingsMovementType.contribution) {
        // Ensure reducing this contribution does not make goal savings negative.
        final newGoalSaved = currentGoalSaved - existing.amount + amount;
        if (newGoalSaved < 0) {
          throw ArgumentError(
            'Cannot reduce contribution below already withdrawn savings.',
          );
        }

        // Ensure target wallet has enough funds for the updated contribution.
        final currentWalletBalance = await _computeWalletBalance(walletId);
        final availableBefore = walletId == existing.walletId
            ? currentWalletBalance + existing.amount
            : currentWalletBalance;
        if (amount > availableBefore) {
          throw ArgumentError(
            'Insufficient wallet balance (${PulseFormatter.rupiah(availableBefore)} available).',
          );
        }
      } else {
        // Withdrawal: cannot exceed available savings before this withdrawal.
        final savedBeforeThisWithdrawal = currentGoalSaved + existing.amount;
        if (amount > savedBeforeThisWithdrawal) {
          throw ArgumentError(
            'Withdrawal exceeds available savings (${PulseFormatter.rupiah(savedBeforeThisWithdrawal)}).',
          );
        }

        // Ensure old destination wallet does not drop below zero if reduced or moved.
        if (walletId != existing.walletId) {
          final oldWalletBalance = await _computeWalletBalance(
            existing.walletId,
          );
          if (oldWalletBalance - existing.amount < 0) {
            throw ArgumentError(
              'Original destination wallet does not have enough balance to move this withdrawal.',
            );
          }
        } else if (amount < existing.amount) {
          final currentWalletBalance = await _computeWalletBalance(walletId);
          final delta = existing.amount - amount;
          if (currentWalletBalance - delta < 0) {
            throw ArgumentError(
              'Destination wallet balance would become negative.',
            );
          }
        }
      }

      final now = DateTime.now();
      await (_database.update(
        _database.savingsMovements,
      )..where((m) => m.id.equals(movementId))).write(
        SavingsMovementsCompanion(
          amount: Value(amount),
          walletId: Value(walletId),
          movementDate: Value(
            PulseFinancialMath.toLocalTimestamp(movementDate),
          ),
          note: Value(_normalizeOptionalText(note)),
        ),
      );

      await (_database.update(_database.savingsGoals)
            ..where((g) => g.id.equals(existing.goalId)))
          .write(SavingsGoalsCompanion(updatedAt: Value(now)));
    });
  }

  /// Safely reverses a contribution or withdrawal by soft-voiding it (retaining
  /// full audit history) and restoring wallet & goal balances atomically.
  Future<void> voidMovement(int movementId) async {
    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsMovements,
      )..where((m) => m.id.equals(movementId))).getSingleOrNull();
      if (existing == null || existing.isVoided) {
        throw StateError('Savings entry not found.');
      }

      final movementType = SavingsMovementType.fromStorageKey(existing.type);
      final currentGoalSaved = await _computeGoalSavedBalance(existing.goalId);

      if (movementType == SavingsMovementType.contribution) {
        if (currentGoalSaved - existing.amount < 0) {
          throw StateError(
            'Cannot reverse this contribution because part of its funds have already been withdrawn.',
          );
        }
      } else {
        final destinationWalletBalance = await _computeWalletBalance(
          existing.walletId,
        );
        if (destinationWalletBalance - existing.amount < 0) {
          throw StateError(
            'Cannot reverse this withdrawal because the destination wallet balance is too low.',
          );
        }
      }

      await (_database.update(_database.savingsMovements)
            ..where((m) => m.id.equals(movementId)))
          .write(const SavingsMovementsCompanion(isVoided: Value(true)));

      await (_database.update(_database.savingsGoals)
            ..where((g) => g.id.equals(existing.goalId)))
          .write(SavingsGoalsCompanion(updatedAt: Value(DateTime.now())));
    });
  }

  /// Returns whether an income transaction has already been handled
  /// (either contributed or skipped) by the savings reminder system.
  Future<bool> isIncomeReminderHandled(int incomeTransactionId) async {
    final existing =
        await (_database.select(_database.savingsIncomeReminderEvents)
              ..where((e) => e.incomeTransactionId.equals(incomeTransactionId)))
            .getSingleOrNull();
    return existing != null;
  }

  /// Marks an income transaction's savings reminder as skipped idempotently.
  Future<void> markIncomeReminderSkipped(int incomeTransactionId) async {
    await _database
        .into(_database.savingsIncomeReminderEvents)
        .insert(
          SavingsIncomeReminderEventsCompanion.insert(
            incomeTransactionId: incomeTransactionId,
            outcome: 'skipped',
            handledAt: Value(DateTime.now()),
          ),
          mode: InsertMode.insertOrIgnore,
        );
  }

  /// Checks idempotency and returns active goals eligible for an income-based
  /// savings reminder for [incomeTransactionId] and [walletId].
  ///
  /// Returns an empty list if:
  /// - the income event was already handled (contributed or skipped),
  /// - no active, non-completed goal with reminders enabled matches [walletId].
  Future<List<SavingsGoalDetails>> findEligibleGoalsForIncome({
    required int incomeTransactionId,
    required int walletId,
  }) async {
    if (await isIncomeReminderHandled(incomeTransactionId)) {
      return const <SavingsGoalDetails>[];
    }

    final goals =
        await (_database.select(_database.savingsGoals)..where(
              (g) =>
                  g.isArchived.equals(false) &
                  g.reminderEnabled.equals(true) &
                  g.fundingWalletId.equals(walletId),
            ))
            .get();
    if (goals.isEmpty) return const <SavingsGoalDetails>[];

    final goalIds = goals.map((g) => g.id).toList(growable: false);
    final movements = await (_database.select(
      _database.savingsMovements,
    )..where((m) => m.goalId.isIn(goalIds))).get();

    final overview = SavingsCalculator.buildOverview(goals, movements);
    return SavingsCalculator.eligibleGoalsForIncome(
      goals: overview.goals,
      walletId: walletId,
    );
  }

  /// Computes the available balance of [walletId] directly inside SQLite,
  /// using the exact same single-source-of-truth formula as [WalletBalance].
  Future<int> computeAvailableWalletBalance(int walletId) =>
      _computeWalletBalance(walletId);

  Future<int> _computeGoalSavedBalance(int goalId) async {
    final movements = await (_database.select(
      _database.savingsMovements,
    )..where((m) => m.goalId.equals(goalId) & m.isVoided.equals(false))).get();
    var saved = 0;
    for (final m in movements) {
      if (SavingsMovementType.fromStorageKey(m.type) ==
          SavingsMovementType.withdrawal) {
        saved -= m.amount;
      } else {
        saved += m.amount;
      }
    }
    return saved < 0 ? 0 : saved;
  }

  Future<int> _computeWalletBalance(int walletId) async {
    final wallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(walletId))).getSingle();

    final transactions = await (_database.select(
      _database.transactions,
    )..where((t) => t.walletId.equals(walletId))).get();
    var income = 0;
    var expense = 0;
    for (final tx in transactions) {
      if (PulseFinancialMath.isIncomeType(tx.type)) {
        income += tx.amount;
      } else if (PulseFinancialMath.isExpenseType(tx.type)) {
        expense += tx.amount;
      }
    }

    final transfers =
        await (_database.select(_database.transfers)..where(
              (t) =>
                  t.sourceWalletId.equals(walletId) |
                  t.destinationWalletId.equals(walletId),
            ))
            .get();
    var transferIn = 0;
    var transferOut = 0;
    for (final tr in transfers) {
      if (tr.destinationWalletId == walletId) transferIn += tr.amount;
      if (tr.sourceWalletId == walletId) transferOut += tr.amount;
    }

    final outgoingLoans =
        await (_database.select(_database.loans)..where(
              (l) =>
                  l.sourceWalletId.equals(walletId) & l.isVoided.equals(false),
            ))
            .get();
    final loansOut = outgoingLoans.fold<int>(0, (sum, l) => sum + l.amount);

    final incomingRepayments =
        await (_database.select(_database.loanRepayments)..where(
              (r) =>
                  r.destinationWalletId.equals(walletId) &
                  r.isVoided.equals(false),
            ))
            .get();
    final repaymentsIn = incomingRepayments.fold<int>(
      0,
      (sum, r) => sum + r.amount,
    );

    final walletSavingsMovements =
        await (_database.select(_database.savingsMovements)..where(
              (m) => m.walletId.equals(walletId) & m.isVoided.equals(false),
            ))
            .get();
    var savingsOut = 0;
    var savingsIn = 0;
    for (final m in walletSavingsMovements) {
      if (SavingsMovementType.fromStorageKey(m.type) ==
          SavingsMovementType.withdrawal) {
        savingsIn += m.amount;
      } else {
        savingsOut += m.amount;
      }
    }

    return wallet.initialBalance +
        income -
        expense +
        transferIn -
        transferOut -
        loansOut +
        repaymentsIn -
        savingsOut +
        savingsIn;
  }

  Future<WalletEntry> _requireExistingWallet(int walletId) async {
    final wallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(walletId))).getSingleOrNull();
    if (wallet == null) {
      throw ArgumentError('Selected wallet does not exist.');
    }
    return wallet;
  }

  Future<WalletEntry> _requireActiveWallet(int walletId) async {
    final wallet = await _requireExistingWallet(walletId);
    if (wallet.isArchived) {
      throw StateError('Selected wallet is archived.');
    }
    return wallet;
  }

  void _validateGoalFields({
    required String name,
    required int targetAmount,
    required double contributionPercentage,
    DateTime? targetDate,
  }) {
    if (name.isEmpty) {
      throw ArgumentError('Goal name cannot be empty.');
    }
    if (name.length > 80) {
      throw ArgumentError('Goal name cannot exceed 80 characters.');
    }
    if (targetAmount <= 0) {
      throw ArgumentError('Target amount must be greater than zero.');
    }
    _validatePercentage(contributionPercentage);
    if (targetDate != null && targetDate.year < 2000) {
      throw ArgumentError('Please enter a valid target date.');
    }
  }

  void _validatePercentage(double percentage) {
    if (!percentage.isFinite || percentage <= 0 || percentage > 100) {
      throw ArgumentError(
        'Contribution percentage must be greater than 0% and at most 100%.',
      );
    }
  }

  String? _normalizeOptionalText(String? raw) {
    final trimmed = raw?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
