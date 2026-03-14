import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../shared/providers/shared_providers.dart';
import '../domain/analytics_models.dart';

part 'dashboard_notifier.g.dart';

/// Holds the currently selected analytics period ('week' | 'month' | 'year').
@riverpod
class DashboardPeriod extends _$DashboardPeriod {
  @override
  String build() => AnalyticsPeriod.month;

  void select(String period) => state = period;
}

/// Fetches analytics data for the currently selected period.
/// Re-executes automatically when [dashboardPeriodProvider] changes.
@riverpod
Future<AnalyticsData> dashboardAnalytics(Ref ref) {
  final period = ref.watch(dashboardPeriodProvider);
  return ref.read(dashboardRepositoryProvider).getAnalytics(period);
}
