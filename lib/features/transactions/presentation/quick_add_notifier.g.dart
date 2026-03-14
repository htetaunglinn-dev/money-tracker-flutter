// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quick_add_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$transactionCategoriesHash() =>
    r'6eaf71857204e4217f8aa2ce48b26bcc24bb2d66';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

/// See also [transactionCategories].
@ProviderFor(transactionCategories)
const transactionCategoriesProvider = TransactionCategoriesFamily();

/// See also [transactionCategories].
class TransactionCategoriesFamily
    extends Family<AsyncValue<List<TransactionCategory>>> {
  /// See also [transactionCategories].
  const TransactionCategoriesFamily();

  /// See also [transactionCategories].
  TransactionCategoriesProvider call(
    String type,
  ) {
    return TransactionCategoriesProvider(
      type,
    );
  }

  @override
  TransactionCategoriesProvider getProviderOverride(
    covariant TransactionCategoriesProvider provider,
  ) {
    return call(
      provider.type,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'transactionCategoriesProvider';
}

/// See also [transactionCategories].
class TransactionCategoriesProvider
    extends AutoDisposeFutureProvider<List<TransactionCategory>> {
  /// See also [transactionCategories].
  TransactionCategoriesProvider(
    String type,
  ) : this._internal(
          (ref) => transactionCategories(
            ref as TransactionCategoriesRef,
            type,
          ),
          from: transactionCategoriesProvider,
          name: r'transactionCategoriesProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$transactionCategoriesHash,
          dependencies: TransactionCategoriesFamily._dependencies,
          allTransitiveDependencies:
              TransactionCategoriesFamily._allTransitiveDependencies,
          type: type,
        );

  TransactionCategoriesProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.type,
  }) : super.internal();

  final String type;

  @override
  Override overrideWith(
    FutureOr<List<TransactionCategory>> Function(
            TransactionCategoriesRef provider)
        create,
  ) {
    return ProviderOverride(
      origin: this,
      override: TransactionCategoriesProvider._internal(
        (ref) => create(ref as TransactionCategoriesRef),
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        type: type,
      ),
    );
  }

  @override
  AutoDisposeFutureProviderElement<List<TransactionCategory>> createElement() {
    return _TransactionCategoriesProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is TransactionCategoriesProvider && other.type == type;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, type.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin TransactionCategoriesRef
    on AutoDisposeFutureProviderRef<List<TransactionCategory>> {
  /// The parameter `type` of this provider.
  String get type;
}

class _TransactionCategoriesProviderElement
    extends AutoDisposeFutureProviderElement<List<TransactionCategory>>
    with TransactionCategoriesRef {
  _TransactionCategoriesProviderElement(super.provider);

  @override
  String get type => (origin as TransactionCategoriesProvider).type;
}

String _$quickAddNotifierHash() => r'848f3b1f7bff0b238f8d7721c5a1c88cee4857a1';

/// See also [QuickAddNotifier].
@ProviderFor(QuickAddNotifier)
final quickAddNotifierProvider =
    AutoDisposeNotifierProvider<QuickAddNotifier, QuickAddState>.internal(
  QuickAddNotifier.new,
  name: r'quickAddNotifierProvider',
  debugGetCreateSourceHash: const bool.fromEnvironment('dart.vm.product')
      ? null
      : _$quickAddNotifierHash,
  dependencies: null,
  allTransitiveDependencies: null,
);

typedef _$QuickAddNotifier = AutoDisposeNotifier<QuickAddState>;
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
