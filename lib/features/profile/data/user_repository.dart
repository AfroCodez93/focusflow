import 'package:supabase_flutter/supabase_flutter.dart';

import 'user_model.dart';

class UserRepository {
  UserRepository(this._client);

  final SupabaseClient _client;

  Future<AppUser?> fetchUser(String userId) async {
    final row =
        await _client.from('users').select().eq('id', userId).maybeSingle();
    return row == null ? null : AppUser.fromJson(row);
  }

  Future<void> completeOnboarding({
    required String userId,
    required String name,
    required String focusAreas,
    required String biggestChallenge,
    required String reminderTime,
  }) {
    return _client.from('users').update({
      'name': name,
      'focus_areas': focusAreas,
      'biggest_challenge': biggestChallenge,
      'reminder_time': reminderTime,
      'has_completed_onboarding': true,
    }).eq('id', userId);
  }
}
