import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

/// The result of asking for the access the app needs to write an image.
enum StorageAccess {
  /// The app may write to the output directory.
  granted,

  /// The user refused the permission for now.
  denied,

  /// The user refused the permission permanently. It can only be granted in
  /// the system settings.
  permanentlyDenied,
}

/// Asks for the access the app needs to write the modified images.
///
/// The app writes into its own media directory, which needs no permission at
/// all, so the permission is only asked for when that write actually fails.
/// Asking for it at startup would show the system dialog before the user even
/// knows what the app does, and the permission is a restricted one that the
/// Play Store only grants to apps whose core function is file management.
///
/// The result of the request is always checked. The request opens the system
/// settings on Android 11 and later, where the user can grant the permission
/// there, so the status is read a second time instead of trusting the result
/// of the request.
class StoragePermissionService {
  const StoragePermissionService();

  /// Whether the app may write to the output directory.
  Future<StorageAccess> ensureAccess() async {
    try {
      if (await Permission.manageExternalStorage.status.isGranted) {
        return StorageAccess.granted;
      }

      final PermissionStatus result =
          await Permission.manageExternalStorage.request();
      if (result.isGranted) {
        return StorageAccess.granted;
      }

      // The user may have enabled the permission in the settings screen that
      // the request opens, which the result of the request does not report.
      if (await Permission.manageExternalStorage.status.isGranted) {
        return StorageAccess.granted;
      }

      if (result.isPermanentlyDenied) {
        return StorageAccess.permanentlyDenied;
      }
      return StorageAccess.denied;
    } catch (error) {
      debugPrint('The storage permission could not be requested: $error');
      return StorageAccess.denied;
    }
  }
}
