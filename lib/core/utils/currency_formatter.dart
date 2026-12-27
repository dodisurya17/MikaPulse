import 'package:intl/intl.dart';

/// Shared currency and date formatting utilities.
///
/// Reuses static formatter instances to avoid repeated allocations inside
/// `build()` methods and list item builders.
class FinanceFormatter {
  FinanceFormatter._();

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(int amount) => _rupiahFormatter.format(amount);

  static String signedRupiah(int amount, {required bool isIncome}) {
    return '${isIncome ? '+' : '-'} ${_rupiahFormatter.format(amount)}';
  }

  static String percentage(double? value) {
    if (value == null) return 'N/A';
    return '${value.toStringAsFixed(1)}%';
  }

  static String compactBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
