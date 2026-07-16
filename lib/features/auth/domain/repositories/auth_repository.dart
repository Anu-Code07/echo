import 'package:supabase_flutter/supabase_flutter.dart';

abstract class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<void> signUp({required String email, required String password});
  Future<void> signInWithGoogle();
  Future<void> signOut();
  Future<void> restoreSession();
  Stream<Session?> get authSessions;
  Session? get currentSession;
  bool get isAuthenticated;
}
