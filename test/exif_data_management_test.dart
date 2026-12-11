import 'dart:io';

import 'package:exif_toolkit/services/exif_data_management.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('native_exif');

  final List<MethodCall> calls = <MethodCall>[];
  Map<String, Object> attributes = <String, Object>{};
  Map<String, Object> singleValues = <String, Object>{};
  Map<String, Object> written = <String, Object>{};
  final Set<String> ignoredTags = <String>{};

  void installMock() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (MethodCall call) async {
      calls.add(call);
      // The argument of initPath is the path of the file, not a map.
      final Map<Object?, Object?> arguments =
          call.arguments is Map<Object?, Object?>
              ? call.arguments as Map<Object?, Object?>
              : <Object?, Object?>{};
      switch (call.method) {
        case 'initPath':
          return 1;
        case 'getAttributes':
          return attributes;
        case 'getAttribute':
          return singleValues[arguments['tag']];
        case 'setAttributes':
          written = Map<String, Object>.from(
              (arguments['values'] as Map<Object?, Object?>?) ??
                  <Object?, Object?>{});
          attributes = <String, Object>{
            for (final MapEntry<String, Object> entry in written.entries)
              if (!ignoredTags.contains(entry.key)) entry.key: entry.value,
          };
          return null;
        case 'close':
          return null;
      }
      return null;
    });
  }

  setUp(() {
    calls.clear();
    attributes = <String, Object>{};
    singleValues = <String, Object>{};
    written = <String, Object>{};
    ignoredTags.clear();
    installMock();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('getExifData', () {
    test('reads the ISO speed from the ISOSpeedRatings tag', () async {
      attributes = <String, Object>{
        'ISOSpeedRatings': '400',
        'Make': 'Canon',
      };

      final Map<String, dynamic> data =
          await ExifDataManagement().getExifData(File('photo.jpg'));

      expect(data['ISO Speed Ratings'], '400');
      expect(data['Make'], 'Canon');
    });

    test('does not return fields the image does not have', () async {
      attributes = <String, Object>{'Make': 'Canon'};

      final Map<String, dynamic> data =
          await ExifDataManagement().getExifData(File('photo.jpg'));

      expect(data.containsKey('Model'), isFalse);
      expect(data.containsKey('Lens Serial Number'), isFalse);
    });

    test('restores the southern and western hemisphere', () async {
      attributes = <String, Object>{
        'GPSLatitude': 6.9271,
        'GPSLongitude': 79.8612,
        'GPSLatitudeRef': 'S',
        'GPSLongitudeRef': 'W',
      };

      final Map<String, dynamic> data =
          await ExifDataManagement().getExifData(File('photo.jpg'));

      expect(data['Latitude'], -6.9271);
      expect(data['Longitude'], -79.8612);
    });

    test('keeps the northern and eastern hemisphere positive', () async {
      attributes = <String, Object>{
        'GPSLatitude': 6.9271,
        'GPSLongitude': 79.8612,
        'GPSLatitudeRef': 'N',
        'GPSLongitudeRef': 'E',
      };

      final Map<String, dynamic> data =
          await ExifDataManagement().getExifData(File('photo.jpg'));

      expect(data['Latitude'], 6.9271);
      expect(data['Longitude'], 79.8612);
    });

    test('closes the native interface again', () async {
      await ExifDataManagement().getExifData(File('photo.jpg'));
      expect(
        calls.where((MethodCall call) => call.method == 'close'),
        isNotEmpty,
      );
    });
  });

  group('buildWritePlan', () {
    test('writes the ISO speed to the ISOSpeedRatings tag', () {
      final ExifWritePlan plan =
          ExifDataManagement.buildWritePlan(<String, dynamic>{
        'ISO Speed Ratings': '400',
      });

      expect(plan.values['ISOSpeedRatings'], '400');
      expect(plan.values.containsKey('ISOSpeed'), isFalse);
    });

    test('writes the coordinates as strings', () {
      final ExifWritePlan plan =
          ExifDataManagement.buildWritePlan(<String, dynamic>{
        'Latitude': -6.9271,
        'Longitude': 79.8612,
      });

      expect(plan.values['GPSLatitude'], isA<String>());
      expect(plan.values['GPSLatitude'], '-6.9271');
      expect(plan.values['GPSLongitude'], isA<String>());
    });

    test('does not write the fields the camera derives', () {
      final ExifWritePlan plan =
          ExifDataManagement.buildWritePlan(<String, dynamic>{
        'Pixel X Dimension': '4000',
        'Lens Serial Number': '12345',
      });

      expect(plan.values, isEmpty);
      expect(plan.isValid, isTrue);
    });

    test('rejects a value AndroidX cannot parse', () {
      final ExifWritePlan plan =
          ExifDataManagement.buildWritePlan(<String, dynamic>{
        'Orientation': 'auto',
      });

      expect(plan.isValid, isFalse);
      expect(plan.errors.first, contains('Orientation'));
    });

    test('requires the coordinates to be set together', () {
      final ExifWritePlan plan =
          ExifDataManagement.buildWritePlan(<String, dynamic>{
        'Latitude': 6.9271,
      });

      expect(plan.isValid, isFalse);
      expect(plan.errors.first, contains('Longitude'));
    });
  });

  group('saveModifiedExif', () {
    late Directory temporaryDirectory;

    setUp(() async {
      temporaryDirectory = await Directory.systemTemp.createTemp('exif');
    });

    tearDown(() async {
      if (temporaryDirectory.existsSync()) {
        await temporaryDirectory.delete(recursive: true);
      }
    });

    test('writes the data to a copy and verifies it', () async {
      final File source = File('${temporaryDirectory.path}/photo.jpg');
      await source.writeAsString('not a real jpeg');
      final ExifDataManagement exif =
          ExifDataManagement(outputDirectory: '${temporaryDirectory.path}/out');

      final ExifSaveResult result = await exif.saveModifiedExif(
        source,
        <String, dynamic>{'Make': 'Canon', 'ISO Speed Ratings': '400'},
      );

      expect(result.ok, isTrue, reason: result.error);
      expect(result.outputPath, endsWith('photo_modified.jpg'));
      expect(result.unverified, isEmpty);
      expect(written['ISOSpeedRatings'], '400');
    });

    test('does not overwrite an earlier export', () async {
      final File source = File('${temporaryDirectory.path}/photo.jpg');
      await source.writeAsString('not a real jpeg');
      final ExifDataManagement exif =
          ExifDataManagement(outputDirectory: '${temporaryDirectory.path}/out');

      await exif.saveModifiedExif(source, <String, dynamic>{'Make': 'Canon'});
      final ExifSaveResult second = await exif
          .saveModifiedExif(source, <String, dynamic>{'Make': 'Canon'});

      expect(second.outputPath, endsWith('photo_modified_1.jpg'));
    });

    test('reports a field that could not be written', () async {
      ignoredTags.add('ISOSpeedRatings');
      final File source = File('${temporaryDirectory.path}/photo.jpg');
      await source.writeAsString('not a real jpeg');
      final ExifDataManagement exif =
          ExifDataManagement(outputDirectory: '${temporaryDirectory.path}/out');

      final ExifSaveResult result = await exif.saveModifiedExif(
        source,
        <String, dynamic>{'ISO Speed Ratings': '400'},
      );

      expect(result.ok, isTrue);
      expect(result.unverified, contains('ISO Speed Ratings'));
    });

    test('does not touch the file when a value is invalid', () async {
      final File source = File('${temporaryDirectory.path}/photo.jpg');
      await source.writeAsString('not a real jpeg');
      final ExifDataManagement exif =
          ExifDataManagement(outputDirectory: '${temporaryDirectory.path}/out');

      final ExifSaveResult result = await exif.saveModifiedExif(
        source,
        <String, dynamic>{'Orientation': 'auto'},
      );

      expect(result.ok, isFalse);
      expect(result.validationErrors, isNotEmpty);
      expect(
        calls.where((MethodCall call) => call.method == 'setAttributes'),
        isEmpty,
      );
    });

    test('fails without an image', () async {
      final ExifSaveResult result = await ExifDataManagement()
          .saveModifiedExif(null, <String, dynamic>{'Make': 'Canon'});

      expect(result.ok, isFalse);
      expect(result.error, contains('No image'));
    });
  });

  group('buildOutputFileName', () {
    test('keeps the whole name of a file with several dots', () {
      expect(
        ExifDataManagement.buildOutputFileName('/a/b/my.photo.2024.jpg'),
        'my.photo.2024_modified.jpg',
      );
    });

    test('does not add an extension to a file without one', () {
      expect(
        ExifDataManagement.buildOutputFileName('/a/b/photo'),
        'photo_modified',
      );
    });
  });
}
