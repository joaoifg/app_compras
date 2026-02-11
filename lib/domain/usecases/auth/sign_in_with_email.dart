import '../../../core/utils/result.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class SignInWithEmail {
  final AuthRepository _repository;

  SignInWithEmail(this._repository);

  FutureResult<User> call(String email, String password) {
    return _repository.signInWithEmail(email, password);
  }
}
