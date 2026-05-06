import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/wallet.dart';

class WalletRepository {
  final _client = Supabase.instance.client;

  Future<Wallet> fetchWallet() async {
    final userId = _client.auth.currentUser!.id;
    final data = await _client
        .from('wallets')
        .select()
        .eq('user_id', userId)
        .single();
    return Wallet.fromMap(data);
  }

  Future<void> addMoney({
    required double amount,
    required String source,
  }) async {
    final result = await _client.rpc('add_money', params: {
      'p_amount': amount,
      'p_source': source,
    }) as Map<String, dynamic>;

    if (result['error'] != null) {
      throw Exception(result['error']);
    }
  }
}
