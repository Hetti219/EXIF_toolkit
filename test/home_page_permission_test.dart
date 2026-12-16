import 'dart:convert';
import 'dart:io';

import 'package:exif_toolkit/app_messenger.dart';
import 'package:exif_toolkit/pages/home_page.dart';
import 'package:exif_toolkit/services/exif_data_management.dart';
import 'package:exif_toolkit/services/storage_permission_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';

/// A one pixel image that the page can show.
const String _onePixelPng =
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

/// A service whose first write fails because the app may not write yet.
class _FlakyExifManagement extends ExifDataManagement {
  _FlakyExifManagement();

  /// How often the data was written.
  int saveAttempts = 0;

  @override
  Future<Map<String, dynamic>> getExifData(File imageFile) async {
    return <String, dynamic>{'Artist': 'Someone'};
  }

  @override
  Future<ExifSaveResult> saveModifiedExif(
    File? sourceFile,
    Map<String, dynamic>? exifData,
  ) async {
    saveAttempts++;
    if (saveAttempts == 1) {
      return const ExifSaveResult.failure(
        'Could not create the output file: Permission denied',
        cause: FileSystemException('Permission denied', ''),
      );
    }
    return const ExifSaveResult.success('/tmp/output.jpg');
  }
}

/// A service that grants the access to the storage.
class _GrantingStoragePermissionService extends StoragePermissionService {
  _GrantingStoragePermissionService();

  /// How often the access was asked for.
  int requests = 0;

  @override
  Future<StorageAccess> ensureAccess() async {
    requests++;
    return StorageAccess.granted;
  }
}

/// A service that refuses the access to the storage.
class _RefusingStoragePermissionService extends StoragePermissionService {
  _RefusingStoragePermissionService();

  /// How often the access was asked for.
  int requests = 0;

  @override
  Future<StorageAccess> ensureAccess() async {
    requests++;
    return StorageAccess.denied;
  }
}

void main() {
  late Directory directory;
  late File image;

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('exif_toolkit_test');
    image = File('${directory.path}/photo.png');
    await image.writeAsBytes(base64Decode(_onePixelPng));
  });

  tearDown(() async {
    await directory.delete(recursive: true);
  });

  Future<void> pickImage(
    WidgetTester tester, {
    required ExifDataManagement exifManagement,
    required StoragePermissionService storagePermission,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        scaffoldMessengerKey: appMessengerKey,
        home: HomePage(
          exifManagement: exifManagement,
          storagePermission: storagePermission,
          pickImage: (ImageSource source) async => image,
        ),
      ),
    );

    await tester.tap(find.text('Select image to access EXIF data'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Photo Library'));
    await tester.pumpAndSettle();
  }

  testWidgets('does not ask for the access while an image is picked',
      (WidgetTester tester) async {
    final _FlakyExifManagement exif = _FlakyExifManagement();
    final _GrantingStoragePermissionService permission =
        _GrantingStoragePermissionService();

    await pickImage(
      tester,
      exifManagement: exif,
      storagePermission: permission,
    );

    expect(permission.requests, 0);
    expect(exif.saveAttempts, 0);
  });

  testWidgets('asks for the access when the write fails and writes again',
      (WidgetTester tester) async {
    final _FlakyExifManagement exif = _FlakyExifManagement();
    final _GrantingStoragePermissionService permission =
        _GrantingStoragePermissionService();

    await pickImage(
      tester,
      exifManagement: exif,
      storagePermission: permission,
    );

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Save Modified EXIF'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Modified EXIF'));
    await tester.pumpAndSettle();

    expect(permission.requests, 1);
    expect(exif.saveAttempts, 2);
    expect(find.textContaining('EXIF data saved to'), findsOneWidget);
  });

  testWidgets('explains the missing access when it is refused',
      (WidgetTester tester) async {
    final _FlakyExifManagement exif = _FlakyExifManagement();
    final _RefusingStoragePermissionService permission =
        _RefusingStoragePermissionService();

    await pickImage(
      tester,
      exifManagement: exif,
      storagePermission: permission,
    );

    await tester.ensureVisible(
      find.widgetWithText(ElevatedButton, 'Save Modified EXIF'),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ElevatedButton, 'Save Modified EXIF'));
    await tester.pumpAndSettle();

    expect(permission.requests, 1);
    //The image was not written a second time without the access.
    expect(exif.saveAttempts, 1);
    expect(
      find.text(
          'The app needs access to all files to write the modified image.'),
      findsOneWidget,
    );
    expect(find.text('Settings'), findsOneWidget);
  });
}
