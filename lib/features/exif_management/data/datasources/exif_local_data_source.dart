import 'dart:io';
import 'dart:developer';
import 'package:flutter/services.dart';
import 'package:flutter_exif_plugin/tags.dart';
import 'package:native_exif/native_exif.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/constants/app_constants.dart';
import '../models/exif_data_model.dart';

abstract class ExifLocalDataSource {
  Future<ExifDataModel> getExifData(File imageFile);
  Future<void> saveExifData({
    required File imageFile,
    required ExifDataModel exifData,
  });
}

class ExifLocalDataSourceImpl implements ExifLocalDataSource {
  @override
  Future<ExifDataModel> getExifData(File imageFile) async {
    try {
      final exif = await Exif.fromPath(imageFile.path);

      final exifMap = <String, dynamic>{};

      exifMap['Date Time Original'] = await exif.getAttribute(TAG_DATETIME_ORIGINAL);
      exifMap['Make'] = await exif.getAttribute(TAG_MAKE);
      exifMap['Model'] = await exif.getAttribute(TAG_MODEL);
      exifMap['Software'] = await exif.getAttribute(TAG_SOFTWARE);
      exifMap['Orientation'] = await exif.getAttribute(TAG_ORIENTATION);

      exifMap['Exposure Time'] = await exif.getAttribute(TAG_EXPOSURE_TIME);
      exifMap['F Number'] = await exif.getAttribute(TAG_F_NUMBER);
      exifMap['ISO Speed Ratings'] = await exif.getAttribute(TAG_ISO_SPEED);
      exifMap['Focal Length'] = await exif.getAttribute(TAG_FOCAL_LENGTH);
      exifMap['Aperture Value'] = await exif.getAttribute(TAG_APERTURE_VALUE);
      exifMap['Shutter Speed Value'] = await exif.getAttribute(TAG_SHUTTER_SPEED_VALUE);
      exifMap['Metering Mode'] = await exif.getAttribute(TAG_METERING_MODE);
      exifMap['Flash'] = await exif.getAttribute(TAG_FLASH);
      exifMap['White Balance'] = await exif.getAttribute(TAG_WHITE_BALANCE);
      exifMap['Exposure Bias Value'] = await exif.getAttribute(TAG_EXPOSURE_BIAS_VALUE);

      exifMap['Lens Model'] = await exif.getAttribute(TAG_LENS_MODEL);
      exifMap['Lens Serial Number'] = await exif.getAttribute(TAG_LENS_SERIAL_NUMBER);
      exifMap['Focal Length in 35mm Film'] = await exif.getAttribute(TAG_FOCAL_LENGTH_IN_35MM_FILM);

      exifMap['Pixel X Dimension'] = await exif.getAttribute(TAG_PIXEL_X_DIMENSION);
      exifMap['Pixel Y Dimension'] = await exif.getAttribute(TAG_PIXEL_Y_DIMENSION);

      exifMap['Latitude'] = await exif.getAttribute(TAG_GPS_LATITUDE);
      exifMap['Longitude'] = await exif.getAttribute(TAG_GPS_LONGITUDE);
      exifMap['Altitude'] = await exif.getAttribute(TAG_GPS_ALTITUDE);
      exifMap['GPS Processing Method'] = await exif.getAttribute(TAG_GPS_PROCESSING_METHOD);
      exifMap['GPS Datestamp'] = await exif.getAttribute(TAG_GPS_DATESTAMP);
      exifMap['GPS Map Datum'] = await exif.getAttribute(TAG_GPS_MAP_DATUM);

      exifMap['Color Space'] = await exif.getAttribute(TAG_COLOR_SPACE);
      exifMap['User Comment'] = await exif.getAttribute(TAG_USER_COMMENT);
      exifMap['Copyright'] = await exif.getAttribute(TAG_COPYRIGHT);
      exifMap['Artist'] = await exif.getAttribute(TAG_ARTIST);

      return ExifDataModel.fromMap(exifMap);
    } catch (e) {
      throw ExifException('Failed to read EXIF data: $e');
    }
  }

