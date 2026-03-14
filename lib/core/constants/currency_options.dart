class CurrencyOption {
  const CurrencyOption({
    required this.value,
    required this.label,
    required this.symbol,
  });

  final String value;
  final String label;
  final String symbol;
}

/// Mirrors CURRENCY_OPTIONS in src/store/settingsStore.ts
const List<CurrencyOption> kCurrencyOptions = [
  CurrencyOption(value: 'USD', label: 'US Dollar', symbol: '\$'),
  CurrencyOption(value: 'EUR', label: 'Euro', symbol: '€'),
  CurrencyOption(value: 'GBP', label: 'British Pound', symbol: '£'),
  CurrencyOption(value: 'THB', label: 'Thai Baht', symbol: '฿'),
  CurrencyOption(value: 'SGD', label: 'Singapore Dollar', symbol: 'S\$'),
  CurrencyOption(value: 'MYR', label: 'Malaysian Ringgit', symbol: 'RM'),
  CurrencyOption(value: 'MMK', label: 'Myanmar Kyat', symbol: 'K'),
];

CurrencyOption currencyOptionFor(String value) {
  return kCurrencyOptions.firstWhere(
    (o) => o.value == value,
    orElse: () => kCurrencyOptions.first,
  );
}
