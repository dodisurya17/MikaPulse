import 'package:intl/intl.dart';

/// Shared currency and byte-size formatting utilities to avoid repeated
/// formatter allocations inside widget `build()` methods.
class PulseFormatter {
  PulseFormatter._();

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static String rupiah(int amount) => _rupiahFormatter.format(amount);

  static String compactBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
