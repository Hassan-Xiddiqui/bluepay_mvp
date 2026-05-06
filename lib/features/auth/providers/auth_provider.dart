import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/app_user.dart';
import '../repositories/auth_repository.dart';

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository());

/// Live stream of Supabase auth state changes.
final authStateProvider = StreamProvider<AuthState>((ref) {
  return Supabase.instance.client.auth.onAuthStateChange;
});

/// Current user profile loaded from the profiles table.
final currentUserProvider = FutureProvider<AppUser?>((ref) async {
  // Re-run whenever auth state changes.
  final authAsync = ref.watch(authStateProvider);
  final session = authAsync.valueOrNull?.session;
  if (session == null) return null;
  return ref.read(authRepositoryProvider).fetchCurrentUser();
});
