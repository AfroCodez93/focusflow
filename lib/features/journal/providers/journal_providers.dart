import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/supabase/current_user_id_provider.dart';
import '../../../core/supabase/supabase_client_provider.dart';
import '../data/journal_entry_model.dart';
import '../data/journal_repository.dart';

final journalRepositoryProvider = Provider<JournalRepository>((ref) {
  return JournalRepository(ref.watch(supabaseClientProvider));
});

final latestHighlightProvider = FutureProvider<String?>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Future.value(null);
  return ref.watch(journalRepositoryProvider).fetchLatestHighlight(userId);
});

final journalEntriesProvider = FutureProvider<List<JournalEntry>>((ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) return Future.value(const <JournalEntry>[]);
  return ref.watch(journalRepositoryProvider).fetchEntries(userId);
});
