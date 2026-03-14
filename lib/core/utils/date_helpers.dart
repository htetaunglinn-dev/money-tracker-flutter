import 'package:intl/intl.dart';

/// Parses an ISO 8601 string from the API and converts to local time.
DateTime parseApiDate(String iso) => DateTime.parse(iso).toLocal();

/// Serializes a DateTime for sending to the API (UTC ISO 8601).
String toApiDate(DateTime dt) => dt.toUtc().toIso8601String();

/// Returns e.g. "Mar 13" for display in lists.
String formatShort(DateTime dt) => DateFormat('MMM d').format(dt);

/// Returns e.g. "March 2026" for reports header.
String formatMonthYear(DateTime dt) => DateFormat('MMMM yyyy').format(dt);

/// Returns "Jan", "Feb", etc. for chart axis labels.
String formatMonthAbbr(DateTime dt) => DateFormat('MMM').format(dt);

/// Number of days remaining in the current month (inclusive of today).
int remainingDaysInMonth() {
  final now = DateTime.now();
  final lastDay = DateTime(now.year, now.month + 1, 0).day;
  return lastDay - now.day + 1;
}

/// Returns the start of the current month (midnight).
DateTime startOfMonth() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, 1);
}

/// Returns the start date for a given period string ("week" | "month" | "year").
DateTime periodStart(String period) {
  final now = DateTime.now();
  switch (period) {
    case 'week':
      return now.subtract(const Duration(days: 7));
    case 'year':
      return now.subtract(const Duration(days: 365));
    case 'month':
    default:
      return DateTime(now.year, now.month, 1);
  }
}
