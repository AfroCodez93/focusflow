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

  Future<void> createEntry({
    required String userId,
    required String highlight,
    String? body,
    String? focusArea,
  }) async {
    await _client.from('journal_entries').insert({
      'user_id': userId,
      'highlight': highlight,
      if (body != null && body.isNotEmpty) 'body': body,
      if (focusArea != null) 'focus_area': focusArea,
    });
  }
}
