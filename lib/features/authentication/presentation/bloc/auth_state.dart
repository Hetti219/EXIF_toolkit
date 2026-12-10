part of 'auth_bloc.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}

class AuthError extends AuthState {
  const AuthError(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}

class BiometricAuthSuccess extends AuthState {
  const BiometricAuthSuccess();
}

class BiometricAuthError extends AuthState {
  const BiometricAuthError(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}

class SignUpSuccess extends AuthState {
  const SignUpSuccess(this.user);

  final User user;

  @override
  List<Object> get props => [user];
}