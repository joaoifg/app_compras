import '../../core/utils/result.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  FutureResult<User> signInWithEmail(String email, String password);
  FutureResult<User> signUpWithEmail({
    required String email,
    required String password,
    required String name,
    required String city,
    String? cpf,
  });
  FutureResult<User> signInWithGoogle();
  FutureResult<User> signInWithApple();
  FutureResult<void> signOut();
  FutureResult<User> getCurrentUser();
  FutureResult<User> updateProfile({String? name, String? city});
  Future<String?> getAuthToken();
  Stream<bool> get authStateChanges;
}
