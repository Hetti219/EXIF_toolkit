import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedef.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

class CreateUserWithEmailAndPassword extends UseCaseWithParams<User, CreateUserParams> {
  const CreateUserWithEmailAndPassword(this._repository);

  final AuthRepository _repository;

  @override
  ResultFuture<User> call(CreateUserParams params) => _repository.createUserWithEmailAndPassword(
        email: params.email,
        password: params.password,
      );
}

class CreateUserParams extends Equatable {
  const CreateUserParams({
    required this.email,
    required this.password,
  });

  const CreateUserParams.empty()
      : email = '',
        password = '';

  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}