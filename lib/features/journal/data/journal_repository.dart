import 'package:supabase_flutter/supabase_flutter.dart';

class JournalRepository {
  JournalRepository(this._client);

  final SupabaseClient _client;

  Future<String?> fetchLatestHighlight(String userId) async {
    final row = await _client
        .from('journal_entries')
        .select('highlight')
        .eq('user_id', userId)
        .not('highlight', 'is', null)
        .order('created_at', ascending: false)
        .limit(1)
        .maybeSingle();

    return row?['highlight'] as String?;
  }
}
