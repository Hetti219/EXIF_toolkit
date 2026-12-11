import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/utils/typedef.dart';
import '../../domain/entities/exif_data.dart';
import '../../domain/repositories/exif_repository.dart';
import '../datasources/exif_local_data_source.dart';
import '../models/exif_data_model.dart';

class ExifRepositoryImpl implements ExifRepository {
  const ExifRepositoryImpl(this._localDataSource);

  final ExifLocalDataSource _localDataSource;

  @override
  ResultFuture<ExifData> getExifData(File imageFile) async {
    try {
      final result = await _localDataSource.getExifData(imageFile);
      return Right(result);
    } on ExifException catch (e) {
      return Left(ExifFailure(e.message));
    } catch (e) {
      return Left(ExifFailure(e.toString()));
    }
  }

  @override
  ResultVoid saveExifData({
    required File imageFile,
    required ExifData exifData,
  }) async {
    try {
      final exifDataModel = ExifDataModel.fromEntity(exifData);
      await _localDataSource.saveExifData(
        imageFile: imageFile,
        exifData: exifDataModel,
      );
      return const Right(null);
    } on ExifException catch (e) {
      return Left(ExifFailure(e.message));
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (e) {
      return Left(ExifFailure(e.toString()));
    }
  }
}
