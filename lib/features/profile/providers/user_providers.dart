import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/current_user_id_provider.dart';
import '../../../core/supabase/supabase_client_provider.dart';
import '../data/user_model.dart';
import '../data/user_repository.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(ref.watch(supabaseClientProvider));
});

final currentUserProvider = FutureProvider<AppUser?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Future.value(null);
  return ref.watch(userRepositoryProvider).fetchUser(userId);
});
