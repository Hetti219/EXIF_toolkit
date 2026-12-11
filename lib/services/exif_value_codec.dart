import 'exif_fields.dart';

/// The result of encoding a user supplied value for a single EXIF field.
class ExifValueEncoding {
  const ExifValueEncoding.valid(this.value)
      : error = null,
        skipped = false;

  const ExifValueEncoding.invalid(this.error)
      : value = null,
        skipped = false;

  /// The field was left empty, so it is not written at all.
  ///
  /// `native_exif` cannot delete a tag, so an emptied field keeps its
  /// previous value instead of being wiped.
  const ExifValueEncoding.skipped()
      : value = null,
        error = null,
        skipped = true;

  /// The encoded value, ready to be handed to `native_exif`.
  final String? value;

  /// A human readable reason why the value was rejected.
  final String? error;

  /// Whether the field was skipped because it was empty.
  final bool skipped;

  bool get isValid => error == null && !skipped;
}

/// Encodes user supplied values into the representation AndroidX
/// `ExifInterface` expects for the storage format of the tag.
///
/// The native bridge only accepts strings, so every value has to be converted
/// here. Writing a value that does not match the storage format of its tag is
/// silently ignored by AndroidX, and writing a value that cannot be parsed at
/// all aborts the write with an exception - which would leave the file with a
/// partially applied set of tags.
class ExifValueCodec {
  const ExifValueCodec._();

  static final RegExp _dateTimePattern = RegExp(
    r'^(\d{4})[:./-](\d{1,2})[:./-](\d{1,2})'
    r'(?:[ T](\d{1,2})[:./-](\d{1,2})(?:[:./-](\d{1,2}))?)?$',
  );

  /// Encodes [raw] for [descriptor].
  static ExifValueEncoding encode(
    ExifFieldDescriptor descriptor,
    Object? raw,
  ) {
    if (raw == null) {
      return const ExifValueEncoding.skipped();
    }
    final text = raw.toString().trim();
    if (text.isEmpty) {
      return const ExifValueEncoding.skipped();
    }
    return switch (descriptor.type) {
      ExifFieldType.text => ExifValueEncoding.valid(text),
      ExifFieldType.integer => _encodeInteger(text),
      ExifFieldType.rational => _encodeRational(text, allowNegative: false),
      ExifFieldType.signedRational =>
        _encodeRational(text, allowNegative: true),
      ExifFieldType.timestamp => _encodeTimestamp(text),
      ExifFieldType.date => _encodeDate(text),
      ExifFieldType.coordinate => _encodeCoordinate(descriptor, text),
    };
  }

  /// Whether the value that was written is the value that was read back.
  ///
  /// AndroidX is free to return a rational in a different but equivalent form
  /// (`28/10` instead of `14/5`), so the comparison is numeric for every
  /// numeric field.
  static bool matches(
    ExifFieldDescriptor descriptor,
    String written,
    Object? readBack,
  ) {
    if (readBack == null) {
      return false;
    }
    switch (descriptor.type) {
      case ExifFieldType.text:
        return written.trim() == readBack.toString().trim();
      case ExifFieldType.integer:
        final writtenValue = int.tryParse(written);
        final readValue = int.tryParse(readBack.toString().trim());
        return writtenValue != null &&
            readValue != null &&
            writtenValue == readValue;
      case ExifFieldType.rational:
      case ExifFieldType.signedRational:
      case ExifFieldType.coordinate:
        final writtenValue = toDouble(written);
        final readValue = toDouble(readBack);
        if (writtenValue == null || readValue == null) {
          return false;
        }
        final difference = (writtenValue - readValue).abs();
        return difference <= 1e-9 * (1 + writtenValue.abs());
      case ExifFieldType.timestamp:
      case ExifFieldType.date:
        return written.trim() == readBack.toString().trim();
    }
  }

  /// Reads a value as a number. Understands plain decimals and rationals.
  static double? toDouble(Object? value) {
    if (value == null) {
      return null;
    }
    if (value is num) {
      return value.toDouble();
    }
    final text = value.toString().trim();
    if (text.contains('/')) {
      final parts = text.split('/');
      if (parts.length != 2) {
        return null;
      }
      final numerator = double.tryParse(parts[0].trim());
      final denominator = double.tryParse(parts[1].trim());
      if (numerator == null || denominator == null || denominator == 0) {
        return null;
      }
      return numerator / denominator;
    }
    return double.tryParse(text);
  }

  static ExifValueEncoding _encodeInteger(String text) {
    final parsed = int.tryParse(text);
    if (parsed == null) {
      return const ExifValueEncoding.invalid('must be a whole number');
    }
    if (parsed < 0) {
      return const ExifValueEncoding.invalid('cannot be negative');
    }
    return ExifValueEncoding.valid(parsed.toString());
  }

