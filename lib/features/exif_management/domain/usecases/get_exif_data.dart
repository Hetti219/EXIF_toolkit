import 'dart:io';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedef.dart';
import '../entities/exif_data.dart';
import '../repositories/exif_repository.dart';

class GetExifData extends UseCaseWithParams<ExifData, File> {
  const GetExifData(this._repository);

  final ExifRepository _repository;

  @override
  ResultFuture<ExifData> call(File params) => _repository.getExifData(params);
}
