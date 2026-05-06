import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/sign_in_with_provider.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({
    required AuthRepository authRepository,
    required SignInWithProvider signInWithProvider,
  }) : _authRepository = authRepository,
       _signInWithProvider = signInWithProvider,
       super(const AuthState.initial()) {
    _authSubscription = _authRepository.authStateChanges.listen(_onAuthChanged);
  }

  final AuthRepository _authRepository;
  final SignInWithProvider _signInWithProvider;
  late final StreamSubscription<AppUser?> _authSubscription;

  Future<void> initialize() async {
    emit(const AuthState.checking());

    final user = _authRepository.currentUser;
    if (user == null) {
      emit(const AuthState.unauthenticated());
      return;
    }

    emit(AuthState.authenticated(user));
  }

  void _onAuthChanged(AppUser? user) {
    if (state.status == AuthStatus.checking ||
        state.status == AuthStatus.initial) {
      return;
    }

    if (user == null) {
      emit(const AuthState.unauthenticated());
      return;
    }

    emit(AuthState.authenticated(user));
  }

  Future<void> signInWithProvider(String provider) async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      await _signInWithProvider(provider);
      if (state.user == null) {
        emit(const AuthState.unauthenticated());
      }
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: 'Sign in failed. Please try again.',
        ),
      );
    }
  }

  Future<void> signOut() async {
    emit(state.copyWith(status: AuthStatus.loading, message: null));

    try {
      await _authRepository.signOut();
    } catch (e) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          message: 'Sign out failed. Please try again.',
        ),
      );
    }
  }

  @override
  Future<void> close() async {
    await _authSubscription.cancel();
    return super.close();
  }
}