  static ExifValueEncoding _encodeRational(
    String text, {
    required bool allowNegative,
  }) {
    if (text.contains('/')) {
      final parts = text.split('/');
      if (parts.length != 2) {
        return const ExifValueEncoding.invalid('must look like 1/125');
      }
      final numerator = int.tryParse(parts[0].trim());
      final denominator = int.tryParse(parts[1].trim());
      if (numerator == null || denominator == null) {
        return const ExifValueEncoding.invalid(
          'numerator and denominator must be whole numbers',
        );
      }
      if (denominator == 0) {
        return const ExifValueEncoding.invalid('denominator cannot be zero');
      }
      if (!allowNegative && (numerator < 0 || denominator < 0)) {
        return const ExifValueEncoding.invalid('cannot be negative');
      }
      return ExifValueEncoding.valid('$numerator/$denominator');
    }
    final parsed = double.tryParse(text);
    if (parsed == null) {
      return const ExifValueEncoding.invalid('must be a number');
    }
    if (!allowNegative && parsed < 0) {
      return const ExifValueEncoding.invalid('cannot be negative');
    }
    return ExifValueEncoding.valid(toRational(parsed));
  }

  /// Converts a decimal into a rational, e.g. `0.008` into `1/125`.
  static String toRational(double value) {
    const int scale = 1000000;
    var numerator = (value * scale).round();
    var denominator = scale;
    final divisor = _gcd(numerator.abs(), denominator);
    if (divisor > 1) {
      numerator = numerator ~/ divisor;
      denominator = denominator ~/ divisor;
    }
    return '$numerator/$denominator';
  }

  static int _gcd(int a, int b) {
    while (b != 0) {
      final remainder = a % b;
      a = b;
      b = remainder;
    }
    return a;
  }

  static ExifValueEncoding _encodeTimestamp(String text) {
    final match = _dateTimePattern.firstMatch(text);
    if (match == null) {
      return const ExifValueEncoding.invalid('use yyyy:MM:dd HH:mm:ss');
    }
    final date = _parseDateParts(match);
    if (date == null) {
      return const ExifValueEncoding.invalid('not a valid date and time');
    }
    return ExifValueEncoding.valid(_formatTimestamp(date));
  }

  static ExifValueEncoding _encodeDate(String text) {
    final match = _dateTimePattern.firstMatch(text);
    if (match == null) {
      return const ExifValueEncoding.invalid('use yyyy:MM:dd');
    }
    final date = _parseDateParts(match);
    if (date == null) {
      return const ExifValueEncoding.invalid('not a valid date');
    }
    return ExifValueEncoding.valid(_formatDate(date));
  }

  static DateTime? _parseDateParts(RegExpMatch match) {
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);
    if (month < 1 || month > 12 || day < 1 || day > 31) {
      return null;
    }
    var hour = 0;
    var minute = 0;
    var second = 0;
    if (match.group(4) != null || match.group(5) != null) {
      // A partial time is not a valid EXIF timestamp.
      if (match.group(4) == null || match.group(5) == null) {
        return null;
      }
      hour = int.parse(match.group(4)!);
      minute = int.parse(match.group(5)!);
      second = match.group(6) == null ? 0 : int.parse(match.group(6)!);
      if (hour > 23 || minute > 59 || second > 59) {
        return null;
      }
    }
    final date = DateTime(year, month, day, hour, minute, second);
    if (date.year != year || date.month != month || date.day != day) {
      // For example the 31st of February.
      return null;
    }
    return date;
  }

  static String _formatTimestamp(DateTime date) {
    return '${_formatDate(date)} '
        '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}:'
        '${_twoDigits(date.second)}';
  }

  static String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}:'
        '${_twoDigits(date.month)}:${_twoDigits(date.day)}';
  }

  static String _twoDigits(int value) {
    return value.toString().padLeft(2, '0');
  }

  static ExifValueEncoding _encodeCoordinate(
    ExifFieldDescriptor descriptor,
    String text,
  ) {
    final parsed = double.tryParse(text);
    if (parsed == null) {
      return const ExifValueEncoding.invalid('must be a number');
    }
    if (parsed.isNaN || parsed.isInfinite) {
      return const ExifValueEncoding.invalid('must be a finite number');
    }
    final double? min = descriptor.min;
    final double? max = descriptor.max;
    if (min != null && max != null && (parsed < min || parsed > max)) {
      return ExifValueEncoding.invalid('must be between $min and $max');
    }
    return ExifValueEncoding.valid(parsed.toString());
  }
}
