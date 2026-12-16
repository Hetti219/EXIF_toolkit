import 'package:equatable/equatable.dart';

class ExifData extends Equatable {
  const ExifData({
    this.dateTimeOriginal,
    this.make,
    this.model,
    this.software,
    this.orientation,
    this.exposureTime,
    this.fNumber,
    this.isoSpeedRatings,
    this.focalLength,
    this.apertureValue,
    this.shutterSpeedValue,
    this.meteringMode,
    this.flash,
    this.whiteBalance,
    this.exposureBiasValue,
    this.lensModel,
    this.lensSerialNumber,
    this.focalLengthIn35mmFilm,
    this.pixelXDimension,
    this.pixelYDimension,
    this.latitude,
    this.longitude,
    this.altitude,
    this.gpsProcessingMethod,
    this.gpsDatestamp,
    this.gpsMapDatum,
    this.colorSpace,
    this.userComment,
    this.copyright,
    this.artist,
  });

  final String? dateTimeOriginal;
  final String? make;
  final String? model;
  final String? software;
  final String? orientation;
  final String? exposureTime;
  final String? fNumber;
  final String? isoSpeedRatings;
  final String? focalLength;
  final String? apertureValue;
  final String? shutterSpeedValue;
  final String? meteringMode;
  final String? flash;
  final String? whiteBalance;
  final String? exposureBiasValue;
  final String? lensModel;
  final int? lensSerialNumber;
  final String? focalLengthIn35mmFilm;
  final String? pixelXDimension;
  final String? pixelYDimension;
  final double? latitude;
  final double? longitude;
  final double? altitude;
  final String? gpsProcessingMethod;
  final String? gpsDatestamp;
  final String? gpsMapDatum;
  final String? colorSpace;
  final String? userComment;
  final String? copyright;
  final String? artist;

  @override
  List<Object?> get props => [
        dateTimeOriginal,
        make,
        model,
        software,
        orientation,
        exposureTime,
        fNumber,
        isoSpeedRatings,
        focalLength,
        apertureValue,
        shutterSpeedValue,
        meteringMode,
        flash,
        whiteBalance,
        exposureBiasValue,
        lensModel,
        lensSerialNumber,
        focalLengthIn35mmFilm,
        pixelXDimension,
        pixelYDimension,
        latitude,
        longitude,
        altitude,
        gpsProcessingMethod,
        gpsDatestamp,
        gpsMapDatum,
        colorSpace,
        userComment,
        copyright,
        artist,
      ];

  ExifData copyWith({
    String? dateTimeOriginal,
    String? make,
    String? model,
    String? software,
    String? orientation,
    String? exposureTime,
    String? fNumber,
    String? isoSpeedRatings,
    String? focalLength,
    String? apertureValue,
    String? shutterSpeedValue,
    String? meteringMode,
    String? flash,
    String? whiteBalance,
    String? exposureBiasValue,
    String? lensModel,
    int? lensSerialNumber,
    String? focalLengthIn35mmFilm,
    String? pixelXDimension,
    String? pixelYDimension,
    double? latitude,
    double? longitude,
    double? altitude,
    String? gpsProcessingMethod,
    String? gpsDatestamp,
    String? gpsMapDatum,
    String? colorSpace,
    String? userComment,
    String? copyright,
    String? artist,
  }) {
    return ExifData(
      dateTimeOriginal: dateTimeOriginal ?? this.dateTimeOriginal,
      make: make ?? this.make,
      model: model ?? this.model,
      software: software ?? this.software,
      orientation: orientation ?? this.orientation,
      exposureTime: exposureTime ?? this.exposureTime,
      fNumber: fNumber ?? this.fNumber,
      isoSpeedRatings: isoSpeedRatings ?? this.isoSpeedRatings,
      focalLength: focalLength ?? this.focalLength,
      apertureValue: apertureValue ?? this.apertureValue,
      shutterSpeedValue: shutterSpeedValue ?? this.shutterSpeedValue,
      meteringMode: meteringMode ?? this.meteringMode,
      flash: flash ?? this.flash,
      whiteBalance: whiteBalance ?? this.whiteBalance,
      exposureBiasValue: exposureBiasValue ?? this.exposureBiasValue,
      lensModel: lensModel ?? this.lensModel,
      lensSerialNumber: lensSerialNumber ?? this.lensSerialNumber,
      focalLengthIn35mmFilm:
          focalLengthIn35mmFilm ?? this.focalLengthIn35mmFilm,
      pixelXDimension: pixelXDimension ?? this.pixelXDimension,
      pixelYDimension: pixelYDimension ?? this.pixelYDimension,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      altitude: altitude ?? this.altitude,
      gpsProcessingMethod: gpsProcessingMethod ?? this.gpsProcessingMethod,
      gpsDatestamp: gpsDatestamp ?? this.gpsDatestamp,
      gpsMapDatum: gpsMapDatum ?? this.gpsMapDatum,
      colorSpace: colorSpace ?? this.colorSpace,
      userComment: userComment ?? this.userComment,
      copyright: copyright ?? this.copyright,
      artist: artist ?? this.artist,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'Date Time Original': dateTimeOriginal,
      'Make': make,
      'Model': model,
      'Software': software,
      'Orientation': orientation,
      'Exposure Time': exposureTime,
      'F Number': fNumber,
      'ISO Speed Ratings': isoSpeedRatings,
      'Focal Length': focalLength,
      'Aperture Value': apertureValue,
      'Shutter Speed Value': shutterSpeedValue,
      'Metering Mode': meteringMode,
      'Flash': flash,
      'White Balance': whiteBalance,
      'Exposure Bias Value': exposureBiasValue,
      'Lens Model': lensModel,
      'Lens Serial Number': lensSerialNumber,
      'Focal Length in 35mm Film': focalLengthIn35mmFilm,
      'Pixel X Dimension': pixelXDimension,
      'Pixel Y Dimension': pixelYDimension,
      'Latitude': latitude,
      'Longitude': longitude,
      'Altitude': altitude,
      'GPS Processing Method': gpsProcessingMethod,
      'GPS Datestamp': gpsDatestamp,
      'GPS Map Datum': gpsMapDatum,
      'Color Space': colorSpace,
      'User Comment': userComment,
      'Copyright': copyright,
      'Artist': artist,
    };
  }
}
