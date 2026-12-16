part of 'exif_bloc.dart';

sealed class ExifState extends Equatable {
  const ExifState();

  @override
  List<Object?> get props => [];
}

class ExifInitial extends ExifState {
  const ExifInitial();
}

class ExifLoading extends ExifState {
  const ExifLoading();
}

class ExifLoaded extends ExifState {
  const ExifLoaded(this.exifData);

  final ExifData exifData;

  @override
  List<Object> get props => [exifData];
}

class ExifUpdated extends ExifState {
  const ExifUpdated(this.exifData);

  final ExifData exifData;

  @override
  List<Object> get props => [exifData];
}

class ExifSaving extends ExifState {
  const ExifSaving();
}

class ExifSaved extends ExifState {
  const ExifSaved();
}

class ExifError extends ExifState {
  const ExifError(this.message);

  final String message;

  @override
  List<Object> get props => [message];
}
