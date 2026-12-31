import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../demon_court/data/demon_court_progression_engine.dart';
import '../domain/savings_models.dart';

/// Modes for contextual income-based savings suggestions.
enum IncomeSavingsReminderMode {
  /// Income arrived in an ordinary wallet -> suggest real wallet-to-wallet
  /// transfer from that wallet into a dedicated Savings Wallet.
  transferToSavingsWallet,

  /// Income arrived directly in a Savings Wallet -> do not suggest a redundant
  /// wallet transfer; optionally allocate existing unallocated funds to a goal.
  allocateInSavingsWallet,
}

/// Resolved contextual plan for an income-based savings reminder.
class IncomeSavingsReminderPlan {
  const IncomeSavingsReminderPlan({
    required this.mode,
    required this.sourceWallet,
    required this.savingsWallets,
    required this.eligibleGoalsByWallet,
    required this.defaultSavingsWalletId,
    required this.defaultGoalId,
  });

  final IncomeSavingsReminderMode mode;
  final WalletEntry sourceWallet;
  final List<WalletEntry> savingsWallets;
  final Map<int, List<SavingsGoalDetails>> eligibleGoalsByWallet;
  final int defaultSavingsWalletId;
  final int? defaultGoalId;
}

/// Transactional repository managing Savings Goals, Dedicated Savings Wallet
/// transfers (contributions & withdrawals), unallocated goal allocations,
/// safe reversals/edits, and idempotent income-based savings reminders.
class SavingsRepository {
  SavingsRepository(this._database);

  final AppDatabase _database;

