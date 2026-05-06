import '../repositories/auth_repository.dart';

class SignInWithProvider {
  const SignInWithProvider(this.repository);

  final AuthRepository repository;

  Future<void> call(String provider) {
    return repository.signInWithProvider(provider);
  }
}
