import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/injection_container.dart';
import '../bloc/exif_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<ExifBloc>(),
      child: const HomeView(),
    );
  }
}

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  File? galleryFile;
  final picker = ImagePicker();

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
      body: BlocConsumer<ExifBloc, ExifState>(
        listener: (context, state) {
          if (state is ExifSaved) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'EXIF data saved successfully',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          } else if (state is ExifError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.message,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }
        },
        builder: (context, state) {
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
                            ),
                          )
                        : Center(
                            child: Image.file(galleryFile!),
                          ),
                  ),
                  const SizedBox(height: 20),
                  if (state is ExifLoading)
                    const CircularProgressIndicator()
                  else if (state is ExifLoaded || state is ExifUpdated)
                    _buildExifFields(context, state, theme)
                  else if (state is ExifSaving)
                    const Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 10),
                        Text('Saving EXIF data...'),
                      ],
                    ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: (state is ExifLoaded || state is ExifUpdated) &&
                            galleryFile != null
                        ? () {
                            final exifData = state is ExifLoaded
                                ? state.exifData
                                : (state as ExifUpdated).exifData;
                            context.read<ExifBloc>().add(
                                  SaveExifDataEvent(
                                    imageFile: galleryFile!,
                                    exifData: exifData,
                                  ),
                                );
                          }
                        : null,
                    child: Text(
                      'Save Modified EXIF',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildExifFields(
      BuildContext context, ExifState state, ThemeData theme) {
    final exifData =
        state is ExifLoaded ? state.exifData : (state as ExifUpdated).exifData;

    final exifMap = exifData.toMap();

    return Column(
      children: exifMap.entries.map((entry) {
        return ListTile(
          subtitle: TextField(
            controller: TextEditingController(
              text: entry.value?.toString() ?? '',
            ),
            onChanged: (value) {
              context.read<ExifBloc>().add(
                    UpdateExifField(
                      fieldName: entry.key,
                      value: value,
                    ),
                  );
            },
            decoration: InputDecoration(
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
                borderSide: const BorderSide(color: Color(0xFF1877F2)),
              ),
              labelText: entry.key,
              labelStyle: theme.textTheme.bodyLarge,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            cursorColor: const Color(0xFF1877F2),
          ),
        );
      }).toList(),
    );
  }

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
          ),
        );
      },
    );
  }

  Future _getImage(ImageSource img) async {
    // The bloc, the messenger and the theme are taken before the image is
    // picked, so the context is not used across the gap.
    final ExifBloc bloc = context.read<ExifBloc>();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final ThemeData theme = Theme.of(context);

    final pickedFile = await picker.pickImage(source: img);
    if (!mounted) {
      return;
    }
    if (pickedFile != null) {
      setState(() {
        galleryFile = File(pickedFile.path);
      });

      // Clear previous EXIF data and load new one
      bloc.add(const ClearExifData());
      bloc.add(LoadExifData(galleryFile!));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'No image selected',
            style: theme.textTheme.bodyMedium,
          ),
        ),
      );
    }
  }
}
