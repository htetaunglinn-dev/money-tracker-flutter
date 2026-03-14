// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transactions_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionsListHash() => r'd598771badd3be816e4f1b64e688b4a8997df97f';

/// See also [transactionsList].
@ProviderFor(transactionsList)
final transactionsListProvider =
    AutoDisposeFutureProvider<List<DashboardTransaction>>.internal(
  transactionsList,
  name: r'transactionsListProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$transactionsListHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef TransactionsListRef
    = AutoDisposeFutureProviderRef<List<DashboardTransaction>>;
String _$transactionsFilterHash() =>
    r'5d5096930cb3ce13c51a18a8923ad43d56ef48d3';

/// See also [TransactionsFilter].
@ProviderFor(TransactionsFilter)
final transactionsFilterProvider =
    AutoDisposeNotifierProvider<TransactionsFilter, String>.internal(
  TransactionsFilter.new,
  name: r'transactionsFilterProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$transactionsFilterHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$TransactionsFilter = AutoDisposeNotifier<String>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
