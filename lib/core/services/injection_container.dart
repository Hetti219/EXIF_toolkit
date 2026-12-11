import 'package:get_it/get_it.dart';

import '../../features/exif_management/data/datasources/exif_local_data_source.dart';
import '../../features/exif_management/data/repositories/exif_repository_impl.dart';
import '../../features/exif_management/domain/repositories/exif_repository.dart';
import '../../features/exif_management/domain/usecases/get_exif_data.dart';
import '../../features/exif_management/domain/usecases/save_exif_data.dart';
import '../../features/exif_management/presentation/bloc/exif_bloc.dart';

final sl = GetIt.instance;

Future<void> init() async {
  await _initExif();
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
