import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/providers/auth_providers.dart';
import 'supabase_client_provider.dart';

/// Signed-in user's id. Re-evaluates on every auth change, so providers that
/// watch it reset on sign-out / sign-in instead of showing the previous
/// user's data.
final currentUserIdProvider = Provider<String?>((ref) {
  ref.watch(authStateChangesProvider);
  return ref.watch(supabaseClientProvider).auth.currentUser?.id;
});
