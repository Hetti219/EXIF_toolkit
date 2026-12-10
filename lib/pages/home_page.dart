import 'dart:io';

import 'package:exif_toolkit/app_messenger.dart';
import 'package:exif_toolkit/authentication/auth_service.dart';
import 'package:exif_toolkit/services/exif_data_management.dart';
import 'package:exif_toolkit/services/exif_fields.dart';
import 'package:exif_toolkit/services/storage_permission_service.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

class HomePage extends StatefulWidget {
  const HomePage({
    super.key,
    this.authService,
    this.exifManagement,
    this.storagePermission,
    this.pickImage,
  });

  /// The service used to sign out. Only overridden in tests.
  final AuthService? authService;

  /// The service that reads and writes the EXIF data. Only overridden in
  /// tests.
  final ExifDataManagement? exifManagement;

  /// The service that asks for the access to the storage. Only overridden in
  /// tests.
  final StoragePermissionService? storagePermission;

  /// Picks the image the user wants to edit. Only overridden in tests.
  final Future<File?> Function(ImageSource source)? pickImage;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? galleryFile;
  final picker = ImagePicker();
  Map<String, dynamic>? exifData;

  late final AuthService _auth = widget.authService ?? AuthService();
  late final ExifDataManagement _exifManagement =
      widget.exifManagement ?? ExifDataManagement();
  late final StoragePermissionService _storagePermission =
      widget.storagePermission ?? const StoragePermissionService();

  //One controller per field so that the values survive a rebuild.
  final Map<String, TextEditingController> _controllers =
      <String, TextEditingController>{};

  //Whether the image is currently being saved
  bool _isSaving = false;

  @override
  void dispose() {
    _disposeControllers();
    super.dispose();
  }

  void _disposeControllers() {
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    _controllers.clear();
  }

  //The messages are shown by the messenger of the app, so that they are still
  //visible after the page has been replaced by the login page.
  void _showMessage(String message) {
    showAppMessage(message);
  }

  void _showStorageAccessMessage(StorageAccess access) {
    showAppMessage(
      access == StorageAccess.permanentlyDenied
          ? 'The app needs access to all files to write the modified image. '
              'Allow "All files access" for EXIF Toolkit in the system '
              'settings.'
          : 'The app needs access to all files to write the modified image.',
      action: const SnackBarAction(
        label: 'Settings',
        onPressed: openAppSettings,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Select an image',
          style: theme.textTheme.headlineMedium,
        ),
        centerTitle: true,
        actions: <Widget>[
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: _signOut,
          ),
        ],
      ),
      body: Builder(
        builder: (BuildContext context) {
          return Center(
              child: SingleChildScrollView(
            child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  ElevatedButton(
                    onPressed: () {
                      _showPicker(context: context);
                    },
                    child: Text(
                      'Select image to access EXIF data',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 200,
                    width: 300,
                    child: galleryFile == null
                        ? Center(
                            child: Text(
                            'File not selected',
                            style: theme.textTheme.bodyMedium,
                          ))
                        : Center(
                            child: Image.file(galleryFile!),
                          ),
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  if (exifData != null)
                    Column(
                      children: _buildFieldTiles(context),
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed:
                        _isSaving || galleryFile == null ? null : _saveExif,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 30, vertical: 16),
                    ),
                    child: Text(
                      _isSaving ? 'Saving...' : 'Save Modified EXIF',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ]),
          ));
        },
      ),
    );
  }

  //Builds one row per EXIF field. Fields that the camera derives are shown as
  //text because writing them would only produce a broken file.
  List<Widget> _buildFieldTiles(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Map<String, dynamic> data = exifData ?? <String, dynamic>{};

    return data.entries.map((MapEntry<String, dynamic> entry) {
      final ExifFieldDescriptor? field = ExifFields.byLabel[entry.key];
      if (field != null && field.readOnly) {
        return ListTile(
          title: Text(entry.key),
          subtitle: Text(entry.value.toString()),
        );
      }

      final TextEditingController controller = _controllers.putIfAbsent(
        entry.key,
        () => TextEditingController(text: entry.value.toString()),
      );

      return ListTile(
        subtitle: TextField(
          controller: controller,
          onChanged: (String value) {
            // Update the exifData map with the new value
            data[entry.key] = value;
          },
          decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                  borderSide: const BorderSide(color: Color(0xFF1877F2))),
              labelText: entry.key,
              labelStyle: theme.textTheme.bodyLarge,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              )),
          cursorColor: const Color(0xFF1877F2),
        ),
      );
    }).toList();
  }

  //Methods for image picking
  void _showPicker({required BuildContext context}) {
    showModalBottomSheet(
        context: context,
        builder: (BuildContext context) {
          return SafeArea(
              child: Wrap(
            children: <Widget>[
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text(
                  'Photo Library',
                  style: TextStyle(fontSize: 14),
                ),
                onTap: () {
                  _getImage(ImageSource.gallery);
                  Navigator.of(context).pop();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text(
                  'Camera',
                  style: TextStyle(fontSize: 14),
                ),
                onTap: () {
                  _getImage(ImageSource.camera);
                  Navigator.of(context).pop();
                },
              ),
            ],
          ));
        });
  }

  Future<void> _getImage(ImageSource img) async {
    final File? pickedFile = widget.pickImage == null
        ? await _pickWithPlugin(img)
        : await widget.pickImage!(img);
    if (pickedFile == null) {
      if (!mounted) {
        return;
      }
      _showMessage('No image selected');
      return;
    }

    final File file = pickedFile;
    try {
      // Call getExifData to fetch EXIF data
      final Map<String, dynamic> data =
          await _exifManagement.getExifData(file);
      if (!mounted) {
        return;
      }
      _disposeControllers();
      setState(() {
        galleryFile = file;
        exifData = data;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      debugPrint('Could not read the EXIF data: $error');
      _showMessage('The EXIF data of this image could not be read.');
    }
  }

  Future<File?> _pickWithPlugin(ImageSource source) async {
    final XFile? picked = await picker.pickImage(source: source);
    return picked == null ? null : File(picked.path);
  }

  Future<void> _signOut() async {
    try {
      await _auth.signOut();
    } on AuthFailure catch (failure) {
      if (!mounted) {
        return;
      }
      _showMessage(failure.message);
    }
  }

  Future<void> _saveExif() async {
    setState(() {
      _isSaving = true;
    });
    try {
      ExifSaveResult result = await _saveExifData();

      if (!result.ok && result.cause is FileSystemException) {
        // The usual reason for a failed write is that the app may not write
        // to the output directory yet. The permission is only asked for here,
        // when it is really needed.
        final StorageAccess access = await _storagePermission.ensureAccess();
        if (!mounted) {
          return;
        }
        if (access == StorageAccess.granted) {
          result = await _saveExifData();
        } else {
          _showStorageAccessMessage(access);
          return;
        }
      }

      if (!mounted) {
        return;
      }
      if (!result.ok) {
        final String details = result.validationErrors.isEmpty
            ? ''
            : '\n${result.validationErrors.join('\n')}';
        _showMessage(
            (result.error ?? 'The EXIF data could not be saved.') + details);
        return;
      }

      String message = 'EXIF data saved to ${result.outputPath ?? ''}';
      if (result.unverified.isNotEmpty) {
        message += '\nThese fields could not be verified: '
            '${result.unverified.join(', ')}';
      }
      _showMessage(message);
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  Future<ExifSaveResult> _saveExifData() {
    return _exifManagement.saveModifiedExif(galleryFile, exifData);
  }
}
