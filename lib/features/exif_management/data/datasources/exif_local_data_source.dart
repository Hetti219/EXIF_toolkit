import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:native_exif/native_exif.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../services/exif_fields.dart';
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
      final Exif exif = await Exif.fromPath(imageFile.path);
      try {
        final Map<String, dynamic> exifMap = <String, dynamic>{};

        // The tags come from the table of the verified tags, so every field is
        // read with the tag AndroidX understands. The ISO speed used to be
        // bound to the wrong tag here.
        for (final ExifFieldDescriptor field in ExifFields.all) {
          final Object? value = await exif.getAttribute(field.tag);
          if (value != null) {
            exifMap[field.label] = value;
          }
        }

        return ExifDataModel.fromMap(exifMap);
      } finally {
        // The package documents that the native interface has to be closed
        // again, otherwise its memory grows with every image.
        await exif.close();
      }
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
      final File externalFile = await _moveImageToExternalStorage(imageFile);
      final Exif exif = await Exif.fromPath(externalFile.path);
      try {
        await _write(exif, 'Date Time Original', exifData.dateTimeOriginal);
        await _write(exif, 'Make', exifData.make);
        await _write(exif, 'Model', exifData.model);
        await _write(exif, 'Software', exifData.software);
        await _write(exif, 'Orientation', exifData.orientation);
        await _write(exif, 'Exposure Time', exifData.exposureTime);
        await _write(exif, 'F Number', exifData.fNumber);
        await _write(exif, 'ISO Speed Ratings', exifData.isoSpeedRatings);
        await _write(exif, 'Focal Length', exifData.focalLength);
        await _write(exif, 'Aperture Value', exifData.apertureValue);
        await _write(exif, 'Shutter Speed Value', exifData.shutterSpeedValue);
        await _write(exif, 'Metering Mode', exifData.meteringMode);
        await _write(exif, 'Flash', exifData.flash);
        await _write(exif, 'White Balance', exifData.whiteBalance);
        await _write(exif, 'Exposure Bias Value', exifData.exposureBiasValue);
        await _write(exif, 'Lens Model', exifData.lensModel);
        await _write(exif, 'Lens Serial Number', exifData.lensSerialNumber);
        await _write(
          exif,
          'Focal Length in 35mm Film',
          exifData.focalLengthIn35mmFilm,
        );
        await _write(exif, 'Pixel X Dimension', exifData.pixelXDimension);
        await _write(exif, 'Pixel Y Dimension', exifData.pixelYDimension);
        await _write(exif, 'Latitude', exifData.latitude);
        await _write(exif, 'Longitude', exifData.longitude);
        await _write(exif, 'Altitude', exifData.altitude);
        await _write(
          exif,
          'GPS Processing Method',
          exifData.gpsProcessingMethod,
        );
        await _write(exif, 'GPS Datestamp', exifData.gpsDatestamp);
        await _write(exif, 'GPS Map Datum', exifData.gpsMapDatum);
        await _write(exif, 'Color Space', exifData.colorSpace);
        await _write(exif, 'User Comment', exifData.userComment);
        await _write(exif, 'Copyright', exifData.copyright);
        await _write(exif, 'Artist', exifData.artist);
      } finally {
        await exif.close();
      }
    } catch (e, s) {
      String errorMessage = 'Failed to save EXIF data: $e';
      if (e is PlatformException) {
        errorMessage += '\nPlatform-specific error: ${e.message}';
      }
      debugPrint('Stack Trace: $s');
      throw ExifException(errorMessage);
    }
  }

  /// Writes one value with the tag of its field.
  ///
  /// The native bridge only accepts text, so every value is handed over as a
  /// string. A value that is not set is not written at all.
  Future<void> _write(Exif exif, String label, Object? value) async {
    if (value == null) {
      return;
    }
    final ExifFieldDescriptor? field = ExifFields.byLabel[label];
    if (field == null) {
      return;
    }
    await exif.writeAttribute(field.tag, '$value');
    debugPrint('Saved $label');
  }

  Future<File> _moveImageToExternalStorage(File file) async {
    try {
      final mediaDirectory = Directory(AppConstants.externalStoragePath);
      await mediaDirectory.create(recursive: true);

      final String name = file.path.split('/').last;
      // The extension is taken from the last dot, so a photo with several
      // dots in its name keeps its name.
      final int dot = name.lastIndexOf('.');
      final String base = dot > 0 ? name.substring(0, dot) : name;
      final String extension = dot > 0 ? name.substring(dot + 1) : '';
      final String newFileName = extension.isEmpty
          ? '${base}_modified'
          : '${base}_modified.$extension';
      final String newPath = '${mediaDirectory.path}/$newFileName';

      final File newFile = await file.copy(newPath);
      return newFile;
    } catch (e) {
      throw StorageException('Failed to move image to external storage: $e');
    }
  }
}
