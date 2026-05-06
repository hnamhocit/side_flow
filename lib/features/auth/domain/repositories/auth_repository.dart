import 'package:side_flow/features/auth/domain/entities/app_user.dart';

abstract class AuthRepository {
  AppUser? get currentUser;

  Stream<AppUser?> get authStateChanges;

  Future<void> signInWithProvider(String provider);

  Future<void> signOut();
}
