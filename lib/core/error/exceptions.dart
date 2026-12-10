class AuthException implements Exception {
  final String message;
  const AuthException(this.message);
}

class ExifException implements Exception {
  final String message;
  const ExifException(this.message);
}

class ValidationException implements Exception {
  final String message;
  const ValidationException(this.message);
}

class StorageException implements Exception {
  final String message;
  const StorageException(this.message);
}