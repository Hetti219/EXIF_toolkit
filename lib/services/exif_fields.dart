/// Typed description of the EXIF tags the app can read and write.
///
/// The native `native_exif` bridge only accepts `String` values and forwards
/// them to AndroidX `ExifInterface.setAttribute()`, which interprets the
/// string according to the storage format declared by the tag itself (USHORT,
/// URATIONAL, SRATIONAL, ASCII, ...). A value that does not match the declared
/// format is discarded *silently* by AndroidX, so every field carries its type
/// here and every value is normalised before it reaches the platform channel.
library;

/// The storage formats the app writes, mapped from AndroidX `ExifInterface`.
enum ExifFieldType {
  /// ASCII text.
  text,

  /// Unsigned integer (USHORT / ULONG).
  integer,

  /// Unsigned rational, stored as `numerator/denominator`.
  rational,

  /// Signed rational, stored as `numerator/denominator`.
  signedRational,

  /// EXIF timestamp, stored as `yyyy:MM:dd HH:mm:ss`.
  timestamp,

  /// EXIF date, stored as `yyyy:MM:dd`.
  date,

  /// GPS coordinate in signed decimal degrees.
  coordinate,
}

/// Describes a single EXIF field exposed by the app.
class ExifFieldDescriptor {
  const ExifFieldDescriptor({
    required this.label,
    required this.tag,
    required this.type,
    this.readOnly = false,
    this.bulk = true,
    this.min,
    this.max,
  });

  /// Human readable name. Also the key used in the EXIF data map.
  final String label;

  /// The EXIF tag name understood by AndroidX `ExifInterface`.
  final String tag;

  /// How the value has to be encoded before it is written.
  final ExifFieldType type;

  /// Whether the value is derived by the camera and must not be edited.
  final bool readOnly;

  /// Whether `native_exif`'s bulk `getAttributes()` call returns this tag.
  /// Tags that are not part of that list have to be read one by one.
  final bool bulk;

  /// Inclusive lower bound. Only used by [ExifFieldType.coordinate].
  final double? min;

  /// Inclusive upper bound. Only used by [ExifFieldType.coordinate].
  final double? max;
}

/// The catalogue of EXIF fields the app exposes.
///
/// The tag names are the ones AndroidX `ExifInterface` uses. `flutter_exif_plugin`
/// is only used for the tag constants it does define; `ISOSpeedRatings` is
/// spelled out here because the plugin is missing that constant and its
/// `TAG_ISO_SPEED` points at a completely different tag (Exif 3.0 tag 34867).
class ExifFields {
  const ExifFields._();

  /// Tag name of the camera ISO speed ratings (EXIF tag 0x8827).
  static const String isoSpeedRatingsTag = 'ISOSpeedRatings';

  static const ExifFieldDescriptor dateTimeOriginal = ExifFieldDescriptor(
    label: 'Date Time Original',
    tag: 'DateTimeOriginal',
    type: ExifFieldType.timestamp,
  );

  static const ExifFieldDescriptor make = ExifFieldDescriptor(
    label: 'Make',
    tag: 'Make',
    type: ExifFieldType.text,
  );

  static const ExifFieldDescriptor model = ExifFieldDescriptor(
    label: 'Model',
    tag: 'Model',
    type: ExifFieldType.text,
  );

  static const ExifFieldDescriptor software = ExifFieldDescriptor(
    label: 'Software',
    tag: 'Software',
    type: ExifFieldType.text,
  );

  static const ExifFieldDescriptor orientation = ExifFieldDescriptor(
    label: 'Orientation',
    tag: 'Orientation',
    type: ExifFieldType.integer,
  );

  static const ExifFieldDescriptor exposureTime = ExifFieldDescriptor(
    label: 'Exposure Time',
    tag: 'ExposureTime',
    type: ExifFieldType.rational,
  );

  static const ExifFieldDescriptor fNumber = ExifFieldDescriptor(
    label: 'F Number',
    tag: 'FNumber',
    type: ExifFieldType.rational,
  );

  static const ExifFieldDescriptor isoSpeedRatings = ExifFieldDescriptor(
    label: 'ISO Speed Ratings',
    tag: isoSpeedRatingsTag,
    type: ExifFieldType.integer,
  );

  static const ExifFieldDescriptor focalLength = ExifFieldDescriptor(
    label: 'Focal Length',
    tag: 'FocalLength',
    type: ExifFieldType.rational,
  );

  static const ExifFieldDescriptor apertureValue = ExifFieldDescriptor(
    label: 'Aperture Value',
    tag: 'ApertureValue',
    type: ExifFieldType.rational,
  );

  static const ExifFieldDescriptor shutterSpeedValue = ExifFieldDescriptor(
    label: 'Shutter Speed Value',
    tag: 'ShutterSpeedValue',
    type: ExifFieldType.signedRational,
  );

  static const ExifFieldDescriptor meteringMode = ExifFieldDescriptor(
    label: 'Metering Mode',
    tag: 'MeteringMode',
    type: ExifFieldType.integer,
    bulk: false,
  );

  static const ExifFieldDescriptor flash = ExifFieldDescriptor(
    label: 'Flash',
    tag: 'Flash',
    type: ExifFieldType.integer,
  );

  static const ExifFieldDescriptor whiteBalance = ExifFieldDescriptor(
    label: 'White Balance',
    tag: 'WhiteBalance',
    type: ExifFieldType.integer,
  );

