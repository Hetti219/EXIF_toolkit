part of 'exif_bloc.dart';

sealed class ExifEvent extends Equatable {
  const ExifEvent();

  @override
  List<Object> get props => [];
}

class LoadExifData extends ExifEvent {
  const LoadExifData(this.imageFile);

  final File imageFile;

  @override
  List<Object> get props => [imageFile];
}

class UpdateExifField extends ExifEvent {
  const UpdateExifField({
    required this.fieldName,
    required this.value,
  });

  final String fieldName;
  final String value;

  @override
  List<Object> get props => [fieldName, value];
}

class SaveExifDataEvent extends ExifEvent {
  const SaveExifDataEvent({
    required this.imageFile,
    required this.exifData,
  });

  final File imageFile;
  final ExifData exifData;

  @override
  List<Object> get props => [imageFile, exifData];
}

class ClearExifData extends ExifEvent {
  const ClearExifData();
}
