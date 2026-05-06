import 'package:supabase_flutter/supabase_flutter.dart';

class AuthRemoteDataSource {
  const AuthRemoteDataSource(this.client);

  final SupabaseClient client;

  User? get currentUser => client.auth.currentUser;

  Stream<User?> get authStateChanges =>
      client.auth.onAuthStateChange.map((event) => event.session?.user);

  Future<void> signInWithProvider(String provider) {
    late final OAuthProvider oauthProvider;

    switch (provider) {
      case 'google':
        oauthProvider = OAuthProvider.google;
        break;
      case 'facebook':
        oauthProvider = OAuthProvider.facebook;
        break;
      default:
        throw ArgumentError('Unsupported provider: $provider');
    }

    return client.auth.signInWithOAuth(
      oauthProvider,
      redirectTo: 'sideflow://login-callback',
    );
  }

  Future<void> signOut() {
    return client.auth.signOut();
  }
}
