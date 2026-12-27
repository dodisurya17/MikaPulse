import 'package:intl/intl.dart';

/// Shared currency, percentage, and byte-size formatting utilities used as a
/// single source of truth across Dashboard, Insights, Budgets, Wallets, and Activity.
class PulseFormatter {
  PulseFormatter._();

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  static final NumberFormat _percentNumberFormatter = NumberFormat(
    '#,##0.0',
    'en_US',
  );

  /// Formats Indonesian Rupiah cleanly, keeping negative signs before `Rp `
  /// (e.g. `Rp 1.500.000`, `-Rp 50.000`).
  static String rupiah(int amount) {
    if (amount < 0) {
      return '-${_rupiahFormatter.format(amount.abs())}';
    }
    return _rupiahFormatter.format(amount);
  }

  /// Formats a transaction amount with explicit `+` or `-` prefix.
  static String signedRupiah(int amount, {required bool isIncome}) {
    final formatted = _rupiahFormatter.format(amount.abs());
    return '${isIncome ? '+' : '-'}$formatted';
  }

  /// Formats a period-over-period percentage change without rounding artifacts
  /// like `-0.0%` or `Infinity`.
  ///
  /// - `null` / non-finite -> [zeroBaselineLabel] (`'New'`)
  /// - `|value| < 0.05` -> `'0%'`
  /// - `value ≈ -100` -> `'-100%'`
  /// - Other values -> `'+8.9%'`, `'-8.2%'`, `'+4,845.7%'`
  static String percentageChange(
    double? value, {
    String zeroBaselineLabel = 'New',
  }) {
    if (value == null || !value.isFinite) return zeroBaselineLabel;
    if (value.abs() < 0.05) return '0%';
    if ((value + 100.0).abs() < 0.05) return '-100%';
    final sign = value > 0 ? '+' : '-';
    final formatted = _percentNumberFormatter.format(value.abs());
    return '$sign$formatted%';
  }

  /// Formats a magnitude percentage without sign (e.g. `'4,845.7%'`, `'100%'`).
  static String percentageMagnitude(double value) {
    if (!value.isFinite) return '0%';
    final abs = value.abs();
    if (abs < 0.05) return '0%';
    if ((abs - 100.0).abs() < 0.05) return '100%';
    return '${_percentNumberFormatter.format(abs)}%';
  }

  /// Formats a standalone ratio percentage such as Savings Rate or Expense Ratio.
  static String ratioPercentage(double? value) {
    if (value == null || !value.isFinite) return 'N/A';
    if (value.abs() < 0.05) return '0.0%';
    final sign = value < 0 ? '-' : '';
    return '$sign${_percentNumberFormatter.format(value.abs())}%';
  }

  static String compactBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }
}
