import 'dart:io';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import '../../domain/entities/exif_data.dart';
import '../../domain/usecases/get_exif_data.dart';
import '../../domain/usecases/save_exif_data.dart';

part 'exif_event.dart';
part 'exif_state.dart';

class ExifBloc extends Bloc<ExifEvent, ExifState> {
  ExifBloc({
    required GetExifData getExifData,
    required SaveExifData saveExifData,
  })  : _getExifData = getExifData,
        _saveExifData = saveExifData,
        super(const ExifInitial()) {
    on<LoadExifData>(_onLoadExifData);
    on<UpdateExifField>(_onUpdateExifField);
    on<SaveExifDataEvent>(_onSaveExifData);
    on<ClearExifData>(_onClearExifData);
  }

  final GetExifData _getExifData;
  final SaveExifData _saveExifData;

  Future<void> _onLoadExifData(
    LoadExifData event,
    Emitter<ExifState> emit,
  ) async {
    emit(const ExifLoading());

    final result = await _getExifData(event.imageFile);

    result.fold(
      (failure) =>
          emit(ExifError(failure.message ?? 'Failed to load EXIF data')),
      (exifData) => emit(ExifLoaded(exifData)),
    );
  }

  void _onUpdateExifField(
    UpdateExifField event,
    Emitter<ExifState> emit,
  ) {
    final currentState = state;
    if (currentState is ExifLoaded) {
      final updatedExifData = _updateExifDataField(
        currentState.exifData,
        event.fieldName,
        event.value,
      );
      emit(ExifUpdated(updatedExifData));
    } else if (currentState is ExifUpdated) {
      final updatedExifData = _updateExifDataField(
        currentState.exifData,
        event.fieldName,
        event.value,
      );
      emit(ExifUpdated(updatedExifData));
    }
  }

  Future<void> _onSaveExifData(
    SaveExifDataEvent event,
    Emitter<ExifState> emit,
  ) async {
    emit(const ExifSaving());

    final result = await _saveExifData(
      SaveExifDataParams(
        imageFile: event.imageFile,
        exifData: event.exifData,
      ),
    );

    result.fold(
      (failure) =>
          emit(ExifError(failure.message ?? 'Failed to save EXIF data')),
      (_) => emit(const ExifSaved()),
    );
  }

  void _onClearExifData(
    ClearExifData event,
    Emitter<ExifState> emit,
  ) {
    emit(const ExifInitial());
  }

  ExifData _updateExifDataField(
      ExifData exifData, String fieldName, String value) {
    switch (fieldName) {
      case 'Date Time Original':
        return exifData.copyWith(dateTimeOriginal: value);
      case 'Make':
        return exifData.copyWith(make: value);
      case 'Model':
        return exifData.copyWith(model: value);
      case 'Software':
        return exifData.copyWith(software: value);
      case 'Orientation':
        return exifData.copyWith(orientation: value);
      case 'Exposure Time':
        return exifData.copyWith(exposureTime: value);
      case 'F Number':
        return exifData.copyWith(fNumber: value);
      case 'ISO Speed Ratings':
        return exifData.copyWith(isoSpeedRatings: value);
      case 'Focal Length':
        return exifData.copyWith(focalLength: value);
      case 'Aperture Value':
        return exifData.copyWith(apertureValue: value);
      case 'Shutter Speed Value':
        return exifData.copyWith(shutterSpeedValue: value);
      case 'Metering Mode':
        return exifData.copyWith(meteringMode: value);
      case 'Flash':
        return exifData.copyWith(flash: value);
      case 'White Balance':
        return exifData.copyWith(whiteBalance: value);
      case 'Exposure Bias Value':
        return exifData.copyWith(exposureBiasValue: value);
      case 'Lens Model':
        return exifData.copyWith(lensModel: value);
      case 'Lens Serial Number':
        final intValue = int.tryParse(value);
        return exifData.copyWith(lensSerialNumber: intValue);
      case 'Focal Length in 35mm Film':
        return exifData.copyWith(focalLengthIn35mmFilm: value);
      case 'Pixel X Dimension':
        return exifData.copyWith(pixelXDimension: value);
      case 'Pixel Y Dimension':
        return exifData.copyWith(pixelYDimension: value);
      case 'Latitude':
        final doubleValue = double.tryParse(value);
        return exifData.copyWith(latitude: doubleValue);
      case 'Longitude':
        final doubleValue = double.tryParse(value);
        return exifData.copyWith(longitude: doubleValue);
      case 'Altitude':
        final doubleValue = double.tryParse(value);
        return exifData.copyWith(altitude: doubleValue);
      case 'GPS Processing Method':
        return exifData.copyWith(gpsProcessingMethod: value);
      case 'GPS Datestamp':
        return exifData.copyWith(gpsDatestamp: value);
      case 'GPS Map Datum':
        return exifData.copyWith(gpsMapDatum: value);
      case 'Color Space':
        return exifData.copyWith(colorSpace: value);
      case 'User Comment':
        return exifData.copyWith(userComment: value);
      case 'Copyright':
        return exifData.copyWith(copyright: value);
      case 'Artist':
        return exifData.copyWith(artist: value);
      default:
        return exifData;
    }
  }
}
