import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

abstract final class CurrencyFormatter {
  static final NumberFormat _fmt = NumberFormat.currency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 2,
  );

  static final NumberFormat _compact = NumberFormat.compactCurrency(
    locale: 'en_IN',
    symbol: AppConstants.currencySymbol,
    decimalDigits: 1,
  );

  /// Converts paise (int) to a formatted ₹ string. e.g. 85000 → "₹850.00"
  static String fromPaise(int paise) {
    final rupees = paise / AppConstants.paisePerRupee;
    return _fmt.format(rupees);
  }

  /// Compact version for space-constrained UI. e.g. 85000 → "₹850"
  static String compactFromPaise(int paise) {
    final rupees = paise / AppConstants.paisePerRupee;
    if (paise % AppConstants.paisePerRupee == 0) {
      return '${AppConstants.currencySymbol}${rupees.toInt()}';
    }
    return _compact.format(rupees);
  }

  /// Parses a ₹ string back to paise. Returns null if unparseable.
  static int? toPaise(String input) {
    final cleaned = input.replaceAll(RegExp(r'[₹,\s]'), '');
    final value = double.tryParse(cleaned);
    if (value == null) return null;
    return (value * AppConstants.paisePerRupee).round();
  }

  /// Converts rupee double to paise int.
  static int rupeesToPaise(double rupees) =>
      (rupees * AppConstants.paisePerRupee).round();

  /// Converts paise int to rupees double.
  static double paiseTwRupees(int paise) =>
      paise / AppConstants.paisePerRupee;
}