  @override
  Future<void> saveExifData({
    required File imageFile,
    required ExifDataModel exifData,
  }) async {
    try {
      final externalFile = await _moveImageToExternalStorage(imageFile);
      final exif = await Exif.fromPath(externalFile.path);

      if (exifData.dateTimeOriginal != null) {
        await exif.writeAttribute(TAG_DATETIME_ORIGINAL, exifData.dateTimeOriginal!);
        log('Saved Date time');
      }
      if (exifData.make != null) {
        await exif.writeAttribute(TAG_MAKE, exifData.make!);
        log('Saved make');
      }
      if (exifData.model != null) {
        await exif.writeAttribute(TAG_MODEL, exifData.model!);
        log('Saved model');
      }
      if (exifData.software != null) {
        await exif.writeAttribute(TAG_SOFTWARE, exifData.software!);
        log('Saved Software');
      }
      if (exifData.orientation != null) {
        await exif.writeAttribute(TAG_ORIENTATION, exifData.orientation!);
        log('Saved Orientation');
      }

      if (exifData.exposureTime != null) {
        await exif.writeAttribute(TAG_EXPOSURE_TIME, exifData.exposureTime!);
        log('Saved exposure time');
      }
      if (exifData.fNumber != null) {
        await exif.writeAttribute(TAG_F_NUMBER, exifData.fNumber!);
        log('Saved f number');
      }
      if (exifData.isoSpeedRatings != null) {
        await exif.writeAttribute(TAG_ISO_SPEED, exifData.isoSpeedRatings!);
        log('Saved iso speed');
      }
      if (exifData.focalLength != null) {
        await exif.writeAttribute(TAG_FOCAL_LENGTH, exifData.focalLength!);
        log('Saved focal len');
      }
      if (exifData.apertureValue != null) {
        await exif.writeAttribute(TAG_APERTURE_VALUE, exifData.apertureValue!);
        log('Saved Aperture Value');
      }
      if (exifData.shutterSpeedValue != null) {
        await exif.writeAttribute(TAG_SHUTTER_SPEED_VALUE, exifData.shutterSpeedValue!);
        log('Saved Shutter Speed Value');
      }
      if (exifData.meteringMode != null) {
        await exif.writeAttribute(TAG_METERING_MODE, exifData.meteringMode!);
        log('Saved metering');
      }
      if (exifData.flash != null) {
        await exif.writeAttribute(TAG_FLASH, exifData.flash!);
        log('Saved flash');
      }
      if (exifData.whiteBalance != null) {
        await exif.writeAttribute(TAG_WHITE_BALANCE, exifData.whiteBalance!);
        log('Saved white bal');
      }
      if (exifData.exposureBiasValue != null) {
        await exif.writeAttribute(TAG_EXPOSURE_BIAS_VALUE, exifData.exposureBiasValue!);
        log('Saved Exposure bias value');
      }

      if (exifData.lensModel != null) {
        await exif.writeAttribute(TAG_LENS_MODEL, exifData.lensModel!);
        log('Saved lens model');
      }
      if (exifData.lensSerialNumber != null) {
        await exif.writeAttribute(TAG_LENS_SERIAL_NUMBER, exifData.lensSerialNumber!);
        log('Saved serial no');
      }
      if (exifData.focalLengthIn35mmFilm != null) {
        await exif.writeAttribute(TAG_FOCAL_LENGTH_IN_35MM_FILM, exifData.focalLengthIn35mmFilm!);
        log('Saved focal len 35');
      }

      if (exifData.pixelXDimension != null) {
        await exif.writeAttribute(TAG_PIXEL_X_DIMENSION, exifData.pixelXDimension!);
        log('Saved pixel x');
      }
      if (exifData.pixelYDimension != null) {
        await exif.writeAttribute(TAG_PIXEL_Y_DIMENSION, exifData.pixelYDimension!);
        log('Saved pixel y');
      }

      if (exifData.latitude != null) {
        await exif.writeAttribute(TAG_GPS_LATITUDE, exifData.latitude!);
        log('Saved lat');
      }
      if (exifData.longitude != null) {
        await exif.writeAttribute(TAG_GPS_LONGITUDE, exifData.longitude!);
        log('Saved lon');
      }
      if (exifData.altitude != null) {
        await exif.writeAttribute(TAG_GPS_ALTITUDE, exifData.altitude!);
        log('Saved alt');
      }
      if (exifData.gpsProcessingMethod != null) {
        await exif.writeAttribute(TAG_GPS_PROCESSING_METHOD, exifData.gpsProcessingMethod!);
        log('Saved GPS Processing Method');
      }
      if (exifData.gpsDatestamp != null) {
        await exif.writeAttribute(TAG_GPS_DATESTAMP, exifData.gpsDatestamp!);
        log('Saved GPS Datestamp');
      }
      if (exifData.gpsMapDatum != null) {
        await exif.writeAttribute(TAG_GPS_MAP_DATUM, exifData.gpsMapDatum!);
        log('Saved GPS Map Datum');
      }

      if (exifData.colorSpace != null) {
        await exif.writeAttribute(TAG_COLOR_SPACE, exifData.colorSpace!);
        log('Saved Color Space');
      }
      if (exifData.userComment != null) {
        await exif.writeAttribute(TAG_USER_COMMENT, exifData.userComment!);
        log('Saved User Comment');
      }
      if (exifData.copyright != null) {
        await exif.writeAttribute(TAG_COPYRIGHT, exifData.copyright!);
        log('Saved Copyright');
      }
      if (exifData.artist != null) {
        await exif.writeAttribute(TAG_ARTIST, exifData.artist!);
        log('Saved Artist');
      }
    } catch (e, s) {
      String errorMessage = 'Failed to save EXIF data: $e';
      if (e is PlatformException) {
        errorMessage += '\nPlatform-specific error: ${e.message}';
      }
      log('Stack Trace: $s');
      throw ExifException(errorMessage);
    }
  }

  Future<File> _moveImageToExternalStorage(File file) async {
    try {
      final mediaDirectory = Directory(AppConstants.externalStoragePath);
      await mediaDirectory.create(recursive: true);

      final originalFileNameWithoutExtension = file.path.split('/').last.split('.').first;
      final newFileName = '${originalFileNameWithoutExtension}_modified.${file.path.split('.').last}';
      final newPath = '${mediaDirectory.path}/$newFileName';

      final newFile = await file.copy(newPath);
      return newFile;
    } catch (e) {
      throw StorageException('Failed to move image to external storage: $e');
    }
  }
}