import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../features/wallets/domain/wallet_models.dart';
import '../../../shared/providers/shared_providers.dart';

part 'wallets_notifier.g.dart';

@riverpod
Future<WalletSummary> walletsData(Ref ref) {
  return ref.read(walletRepositoryProvider).getWallets();
}
