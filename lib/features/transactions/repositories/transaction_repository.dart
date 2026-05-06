import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/transaction.dart';

class TransactionRepository {
  final _client = Supabase.instance.client;

  Future<List<WalletTransaction>> fetchTransactions({int limit = 50}) async {
    final userId = _client.auth.currentUser!.id;

    final data = await _client
        .from('transactions')
        .select(
          '*, sender:profiles!sender_id(full_name), receiver:profiles!receiver_id(full_name)',
        )
        .or('sender_id.eq.$userId,receiver_id.eq.$userId')
        .order('created_at', ascending: false)
        .limit(limit);

    return (data as List)
        .map((map) => WalletTransaction.fromMap(
              map as Map<String, dynamic>,
              userId,
            ))
        .toList();
  }

  Future<void> transferMoney({
    required String receiverEmail,
    required double amount,
    String? note,
  }) async {
    final result = await _client.rpc('transfer_money', params: {
      'p_receiver_email': receiverEmail,
      'p_amount': amount,
      'p_note': note,
    }) as Map<String, dynamic>;

    if (result['error'] != null) {
      throw Exception(result['error']);
    }
  }

  /// Returns the recipient's full name, or null if not found.
  Future<String?> lookupUserByEmail(String email) async {
    final result = await _client.rpc('lookup_user_by_email', params: {
      'p_email': email,
    }) as List;

    if (result.isEmpty) return null;
    return (result.first as Map<String, dynamic>)['full_name'] as String?;
  }
}
