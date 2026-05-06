import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/wallet.dart';
import '../repositories/wallet_repository.dart';

final walletRepositoryProvider =
    Provider<WalletRepository>((ref) => WalletRepository());

final walletProvider = FutureProvider<Wallet>((ref) async {
  return ref.read(walletRepositoryProvider).fetchWallet();
});
