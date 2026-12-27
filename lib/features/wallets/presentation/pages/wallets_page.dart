import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/wallet_provider.dart';
import '../widgets/transfer_section.dart';
import '../widgets/wallet_form_sheet.dart';

class WalletsPage extends ConsumerWidget {
  const WalletsPage({super.key});

  Future<void> _openWalletForm(
    BuildContext context,
    WidgetRef ref, {
    WalletBalance? walletBalance,
  }) async {
    final wallet = walletBalance?.wallet;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WalletFormSheet(
        wallet: wallet,
        currentBalance: walletBalance?.balance,
      ),
    );

    if (!context.mounted || result != true) return;
    final strings = ref.read(appStringsProvider);

    PulseToast.show(
      context,
      wallet == null ? strings.walletCreatedMsg : strings.walletUpdatedMsg,
      title: wallet == null
          ? strings.walletCreatedTitle
          : strings.walletUpdatedTitle,
    );
  }

  Future<void> _archiveWallet(
    BuildContext context,
    WidgetRef ref,
    WalletEntry wallet,
  ) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.archiveWalletQuestion),
          content: Text(strings.archiveWalletConfirm(wallet.name)),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.expense),
              child: Text(strings.archive),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    try {
      await ref
          .read(walletRepositoryProvider)
          .setArchived(id: wallet.id, archived: true);

      if (!context.mounted) return;
      PulseToast.show(
        context,
        strings.walletArchivedMsg,
        title: strings.walletArchivedTitle,
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.walletActionFailedTitle,
      );
    }
  }

  Future<void> _restoreWallet(
    BuildContext context,
    WidgetRef ref,
    WalletEntry wallet,
  ) async {
    final strings = ref.read(appStringsProvider);
    try {
      await ref
          .read(walletRepositoryProvider)
          .setArchived(id: wallet.id, archived: false);

      if (!context.mounted) return;
      PulseToast.show(
        context,
        strings.walletRestoredMsg,
        title: strings.walletRestoredTitle,
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.walletActionFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final balancesAsync = ref.watch(walletBalancesProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, strings),
            Expanded(
              child: balancesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  debugPrint('Wallet loading error: $error');
                  return Center(child: Text(strings.unableToLoadWallets));
                },
                data: (walletBalances) =>
                    _buildContent(context, ref, walletBalances, strings),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openWalletForm(context, ref),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppStrings strings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          if (Navigator.of(context).canPop()) ...[
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: const Icon(Icons.arrow_back_rounded, color: AppTheme.ink),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.myWallets, style: AppTheme.pageTitleStyle),
                const SizedBox(height: 5),
                Text(
                  strings.myWalletsSubtitle,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: AppTheme.raisedDecoration(
              radius: 15,
              color: AppTheme.primarySurface,
              depth: 0.5,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppTheme.primary,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<WalletBalance> walletBalances,
    AppStrings strings,
  ) {
    final activeWallets = walletBalances
        .where((item) => !item.wallet.isArchived)
        .toList(growable: false);
    final archivedWallets = walletBalances
        .where((item) => item.wallet.isArchived)
        .toList(growable: false);

    final totalBalance = walletBalances.fold<int>(
      0,
      (total, item) => total + item.balance,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      children: [
        _buildOverviewCard(
          totalBalance: totalBalance,
          activeCount: activeWallets.length,
          archivedCount: archivedWallets.length,
          strings: strings,
        ),
        const SizedBox(height: 18),
        TransferSection(walletBalances: walletBalances),
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: Text(
                strings.activeWallets,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
            ),
            Text(
              strings.walletsCount(activeWallets.length),
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (activeWallets.isEmpty)
          _buildEmptyState(context, ref, strings)
        else
          ...activeWallets.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildWalletCard(context, ref, item, strings),
            ),
          ),
        if (archivedWallets.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.archivedWallets,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              Text(
                strings.walletsCount(archivedWallets.length),
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...archivedWallets.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildWalletCard(context, ref, item, strings),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOverviewCard({
    required int totalBalance,
    required int activeCount,
    required int archivedCount,
    required AppStrings strings,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: AppTheme.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.totalBalance,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.heroMuted,
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              FinanceFormatter.rupiah(totalBalance),
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w500,
                color: AppTheme.heroText,
              ),
            ),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: _OverviewValue(
                  label: strings.activeWallets,
                  value: activeCount.toString(),
                ),
              ),
              Expanded(
                child: _OverviewValue(
                  label: strings.isId ? 'Diarsipkan' : 'Archived',
                  value: archivedCount.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Text(
            strings.isId
                ? 'Termasuk saldo dari dompet yang diarsipkan.'
                : 'Includes balances from archived wallets.',
            style: const TextStyle(fontSize: 10, color: AppTheme.heroMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(
    BuildContext context,
    WidgetRef ref,
    WalletBalance item,
    AppStrings strings,
  ) {
    final wallet = item.wallet;
    final archived = wallet.isArchived;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: AppTheme.raisedDecoration(
              radius: 15,
              color: _walletBackground(wallet.type),
              depth: 0.42,
            ),
            child: Icon(
              _walletIcon(wallet.type),
              color: _walletColor(wallet.type),
              size: 23,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        wallet.name,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                    if (archived) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.background,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          strings.isId ? 'Arsip' : 'Archived',
                          style: const TextStyle(
                            fontSize: 9,
                            color: AppTheme.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  strings.walletTypeLabel(wallet.type),
                  style: const TextStyle(fontSize: 10, color: AppTheme.muted),
                ),
                const SizedBox(height: 7),
                Text(
                  FinanceFormatter.rupiah(item.balance),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: item.balance < 0 ? AppTheme.expense : AppTheme.ink,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded, color: AppTheme.muted),
            onSelected: (value) {
              if (value == 'edit') {
                _openWalletForm(context, ref, walletBalance: item);
              } else if (value == 'archive') {
                _archiveWallet(context, ref, wallet);
              } else if (value == 'restore') {
                _restoreWallet(context, ref, wallet);
              }
            },
            itemBuilder: (context) => [
              if (!archived)
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 18),
                      const SizedBox(width: 10),
                      Text(strings.edit),
                    ],
                  ),
                ),
              if (!archived)
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.archive_outlined,
                        size: 18,
                        color: AppTheme.expense,
                      ),
                      const SizedBox(width: 10),
                      Text(strings.archive),
                    ],
                  ),
                ),
              if (archived)
                PopupMenuItem(
                  value: 'restore',
                  child: Row(
                    children: [
                      const Icon(
                        Icons.unarchive_outlined,
                        size: 18,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 10),
                      Text(strings.restore),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(
    BuildContext context,
    WidgetRef ref,
    AppStrings strings,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppTheme.primary,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings.isId ? 'Belum ada dompet aktif' : 'No active wallets',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            strings.isId
                ? 'Tambahkan dompet untuk mulai mengelola uang Anda.'
                : 'Add a wallet to start managing your money.',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _openWalletForm(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: Text(strings.addWallet),
          ),
        ],
      ),
    );
  }

  IconData _walletIcon(String type) {
    switch (type) {
      case 'cash':
        return Icons.payments_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      case 'e_wallet':
      case 'ewallet':
        return Icons.phone_android_rounded;
      default:
        return Icons.wallet_outlined;
    }
  }

  Color _walletColor(String type) {
    switch (type) {
      case 'cash':
        return AppTheme.income;
      case 'bank':
        return AppTheme.transportCategory;
      case 'e_wallet':
      case 'ewallet':
        return AppTheme.shoppingCategory;
      default:
        return AppTheme.primary;
    }
  }

  Color _walletBackground(String type) {
    switch (type) {
      case 'cash':
        return AppTheme.incomeSurface;
      case 'bank':
        return AppTheme.transportCategorySurface;
      case 'e_wallet':
      case 'ewallet':
        return AppTheme.shoppingCategorySurface;
      default:
        return AppTheme.primarySurface;
    }
  }
}

class _OverviewValue extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.heroMuted),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: AppTheme.heroText,
          ),
        ),
      ],
    );
  }
}
