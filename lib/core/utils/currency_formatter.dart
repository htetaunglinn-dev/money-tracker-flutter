import 'package:intl/intl.dart';
import '../constants/currency_options.dart';

/// Returns a formatted currency string, e.g. "$1,234.56".
/// Mirrors useFmtCurrency() in settingsStore.ts.
String formatCurrency(double amount, String currencyCode) {
  final option = currencyOptionFor(currencyCode);
  final formatter = NumberFormat.currency(
    locale: _localeFor(currencyCode),
    symbol: option.symbol,
    decimalDigits: 2,
  );
  return formatter.format(amount);
}

/// Returns just the symbol for a currency code.
String currencySymbol(String currencyCode) {
  return currencyOptionFor(currencyCode).symbol;
}

String _localeFor(String code) {
  switch (code) {
    case 'EUR':
      return 'de_DE';
    case 'GBP':
      return 'en_GB';
    case 'THB':
      return 'th_TH';
    case 'SGD':
      return 'en_SG';
    case 'MYR':
      return 'ms_MY';
    case 'MMK':
      return 'my_MM';
    default:
      return 'en_US';
  }
}
