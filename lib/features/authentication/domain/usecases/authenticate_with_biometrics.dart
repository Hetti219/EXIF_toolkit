import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedef.dart';
import '../repositories/auth_repository.dart';

class AuthenticateWithBiometrics extends UseCaseWithoutParams<bool> {
  const AuthenticateWithBiometrics(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<bool> call() => _repository.authenticateWithBiometrics();
}