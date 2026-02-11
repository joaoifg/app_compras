import '../../../core/utils/result.dart';
import '../../repositories/auth_repository.dart';

class SignOut {
  final AuthRepository _repository;

  SignOut(this._repository);

  FutureResult<void> call() {
    return _repository.signOut();
  }
}
