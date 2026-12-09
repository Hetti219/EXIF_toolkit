import 'package:exif_toolkit/services/exif_data_management.dart';
import 'package:exif_toolkit/services/exif_fields.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  File? galleryFile;
  final picker = ImagePicker();
  Map<String, dynamic>? exifData;
  final ExifDataManagement exifManagement = ExifDataManagement();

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

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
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

  Future _getImage(ImageSource img) async {
    final pickedFile = await picker.pickImage(source: img);
    if (pickedFile == null) {
      if (!mounted) {
        return;
      }
      _showMessage('No image selected');
      return;
    }

    final File file = File(pickedFile.path);
    try {
      // Call getExifData to fetch EXIF data
      final Map<String, dynamic> data =
          await exifManagement.getExifData(file);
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

  Future<void> _saveExif() async {
    setState(() {
      _isSaving = true;
    });
    final ExifSaveResult result =
        await exifManagement.saveModifiedExif(galleryFile, exifData);
    if (!mounted) {
      return;
    }
    setState(() {
      _isSaving = false;
    });

    if (!result.ok) {
      final String details = result.validationErrors.isEmpty
          ? ''
          : '\n${result.validationErrors.join('\n')}';
      _showMessage((result.error ?? 'The EXIF data could not be saved.') +
          details);
      return;
    }

    String message = 'EXIF data saved to ${result.outputPath ?? ''}';
    if (result.unverified.isNotEmpty) {
      message += '\nThese fields could not be verified: '
          '${result.unverified.join(', ')}';
    }
    _showMessage(message);
  }
}