  static const ExifFieldDescriptor exposureBiasValue = ExifFieldDescriptor(
    label: 'Exposure Bias Value',
    tag: 'ExposureBiasValue',
    type: ExifFieldType.signedRational,
    bulk: false,
  );

  static const ExifFieldDescriptor lensModel = ExifFieldDescriptor(
    label: 'Lens Model',
    tag: 'LensModel',
    type: ExifFieldType.text,
    bulk: false,
  );

  /// AndroidX does not expose this tag for writing, so it is read only.
  static const ExifFieldDescriptor lensSerialNumber = ExifFieldDescriptor(
    label: 'Lens Serial Number',
    tag: 'LensSerialNumber',
    type: ExifFieldType.integer,
    readOnly: true,
    bulk: false,
  );

  /// Derived from the image itself by the writer.
  static const ExifFieldDescriptor focalLengthIn35mmFilm = ExifFieldDescriptor(
    label: 'Focal Length in 35mm Film',
    tag: 'FocalLengthIn35mmFilm',
    type: ExifFieldType.integer,
    readOnly: true,
    bulk: false,
  );

  /// Derived from the image itself by the writer.
  static const ExifFieldDescriptor pixelXDimension = ExifFieldDescriptor(
    label: 'Pixel X Dimension',
    tag: 'PixelXDimension',
    type: ExifFieldType.integer,
    readOnly: true,
    bulk: false,
  );

  /// Derived from the image itself by the writer.
  static const ExifFieldDescriptor pixelYDimension = ExifFieldDescriptor(
    label: 'Pixel Y Dimension',
    tag: 'PixelYDimension',
    type: ExifFieldType.integer,
    readOnly: true,
    bulk: false,
  );

  static const ExifFieldDescriptor latitude = ExifFieldDescriptor(
    label: 'Latitude',
    tag: 'GPSLatitude',
    type: ExifFieldType.coordinate,
    min: -90,
    max: 90,
  );

  static const ExifFieldDescriptor longitude = ExifFieldDescriptor(
    label: 'Longitude',
    tag: 'GPSLongitude',
    type: ExifFieldType.coordinate,
    min: -180,
    max: 180,
  );

  static const ExifFieldDescriptor altitude = ExifFieldDescriptor(
    label: 'Altitude',
    tag: 'GPSAltitude',
    type: ExifFieldType.rational,
  );

  static const ExifFieldDescriptor gpsProcessingMethod = ExifFieldDescriptor(
    label: 'GPS Processing Method',
    tag: 'GPSProcessingMethod',
    type: ExifFieldType.text,
  );

  static const ExifFieldDescriptor gpsDatestamp = ExifFieldDescriptor(
    label: 'GPS Datestamp',
    tag: 'GPSDateStamp',
    type: ExifFieldType.date,
  );

  static const ExifFieldDescriptor gpsMapDatum = ExifFieldDescriptor(
    label: 'GPS Map Datum',
    tag: 'GPSMapDatum',
    type: ExifFieldType.text,
    bulk: false,
  );

  /// Derived from the image itself by the writer.
  static const ExifFieldDescriptor colorSpace = ExifFieldDescriptor(
    label: 'Color Space',
    tag: 'ColorSpace',
    type: ExifFieldType.integer,
    readOnly: true,
    bulk: false,
  );

  static const ExifFieldDescriptor userComment = ExifFieldDescriptor(
    label: 'User Comment',
    tag: 'UserComment',
    type: ExifFieldType.text,
  );

  static const ExifFieldDescriptor copyright = ExifFieldDescriptor(
    label: 'Copyright',
    tag: 'Copyright',
    type: ExifFieldType.text,
    bulk: false,
  );

  static const ExifFieldDescriptor artist = ExifFieldDescriptor(
    label: 'Artist',
    tag: 'Artist',
    type: ExifFieldType.text,
  );

  /// Every field the app can show, in the order they are shown.
  static const List<ExifFieldDescriptor> all = <ExifFieldDescriptor>[
    dateTimeOriginal,
    make,
    model,
    software,
    orientation,
    exposureTime,
    fNumber,
    isoSpeedRatings,
    focalLength,
    apertureValue,
    shutterSpeedValue,
    meteringMode,
    flash,
    whiteBalance,
    exposureBiasValue,
    lensModel,
    lensSerialNumber,
    focalLengthIn35mmFilm,
    pixelXDimension,
    pixelYDimension,
    latitude,
    longitude,
    altitude,
    gpsProcessingMethod,
    gpsDatestamp,
    gpsMapDatum,
    colorSpace,
    userComment,
    copyright,
    artist,
  ];

  /// Lookup by the label used as key in the EXIF data map.
  static final Map<String, ExifFieldDescriptor> byLabel =
      Map<String, ExifFieldDescriptor>.unmodifiable(
    <String, ExifFieldDescriptor>{
      for (final ExifFieldDescriptor field in all) field.label: field,
    },
  );

  /// Lookup by the EXIF tag name.
  static final Map<String, ExifFieldDescriptor> byTag =
      Map<String, ExifFieldDescriptor>.unmodifiable(
    <String, ExifFieldDescriptor>{
      for (final ExifFieldDescriptor field in all) field.tag: field,
    },
  );

  /// Tags that describe the hemisphere of the GPS coordinates.
  ///
  /// `native_exif` returns the absolute value of the coordinates, so the
  /// hemisphere has to be restored from these reference tags. They are internal
  /// and are never shown to the user.
  static const String latitudeRefTag = 'GPSLatitudeRef';
  static const String longitudeRefTag = 'GPSLongitudeRef';
}
