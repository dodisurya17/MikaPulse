import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../demon_court/data/demon_court_exp_engine.dart';
import '../../demon_court/data/demon_court_progression_engine.dart';
import '../../demon_court/domain/demon_court_models.dart';
import '../application/loan_reminder_scheduler.dart';
import '../domain/loan_models.dart';

/// Transactional repository managing outgoing loans, repayments, wallet
/// balance validation, safe reversals, and reminder synchronization.
class LoanRepository {
  LoanRepository(
    this._database, {
    LoanReminderScheduler? reminderScheduler,
    this.onExpOutcome,
  }) : _reminderScheduler =
           reminderScheduler ?? AndroidLoanReminderScheduler.instance;

  final AppDatabase _database;
  final LoanReminderScheduler _reminderScheduler;
  final void Function(DemonCourtExpOutcome outcome)? onExpOutcome;

  Stream<List<LoanEntry>> watchLoans() {
    return (_database.select(_database.loans)..orderBy([
          (l) => OrderingTerm(expression: l.loanDate, mode: OrderingMode.desc),
          (l) => OrderingTerm(expression: l.id, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<LoanRepaymentEntry>> watchAllRepayments() {
    return (_database.select(_database.loanRepayments)..orderBy([
          (r) => OrderingTerm(
            expression: r.repaymentDate,
            mode: OrderingMode.desc,
          ),
          (r) => OrderingTerm(expression: r.id, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<LoanRepaymentEntry>> watchRepaymentsForLoan(int loanId) {
    return (_database.select(_database.loanRepayments)
          ..where((r) => r.loanId.equals(loanId))
          ..orderBy([
            (r) => OrderingTerm(
              expression: r.repaymentDate,
              mode: OrderingMode.desc,
            ),
            (r) => OrderingTerm(expression: r.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  /// Creates an outgoing personal loan atomically after validating borrower,
  /// amount, wallet existence, and sufficient available wallet balance.
  Future<int> createLoan({
    required String borrowerName,
    required int amount,
    required int sourceWalletId,
    required DateTime loanDate,
    DateTime? dueDate,
    String? note,
    bool reminderEnabled = false,
    DateTime? reminderDateTime,
    LoanReminderRecurrence reminderRecurrence = LoanReminderRecurrence.once,
  }) async {
    final normalizedName = borrowerName.trim();
    _validateLoanFields(
      borrowerName: normalizedName,
      amount: amount,
      loanDate: loanDate,
      dueDate: dueDate,
      reminderEnabled: reminderEnabled,
      reminderDateTime: reminderDateTime,
    );

    final createdDetails = await _database.transaction(() async {
      await _requireActiveWallet(sourceWalletId);
      await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
        _database,
        sourceWalletId,
        balanceDelta: -amount,
      );
      final availableBalance = await _computeWalletBalance(sourceWalletId);
      if (amount > availableBalance) {
        throw ArgumentError(
          'Insufficient wallet balance (${PulseFormatter.rupiah(availableBalance)} available).',
        );
      }

      final now = DateTime.now();
      final loanId = await _database
          .into(_database.loans)
          .insert(
            LoansCompanion.insert(
              borrowerName: normalizedName,
              amount: amount,
              sourceWalletId: sourceWalletId,
              loanDate: PulseFinancialMath.toLocalTimestamp(loanDate),
              dueDate: Value(
                dueDate == null
                    ? null
                    : PulseFinancialMath.toLocalTimestamp(dueDate),
              ),
              note: Value(_normalizeNote(note)),
              reminderEnabled: Value(reminderEnabled),
              reminderDateTime: Value(
                reminderEnabled && reminderDateTime != null
                    ? PulseFinancialMath.toLocalTimestamp(reminderDateTime)
                    : null,
              ),
              reminderRecurrence: Value(reminderRecurrence.storageKey),
              createdAt: Value(now),
              updatedAt: Value(now),
            ),
          );

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: 'Pinjaman dicatat',
              message: '$normalizedName · ${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      final inserted = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingle();

      final expOutcome = await DemonCourtExpEngine.awardFixedRecordExp(
        _database,
        eventKey: DemonCourtExpEngine.loanEventKey(loanId),
        sourceEventType: 'loan_disbursement',
        sourceRecordId: loanId,
        now: now,
      );

      await DemonCourtProgressionEngine.onEligibleRecordCommitted(
        _database,
        triggerSource: 'loan',
        now: now,
      );

      return (
        details: LoanCalculator.buildDetails(inserted, const []),
        expOutcome: expOutcome,
      );
    });

    await _syncReminder(createdDetails.details);
    if (createdDetails.expOutcome.hasPositiveReward) {
      onExpOutcome?.call(createdDetails.expOutcome);
    }
    return createdDetails.details.loan.id;
  }

  /// Updates an active or partially repaid loan atomically while enforcing
  /// wallet balance and repayment consistency.
  Future<void> updateLoan({
    required int loanId,
    required String borrowerName,
    required int amount,
    required int sourceWalletId,
    required DateTime loanDate,
    DateTime? dueDate,
    String? note,
    bool? reminderEnabled,
    DateTime? reminderDateTime,
    LoanReminderRecurrence? reminderRecurrence,
  }) async {
    final normalizedName = borrowerName.trim();

    final updatedDetails = await _database.transaction(() async {
      final existing = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingleOrNull();
      if (existing == null || existing.isVoided) {
        throw StateError('Loan not found.');
      }

      final effectiveReminderEnabled =
          reminderEnabled ?? existing.reminderEnabled;
      final effectiveReminderDateTime = reminderEnabled == false
          ? null
          : (reminderDateTime ?? existing.reminderDateTime);
      final effectiveRecurrence =
          reminderRecurrence ??
          LoanReminderRecurrence.fromStorageKey(existing.reminderRecurrence);

      _validateLoanFields(
        borrowerName: normalizedName,
        amount: amount,
        loanDate: loanDate,
        dueDate: dueDate,
        reminderEnabled: effectiveReminderEnabled,
        reminderDateTime: effectiveReminderDateTime,
      );

      if (sourceWalletId != existing.sourceWalletId) {
        await _requireActiveWallet(sourceWalletId);
      } else {
        await _requireExistingWallet(sourceWalletId);
      }

      final repayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loanId))).get();
      final totalRepaid = repayments
          .where((r) => !r.isVoided)
          .fold<int>(0, (sum, r) => sum + r.amount);

      if (amount < totalRepaid) {
        throw ArgumentError(
          'Loan amount cannot be less than already repaid (${PulseFormatter.rupiah(totalRepaid)}).',
        );
      }

      // Check sufficient balance on source wallet after removing old outflow.
      final currentWalletBalance = await _computeWalletBalance(sourceWalletId);
      final balanceBeforeThisLoan = sourceWalletId == existing.sourceWalletId
          ? currentWalletBalance + existing.amount
          : currentWalletBalance;
      if (amount > balanceBeforeThisLoan) {
        throw ArgumentError(
          'Insufficient wallet balance (${PulseFormatter.rupiah(balanceBeforeThisLoan)} available).',
        );
      }

      final savingsDelta = sourceWalletId == existing.sourceWalletId
          ? existing.amount - amount
          : -amount;
      if (savingsDelta < 0) {
        await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
          _database,
          sourceWalletId,
          balanceDelta: savingsDelta,
        );
      }

      final isNowSettled = amount == totalRepaid;

      await (_database.update(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).write(
        LoansCompanion(
          borrowerName: Value(normalizedName),
          amount: Value(amount),
          sourceWalletId: Value(sourceWalletId),
          loanDate: Value(PulseFinancialMath.toLocalTimestamp(loanDate)),
          dueDate: Value(
            dueDate == null
                ? null
                : PulseFinancialMath.toLocalTimestamp(dueDate),
          ),
          note: Value(_normalizeNote(note)),
          reminderEnabled: Value(
            isNowSettled ? false : effectiveReminderEnabled,
          ),
          reminderDateTime: Value(
            !isNowSettled &&
                    effectiveReminderEnabled &&
                    effectiveReminderDateTime != null
                ? PulseFinancialMath.toLocalTimestamp(effectiveReminderDateTime)
                : null,
          ),
          reminderRecurrence: Value(effectiveRecurrence.storageKey),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final refreshed = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingle();
      return LoanCalculator.buildDetails(refreshed, repayments);
    });

    await _syncReminder(updatedDetails);
  }

  /// Updates only reminder preferences for an unsettled loan.
  Future<void> updateReminder({
    required int loanId,
    required bool enabled,
    DateTime? reminderDateTime,
    LoanReminderRecurrence recurrence = LoanReminderRecurrence.once,
  }) async {
    if (enabled && reminderDateTime == null) {
      throw ArgumentError('Reminder date and time are required.');
    }

    final updatedDetails = await _database.transaction(() async {
      final existing = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingleOrNull();
      if (existing == null || existing.isVoided) {
        throw StateError('Loan not found.');
      }

      final repayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loanId))).get();
      final currentDetails = LoanCalculator.buildDetails(existing, repayments);
      if (enabled && currentDetails.isSettled) {
        throw StateError('Cannot enable reminders for a settled loan.');
      }

      await (_database.update(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).write(
        LoansCompanion(
          reminderEnabled: Value(enabled),
          reminderDateTime: Value(
            enabled && reminderDateTime != null
                ? PulseFinancialMath.toLocalTimestamp(reminderDateTime)
                : null,
          ),
          reminderRecurrence: Value(recurrence.storageKey),
          updatedAt: Value(DateTime.now()),
        ),
      );

      final refreshed = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingle();
      return LoanCalculator.buildDetails(refreshed, repayments);
    });

    await _syncReminder(updatedDetails);
  }

  /// Records a partial or full repayment into [destinationWalletId].
  /// Automatically cancels reminders once the loan becomes settled.
  Future<int> recordRepayment({
    required int loanId,
    required int destinationWalletId,
    required int amount,
    required DateTime repaymentDate,
    String? note,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Repayment amount must be greater than zero.');
    }

    final (
      :repaymentId,
      :details,
      :expOutcome,
    ) = await _database.transaction(() async {
      final loan = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingleOrNull();
      if (loan == null || loan.isVoided) {
        throw StateError('Loan not found.');
      }

      await _requireActiveWallet(destinationWalletId);

      final existingRepayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loanId))).get();
      final currentDetails = LoanCalculator.buildDetails(
        loan,
        existingRepayments,
      );

      if (currentDetails.isSettled) {
        throw StateError('This loan is already fully settled.');
      }
      if (amount > currentDetails.outstandingAmount) {
        throw ArgumentError(
          'Repayment cannot exceed remaining balance (${PulseFormatter.rupiah(currentDetails.outstandingAmount)}).',
        );
      }

      final id = await _database
          .into(_database.loanRepayments)
          .insert(
            LoanRepaymentsCompanion.insert(
              loanId: loanId,
              destinationWalletId: destinationWalletId,
              amount: amount,
              repaymentDate: PulseFinancialMath.toLocalTimestamp(repaymentDate),
              note: Value(_normalizeNote(note)),
            ),
          );

      final updatedRepayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loanId))).get();
      var refreshedLoan = loan;
      final afterDetails = LoanCalculator.buildDetails(loan, updatedRepayments);

      if (afterDetails.isSettled && loan.reminderEnabled) {
        await (_database.update(
          _database.loans,
        )..where((l) => l.id.equals(loanId))).write(
          LoansCompanion(
            reminderEnabled: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
        refreshedLoan = await (_database.select(
          _database.loans,
        )..where((l) => l.id.equals(loanId))).getSingle();
      } else {
        await (_database.update(_database.loans)
              ..where((l) => l.id.equals(loanId)))
            .write(LoansCompanion(updatedAt: Value(DateTime.now())));
      }

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: afterDetails.isSettled
                  ? 'Pinjaman lunas'
                  : 'Pembayaran pinjaman diterima',
              message:
                  '${loan.borrowerName} · ${PulseFormatter.rupiah(amount)}',
              type: 'system',
            ),
          );

      final expOutcome = await DemonCourtExpEngine.awardFixedRecordExp(
        _database,
        eventKey: DemonCourtExpEngine.repaymentEventKey(id),
        sourceEventType: 'loan_repayment',
        sourceRecordId: id,
      );

      await DemonCourtProgressionEngine.onEligibleRecordCommitted(
        _database,
        triggerSource: 'repayment',
        loanSettled: afterDetails.isSettled,
      );

      return (
        repaymentId: id,
        details: LoanCalculator.buildDetails(refreshedLoan, updatedRepayments),
        expOutcome: expOutcome,
      );
    });

    if (details.isSettled) {
      await _reminderScheduler.cancelForLoan(loanId);
    }
    if (expOutcome.hasPositiveReward) {
      onExpOutcome?.call(expOutcome);
    }
    return repaymentId;
  }

  /// Edits an existing valid repayment atomically and recalculates outstanding.
  Future<void> updateRepayment({
    required int repaymentId,
    required int destinationWalletId,
    required int amount,
    required DateTime repaymentDate,
    String? note,
  }) async {
    if (amount <= 0) {
      throw ArgumentError('Repayment amount must be greater than zero.');
    }

    final details = await _database.transaction(() async {
      final repayment = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.id.equals(repaymentId))).getSingleOrNull();
      if (repayment == null || repayment.isVoided) {
        throw StateError('Repayment record not found.');
      }

      final loan = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(repayment.loanId))).getSingleOrNull();
      if (loan == null || loan.isVoided) {
        throw StateError('Associated loan not found.');
      }

      if (destinationWalletId != repayment.destinationWalletId) {
        await _requireActiveWallet(destinationWalletId);
      } else {
        await _requireExistingWallet(destinationWalletId);
      }

      final allRepayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loan.id))).get();
      final otherRepaid = allRepayments
          .where((r) => !r.isVoided && r.id != repaymentId)
          .fold<int>(0, (sum, r) => sum + r.amount);
      final maxAllowed = loan.amount - otherRepaid;
      if (amount > maxAllowed) {
        throw ArgumentError(
          'Repayment cannot exceed remaining balance (${PulseFormatter.rupiah(maxAllowed)}).',
        );
      }

      await (_database.update(
        _database.loanRepayments,
      )..where((r) => r.id.equals(repaymentId))).write(
        LoanRepaymentsCompanion(
          destinationWalletId: Value(destinationWalletId),
          amount: Value(amount),
          repaymentDate: Value(
            PulseFinancialMath.toLocalTimestamp(repaymentDate),
          ),
          note: Value(_normalizeNote(note)),
        ),
      );

      final refreshedRepayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loan.id))).get();
      final afterDetails = LoanCalculator.buildDetails(
        loan,
        refreshedRepayments,
      );

      if (afterDetails.isSettled && loan.reminderEnabled) {
        await (_database.update(
          _database.loans,
        )..where((l) => l.id.equals(loan.id))).write(
          LoansCompanion(
            reminderEnabled: const Value(false),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }

      final refreshedLoan = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loan.id))).getSingle();
      return LoanCalculator.buildDetails(refreshedLoan, refreshedRepayments);
    });

    await _syncReminder(details);
  }

  /// Safely reverses a single repayment without destroying audit history.
  Future<void> voidRepayment(int repaymentId) async {
    final details = await _database.transaction(() async {
      final repayment = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.id.equals(repaymentId))).getSingleOrNull();
      if (repayment == null || repayment.isVoided) {
        throw StateError('Repayment record not found.');
      }

      await (_database.update(_database.loanRepayments)
            ..where((r) => r.id.equals(repaymentId)))
          .write(const LoanRepaymentsCompanion(isVoided: Value(true)));

      final loan = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(repayment.loanId))).getSingle();
      final repayments = await (_database.select(
        _database.loanRepayments,
      )..where((r) => r.loanId.equals(loan.id))).get();

      await (_database.update(_database.loans)
            ..where((l) => l.id.equals(loan.id)))
          .write(LoansCompanion(updatedAt: Value(DateTime.now())));

      await DemonCourtExpEngine.reverseFixedRecordExp(
        _database,
        originalEventKey: DemonCourtExpEngine.repaymentEventKey(repaymentId),
        reversalEventKey: DemonCourtExpEngine.repaymentReversalKey(repaymentId),
        sourceEventType: 'repayment_reversal',
        sourceRecordId: repaymentId,
      );

      return LoanCalculator.buildDetails(loan, repayments);
    });

    await _syncReminder(details);
  }

  /// Safely voids a loan and all its repayments atomically, reversing every
  /// associated wallet movement and cancelling scheduled reminders.
  Future<void> voidLoan(int loanId) async {
    await _database.transaction(() async {
      final loan = await (_database.select(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).getSingleOrNull();
      if (loan == null || loan.isVoided) {
        throw StateError('Loan not found.');
      }

      final activeRepayments =
          await (_database.select(_database.loanRepayments)..where(
                (r) => r.loanId.equals(loanId) & r.isVoided.equals(false),
              ))
              .get();

      await (_database.update(_database.loanRepayments)
            ..where((r) => r.loanId.equals(loanId)))
          .write(const LoanRepaymentsCompanion(isVoided: Value(true)));

      await (_database.update(
        _database.loans,
      )..where((l) => l.id.equals(loanId))).write(
        LoansCompanion(
          isVoided: const Value(true),
          reminderEnabled: const Value(false),
          updatedAt: Value(DateTime.now()),
        ),
      );

      await DemonCourtExpEngine.reverseFixedRecordExp(
        _database,
        originalEventKey: DemonCourtExpEngine.loanEventKey(loanId),
        reversalEventKey: DemonCourtExpEngine.loanReversalKey(loanId),
        sourceEventType: 'loan_reversal',
        sourceRecordId: loanId,
      );
      for (final repayment in activeRepayments) {
        await DemonCourtExpEngine.reverseFixedRecordExp(
          _database,
          originalEventKey: DemonCourtExpEngine.repaymentEventKey(repayment.id),
          reversalEventKey: DemonCourtExpEngine.repaymentReversalKey(
            repayment.id,
          ),
          sourceEventType: 'repayment_reversal',
          sourceRecordId: repayment.id,
        );
      }
    });

    await _reminderScheduler.cancelForLoan(loanId);
  }

  /// Resynchronizes all active loan reminders (used on startup and restore).
  Future<void> resyncAllReminders() async {
    final allLoans = await _database.select(_database.loans).get();
    final allRepayments = await _database
        .select(_database.loanRepayments)
        .get();
    final repaymentsByLoan = <int, List<LoanRepaymentEntry>>{};
    for (final repayment in allRepayments) {
      repaymentsByLoan
          .putIfAbsent(repayment.loanId, () => <LoanRepaymentEntry>[])
          .add(repayment);
    }

    final allDetails = allLoans
        .map(
          (loan) => LoanCalculator.buildDetails(
            loan,
            repaymentsByLoan[loan.id] ?? const [],
          ),
        )
        .toList(growable: false);
    await _reminderScheduler.resyncAll(allDetails);
  }

  Future<void> _syncReminder(LoanDetails details) async {
    if (details.isSettled ||
        details.isVoided ||
        !details.loan.reminderEnabled ||
        details.loan.reminderDateTime == null) {
      await _reminderScheduler.cancelForLoan(details.loan.id);
    } else {
      await _reminderScheduler.scheduleForLoan(details);
    }
  }

  Future<int> _computeWalletBalance(int walletId) =>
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

  Future<WalletEntry> _requireActiveWallet(int walletId) async {
    final wallet = await _requireExistingWallet(walletId);
    if (wallet.isArchived) {
      throw StateError('Selected wallet is archived.');
    }
    return wallet;
  }

  void _validateLoanFields({
    required String borrowerName,
    required int amount,
    required DateTime loanDate,
    DateTime? dueDate,
    required bool reminderEnabled,
    DateTime? reminderDateTime,
  }) {
    if (borrowerName.isEmpty) {
      throw ArgumentError('Borrower name cannot be empty.');
    }
    if (borrowerName.length > 100) {
      throw ArgumentError('Borrower name cannot exceed 100 characters.');
    }
    if (amount <= 0) {
      throw ArgumentError('Loan amount must be greater than zero.');
    }
    if (dueDate != null) {
      final loanDay = PulseFinancialMath.toLocalDay(loanDate);
      final dueDay = PulseFinancialMath.toLocalDay(dueDate);
      if (dueDay.isBefore(loanDay)) {
        throw ArgumentError('Due date cannot be earlier than the loan date.');
      }
    }
    if (reminderEnabled && reminderDateTime == null) {
      throw ArgumentError('Reminder date and time are required.');
    }
  }

  String? _normalizeNote(String? note) {
    final trimmed = note?.trim();
    return (trimmed == null || trimmed.isEmpty) ? null : trimmed;
  }
}
