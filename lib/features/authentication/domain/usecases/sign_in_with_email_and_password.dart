import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedef.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmailAndPassword extends UseCaseWithParams<User, SignInParams> {
  const SignInWithEmailAndPassword(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<User> call(SignInParams params) => _repository.signInWithEmailAndPassword(
        email: params.email,
        password: params.password,
      );
}

class SignInParams extends Equatable {
  const SignInParams({
    required this.email,
    required this.password,
  });

  const SignInParams.empty()
      : email = '',
        password = '';

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}