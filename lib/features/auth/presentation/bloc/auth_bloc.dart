import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/errors/echo_errors.dart';
import '../../domain/repositories/auth_repository.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInRequested>(_onSignIn);
    on<AuthSignUpRequested>(_onSignUp);
    on<AuthGoogleSignInRequested>(_onGoogleSignIn);
    on<AuthSignOutRequested>(_onSignOut);
    on<AuthSessionChanged>(_onSessionChanged);

    _sessionSub = _repository.authSessions.listen((session) {
      add(AuthSessionChanged(session));
    });
  }

  final AuthRepository _repository;
  late final StreamSubscription<Session?> _sessionSub;

  @override
  Future<void> close() {
    _sessionSub.cancel();
    return super.close();
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    await _repository.restoreSession();
    emit(_repository.isAuthenticated ? const AuthAuthenticated() : const AuthUnauthenticated());
  }

  Future<void> _onSignIn(AuthSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _repository.signIn(email: event.email, password: event.password);
      emit(const AuthAuthenticated());
    } catch (error) {
      emit(AuthFailure(friendlySupabaseError(error)));
    }
  }

  Future<void> _onSignUp(AuthSignUpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _repository.signUp(email: event.email, password: event.password);
      emit(const AuthAuthenticated());
    } catch (error) {
      emit(AuthFailure(friendlySupabaseError(error)));
    }
  }

  Future<void> _onGoogleSignIn(AuthGoogleSignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _repository.signInWithGoogle();
      if (_repository.isAuthenticated) {
        emit(const AuthAuthenticated());
        return;
      }
      // Browser opened for OAuth — leave loading so UI isn't stuck if callback fails.
      emit(const AuthUnauthenticated());
    } catch (error) {
      emit(AuthFailure(friendlySupabaseError(error)));
    }
  }

  Future<void> _onSignOut(AuthSignOutRequested event, Emitter<AuthState> emit) async {
    await _repository.signOut();
    emit(const AuthUnauthenticated());
  }

  void _onSessionChanged(AuthSessionChanged event, Emitter<AuthState> emit) {
    if (event.session != null) {
      emit(const AuthAuthenticated());
      return;
    }
    if (state is AuthAuthenticated) {
      emit(const AuthUnauthenticated());
    }
  }
}
