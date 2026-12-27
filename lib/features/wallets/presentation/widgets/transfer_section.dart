import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/wallet_provider.dart';
import 'transfer_form_sheet.dart';

enum TransferDetailAction { edit, delete }

class TransferSection extends ConsumerWidget {
  final List<WalletBalance> walletBalances;

  const TransferSection({super.key, required this.walletBalances});

  String _formatRupiah(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'en_US').format(date);
  }

  Future<void> _openTransferForm(
    BuildContext context,
    List<WalletEntry> activeWallets, {
    TransferEntry? transfer,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TransferFormSheet(wallets: activeWallets, transfer: transfer);
      },
    );

    if (!context.mounted || result != true) return;

    PulseToast.show(
      context,
      transfer == null
          ? 'Transfer completed successfully.'
          : 'Transfer updated successfully.',
      title: transfer == null ? 'Transfer completed' : 'Transfer updated',
    );
  }

  Future<void> _openTransferDetails(
    BuildContext context,
    WidgetRef ref,
    TransferEntry transfer,
    Map<int, WalletEntry> walletMap,
    List<WalletEntry> activeWallets,
  ) async {
    final sourceWallet = walletMap[transfer.sourceWalletId];
    final destinationWallet = walletMap[transfer.destinationWalletId];

    final canEdit =
        activeWallets.any((wallet) => wallet.id == transfer.sourceWalletId) &&
        activeWallets.any(
          (wallet) => wallet.id == transfer.destinationWalletId,
        );

    final action = await showModalBottomSheet<TransferDetailAction>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) {
        return TransferDetailSheet(
          transfer: transfer,
          sourceWalletName: sourceWallet?.name ?? 'Unavailable wallet',
          destinationWalletName:
              destinationWallet?.name ?? 'Unavailable wallet',
          canEdit: canEdit,
        );
      },
    );

    if (!context.mounted) return;

    if (action == TransferDetailAction.edit && canEdit) {
      await _openTransferForm(context, activeWallets, transfer: transfer);
    } else if (action == TransferDetailAction.delete) {
      await _deleteTransfer(context, ref, transfer);
    }
  }

  Future<void> _deleteTransfer(
    BuildContext context,
    WidgetRef ref,
    TransferEntry transfer,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Transfer?'),
          content: const Text(
            'This transfer will be removed and the wallet balances '
            'will be recalculated.',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: AppTheme.expense),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (!context.mounted || confirmed != true) return;

    try {
      await ref.read(transferRepositoryProvider).deleteTransfer(transfer.id);

      if (!context.mounted) return;

      PulseToast.show(
        context,
        'Transfer deleted successfully.',
        title: 'Transfer deleted',
      );
    } catch (error) {
      if (!context.mounted) return;

      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Transfer action failed',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeWallets = walletBalances
        .where((item) => !item.wallet.isArchived)
        .map((item) => item.wallet)
        .toList();

    final walletMap = {
      for (final item in walletBalances) item.wallet.id: item.wallet,
    };

    final transfersAsync = ref.watch(transfersProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusPanel),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Transfers',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Move money between your wallets.',
                      style: TextStyle(fontSize: 11, color: AppTheme.muted),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: activeWallets.length < 2
                    ? null
                    : () => _openTransferForm(context, activeWallets),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: const Text('Transfer'),
                style: FilledButton.styleFrom(
                  backgroundColor: AppTheme.primarySurface,
                  foregroundColor: AppTheme.primary,
                  disabledBackgroundColor: AppTheme.line,
                  disabledForegroundColor: AppTheme.muted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  textStyle: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          if (activeWallets.length < 2) ...[
            const SizedBox(height: 12),
            const Text(
              'Add at least two active wallets to use transfers.',
              style: TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],

          const SizedBox(height: 20),

          const Divider(height: 1, color: AppTheme.line),

          const SizedBox(height: 16),

          Row(
            children: [
              const Expanded(
                child: Text(
                  'Recent Transfers',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),
              transfersAsync.when(
                data: (transfers) => Text(
                  '${transfers.length} total',
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
                loading: () => const SizedBox.shrink(),
                error: (_, _) => const SizedBox.shrink(),
              ),
            ],
          ),

          const SizedBox(height: 12),

          transfersAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            ),
            error: (error, stackTrace) => const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Unable to load transfers.',
                style: TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ),
            data: (transfers) {
              if (transfers.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 30,
                          color: AppTheme.chartMid,
                        ),
                        SizedBox(height: 8),
                        Text(
                          'No transfers yet.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.ink,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Your transfer history will appear here.',
                          style: TextStyle(fontSize: 11, color: AppTheme.muted),
                        ),
                      ],
                    ),
                  ),
                );
              }

              return Column(
                children: transfers.take(5).map((transfer) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: _TransferHistoryTile(
                      transfer: transfer,
                      sourceWalletName:
                          walletMap[transfer.sourceWalletId]?.name ??
                          'Unavailable wallet',
                      destinationWalletName:
                          walletMap[transfer.destinationWalletId]?.name ??
                          'Unavailable wallet',
                      amount: _formatRupiah(transfer.amount),
                      date: _formatDate(transfer.transferDate),
                      onTap: () => _openTransferDetails(
                        context,
                        ref,
                        transfer,
                        walletMap,
                        activeWallets,
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _TransferHistoryTile extends StatelessWidget {
  final TransferEntry transfer;
  final String sourceWalletName;
  final String destinationWalletName;
  final String amount;
  final String date;
  final VoidCallback onTap;

  const _TransferHistoryTile({
    required this.transfer,
    required this.sourceWalletName,
    required this.destinationWalletName,
    required this.amount,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.background,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Container(
                width: 39,
                height: 39,
                decoration: BoxDecoration(
                  color: AppTheme.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.swap_horiz_rounded,
                  color: AppTheme.primary,
                  size: 21,
                ),
              ),

              const SizedBox(width: 11),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$sourceWalletName → $destinationWalletName',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      date,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    amount,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Transfer',
                    style: TextStyle(fontSize: 11, color: AppTheme.primary),
                  ),
                ],
              ),

              const SizedBox(width: 4),

              const Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: AppTheme.muted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TransferDetailSheet extends StatelessWidget {
  final TransferEntry transfer;
  final String sourceWalletName;
  final String destinationWalletName;
  final bool canEdit;

  const TransferDetailSheet({
    super.key,
    required this.transfer,
    required this.sourceWalletName,
    required this.destinationWalletName,
    required this.canEdit,
  });

  String _formatRupiah(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'en_US').format(date);
  }

  Widget _walletRow({
    required String label,
    required String walletName,
    required IconData icon,
  }) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.primarySurface,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: AppTheme.primary, size: 21),
        ),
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
                walletName,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.ink,
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppTheme.line,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Transfer Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),

              const SizedBox(height: 22),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: AppTheme.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transfer amount',
                      style: TextStyle(fontSize: 11, color: AppTheme.muted),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _formatRupiah(transfer.amount),
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              _walletRow(
                label: 'From wallet',
                walletName: sourceWalletName,
                icon: Icons.north_east_rounded,
              ),

              const Padding(
                padding: EdgeInsets.only(left: 20, top: 10, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.south_rounded,
                    size: 20,
                    color: AppTheme.primary,
                  ),
                ),
              ),

              _walletRow(
                label: 'To wallet',
                walletName: destinationWalletName,
                icon: Icons.south_west_rounded,
              ),

              const SizedBox(height: 20),

              const Divider(color: AppTheme.chartGrid),

              const SizedBox(height: 13),

              Row(
                children: [
                  const Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: AppTheme.muted,
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'Transfer Date',
                      style: TextStyle(fontSize: 11, color: AppTheme.muted),
                    ),
                  ),
                  Text(
                    _formatDate(transfer.transferDate),
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
                    ),
                  ),
                ],
              ),

              if (transfer.note != null &&
                  transfer.note!.trim().isNotEmpty) ...[
                const SizedBox(height: 15),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.notes_rounded,
                      size: 17,
                      color: AppTheme.muted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        transfer.note!,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],

              if (!canEdit) ...[
                const SizedBox(height: 14),
                const Text(
                  'This transfer cannot be edited because one of its wallets is archived.',
                  style: TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
              ],

              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(TransferDetailAction.delete);
                      },
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: const Text('Delete'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.expense,
                        side: const BorderSide(color: AppTheme.expenseSurface),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: canEdit
                          ? () {
                              Navigator.of(
                                context,
                              ).pop(TransferDetailAction.edit);
                            }
                          : null,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: const Text('Edit'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primarySurface,
                        foregroundColor: AppTheme.primary,
                        disabledBackgroundColor: AppTheme.line,
                        disabledForegroundColor: AppTheme.muted,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                        shadowColor: AppTheme.shadowDark.withValues(
                          alpha: 0.42,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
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
}
