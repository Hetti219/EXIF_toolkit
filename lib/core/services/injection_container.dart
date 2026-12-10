import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';
import 'package:local_auth/local_auth.dart';

import '../../features/authentication/data/datasources/auth_remote_data_source.dart';
import '../../features/authentication/data/repositories/auth_repository_impl.dart';
import '../../features/authentication/domain/repositories/auth_repository.dart';
import '../../features/authentication/domain/usecases/authenticate_with_biometrics.dart';
import '../../features/authentication/domain/usecases/create_user_with_email_and_password.dart';
import '../../features/authentication/domain/usecases/sign_in_with_email_and_password.dart';
import '../../features/authentication/domain/usecases/sign_out.dart';
import '../../features/authentication/presentation/bloc/auth_bloc.dart';

import '../../features/exif_management/data/datasources/exif_local_data_source.dart';
import '../../features/exif_management/data/repositories/exif_repository_impl.dart';
import '../../features/exif_management/domain/repositories/exif_repository.dart';
import '../../features/exif_management/domain/usecases/get_exif_data.dart';
import '../../features/exif_management/domain/usecases/save_exif_data.dart';
import '../../features/exif_management/presentation/bloc/exif_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await _initAuth();
  await _initExif();
}

Future<void> _initAuth() async {
  // Bloc
  sl
    ..registerFactory(
      () => AuthBloc(
        signInWithEmailAndPassword: sl(),
        createUserWithEmailAndPassword: sl(),
        signOut: sl(),
        authenticateWithBiometrics: sl(),
      ),
    )

    // Use cases
    ..registerLazySingleton(() => SignInWithEmailAndPassword(sl()))
    ..registerLazySingleton(() => CreateUserWithEmailAndPassword(sl()))
    ..registerLazySingleton(() => SignOut(sl()))
    ..registerLazySingleton(() => AuthenticateWithBiometrics(sl()))

    // Repository
    ..registerLazySingleton<AuthRepository>(
      () => AuthRepositoryImpl(sl()),
    )

    // Data Sources
    ..registerLazySingleton<AuthRemoteDataSource>(
      () => AuthRemoteDataSourceImpl(
        firebaseAuth: sl(),
        localAuth: sl(),
      ),
    )

    // External
    ..registerLazySingleton(() => FirebaseAuth.instance)
    ..registerLazySingleton(() => LocalAuthentication());
}

Future<void> _initExif() async {
  // Bloc
  sl
    ..registerFactory(
      () => ExifBloc(
        getExifData: sl(),
        saveExifData: sl(),
      ),
    )

    // Use cases
    ..registerLazySingleton(() => GetExifData(sl()))
    ..registerLazySingleton(() => SaveExifData(sl()))

    // Repository
    ..registerLazySingleton<ExifRepository>(
      () => ExifRepositoryImpl(sl()),
    )

    // Data Sources
    ..registerLazySingleton<ExifLocalDataSource>(
      () => ExifLocalDataSourceImpl(),
    );
}