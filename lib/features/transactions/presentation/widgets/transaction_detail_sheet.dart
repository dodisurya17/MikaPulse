import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/transaction_provider.dart';

class TransactionDetailSheet extends ConsumerWidget {
  final TransactionEntry transaction;

  const TransactionDetailSheet({super.key, required this.transaction});

  static final DateFormat _timeFormatter = DateFormat('HH:mm');

  String _resolveTitle(AppStrings strings) {
    final note = transaction.note?.trim();
    return note != null && note.isNotEmpty
        ? note
        : strings.categoryLabel(transaction.title);
  }

  Future<void> _deleteTransaction(BuildContext context, WidgetRef ref) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          icon: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: context.pulseTheme.expenseSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.delete_outline_rounded,
              size: 30,
              color: context.pulseTheme.expense,
            ),
          ),
          iconPadding: const EdgeInsets.only(top: 20, bottom: 4),
          title: Text(
            strings.deleteTransactionQuestion,
            textAlign: TextAlign.center,
          ),
          content: Text(
            strings.deleteTransactionConfirmBody,
            textAlign: TextAlign.center,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: context.pulseTheme.expense,
              ),
              child: Text(strings.delete),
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
        strings.transactionDeleteFailedMsg,
        isError: true,
        title: strings.transactionDeleteFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final isIncome = transaction.type == 'income';
    final walletsAsync = ref.watch(walletsProvider);

    final primaryColor = isIncome
        ? context.pulseTheme.income
        : context.pulseTheme.expense;
    final transactionIconColor = isIncome
        ? context.pulseTheme.income
        : AppTheme.categoryIconColor(transaction.category);
    final transactionIcon = isIncome
        ? Icons.arrow_downward_rounded
        : _categoryIcon(transaction.category);
    final iconBackground = isIncome
        ? context.pulseTheme.incomeSurface
        : AppTheme.categoryIconSurface(transaction.category);

    return Container(
      decoration: BoxDecoration(
        color: context.pulseTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 5,
                  decoration: BoxDecoration(
                    color: context.pulseTheme.line,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      strings.transactionDetail,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: 25,
                  horizontal: 18,
                ),
                decoration: context.pulseTheme.raisedDecoration(radius: 22),
                child: Column(
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: context.pulseTheme.raisedDecoration(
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
                      _resolveTitle(strings),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      FinanceFormatter.signedRupiah(
                        transaction.amount,
                        isIncome: isIncome,
                      ),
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
                        isIncome ? strings.income : strings.expense,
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
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: context.pulseTheme.raisedDecoration(radius: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.isId ? 'Informasi' : 'Information',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _DetailRow(
                      label: strings.category,
                      value: strings.categoryLabel(transaction.category),
                      icon: Icons.category_outlined,
                    ),
                    Divider(height: 25, color: context.pulseTheme.line),
                    _buildWalletRow(walletsAsync, strings),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        height: 1,
                        thickness: 1,
                        color: context.pulseTheme.line,
                      ),
                    ),
                    _DetailRow(
                      label: strings.date,
                      value: DateFormat(
                        'dd MMMM yyyy',
                        strings.intlLocale,
                      ).format(transaction.transactionDate),
                      icon: Icons.calendar_today_outlined,
                    ),
                    Divider(height: 25, color: context.pulseTheme.line),
                    _DetailRow(
                      label: strings.isId ? 'Waktu' : 'Time',
                      value: _timeFormatter.format(transaction.transactionDate),
                      icon: Icons.access_time_rounded,
                    ),
                    if (transaction.note != null &&
                        transaction.note!.trim().isNotEmpty) ...[
                      Divider(height: 25, color: context.pulseTheme.line),
                      _DetailRow(
                        label: strings.note,
                        value: transaction.note!.trim(),
                        icon: Icons.notes_rounded,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(context, 'edit'),
                      icon: const Icon(Icons.edit_rounded),
                      label: Text(strings.edit),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.pulseTheme.primaryText,
                        side: BorderSide(color: context.pulseTheme.primaryText),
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
                      onPressed: () => _deleteTransaction(context, ref),
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(strings.delete),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.pulseTheme.expenseSurface,
                        foregroundColor: context.pulseTheme.expense,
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

  Widget _buildWalletRow(
    AsyncValue<List<WalletEntry>> walletsAsync,
    AppStrings strings,
  ) {
    if (transaction.walletId == null) {
      return _DetailRow(
        label: strings.wallet,
        value: strings.unassigned,
        icon: Icons.account_balance_wallet_outlined,
      );
    }

    return walletsAsync.when(
      loading: () => _DetailRow(
        label: strings.wallet,
        value: strings.isId ? 'Memuat dompet...' : 'Loading wallet...',
        icon: Icons.account_balance_wallet_outlined,
      ),
      error: (error, stackTrace) => _DetailRow(
        label: strings.wallet,
        value: strings.unableToLoadWallets,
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
          return _DetailRow(
            label: strings.wallet,
            value: strings.unknownWallet,
            icon: Icons.account_balance_wallet_outlined,
          );
        }

        final walletType = strings.walletTypeLabel(selectedWallet.type);
        final archivedLabel = selectedWallet.isArchived
            ? (strings.isId ? ' • Diarsipkan' : ' • Archived')
            : '';

        return _DetailRow(
          label: strings.wallet,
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
        Icon(icon, size: 19, color: context.pulseTheme.muted),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: context.pulseTheme.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
