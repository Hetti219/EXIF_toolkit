import 'dart:io';
import '../../../../core/utils/typedef.dart';
import '../entities/exif_data.dart';

abstract class ExifRepository {
  ResultFuture<ExifData> getExifData(File imageFile);
  
  ResultVoid saveExifData({
    required File imageFile,
    required ExifData exifData,
  });
}