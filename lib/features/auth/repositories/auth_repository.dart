import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';

class AuthRepository {
  final _client = Supabase.instance.client;

  Future<void> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
  }) async {
    await _client.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
        if (phone != null && phone.isNotEmpty) 'phone': phone,
      },
    );
  }

  Future<void> signIn({
    required String email,
    required String password,
  }) async {
    await _client.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  Future<AppUser?> fetchCurrentUser() async {
    final user = _client.auth.currentUser;
    if (user == null) return null;

    final data = await _client
        .from('profiles')
        .select()
        .eq('id', user.id)
        .single();

    return AppUser.fromMap(data, user.email ?? '');
  }

  Future<void> updateProfile({
    required String fullName,
    String? phone,
  }) async {
    final userId = _client.auth.currentUser!.id;
    await _client.from('profiles').update({
      'full_name': fullName,
      if (phone != null) 'phone': phone,
    }).eq('id', userId);
  }
}
