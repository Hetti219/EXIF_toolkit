import '../../domain/entities/exif_data.dart';

class ExifDataModel extends ExifData {
  const ExifDataModel({
    super.dateTimeOriginal,
    super.make,
    super.model,
    super.software,
    super.orientation,
    super.exposureTime,
    super.fNumber,
    super.isoSpeedRatings,
    super.focalLength,
    super.apertureValue,
    super.shutterSpeedValue,
    super.meteringMode,
    super.flash,
    super.whiteBalance,
    super.exposureBiasValue,
    super.lensModel,
    super.lensSerialNumber,
    super.focalLengthIn35mmFilm,
    super.pixelXDimension,
    super.pixelYDimension,
    super.latitude,
    super.longitude,
    super.altitude,
    super.gpsProcessingMethod,
    super.gpsDatestamp,
    super.gpsMapDatum,
    super.colorSpace,
    super.userComment,
    super.copyright,
    super.artist,
  });

  factory ExifDataModel.fromMap(Map<String, dynamic> map) {
    return ExifDataModel(
      dateTimeOriginal: _text(map['Date Time Original']),
      make: _text(map['Make']),
      model: _text(map['Model']),
      software: _text(map['Software']),
      orientation: _text(map['Orientation']),
      exposureTime: _text(map['Exposure Time']),
      fNumber: _text(map['F Number']),
      isoSpeedRatings: _text(map['ISO Speed Ratings']),
      focalLength: _text(map['Focal Length']),
      apertureValue: _text(map['Aperture Value']),
      shutterSpeedValue: _text(map['Shutter Speed Value']),
      meteringMode: _text(map['Metering Mode']),
      flash: _text(map['Flash']),
      whiteBalance: _text(map['White Balance']),
      exposureBiasValue: _text(map['Exposure Bias Value']),
      lensModel: _text(map['Lens Model']),
      lensSerialNumber: _number(map['Lens Serial Number']),
      focalLengthIn35mmFilm: _text(map['Focal Length in 35mm Film']),
      pixelXDimension: _text(map['Pixel X Dimension']),
      pixelYDimension: _text(map['Pixel Y Dimension']),
      latitude: _decimal(map['Latitude']),
      longitude: _decimal(map['Longitude']),
      altitude: _decimal(map['Altitude']),
      gpsProcessingMethod: _text(map['GPS Processing Method']),
      gpsDatestamp: _text(map['GPS Datestamp']),
      gpsMapDatum: _text(map['GPS Map Datum']),
      colorSpace: _text(map['Color Space']),
      userComment: _text(map['User Comment']),
      copyright: _text(map['Copyright']),
      artist: _text(map['Artist']),
    );
  }

  /// The value of a field as text.
  static String? _text(Object? value) => value?.toString();

  /// The value of a field as a whole number.
  static int? _number(Object? value) {
    if (value is int) {
      return value;
    }
    return int.tryParse('$value');
  }

  /// The value of a field as a decimal number.
  static double? _decimal(Object? value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse('$value');
  }

  factory ExifDataModel.fromEntity(ExifData exifData) {
    return ExifDataModel(
      dateTimeOriginal: exifData.dateTimeOriginal,
      make: exifData.make,
      model: exifData.model,
      software: exifData.software,
      orientation: exifData.orientation,
      exposureTime: exifData.exposureTime,
      fNumber: exifData.fNumber,
      isoSpeedRatings: exifData.isoSpeedRatings,
      focalLength: exifData.focalLength,
      apertureValue: exifData.apertureValue,
      shutterSpeedValue: exifData.shutterSpeedValue,
      meteringMode: exifData.meteringMode,
      flash: exifData.flash,
      whiteBalance: exifData.whiteBalance,
      exposureBiasValue: exifData.exposureBiasValue,
      lensModel: exifData.lensModel,
      lensSerialNumber: exifData.lensSerialNumber,
      focalLengthIn35mmFilm: exifData.focalLengthIn35mmFilm,
      pixelXDimension: exifData.pixelXDimension,
      pixelYDimension: exifData.pixelYDimension,
      latitude: exifData.latitude,
      longitude: exifData.longitude,
      altitude: exifData.altitude,
      gpsProcessingMethod: exifData.gpsProcessingMethod,
      gpsDatestamp: exifData.gpsDatestamp,
      gpsMapDatum: exifData.gpsMapDatum,
      colorSpace: exifData.colorSpace,
      userComment: exifData.userComment,
      copyright: exifData.copyright,
      artist: exifData.artist,
    );
  }
}
