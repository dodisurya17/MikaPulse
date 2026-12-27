import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/mika_avatar.dart';
import '../../../../core/database/app_database.dart';
import '../../data/wallet_provider.dart';
import '../widgets/wallet_form_sheet.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../widgets/transfer_section.dart';

class WalletsPage extends ConsumerWidget {
  const WalletsPage({super.key});

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String _formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
  }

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

    PulseToast.show(
      context,
      wallet == null
          ? 'Wallet created successfully.'
          : 'Wallet updated successfully.',
      title: wallet == null ? 'Wallet created' : 'Wallet updated',
    );
  }

  Future<void> _archiveWallet(
    BuildContext context,
    WidgetRef ref,
    WalletEntry wallet,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Archive Wallet?'),
          content: Text(
            'Archive "${wallet.name}"? '
            'Its transactions and balance will remain recorded.',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.expense),
              child: const Text('Archive'),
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
        'Wallet archived successfully.',
        title: 'Wallet archived',
      );
    } catch (error) {
      if (!context.mounted) return;

      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Wallet action failed',
      );
    }
  }

  Future<void> _restoreWallet(
    BuildContext context,
    WidgetRef ref,
    WalletEntry wallet,
  ) async {
    try {
      await ref
          .read(walletRepositoryProvider)
          .setArchived(id: wallet.id, archived: false);

      if (!context.mounted) return;

      PulseToast.show(
        context,
        'Wallet restored successfully.',
        title: 'Wallet restored',
      );
    } catch (error) {
      if (!context.mounted) return;

      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Wallet action failed',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final balancesAsync = ref.watch(walletBalancesProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: balancesAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  debugPrint('Wallet loading error: $error');

                  return const Center(child: Text('Unable to load wallets.'));
                },
                data: (walletBalances) {
                  return _buildContent(context, ref, walletBalances);
                },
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

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('My Wallets', style: AppTheme.pageTitleStyle),
                SizedBox(height: 5),
                Text(
                  'Manage your money across accounts.',
                  style: TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: AppTheme.raisedDecoration(radius: 15),
            child: const MikaAvatar(
              expression: MikaExpression.confident,
              width: 42,
              height: 42,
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
  ) {
    final activeWallets = walletBalances
        .where((item) => !item.wallet.isArchived)
        .toList();

    final archivedWallets = walletBalances
        .where((item) => item.wallet.isArchived)
        .toList();

    // Saldo wallet arsip tetap dihitung dalam total saldo.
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
        ),

        const SizedBox(height: 18),

        TransferSection(walletBalances: walletBalances),

        const SizedBox(height: 26),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Active Wallets',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
            ),
            Text(
              '${activeWallets.length} wallets',
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (activeWallets.isEmpty)
          _buildEmptyState(context, ref)
        else
          ...activeWallets.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildWalletCard(context, ref, item),
            ),
          ),

        if (archivedWallets.isNotEmpty) ...[
          const SizedBox(height: 20),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Archived Wallets',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              Text(
                '${archivedWallets.length} wallets',
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...archivedWallets.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildWalletCard(context, ref, item),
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
          const Text(
            'Total balance',
            style: TextStyle(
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
              _formatRupiah(totalBalance),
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
                  label: 'Active Wallets',
                  value: activeCount.toString(),
                ),
              ),
              Expanded(
                child: _OverviewValue(
                  label: 'Archived',
                  value: archivedCount.toString(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          const Text(
            'Includes balances from archived wallets.',
            style: TextStyle(fontSize: 10, color: AppTheme.heroMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(
    BuildContext context,
    WidgetRef ref,
    WalletBalance item,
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
                        child: const Text(
                          'Archived',
                          style: TextStyle(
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
                  _walletLabel(wallet.type),
                  style: const TextStyle(fontSize: 10, color: AppTheme.muted),
                ),
                const SizedBox(height: 7),
                Text(
                  _formatRupiah(item.balance),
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
                const PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Edit'),
                    ],
                  ),
                ),
              if (!archived)
                const PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(Icons.archive_outlined, size: 18, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Archive'),
                    ],
                  ),
                ),
              if (archived)
                const PopupMenuItem(
                  value: 'restore',
                  child: Row(
                    children: [
                      Icon(
                        Icons.unarchive_outlined,
                        size: 18,
                        color: AppTheme.primary,
                      ),
                      SizedBox(width: 10),
                      Text('Restore'),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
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
          const Text(
            'No active wallets',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Add a wallet to start managing your money.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _openWalletForm(context, ref),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Wallet'),
          ),
        ],
      ),
    );
  }

  String _walletLabel(String type) {
    switch (type) {
      case 'cash':
        return 'Cash';
      case 'bank':
        return 'Bank Account';
      case 'e_wallet':
        return 'E-Wallet';
      default:
        return 'Other';
    }
  }

  IconData _walletIcon(String type) {
    switch (type) {
      case 'cash':
        return Icons.payments_outlined;
      case 'bank':
        return Icons.account_balance_outlined;
      case 'e_wallet':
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
