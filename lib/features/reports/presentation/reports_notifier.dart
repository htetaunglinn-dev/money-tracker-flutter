import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../features/dashboard/domain/analytics_models.dart';
import '../../../shared/providers/shared_providers.dart';

part 'reports_notifier.g.dart';

// ---------------------------------------------------------------------------
// Period filter state — 'week' | 'month' | 'year'
// ---------------------------------------------------------------------------

@riverpod
class ReportsPeriod extends _$ReportsPeriod {
  @override
  String build() => AnalyticsPeriod.month;

  void select(String period) => state = period;
}

// ---------------------------------------------------------------------------
// Analytics data — refetches when period changes
// ---------------------------------------------------------------------------

@riverpod
Future<AnalyticsData> reportsAnalytics(Ref ref) {
  final period = ref.watch(reportsPeriodProvider);
  return ref.read(dashboardRepositoryProvider).getAnalytics(period);
}
