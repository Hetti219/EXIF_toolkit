import 'dart:io';

import 'package:exif_toolkit/services/storage_permission_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// The channel of the permission handler.
const MethodChannel _channel =
    MethodChannel('flutter.baseflow.com/permissions/methods');

/// The value of the all files access permission.
const int _manageExternalStorage = 22;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  //The status of the permission for every check that is asked for.
  late List<int> statusSequence;

  //The status the request of the permission answers with.
  late int requestResult;

  //The calls that were made to the permission handler.
  late List<MethodCall> calls;

  setUp(() {
    statusSequence = <int>[0];
    requestResult = 0;
    calls = <MethodCall>[];
    int check = 0;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, (MethodCall call) async {
      calls.add(call);
      switch (call.method) {
        case 'checkPermissionStatus':
          final int index =
              check < statusSequence.length ? check : statusSequence.length - 1;
          check++;
          return statusSequence[index];
        case 'requestPermissions':
          final List<dynamic> permissions = call.arguments as List<dynamic>;
          return <int, int>{
            for (final dynamic permission in permissions)
              permission as int: requestResult,
          };
        default:
          return null;
      }
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_channel, null);
  });

  test('the all files access is only asked for in the permission service', () {
    // The permission may only be asked for in the permission service, so that
    // it cannot creep back into the start of the app.
    final List<File> sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((File file) => file.path.endsWith('.dart'))
        .toList();
    final List<String> offenders = <String>[];
    for (final File file in sources) {
      if (file.path.endsWith('storage_permission_service.dart')) {
        continue;
      }
      if (file.readAsStringSync().contains('manageExternalStorage')) {
        offenders.add(file.path);
      }
    }
    expect(
      offenders,
      isEmpty,
      reason: 'The all files access may only be asked for in the permission '
          'service, so it is not requested when the app starts.',
    );
  });

  test('does not ask for a permission that is already granted', () async {
    statusSequence = <int>[1];

    final StorageAccess access =
        await const StoragePermissionService().ensureAccess();

    expect(access, StorageAccess.granted);
    expect(
      calls.where((MethodCall call) => call.method == 'requestPermissions'),
      isEmpty,
    );
  });

  test('returns granted when the user grants the permission', () async {
    statusSequence = <int>[0];
    requestResult = 1;

    final StorageAccess access =
        await const StoragePermissionService().ensureAccess();

    expect(access, StorageAccess.granted);
    final MethodCall request = calls.firstWhere(
      (MethodCall call) => call.method == 'requestPermissions',
    );
    expect(request.arguments, <int>[_manageExternalStorage]);
  });

  test('returns denied when the user refuses the permission', () async {
    statusSequence = <int>[0];
    requestResult = 0;

    final StorageAccess access =
        await const StoragePermissionService().ensureAccess();

    expect(access, StorageAccess.denied);
  });

  test('returns permanently denied when the permission is refused for good',
      () async {
    statusSequence = <int>[0];
    requestResult = 4;

    final StorageAccess access =
        await const StoragePermissionService().ensureAccess();

    expect(access, StorageAccess.permanentlyDenied);
  });

  test('returns granted when the user enables the permission in the settings',
      () async {
    //The first check is denied, the request answers with a refusal and the
    //second check reports the permission the user enabled in the settings.
    statusSequence = <int>[0, 1];
    requestResult = 0;

    final StorageAccess access =
        await const StoragePermissionService().ensureAccess();

    expect(access, StorageAccess.granted);
    expect(
      calls
          .where((MethodCall call) => call.method == 'checkPermissionStatus')
          .length,
      2,
    );
  });
}
