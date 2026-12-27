import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/transaction_provider.dart';
import '../../../wallets/data/wallet_provider.dart';

class TransactionDetailSheet extends ConsumerWidget {
  final TransactionEntry transaction;

  const TransactionDetailSheet({super.key, required this.transaction});

  String get _title {
    final note = transaction.note?.trim();

    return note != null && note.isNotEmpty ? note : transaction.title;
  }

  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

  Future<void> _deleteTransaction(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: SizedBox(
            width: 112,
            height: 112,
            child: Image.asset(
              'assets/images/mika/notification_delete.png',
              cacheWidth: 336,
              filterQuality: FilterQuality.medium,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(
                Icons.delete_outline_rounded,
                size: 64,
                color: AppTheme.expense,
              ),
            ),
          ),
          iconPadding: const EdgeInsets.only(top: 20, bottom: 4),
          title: const Text('Delete Transaction?', textAlign: TextAlign.center),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Mika just wants to double-check.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppTheme.ink,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'This transaction will be permanently deleted. '
                'This action cannot be undone.',
                textAlign: TextAlign.center,
              ),
            ],
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: AppTheme.expense),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await ref
          .read(transactionRepositoryProvider)
          .deleteTransaction(transaction.id);

      if (!context.mounted) return;

      Navigator.pop(context, 'deleted');
    } catch (error) {
      debugPrint('Delete transaction error: $error');

      if (!context.mounted) return;

      PulseToast.show(
        context,
        'Failed to delete transaction.',
        isError: true,
        title: 'Transaction could not be deleted',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isIncome = transaction.type == 'income';
    final walletsAsync = ref.watch(walletsProvider);

    final primaryColor = isIncome ? AppTheme.income : AppTheme.expense;
    final transactionIconColor = isIncome
        ? AppTheme.income
        : AppTheme.categoryIconColor(transaction.category);

    final transactionIcon = isIncome
        ? Icons.arrow_downward_rounded
        : _categoryIcon(transaction.category);

    final iconBackground = isIncome
        ? AppTheme.incomeSurface
        : _categoryBackground(transaction.category);

    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // DRAG HANDLE
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppTheme.line,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // HEADER
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Transaction Details',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),

              const SizedBox(height: 22),

              // AMOUNT CARD
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 18,
                ),
                decoration: AppTheme.raisedDecoration(radius: 22),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: AppTheme.raisedDecoration(
                        radius: 18,
                        color: iconBackground,
                        depth: 0.48,
                      ),
                      child: Icon(
                        transactionIcon,
                        color: transactionIconColor,
                        size: 27,
                      ),
                    ),

                    const SizedBox(height: 14),

                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      '${isIncome ? '+' : '-'} ${_formatRupiah(transaction.amount)}',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: primaryColor,
                      ),
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: iconBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        isIncome ? 'Income' : 'Expense',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // INFORMATION
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: AppTheme.raisedDecoration(radius: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),

                    const SizedBox(height: 18),

                    _DetailRow(
                      label: 'Category',
                      value: transaction.category,
                      icon: Icons.category_outlined,
                    ),

                    const Divider(height: 25, color: AppTheme.line),

                    _buildWalletRow(walletsAsync),

                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: AppTheme.line,
                      ),
                    ),

                    _DetailRow(
                      label: 'Date',
                      value: DateFormat(
                        'dd MMMM yyyy',
                      ).format(transaction.transactionDate),
                      icon: Icons.calendar_today_outlined,
                    ),

                    const Divider(height: 25, color: AppTheme.line),

                    _DetailRow(
                      label: 'Time',
                      value: DateFormat(
                        'HH:mm',
                      ).format(transaction.transactionDate),
                      icon: Icons.access_time_rounded,
                    ),

                    if (transaction.note != null &&
                        transaction.note!.trim().isNotEmpty) ...[
                      const Divider(height: 25, color: AppTheme.line),

                      _DetailRow(
                        label: 'Note',
                        value: transaction.note!.trim(),
                        icon: Icons.notes_rounded,
                      ),
                    ],
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ACTION BUTTONS
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context, 'edit');
                      },
                      icon: const Icon(Icons.edit_rounded),
                      label: const Text('Edit'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.primary,
                        side: const BorderSide(color: AppTheme.primary),
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _deleteTransaction(context, ref);
                      },
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: const Text('Delete'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.expenseSurface,
                        foregroundColor: AppTheme.expense,
                        elevation: 0,
                        minimumSize: const Size(0, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWalletRow(AsyncValue<List<WalletEntry>> walletsAsync) {
    if (transaction.walletId == null) {
      return const _DetailRow(
        label: 'Wallet',
        value: 'Unassigned',
        icon: Icons.account_balance_wallet_outlined,
      );
    }

    return walletsAsync.when(
      loading: () => const _DetailRow(
        label: 'Wallet',
        value: 'Loading wallet...',
        icon: Icons.account_balance_wallet_outlined,
      ),
      error: (error, stackTrace) => const _DetailRow(
        label: 'Wallet',
        value: 'Unable to load wallet',
        icon: Icons.account_balance_wallet_outlined,
      ),
      data: (wallets) {
        WalletEntry? selectedWallet;

        for (final wallet in wallets) {
          if (wallet.id == transaction.walletId) {
            selectedWallet = wallet;
            break;
          }
        }

        if (selectedWallet == null) {
          return const _DetailRow(
            label: 'Wallet',
            value: 'Unknown wallet',
            icon: Icons.account_balance_wallet_outlined,
          );
        }

        final walletType = switch (selectedWallet.type) {
          'cash' => 'Cash',
          'bank' => 'Bank Account',
          'e_wallet' => 'E-Wallet',
          _ => 'Other',
        };

        final archivedLabel = selectedWallet.isArchived ? ' • Archived' : '';

        return _DetailRow(
          label: 'Wallet',
          value: '${selectedWallet.name} • $walletType$archivedLabel',
          icon: Icons.account_balance_wallet_outlined,
        );
      },
    );
  }

  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Food & Drink':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Bills':
        return Icons.receipt_long_rounded;
      case 'Entertainment':
        return Icons.movie_rounded;
      case 'Health':
        return Icons.health_and_safety_rounded;
      case 'Education':
        return Icons.school_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  Color _categoryBackground(String category) =>
      AppTheme.categoryIconSurface(category);
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _DetailRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 19, color: AppTheme.muted),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),

              const SizedBox(height: 4),

              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
