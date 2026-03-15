class ApiEndpoints {
  ApiEndpoints._();

  // Auth (existing Next.js routes)
  static const String register = '/api/auth/register';

  // Auth (new mobile-only routes — added in Sprint 1 backend work)
  static const String mobileToken = '/api/auth/mobile-token';
  static const String mobileGoogle = '/api/auth/mobile-google';

  // Core resources
  static const String transactions = '/api/transactions';
  static const String categories = '/api/categories';
  static const String analytics = '/api/analytics';
  static const String budgets = '/api/budgets';
  static const String wallets = '/api/wallets';
}
