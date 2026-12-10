import '../../../../core/utils/typedef.dart';
import '../entities/user.dart';

abstract class AuthRepository {
  ResultFuture<User> signInWithEmailAndPassword({
    required String email,
    required String password,
  });

  ResultFuture<User> createUserWithEmailAndPassword({
    required String email,
    required String password,
  });

  ResultVoid signOut();

  ResultFuture<bool> authenticateWithBiometrics();
}