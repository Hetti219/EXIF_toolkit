abstract class Failure {
  const Failure([this.message]);
  
  final String? message;
}

class AuthFailure extends Failure {
  const AuthFailure([super.message]);
}

class ExifFailure extends Failure {
  const ExifFailure([super.message]);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message]);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message]);
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message]);
}