  Stream<List<SavingsGoalEntry>> watchGoals() {
    return (_database.select(_database.savingsGoals)
          ..where((g) => g.isDeleted.equals(false))
          ..orderBy([
            (g) =>
                OrderingTerm(expression: g.isArchived, mode: OrderingMode.asc),
            (g) =>
                OrderingTerm(expression: g.createdAt, mode: OrderingMode.desc),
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

  Stream<List<TransferEntry>> watchSavingsTransfers() {
    return (_database.select(_database.transfers)
          ..where(
            (t) =>
                (t.kind.equals(
                      PulseTransferKind.savingsContribution.storageKey,
                    ) |
                    t.kind.equals(
                      PulseTransferKind.savingsWithdrawal.storageKey,
                    )) &
                t.isVoided.equals(false),
          )
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.transferDate,
              mode: OrderingMode.desc,
            ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Creates a new savings goal associated with exactly one active dedicated
  /// Savings Wallet (`isSavingsWallet == true`).
  Future<int> createGoal({
    required String name,
    required int targetAmount,
    required int savingsWalletId,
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
      await _requireActiveSavingsWallet(savingsWalletId);
      final now = DateTime.now();

      return _database
          .into(_database.savingsGoals)
          .insert(
            SavingsGoalsCompanion.insert(
              name: normalizedName,
              targetAmount: targetAmount,
              fundingWalletId: savingsWalletId,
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

  /// Updates an existing savings goal while preserving all movement history.
  Future<void> updateGoal({
    required int goalId,
    required String name,
    required int targetAmount,
    required int savingsWalletId,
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
      if (existing == null || existing.isDeleted) {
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

      if (savingsWalletId != existing.fundingWalletId) {
        final allocated = await WalletLedgerHelper.computeGoalAllocatedBalance(
          _database,
          goalId,
        );
        if (allocated > 0) {
          throw StateError(
            'Withdraw the allocated ${PulseFormatter.rupiah(allocated)} before '
            'moving this goal to another Savings Wallet.',
          );
        }
        await _requireActiveSavingsWallet(savingsWalletId);
      } else {
        await _requireExistingWallet(savingsWalletId);
      }

      await (_database.update(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          name: Value(normalizedName),
          targetAmount: Value(targetAmount),
          fundingWalletId: Value(savingsWalletId),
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
      if (existing == null || existing.isDeleted) {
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
      if (existing == null || existing.isDeleted) {
        throw StateError('Savings goal not found.');
      }

      if (!archived) {
        await _requireActiveSavingsWallet(existing.fundingWalletId);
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

  /// Safely soft-deletes a savings goal without ever deleting or modifying
  /// actual wallet balances or historical wallet transfers.
  ///
  /// If the goal has an allocated balance, releases that exact allocation into
  /// unallocated savings inside the same Savings Wallet via an internal audit
  /// movement (`allocation_release`). Idempotent against repeated submissions.
  ///
  /// Returns the released allocation amount in Rupiah (0 if already deleted or
  /// if the goal had zero allocation).
  Future<int> deleteGoal(int goalId) async {
    return _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (existing == null || existing.isDeleted) {
        // Idempotent guard: never release allocation twice on duplicate taps.
        return 0;
      }

      final allocated = await WalletLedgerHelper.computeGoalAllocatedBalance(
        _database,
        goalId,
      );
      final now = DateTime.now();

      if (allocated > 0) {
        // Release internal goal allocation back to unallocated savings without
        // moving actual wallet funds or creating any wallet transfer.
        await _database
            .into(_database.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: goalId,
                walletId: existing.fundingWalletId,
                type: SavingsMovementType.allocationRelease.storageKey,
                amount: allocated,
                movementDate: now,
                isLegacyVirtual: const Value(false),
                note: const Value(
                  'Released to unallocated savings on goal deletion',
                ),
                createdAt: Value(now),
              ),
            );
      }

      await (_database.update(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).write(
        SavingsGoalsCompanion(
          isDeleted: const Value(true),
          deletedAt: Value(now),
          reminderEnabled: const Value(false),
          updatedAt: Value(now),
        ),
      );

      return allocated;
    });
  }

  /// Executes an atomic **real wallet-to-wallet savings transfer**:
  /// debits [sourceWalletId] (ordinary active wallet), credits
  /// [destinationSavingsWalletId] (dedicated active Savings Wallet), records
  /// one logical `Transfers` entry (`kind = savings_contribution`), and
  /// optionally allocates the transferred amount to [goalId].
  ///
  /// Never counts as ordinary income or expenses.
  Future<int> contributeTransfer({
    required int sourceWalletId,
    required int destinationSavingsWalletId,
    required int amount,
    int? goalId,
    DateTime? movementDate,
    String? note,
    int? linkedIncomeTransactionId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Transfer amount must be greater than zero.');
    }
    if (sourceWalletId == destinationSavingsWalletId) {
      throw ArgumentError(
        'Source wallet and destination Savings Wallet must be different.',
      );
    }

    return _database.transaction(() async {
      final sourceWallet = await _requireActiveOrdinaryWallet(sourceWalletId);
      final destWallet = await _requireActiveSavingsWallet(
        destinationSavingsWalletId,
      );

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

      final availableSource = await WalletLedgerHelper.computeWalletBalance(
        _database,
        sourceWalletId,
      );
      if (amount > availableSource) {
        throw ArgumentError(
          'Insufficient balance in "${sourceWallet.name}" '
          '(${PulseFormatter.rupiah(availableSource)} available).',
        );
      }

      SavingsGoalEntry? goal;
      if (goalId != null) {
        goal = await (_database.select(
          _database.savingsGoals,
        )..where((g) => g.id.equals(goalId))).getSingleOrNull();
        if (goal == null || goal.isDeleted) {
          throw StateError('Selected savings goal not found.');
        }
        if (goal.isArchived) {
          throw StateError('Cannot contribute to an archived savings goal.');
        }
        if (goal.fundingWalletId != destinationSavingsWalletId) {
          throw ArgumentError(
            'Selected goal does not belong to "${destWallet.name}".',
          );
        }
      }

      final now = DateTime.now();
      final effectiveDate = PulseFinancialMath.toLocalTimestamp(
        movementDate ?? now,
      );
      final normalizedNote = _normalizeOptionalText(note);

      final transferId = await _database
          .into(_database.transfers)
          .insert(
            TransfersCompanion.insert(
              sourceWalletId: sourceWalletId,
              destinationWalletId: destinationSavingsWalletId,
              amount: amount,
              transferDate: effectiveDate,
              note: Value(normalizedNote),
              kind: Value(PulseTransferKind.savingsContribution.storageKey),
              savingsGoalId: Value(goalId),
              linkedIncomeTransactionId: Value(linkedIncomeTransactionId),
              createdAt: Value(now),
            ),
          );

      int? movementId;
      if (goal != null) {
        movementId = await _database
            .into(_database.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: goal.id,
                walletId: destinationSavingsWalletId,
                type: SavingsMovementType.contribution.storageKey,
                amount: amount,
                movementDate: effectiveDate,
                transferId: Value(transferId),
                isLegacyVirtual: const Value(false),
                linkedIncomeTransactionId: Value(linkedIncomeTransactionId),
                note: Value(normalizedNote),
                createdAt: Value(now),
              ),
            );

        await (_database.update(_database.savingsGoals)
              ..where((g) => g.id.equals(goal!.id)))
            .write(SavingsGoalsCompanion(updatedAt: Value(now)));
      }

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

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Savings contribution',
              message:
                  '${sourceWallet.name} → ${destWallet.name} · '
                  '${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      // Real ordinary -> Savings Wallet contribution qualifies Daily Savings
      // Habit quest, Financial Streak, and Savings achievements.
      await DemonCourtProgressionEngine.onSavingsContributionCommitted(
        _database,
        goalId: goal?.id,
        now: now,
      );

      return transferId;
    });
  }

  /// Allocates existing **unallocated** funds inside a Savings Wallet to one of
  /// its active goals WITHOUT creating a redundant wallet-to-wallet transfer.
  Future<int> allocateUnallocatedToGoal({
    required int goalId,
    required int amount,
    DateTime? movementDate,
    String? note,
    int? linkedIncomeTransactionId,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Allocation amount must be greater than zero.');
    }

    return _database.transaction(() async {
      final goal = await (_database.select(
        _database.savingsGoals,
      )..where((g) => g.id.equals(goalId))).getSingleOrNull();
      if (goal == null || goal.isDeleted) {
        throw StateError('Savings goal not found.');
      }
      if (goal.isArchived) {
        throw StateError('Cannot allocate to an archived savings goal.');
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

      final savingsWallet = await _requireActiveSavingsWallet(
        goal.fundingWalletId,
      );
      final actualBalance = await WalletLedgerHelper.computeWalletBalance(
        _database,
        savingsWallet.id,
      );
      final totalAllocated =
          await WalletLedgerHelper.computeTotalGoalAllocationsForWallet(
            _database,
            savingsWallet.id,
          );
      final unallocated = actualBalance - totalAllocated;
      if (amount > unallocated) {
        throw ArgumentError(
          'Exceeds unallocated balance in "${savingsWallet.name}" '
          '(${PulseFormatter.rupiah(unallocated < 0 ? 0 : unallocated)} available).',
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
              walletId: savingsWallet.id,
              type: SavingsMovementType.allocation.storageKey,
              amount: amount,
              movementDate: effectiveDate,
              isLegacyVirtual: const Value(false),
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

      return movementId;
    });
  }

  /// Executes an atomic **real wallet-to-wallet savings withdrawal**:
  /// debits [sourceSavingsWalletId] (dedicated Savings Wallet), credits
  /// [destinationWalletId] (ordinary active wallet), records one logical
  /// `Transfers` entry (`kind = savings_withdrawal`), and updates the goal
  /// allocation if [goalId] is specified.
  ///
  /// - When [goalId] is provided, validates `amount <= goalAllocatedBalance`.
  /// - When [goalId] is null (unallocated withdrawal), validates
  ///   `amount <= unallocatedBalance` so other goals' funds are never consumed.
  Future<int> withdrawTransfer({
    required int sourceSavingsWalletId,
    required int destinationWalletId,
    required int amount,
    int? goalId,
    DateTime? movementDate,
    String? note,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Withdrawal amount must be greater than zero.');
    }
    if (sourceSavingsWalletId == destinationWalletId) {
      throw ArgumentError(
        'Savings Wallet and destination wallet must be different.',
      );
    }

    return _database.transaction(() async {
      final sourceWallet = await _requireExistingSavingsWallet(
        sourceSavingsWalletId,
      );
      final destWallet = await _requireActiveOrdinaryWallet(
        destinationWalletId,
      );

      final sourceBalance = await WalletLedgerHelper.computeWalletBalance(
        _database,
        sourceSavingsWalletId,
      );
      if (amount > sourceBalance) {
        throw ArgumentError(
          'Exceeds available balance in "${sourceWallet.name}" '
          '(${PulseFormatter.rupiah(sourceBalance)} available).',
        );
      }

      SavingsGoalEntry? goal;
      if (goalId != null) {
        goal = await (_database.select(
          _database.savingsGoals,
        )..where((g) => g.id.equals(goalId))).getSingleOrNull();
        if (goal == null) {
          throw StateError('Savings goal not found.');
        }
        if (goal.fundingWalletId != sourceSavingsWalletId) {
          throw ArgumentError(
            'Goal does not belong to "${sourceWallet.name}".',
          );
        }
        final goalAllocated =
            await WalletLedgerHelper.computeGoalAllocatedBalance(
              _database,
              goalId,
            );
        if (amount > goalAllocated) {
          throw ArgumentError(
            'Withdrawal exceeds goal allocation (${PulseFormatter.rupiah(goalAllocated)} allocated).',
          );
        }
      } else {
        // Unallocated withdrawal must never consume allocated goal balances.
        final totalAllocated =
            await WalletLedgerHelper.computeTotalGoalAllocationsForWallet(
              _database,
              sourceSavingsWalletId,
            );
        final unallocated = sourceBalance - totalAllocated;
        if (amount > unallocated) {
          throw ArgumentError(
            'Withdrawal exceeds unallocated savings (${PulseFormatter.rupiah(unallocated < 0 ? 0 : unallocated)} unallocated).',
          );
        }
      }

      final now = DateTime.now();
      final effectiveDate = PulseFinancialMath.toLocalTimestamp(
        movementDate ?? now,
      );
      final normalizedNote = _normalizeOptionalText(note);

      final transferId = await _database
          .into(_database.transfers)
          .insert(
            TransfersCompanion.insert(
              sourceWalletId: sourceSavingsWalletId,
              destinationWalletId: destinationWalletId,
              amount: amount,
              transferDate: effectiveDate,
              note: Value(normalizedNote),
              kind: Value(PulseTransferKind.savingsWithdrawal.storageKey),
              savingsGoalId: Value(goalId),
              createdAt: Value(now),
            ),
          );

      if (goal != null) {
        await _database
            .into(_database.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: goal.id,
                walletId: destinationWalletId,
                type: SavingsMovementType.withdrawal.storageKey,
                amount: amount,
                movementDate: effectiveDate,
                transferId: Value(transferId),
                isLegacyVirtual: const Value(false),
                note: Value(normalizedNote),
                createdAt: Value(now),
              ),
            );

        await (_database.update(_database.savingsGoals)
              ..where((g) => g.id.equals(goal!.id)))
            .write(SavingsGoalsCompanion(updatedAt: Value(now)));
      }

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Savings withdrawal',
              message:
                  '${sourceWallet.name} → ${destWallet.name} · '
                  '${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      return transferId;
    });
  }

  /// Safely reverses a savings movement (and its linked wallet transfer if
  /// applicable) by soft-voiding while preserving full audit history.
  Future<void> voidMovement(int movementId) async {
    await _database.transaction(() async {
      final existing = await (_database.select(
        _database.savingsMovements,
      )..where((m) => m.id.equals(movementId))).getSingleOrNull();
      if (existing == null || existing.isVoided) {
        throw StateError('Savings entry not found.');
      }

      final movementType = SavingsMovementType.fromStorageKey(existing.type);
      final currentGoalSaved =
          await WalletLedgerHelper.computeGoalAllocatedBalance(
            _database,
            existing.goalId,
          );

      if (movementType == SavingsMovementType.contribution ||
          movementType == SavingsMovementType.allocation) {
        if (currentGoalSaved - existing.amount < 0) {
          throw StateError(
            'Cannot reverse this entry because part of its funds have already been withdrawn.',
          );
        }
      }

      if (existing.transferId != null) {
        final linkedTransfer = await (_database.select(
          _database.transfers,
        )..where((t) => t.id.equals(existing.transferId!))).getSingleOrNull();
        if (linkedTransfer != null && !linkedTransfer.isVoided) {
          final destBalance = await WalletLedgerHelper.computeWalletBalance(
            _database,
            linkedTransfer.destinationWalletId,
          );
          if (destBalance - linkedTransfer.amount < 0) {
            throw StateError(
              'Cannot reverse this transfer because the destination wallet balance is too low.',
            );
          }

          await (_database.update(_database.transfers)
                ..where((t) => t.id.equals(linkedTransfer.id)))
              .write(const TransfersCompanion(isVoided: Value(true)));
        }
      } else if (existing.isLegacyVirtual &&
          movementType == SavingsMovementType.withdrawal) {
        final walletBalance = await WalletLedgerHelper.computeWalletBalance(
          _database,
          existing.walletId,
        );
        if (walletBalance - existing.amount < 0) {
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

  /// Safely reverses a standalone unallocated savings transfer (from Activity).
  Future<void> voidSavingsTransfer(int transferId) async {
    await _database.transaction(() async {
      final transfer = await (_database.select(
        _database.transfers,
      )..where((t) => t.id.equals(transferId))).getSingleOrNull();
      if (transfer == null || transfer.isVoided) {
        throw StateError('Savings transfer not found.');
      }

      final linkedMovement =
          await (_database.select(_database.savingsMovements)..where(
                (m) =>
                    m.transferId.equals(transferId) & m.isVoided.equals(false),
              ))
              .getSingleOrNull();
      if (linkedMovement != null) {
        await voidMovement(linkedMovement.id);
        return;
      }

      final kind = PulseTransferKind.fromStorageKey(transfer.kind);
      if (kind == PulseTransferKind.savingsContribution) {
        // Reversing an unallocated contribution reduces the Savings Wallet
        // balance — verify remaining goal allocations stay covered.
        await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
          _database,
          transfer.destinationWalletId,
          balanceDelta: -transfer.amount,
        );
      } else if (kind == PulseTransferKind.savingsWithdrawal) {
        final destBalance = await WalletLedgerHelper.computeWalletBalance(
          _database,
          transfer.destinationWalletId,
        );
        if (destBalance - transfer.amount < 0) {
          throw StateError(
            'Cannot reverse this withdrawal because the destination wallet balance is too low.',
          );
        }
      }

      await (_database.update(_database.transfers)
            ..where((t) => t.id.equals(transferId)))
          .write(const TransfersCompanion(isVoided: Value(true)));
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

  /// Builds the contextual reminder plan for a brand-new ordinary income
  /// transaction.
  ///
  /// - Returns `null` if this income event was already handled, or if there
  ///   are no eligible active Savings Wallets / reminder-enabled goals.
  /// - If [incomeWalletId] is already a Savings Wallet, returns
  ///   [IncomeSavingsReminderMode.allocateInSavingsWallet] (only when active
  ///   reminder-enabled goals exist in that wallet) so no redundant wallet
  ///   transfer is ever suggested.
  Future<IncomeSavingsReminderPlan?> findIncomeReminderPlan({
    required int incomeTransactionId,
    required int incomeWalletId,
  }) async {
    if (await isIncomeReminderHandled(incomeTransactionId)) {
      return null;
    }

    final sourceWallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(incomeWalletId))).getSingleOrNull();
    if (sourceWallet == null || sourceWallet.isArchived) return null;

    final allWallets = await (_database.select(
      _database.wallets,
    )..where((w) => w.isArchived.equals(false))).get();
    final activeSavingsWallets = allWallets
        .where((w) => w.isSavingsWallet)
        .toList(growable: false);
    if (activeSavingsWallets.isEmpty) return null;

    final allGoals =
        await (_database.select(_database.savingsGoals)..where(
              (g) => g.isArchived.equals(false) & g.isDeleted.equals(false),
            ))
            .get();
    final allMovements = await _database
        .select(_database.savingsMovements)
        .get();
    final overview = SavingsCalculator.buildOverview(allGoals, allMovements);

    // Case 1: Income recorded directly into a Savings Wallet -> never suggest
    // a redundant transfer; only offer optional allocation into a goal in that
    // same Savings Wallet if it has reminder-enabled active goals.
    if (sourceWallet.isSavingsWallet) {
      final goalsInThisWallet =
          SavingsCalculator.eligibleReminderGoalsForSavingsWallet(
            goals: overview.goals,
            savingsWalletId: sourceWallet.id,
          );
      if (goalsInThisWallet.isEmpty) return null;

      return IncomeSavingsReminderPlan(
        mode: IncomeSavingsReminderMode.allocateInSavingsWallet,
        sourceWallet: sourceWallet,
        savingsWallets: <WalletEntry>[sourceWallet],
        eligibleGoalsByWallet: <int, List<SavingsGoalDetails>>{
          sourceWallet.id: goalsInThisWallet,
        },
        defaultSavingsWalletId: sourceWallet.id,
        defaultGoalId: goalsInThisWallet.first.goal.id,
      );
    }

    // Case 2: Income recorded into an ordinary wallet -> offer real transfer
    // into a Savings Wallet when at least one active Savings Wallet has a
    // reminder-enabled active goal.
    final goalsByWallet = <int, List<SavingsGoalDetails>>{};
    int? defaultSavingsWalletId;
    int? defaultGoalId;

    for (final sw in activeSavingsWallets) {
      final reminderGoals =
          SavingsCalculator.eligibleReminderGoalsForSavingsWallet(
            goals: overview.goals,
            savingsWalletId: sw.id,
          );
      final allActiveGoalsInSw = SavingsCalculator.activeGoalsForSavingsWallet(
        goals: overview.goals,
        savingsWalletId: sw.id,
      );
      goalsByWallet[sw.id] = reminderGoals.isNotEmpty
          ? reminderGoals
          : allActiveGoalsInSw;
      if (defaultSavingsWalletId == null && reminderGoals.isNotEmpty) {
        defaultSavingsWalletId = sw.id;
        defaultGoalId = reminderGoals.first.goal.id;
      }
    }

    if (defaultSavingsWalletId == null) {
      return null;
    }

    return IncomeSavingsReminderPlan(
      mode: IncomeSavingsReminderMode.transferToSavingsWallet,
      sourceWallet: sourceWallet,
      savingsWallets: activeSavingsWallets,
      eligibleGoalsByWallet: goalsByWallet,
      defaultSavingsWalletId: defaultSavingsWalletId,
      defaultGoalId: defaultGoalId,
    );
  }

  /// Exposes SQLite-level wallet balance check using the single source of truth.
  Future<int> computeAvailableWalletBalance(int walletId) =>
      WalletLedgerHelper.computeWalletBalance(_database, walletId);

  Future<WalletEntry> _requireExistingWallet(int walletId) async {
    final wallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(walletId))).getSingleOrNull();
    if (wallet == null) {
      throw ArgumentError('Selected wallet does not exist.');
    }
    return wallet;
  }

  Future<WalletEntry> _requireActiveOrdinaryWallet(int walletId) async {
    final wallet = await _requireExistingWallet(walletId);
    if (wallet.isArchived) {
      throw StateError('Selected wallet is archived.');
    }
    if (wallet.isSavingsWallet) {
      throw ArgumentError(
        '"${wallet.name}" is a Savings Wallet. Select an ordinary wallet instead.',
      );
    }
    return wallet;
  }

  Future<WalletEntry> _requireExistingSavingsWallet(int walletId) async {
    final wallet = await _requireExistingWallet(walletId);
    if (!wallet.isSavingsWallet) {
      throw ArgumentError(
        '"${wallet.name}" is not designated as a Savings Wallet.',
      );
    }
    return wallet;
  }

  Future<WalletEntry> _requireActiveSavingsWallet(int walletId) async {
    final wallet = await _requireExistingSavingsWallet(walletId);
    if (wallet.isArchived) {
      throw StateError('Selected Savings Wallet is archived.');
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
