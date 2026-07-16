import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/config/echo_auth.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  AuthRepositoryImpl(this._client);

  final SupabaseClient _client;

  @override
  Stream<Session?> get authSessions => _client.auth.onAuthStateChange.map((event) => event.session);

  @override
  Session? get currentSession => _client.auth.currentSession;

  @override
  bool get isAuthenticated => currentSession != null;

  @override
  Future<void> restoreSession() async {
    if (_client.auth.currentSession == null) return;
    try {
      await _client.auth.refreshSession().timeout(const Duration(seconds: 5));
    } catch (_) {
      await _client.auth.signOut();
    }
  }

  @override
  Future<void> signIn({required String email, required String password}) async {
    final response = await _client.auth.signInWithPassword(email: email.trim(), password: password);
    _ensureSession(response.session, 'Sign in failed. Check your email and password.');
  }

  @override
  Future<void> signUp({required String email, required String password}) async {
    final response = await _client.auth.signUp(email: email.trim(), password: password);
    if (response.session == null) {
      throw const AuthException(
        'Account created. Check your email to confirm, then sign in.',
      );
    }
  }

  @override
  Future<void> signInWithGoogle() async {
    await _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: EchoAuth.redirectUrl,
      authScreenLaunchMode: LaunchMode.externalApplication,
    );
  }

  @override
  Future<void> signOut() async {
    await _client.auth.signOut();
  }

  void _ensureSession(Session? session, String message) {
    if (session == null) {
      throw AuthException(message);
    }
  }
}
