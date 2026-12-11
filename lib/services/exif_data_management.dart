import 'dart:io';

import 'package:native_exif/native_exif.dart';

import 'exif_fields.dart';
import 'exif_value_codec.dart';

/// The validated set of tags that should be written to an image.
class ExifWritePlan {
  const ExifWritePlan({required this.values, required this.errors});

  /// Tag name to encoded value, ready to be handed to `native_exif`.
  final Map<String, String> values;

  /// One message per field that could not be encoded.
  final List<String> errors;

  bool get isValid => errors.isEmpty;
}

/// The outcome of an attempt to write EXIF data.
class ExifSaveResult {
  const ExifSaveResult.success(
    this.outputPath, {
    this.unverified = const <String>[],
  })  : error = null,
        cause = null,
        validationErrors = const <String>[];

  const ExifSaveResult.failure(
    this.error, {
    this.validationErrors = const <String>[],
    this.cause,
  })  : outputPath = null,
        unverified = const <String>[];

  /// The path of the written copy, `null` when the save failed.
  final String? outputPath;

  /// A summary of what went wrong, `null` when the save succeeded.
  final String? error;

  /// One message per field that was rejected before anything was written.
  final List<String> validationErrors;

  /// Labels of the tags that could not be read back after writing.
  final List<String> unverified;

  /// The exception that caused the failure, when there was one.
  ///
  /// A [FileSystemException] means the app is not allowed to write to the
  /// output directory yet.
  final Object? cause;

  bool get ok => error == null;
}

/// Reads and writes the EXIF data of images.
class ExifDataManagement {
  /// The directory the modified copies are written to by default.
  static const String defaultOutputDirectory =
      '/storage/emulated/0/Android/media/io.github.hetti219/EXIF Toolkit';

  ExifDataManagement({this.outputDirectory = defaultOutputDirectory});

  /// The directory the modified copies are written to.
  final String outputDirectory;

  /// Reads the EXIF data of [imageFile].
  ///
  /// Only tags that are actually present are returned, so the user is not
  /// shown empty fields. The bulk `getAttributes()` call is used first and the
  /// remaining tags are fetched one by one, which keeps the number of platform
  /// channel round trips well below one per tag.
  Future<Map<String, dynamic>> getExifData(File imageFile) async {
    final exif = await Exif.fromPath(imageFile.path);
    try {
      final attributes = await exif.getAttributes() ?? <String, Object>{};
      final data = <String, dynamic>{};

      for (final ExifFieldDescriptor field in ExifFields.all) {
        if (!field.bulk) {
          continue;
        }
        final Object? value = attributes[field.tag];
        if (value != null) {
          data[field.label] = value;
        }
      }

      for (final ExifFieldDescriptor field in ExifFields.all) {
        if (field.bulk) {
          continue;
        }
        final Object? value = await exif.getAttribute(field.tag);
        if (value != null) {
          data[field.label] = value;
        }
      }

      await _restoreHemisphere(exif, attributes, data);
      return data;
    } finally {
      await exif.close();
    }
  }

  /// Restores the hemisphere of the GPS coordinates.
  ///
  /// `native_exif` returns the absolute value of the coordinates and keeps the
  /// hemisphere in separate reference tags. Without this the coordinates of a
  /// photo taken in the southern or western hemisphere would be displayed - and
  /// later saved - at the wrong place on the globe.
  Future<void> _restoreHemisphere(
    Exif exif,
    Map<String, Object> attributes,
    Map<String, dynamic> data,
  ) async {
    final Object? latitude = data[ExifFields.latitude.label];
    if (latitude is num) {
      final String? reference =
          await _reference(exif, attributes, ExifFields.latitudeRefTag);
      data[ExifFields.latitude.label] =
          _applyReference(latitude.toDouble(), reference);
    }

    final Object? longitude = data[ExifFields.longitude.label];
    if (longitude is num) {
      final String? reference =
          await _reference(exif, attributes, ExifFields.longitudeRefTag);
      data[ExifFields.longitude.label] =
          _applyReference(longitude.toDouble(), reference);
    }
  }

  Future<String?> _reference(
    Exif exif,
    Map<String, Object> attributes,
    String tag,
  ) async {
    final Object? bulk = attributes[tag];
    if (bulk is String) {
      return bulk;
    }
    final Object? single = await exif.getAttribute(tag);
    return single is String ? single : null;
  }

  static double _applyReference(double value, String? reference) {
    if (reference == 'S' || reference == 'W') {
      return -value;
    }
    return value;
  }

