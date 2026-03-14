// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'dashboard_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$dashboardAnalyticsHash() =>
    r'073c1764f49963bfd77a95269a180d7f78281fcc';

/// Fetches analytics data for the currently selected period.
/// Re-executes automatically when [dashboardPeriodProvider] changes.
///
/// Copied from [dashboardAnalytics].
@ProviderFor(dashboardAnalytics)
final dashboardAnalyticsProvider =
    AutoDisposeFutureProvider<AnalyticsData>.internal(
  dashboardAnalytics,
  name: r'dashboardAnalyticsProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardAnalyticsHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef DashboardAnalyticsRef = AutoDisposeFutureProviderRef<AnalyticsData>;
String _$dashboardPeriodHash() => r'f9c4cfa8fa81ea5657800dfc6b4c2b6d6986653f';

/// Holds the currently selected analytics period ('week' | 'month' | 'year').
///
/// Copied from [DashboardPeriod].
@ProviderFor(DashboardPeriod)
final dashboardPeriodProvider =
    AutoDisposeNotifierProvider<DashboardPeriod, String>.internal(
  DashboardPeriod.new,
  name: r'dashboardPeriodProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$dashboardPeriodHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$DashboardPeriod = AutoDisposeNotifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
