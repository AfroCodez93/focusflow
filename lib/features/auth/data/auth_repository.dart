import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  Session? get currentSession => _client.auth.currentSession;

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) {
    return _client.auth.signInWithPassword(email: email, password: password);
  }

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    final response =
        await _client.auth.signUp(email: email, password: password);

    final user = response.user;
    if (user != null) {
      await _client.from('users').insert({'id': user.id});
    }

    return response;
  }

  Future<void> signOut() => _client.auth.signOut();
}