  /// Validates and encodes every value of [exifData].
  ///
  /// This is a pure function so that the rules can be tested without touching
  /// the file system. Nothing is written when the plan contains an error: a
  /// value AndroidX cannot parse aborts the write with an exception and would
  /// leave the file with a partially applied set of tags.
  static ExifWritePlan buildWritePlan(Map<String, dynamic>? exifData) {
    final values = <String, String>{};
    final errors = <String>[];
    if (exifData == null) {
      return ExifWritePlan(values: values, errors: errors);
    }

    for (final MapEntry<String, dynamic> entry in exifData.entries) {
      final ExifFieldDescriptor? field = ExifFields.byLabel[entry.key];
      if (field == null || field.readOnly) {
        continue;
      }
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(field, entry.value);
      if (encoding.isValid) {
        values[field.tag] = encoding.value!;
      } else if (!encoding.skipped) {
        errors.add('${field.label}: ${encoding.error!}');
      }
    }

    // The native plugin writes both coordinates at once and fails when only
    // one of them is given for an image without GPS data.
    final bool hasLatitude = values.containsKey(ExifFields.latitude.tag);
    final bool hasLongitude = values.containsKey(ExifFields.longitude.tag);
    if (hasLatitude != hasLongitude) {
      errors.add(
        'Latitude and Longitude have to be set together.',
      );
    }

    return ExifWritePlan(values: values, errors: errors);
  }

  /// Writes the modified EXIF data of [sourceFile] to a copy in the output
  /// directory.
  ///
  /// The original image is never modified. The written copy is read back
  /// afterwards so that a value AndroidX silently discarded is reported
  /// instead of being presented as a success.
  Future<ExifSaveResult> saveModifiedExif(
    File? sourceFile,
    Map<String, dynamic>? exifData,
  ) async {
    final ExifWritePlan plan = buildWritePlan(exifData);
    if (!plan.isValid) {
      return ExifSaveResult.failure(
        'Some values could not be saved.',
        validationErrors: plan.errors,
      );
    }
    if (sourceFile == null) {
      return const ExifSaveResult.failure('No image selected.');
    }

    File output;
    try {
      output = await _copyToOutputDirectory(sourceFile);
    } catch (error) {
      return ExifSaveResult.failure(
        'Could not create the output file: $error',
        cause: error,
      );
    }

    try {
      final Exif exif = await Exif.fromPath(output.path);
      try {
        if (plan.values.isNotEmpty) {
          await exif.writeAttributes(plan.values);
        }
      } finally {
        await exif.close();
      }
    } catch (error) {
      return ExifSaveResult.failure(
        'Failed to save EXIF data: $error',
        cause: error,
      );
    }

    final List<String> unverified = await _verify(output, plan.values);
    return ExifSaveResult.success(output.path, unverified: unverified);
  }

  Future<List<String>> _verify(
    File output,
    Map<String, String> written,
  ) async {
    if (written.isEmpty) {
      return const <String>[];
    }
    final List<String> unverified = <String>[];
    final Exif exif = await Exif.fromPath(output.path);
    try {
      final Map<String, Object> attributes =
          await exif.getAttributes() ?? <String, Object>{};
      for (final MapEntry<String, String> entry in written.entries) {
        final ExifFieldDescriptor? field = ExifFields.byTag[entry.key];
        if (field == null) {
          continue;
        }
        final Object? readBack =
            attributes[field.tag] ?? await exif.getAttribute(field.tag);
        if (!ExifValueCodec.matches(field, entry.value, readBack)) {
          unverified.add(field.label);
        }
      }
    } finally {
      await exif.close();
    }
    return unverified;
  }

  Future<File> _copyToOutputDirectory(File source) async {
    final Directory directory = Directory(outputDirectory);
    await directory.create(recursive: true);
    final File target =
        await _uniqueTarget(directory, buildOutputFileName(source.path));
    return source.copy(target.path);
  }

  /// Builds the name of the exported copy.
  ///
  /// The extension is taken from the last dot of the file name, not from the
  /// first one, so `my.photo.2024.jpg` does not become `my_modified.jpg`.
  static String buildOutputFileName(String path) {
    final String name = path.split('/').last;
    final int dot = name.lastIndexOf('.');
    final String base = dot > 0 ? name.substring(0, dot) : name;
    final String extension = dot > 0 ? name.substring(dot + 1) : '';
    final String safeBase = base.isEmpty ? 'image' : base;
    if (extension.isEmpty) {
      return '${safeBase}_modified';
    }
    return '${safeBase}_modified.$extension';
  }

  /// Finds a free file name so that an earlier export is never overwritten.
  static Future<File> _uniqueTarget(
      Directory directory, String fileName) async {
    final int dot = fileName.lastIndexOf('.');
    final String base = dot > 0 ? fileName.substring(0, dot) : fileName;
    final String extension = dot > 0 ? fileName.substring(dot) : '';

    File candidate = File('${directory.path}/$fileName');
    int counter = 1;
    while (await candidate.exists()) {
      candidate = File(
        '${directory.path}/${base}_$counter$extension',
      );
      counter++;
    }
    return candidate;
  }
}
