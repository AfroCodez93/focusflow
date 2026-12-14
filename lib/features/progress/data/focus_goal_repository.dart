import 'package:supabase_flutter/supabase_flutter.dart';

class FocusGoalRepository {
  FocusGoalRepository(this._client);

  final SupabaseClient _client;

  /// Focus area -> days per week.
  Future<Map<String, int>> fetchTargets(String userId) async {
    final rows = await _client
        .from('focus_goals')
        .select('focus_area, weekly_target')
        .eq('user_id', userId);
    return {
      for (final r in rows)
        r['focus_area'] as String: r['weekly_target'] as int,
    };
  }

  Future<void> setTarget({
    required String userId,
    required String focusArea,
    required int weeklyTarget,
  }) async {
    await _client.from('focus_goals').upsert({
      'user_id': userId,
      'focus_area': focusArea,
      'weekly_target': weeklyTarget,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  Future<void> clearTarget({
    required String userId,
    required String focusArea,
  }) async {
    await _client
        .from('focus_goals')
        .delete()
        .eq('user_id', userId)
        .eq('focus_area', focusArea);
  }
}
