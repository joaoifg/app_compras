import '../../../core/utils/result.dart';
import '../../entities/user.dart';
import '../../repositories/auth_repository.dart';

class SignUpWithEmail {
  final AuthRepository _repository;

  SignUpWithEmail(this._repository);

  FutureResult<User> call({
    required String email,
    required String password,
    required String name,
    required String city,
    String? cpf,
  }) {
    return _repository.signUpWithEmail(
      email: email,
      password: password,
      name: name,
      city: city,
      cpf: cpf,
    );
  }
}
