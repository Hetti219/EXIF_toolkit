import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/typedef.dart';
import '../entities/exif_data.dart';
import '../repositories/exif_repository.dart';

class SaveExifData extends UseCaseWithParams<void, SaveExifDataParams> {
  const SaveExifData(this._repository);

  final ExifRepository _repository;

  @override
  ResultVoid call(SaveExifDataParams params) => _repository.saveExifData(
        imageFile: params.imageFile,
        exifData: params.exifData,
      );
}

class SaveExifDataParams extends Equatable {
  const SaveExifDataParams({
    required this.imageFile,
    required this.exifData,
  });

  final File imageFile;
  final ExifData exifData;

  @override
  List<Object?> get props => [imageFile, exifData];
}
