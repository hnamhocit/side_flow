import '../../domain/entities/app_user.dart';

enum AuthStatus {
  initial,
  checking,
  loading,
  authenticated,
  unauthenticated,
  failure,
}

const _noValue = Object();

class AuthState {
  const AuthState({required this.status, this.user, this.message});

  final AuthStatus status;
  final AppUser? user;
  final String? message;

  const AuthState.initial() : this(status: AuthStatus.initial);

  const AuthState.checking() : this(status: AuthStatus.checking);

  const AuthState.authenticated(AppUser user)
    : this(status: AuthStatus.authenticated, user: user);

  const AuthState.unauthenticated() : this(status: AuthStatus.unauthenticated);

  AuthState copyWith({
    AuthStatus? status,
    Object? user = _noValue,
    Object? message = _noValue,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: identical(user, _noValue) ? this.user : user as AppUser?,
      message: identical(message, _noValue) ? this.message : message as String?,
    );
  }
}
