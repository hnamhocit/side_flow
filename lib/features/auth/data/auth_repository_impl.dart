import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';
import 'auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this.remote);

  final AuthRemoteDataSource remote;

  AppUser mapUser(User user) {
    final meta = user.userMetadata ?? {};

    return AppUser(
      id: user.id,
      email: user.email,
      displayName:
          meta['full_name'] ??
          meta['name'] ??
          meta['display_name'] ??
          user.email ??
          'User',
      photoURL: meta['avatar_url'] ?? meta['picture'] ?? meta['photo_url'],
    );
  }

  @override
  AppUser? get currentUser {
    final user = remote.currentUser;
    if (user == null) return null;

    return mapUser(user);
  }

  @override
  Stream<AppUser?> get authStateChanges => remote.authStateChanges.map(
    (user) => user == null ? null : mapUser(user),
  );

  @override
  Future<void> signInWithProvider(String provider) {
    return remote.signInWithProvider(provider);
  }

  @override
  Future<void> signOut() {
    return remote.signOut();
  }
}
