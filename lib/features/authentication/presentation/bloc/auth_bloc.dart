import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/authenticate_with_biometrics.dart';
import '../../domain/usecases/create_user_with_email_and_password.dart';
import '../../domain/usecases/sign_in_with_email_and_password.dart';
import '../../domain/usecases/sign_out.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required SignInWithEmailAndPassword signInWithEmailAndPassword,
    required CreateUserWithEmailAndPassword createUserWithEmailAndPassword,
    required SignOut signOut,
    required AuthenticateWithBiometrics authenticateWithBiometrics,
  })  : _signInWithEmailAndPassword = signInWithEmailAndPassword,
        _createUserWithEmailAndPassword = createUserWithEmailAndPassword,
        _signOut = signOut,
        _authenticateWithBiometrics = authenticateWithBiometrics,
        super(const AuthInitial()) {
    on<SignInRequested>(_onSignInRequested);
    on<SignUpRequested>(_onSignUpRequested);
    on<SignOutRequested>(_onSignOutRequested);
    on<BiometricAuthRequested>(_onBiometricAuthRequested);
  }

  final SignInWithEmailAndPassword _signInWithEmailAndPassword;
  final CreateUserWithEmailAndPassword _createUserWithEmailAndPassword;
  final SignOut _signOut;
  final AuthenticateWithBiometrics _authenticateWithBiometrics;

  Future<void> _onSignInRequested(
    SignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signInWithEmailAndPassword(
      SignInParams(
        email: event.email,
        password: event.password,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message ?? 'Authentication failed')),
      (user) => emit(AuthSuccess(user)),
    );
  }

  Future<void> _onSignUpRequested(
    SignUpRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _createUserWithEmailAndPassword(
      CreateUserParams(
        email: event.email,
        password: event.password,
      ),
    );

    result.fold(
      (failure) => emit(AuthError(failure.message ?? 'Sign up failed')),
      (user) => emit(SignUpSuccess(user)),
    );
  }

  Future<void> _onSignOutRequested(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final result = await _signOut();

    result.fold(
      (failure) => emit(AuthError(failure.message ?? 'Sign out failed')),
      (_) => emit(const AuthInitial()),
    );
  }

  Future<void> _onBiometricAuthRequested(
    BiometricAuthRequested event,
    Emitter<AuthState> emit,
  ) async {
    final result = await _authenticateWithBiometrics();

    result.fold(
      (failure) => emit(BiometricAuthError(failure.message ?? 'Biometric authentication failed')),
      (success) {
        if (success) {
          emit(const BiometricAuthSuccess());
        } else {
          emit(const BiometricAuthError('Biometric authentication failed'));
        }
      },
    );
  }
}