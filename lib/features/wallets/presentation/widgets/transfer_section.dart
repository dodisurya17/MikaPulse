import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/wallet_provider.dart';
import 'transfer_form_sheet.dart';

enum TransferDetailAction { edit, delete }

class TransferSection extends ConsumerWidget {
  final List<WalletBalance> walletBalances;

  const TransferSection({super.key, required this.walletBalances});

  Future<void> _openTransferForm(
    BuildContext context,
    WidgetRef ref,
    List<WalletEntry> activeWallets, {
    TransferEntry? transfer,
  }) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          TransferFormSheet(wallets: activeWallets, transfer: transfer),
    );

    if (!context.mounted || result != true) return;
    final strings = ref.read(appStringsProvider);

    PulseToast.show(
      context,
      strings.transferSuccessMsg,
      title: strings.transferSuccessTitle,
    );
  }

  Future<void> _openTransferDetails(
    BuildContext context,
    WidgetRef ref,
    TransferEntry transfer,
    Map<int, WalletEntry> walletMap,
    List<WalletEntry> activeWallets,
    AppStrings strings,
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
      builder: (_) => TransferDetailSheet(
        transfer: transfer,
        sourceWalletName: sourceWallet?.name ?? strings.unknownWallet,
        destinationWalletName: destinationWallet?.name ?? strings.unknownWallet,
        canEdit: canEdit,
        strings: strings,
      ),
    );

    if (!context.mounted) return;

    if (action == TransferDetailAction.edit && canEdit) {
      await _openTransferForm(context, ref, activeWallets, transfer: transfer);
    } else if (action == TransferDetailAction.delete) {
      await _deleteTransfer(context, ref, transfer);
    }
  }

  Future<void> _deleteTransfer(
    BuildContext context,
    WidgetRef ref,
    TransferEntry transfer,
  ) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.isId ? 'Hapus Transfer?' : 'Delete Transfer?'),
          content: Text(
            strings.isId
                ? 'Transfer ini akan dihapus dan saldo dompet akan dihitung ulang.'
                : 'This transfer will be removed and the wallet balances will be recalculated.',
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

    if (!context.mounted || confirmed != true) return;

    try {
      await ref.read(transferRepositoryProvider).deleteTransfer(transfer.id);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        strings.transferDeletedMsg,
        title: strings.transferDeletedTitle,
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.actionFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final activeWallets = walletBalances
        .where((item) => !item.wallet.isArchived)
        .map((item) => item.wallet)
        .toList(growable: false);

    final walletMap = {
      for (final item in walletBalances) item.wallet.id: item.wallet,
    };

    final transfersAsync = ref.watch(transfersProvider);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: context.pulseTheme.raisedDecoration(
        radius: AppTheme.radiusPanel,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.transfers,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.isId
                          ? 'Pindahkan saldo antar dompet Anda.'
                          : 'Move money between your wallets.',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.pulseTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton.icon(
                onPressed: activeWallets.length < 2
                    ? null
                    : () => _openTransferForm(context, ref, activeWallets),
                icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                label: Text(strings.isId ? 'Transfer' : 'Transfer'),
                style: FilledButton.styleFrom(
                  backgroundColor: context.pulseTheme.primarySurface,
                  foregroundColor: context.pulseTheme.primaryText,
                  disabledBackgroundColor: context.pulseTheme.line,
                  disabledForegroundColor: context.pulseTheme.muted,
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
            Text(
              strings.isId
                  ? 'Tambahkan minimal dua dompet aktif untuk melakukan transfer.'
                  : 'Add at least two active wallets to use transfers.',
              style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
            ),
          ],
          const SizedBox(height: 20),
          Divider(height: 1, color: context.pulseTheme.line),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.isId ? 'Transfer Terbaru' : 'Recent Transfers',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
              ),
              transfersAsync.when(
                data: (transfers) => Text(
                  '${transfers.length} total',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.pulseTheme.muted,
                  ),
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
            error: (error, stackTrace) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                strings.isId
                    ? 'Tidak dapat memuat transfer.'
                    : 'Unable to load transfers.',
                style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
              ),
            ),
            data: (transfers) {
              if (transfers.isEmpty) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.swap_horiz_rounded,
                          size: 30,
                          color: context.pulseTheme.chartMid,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          strings.isId
                              ? 'Belum ada transfer.'
                              : 'No transfers yet.',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: context.pulseTheme.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          strings.isId
                              ? 'Riwayat transfer Anda akan muncul di sini.'
                              : 'Your transfer history will appear here.',
                          style: TextStyle(
                            fontSize: 11,
                            color: context.pulseTheme.muted,
                          ),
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
                      sourceWalletName:
                          walletMap[transfer.sourceWalletId]?.name ??
                          strings.unknownWallet,
                      destinationWalletName:
                          walletMap[transfer.destinationWalletId]?.name ??
                          strings.unknownWallet,
                      amount: FinanceFormatter.rupiah(transfer.amount),
                      date: strings.formatShortDate(transfer.transferDate),
                      onTap: () => _openTransferDetails(
                        context,
                        ref,
                        transfer,
                        walletMap,
                        activeWallets,
                        strings,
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
  final String sourceWalletName;
  final String destinationWalletName;
  final String amount;
  final String date;
  final VoidCallback onTap;

  const _TransferHistoryTile({
    required this.sourceWalletName,
    required this.destinationWalletName,
    required this.amount,
    required this.date,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.pulseTheme.background,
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
                  color: context.pulseTheme.primarySurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.swap_horiz_rounded,
                  color: context.pulseTheme.primaryText,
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
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      date,
                      style: TextStyle(
                        fontSize: 10,
                        color: context.pulseTheme.muted,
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
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.pulseTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Transfer',
                    style: TextStyle(
                      fontSize: 11,
                      color: context.pulseTheme.primaryText,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.chevron_right_rounded,
                size: 18,
                color: context.pulseTheme.muted,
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
  final AppStrings strings;

  const TransferDetailSheet({
    super.key,
    required this.transfer,
    required this.sourceWalletName,
    required this.destinationWalletName,
    required this.canEdit,
    required this.strings,
  });

  Widget _walletRow({
    required BuildContext context,
    required String label,
    required String walletName,
    required IconData icon,
  }) {
    final tokens = context.pulseTheme;
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: tokens.primarySurface,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(icon, color: tokens.primaryText, size: 21),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: tokens.muted)),
              const SizedBox(height: 4),
              Text(
                walletName,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: tokens.ink,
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
      decoration: BoxDecoration(
        color: context.pulseTheme.background,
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
                    color: context.pulseTheme.line,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  strings.isId ? 'Detail Transfer' : 'Transfer Details',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.pulseTheme.surface,
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  border: Border.all(color: context.pulseTheme.line),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.isId ? 'Nominal transfer' : 'Transfer amount',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.pulseTheme.muted,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      FinanceFormatter.rupiah(transfer.amount),
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              _walletRow(
                context: context,
                label: strings.sourceWallet,
                walletName: sourceWalletName,
                icon: Icons.north_east_rounded,
              ),
              Padding(
                padding: EdgeInsets.only(left: 20, top: 10, bottom: 10),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Icon(
                    Icons.south_rounded,
                    size: 20,
                    color: context.pulseTheme.primaryText,
                  ),
                ),
              ),
              _walletRow(
                context: context,
                label: strings.destinationWallet,
                walletName: destinationWalletName,
                icon: Icons.south_west_rounded,
              ),
              const SizedBox(height: 20),
              Divider(color: context.pulseTheme.chartGrid),
              const SizedBox(height: 13),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 17,
                    color: context.pulseTheme.muted,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      strings.isId ? 'Tanggal Transfer' : 'Transfer Date',
                      style: TextStyle(
                        fontSize: 11,
                        color: context.pulseTheme.muted,
                      ),
                    ),
                  ),
                  Text(
                    strings.formatShortDate(transfer.transferDate),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: context.pulseTheme.ink,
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
                    Icon(
                      Icons.notes_rounded,
                      size: 17,
                      color: context.pulseTheme.muted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        transfer.note!,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.pulseTheme.ink,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
              if (!canEdit) ...[
                const SizedBox(height: 14),
                Text(
                  strings.isId
                      ? 'Transfer ini tidak dapat diubah karena salah satu dompetnya diarsipkan.'
                      : 'This transfer cannot be edited because one of its wallets is archived.',
                  style: TextStyle(
                    fontSize: 11,
                    color: context.pulseTheme.muted,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(TransferDetailAction.delete),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(strings.delete),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.pulseTheme.expense,
                        side: BorderSide(
                          color: context.pulseTheme.expenseSurface,
                        ),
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
                          ? () => Navigator.of(
                              context,
                            ).pop(TransferDetailAction.edit)
                          : null,
                      icon: const Icon(Icons.edit_outlined, size: 18),
                      label: Text(strings.edit),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.pulseTheme.primarySurface,
                        foregroundColor: context.pulseTheme.primaryText,
                        disabledBackgroundColor: context.pulseTheme.line,
                        disabledForegroundColor: context.pulseTheme.muted,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        elevation: 2,
                        shadowColor: context.pulseTheme.shadowDark.withValues(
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
