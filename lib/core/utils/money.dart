import 'package:intl/intl.dart';

/// Money helpers using integer paise to avoid floating-point drift.
///
/// 1 INR = 100 paise. All money math in the app uses [int] paise.
abstract final class Money {
  static final NumberFormat _inr = NumberFormat.currency(
    locale: 'en_IN',
    symbol: '₹',
    decimalDigits: 2,
  );

  static final NumberFormat _pct = NumberFormat('+#0.00%;-#0.00%');

  static final NumberFormat _pctPlain = NumberFormat('+#0.00;-#0.00');

  /// Convert rupees (double from UI) to paise with bankers-safe rounding.
  static int fromRupees(num rupees) => (rupees * 100).round();

  /// Convert paise to rupees as a precise 2-decimal string source.
  static double toRupees(int paise) => paise / 100.0;

  /// Format paise as ₹X,XXX.XX
  static String format(int paise) => _inr.format(toRupees(paise));

  /// Format signed change in paise, e.g. +₹12.50 / -₹3.00
  static String formatSigned(int paise) {
    final sign = paise > 0 ? '+' : (paise < 0 ? '-' : '');
    return '$sign${_inr.format(toRupees(paise.abs()))}';
  }

  /// Change percent: (change / previous) — returns fraction for formatting.
  static double changePercent(int changePaise, int previousPaise) {
    if (previousPaise == 0) return 0;
    return changePaise / previousPaise;
  }

  /// Format fraction as +1.23% / -0.45%
  static String formatPercent(double fraction) => _pct.format(fraction);

  /// Format already-computed percent points (e.g. 1.23 meaning 1.23%).
  static String formatPercentPoints(double points) =>
      '${_pctPlain.format(points)}%';

  /// Multiply qty × LTP (paise) → order value in paise.
  static int orderValue(int quantity, int ltpPaise) => quantity * ltpPaise;

  /// Weighted average cost after buy:
  /// newAvg = (oldQty * oldAvg + buyQty * buyPrice) / (oldQty + buyQty)
  static int weightedAvgPaise({
    required int oldQty,
    required int oldAvgPaise,
    required int buyQty,
    required int buyPricePaise,
  }) {
    final totalQty = oldQty + buyQty;
    if (totalQty == 0) return 0;
    final totalCost = (oldQty * oldAvgPaise) + (buyQty * buyPricePaise);
    return (totalCost / totalQty).round();
  }
}
