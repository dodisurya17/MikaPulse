import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/mika_avatar.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../core/database/app_database.dart';
import '../../data/wallet_provider.dart';
import '../widgets/wallet_form_sheet.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../widgets/transfer_section.dart';

class WalletsPage extends ConsumerWidget {
  const WalletsPage({super.key});

  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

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
              style: TextButton.styleFrom(
                foregroundColor: dialogContext.pulseTheme.expense,
              ),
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
    final tokens = context.pulseTheme;
    final balancesAsync = ref.watch(walletBalancesProvider);

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: balancesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          debugPrint('Wallet loading error: $error');

          return const Center(child: Text('Unable to load wallets.'));
        },
        data: (walletBalances) {
          return _buildContent(context, ref, walletBalances, tokens, topInset);
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openWalletForm(context, ref),
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, PulseThemeTokens tokens) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('My Wallets', style: tokens.pageTitleStyle),
              const SizedBox(height: 5),
              Text(
                'Manage your money across accounts.',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: tokens.raisedDecoration(radius: 15),
          child: const MikaAvatar(
            expression: MikaExpression.confident,
            width: 42,
            height: 42,
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    BuildContext context,
    WidgetRef ref,
    List<WalletBalance> walletBalances,
    PulseThemeTokens tokens,
    double topInset,
  ) {
    final activeWallets = walletBalances
        .where((item) => !item.wallet.isArchived)
        .toList();

    final archivedWallets = walletBalances
        .where((item) => item.wallet.isArchived)
        .toList();

    final totalBalance = walletBalances.fold<int>(
      0,
      (total, item) => total + item.balance,
    );

    return PulseRefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () => ref
          .read(pulseRefreshCoordinatorProvider)
          .refresh(PulseRefreshScope.wallets),
      child: ListView(
        key: const PageStorageKey<String>('wallets-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, topInset + 22, 20, 100),
        children: [
          _buildHeader(context, tokens),
          const SizedBox(height: 18),
          _buildOverviewCard(
            totalBalance: totalBalance,
            activeCount: activeWallets.length,
            archivedCount: archivedWallets.length,
            tokens: tokens,
          ),

          const SizedBox(height: 18),

          TransferSection(walletBalances: walletBalances),

          const SizedBox(height: 26),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Active Wallets',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
              ),
              Text(
                '${activeWallets.length} wallets',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (activeWallets.isEmpty)
            _buildEmptyState(context, ref, tokens)
          else
            ...activeWallets.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildWalletCard(context, ref, item, tokens),
              ),
            ),

          if (archivedWallets.isNotEmpty) ...[
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Archived Wallets',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: tokens.ink,
                    ),
                  ),
                ),
                Text(
                  '${archivedWallets.length} wallets',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
            const SizedBox(height: 14),
            ...archivedWallets.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildWalletCard(context, ref, item, tokens),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOverviewCard({
    required int totalBalance,
    required int activeCount,
    required int archivedCount,
    required PulseThemeTokens tokens,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total balance',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tokens.heroMuted,
            ),
          ),
          const SizedBox(height: 9),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatRupiah(totalBalance),
              style: TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.w500,
                color: tokens.heroText,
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
          Text(
            'Includes balances from archived wallets.',
            style: TextStyle(fontSize: 10, color: tokens.heroMuted),
          ),
        ],
      ),
    );
  }

  Widget _buildWalletCard(
    BuildContext context,
    WidgetRef ref,
    WalletBalance item,
    PulseThemeTokens tokens,
  ) {
    final wallet = item.wallet;
    final archived = wallet.isArchived;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          Container(
            width: 47,
            height: 47,
            decoration: tokens.raisedDecoration(
              radius: 15,
              color: _walletBackground(wallet.type, tokens),
              depth: 0.42,
            ),
            child: Icon(
              _walletIcon(wallet.type),
              color: _walletColor(wallet.type, tokens),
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
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    if (wallet.isSavingsWallet) ...[
                      const SizedBox(width: 7),
                      Container(
                        key: ValueKey('wallet-savings-badge-${wallet.id}'),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.incomeSurface,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'Savings Wallet',
                          style: TextStyle(
                            fontSize: 9.5,
                            color: tokens.income,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                    if (archived) ...[
                      const SizedBox(width: 7),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.background,
                          borderRadius: BorderRadius.circular(7),
                        ),
                        child: Text(
                          'Archived',
                          style: TextStyle(
                            fontSize: 9,
                            color: tokens.muted,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  '${_walletLabel(wallet.type)} · '
                  '${wallet.isSavingsWallet ? 'Savings Wallet' : 'Ordinary Wallet'}',
                  style: TextStyle(fontSize: 10, color: tokens.muted),
                ),
                const SizedBox(height: 7),
                Text(
                  _formatRupiah(item.balance),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: item.balance < 0 ? tokens.expense : tokens.ink,
                  ),
                ),
              ],
            ),
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert_rounded, color: tokens.muted),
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
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      Icon(
                        Icons.archive_outlined,
                        size: 18,
                        color: tokens.expense,
                      ),
                      const SizedBox(width: 10),
                      const Text('Archive'),
                    ],
                  ),
                ),
              if (archived)
                PopupMenuItem(
                  value: 'restore',
                  child: Row(
                    children: [
                      Icon(
                        Icons.unarchive_outlined,
                        size: 18,
                        color: tokens.primaryText,
                      ),
                      const SizedBox(width: 10),
                      const Text('Restore'),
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
    PulseThemeTokens tokens,
  ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: tokens.primarySurface,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: tokens.primaryText,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'No active wallets',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Add a wallet to start managing your money.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: tokens.muted),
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

  Color _walletColor(String type, PulseThemeTokens tokens) {
    switch (type) {
      case 'cash':
        return tokens.income;
      case 'bank':
        return tokens.categoryIconColor('transport');
      case 'e_wallet':
        return tokens.categoryIconColor('shopping');
      default:
        return tokens.primaryText;
    }
  }

  Color _walletBackground(String type, PulseThemeTokens tokens) {
    switch (type) {
      case 'cash':
        return tokens.incomeSurface;
      case 'bank':
        return tokens.categoryIconSurface('transport');
      case 'e_wallet':
        return tokens.categoryIconSurface('shopping');
      default:
        return tokens.primarySurface;
    }
  }
}

class _OverviewValue extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: tokens.heroMuted)),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: tokens.heroText,
          ),
        ),
      ],
    );
  }
}
