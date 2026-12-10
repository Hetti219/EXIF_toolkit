import 'package:exif_toolkit/services/exif_fields.dart';
import 'package:exif_toolkit/services/exif_value_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ExifValueCodec.encode', () {
    test('keeps text as it is', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.make, '  Canon  ');
      expect(encoding.isValid, isTrue);
      expect(encoding.value, 'Canon');
    });

    test('skips an empty value instead of writing it', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.make, '   ');
      expect(encoding.skipped, isTrue);
      expect(encoding.isValid, isFalse);
    });

    test('skips a missing value', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.make, null);
      expect(encoding.skipped, isTrue);
    });

    test('writes a whole number without a sign', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.orientation, '6');
      expect(encoding.value, '6');
    });

    test('rejects a value that is not a whole number', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.orientation, 'auto');
      expect(encoding.isValid, isFalse);
      expect(encoding.error, contains('whole number'));
    });

    test('rejects a negative whole number', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.orientation, '-1');
      expect(encoding.isValid, isFalse);
      expect(encoding.error, contains('negative'));
    });

    test('keeps a rational as it is', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.exposureTime, '1/125');
      expect(encoding.value, '1/125');
    });

    test('converts a decimal into a rational', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.exposureTime, '0.008');
      expect(encoding.value, '1/125');
    });

    test('rejects a negative unsigned rational', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.apertureValue, '-1/125');
      expect(encoding.isValid, isFalse);
      expect(encoding.error, contains('negative'));
    });

    test('keeps a negative signed rational', () {
      final ExifValueEncoding encoding = ExifValueCodec.encode(
          ExifFields.shutterSpeedValue, '-1/125');
      expect(encoding.value, '-1/125');
    });

    test('rejects a rational with a zero denominator', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.exposureTime, '1/0');
      expect(encoding.isValid, isFalse);
      expect(encoding.error, contains('zero'));
    });

    test('normalises a timestamp to the EXIF format', () {
      final ExifValueEncoding encoding = ExifValueCodec.encode(
          ExifFields.dateTimeOriginal, '2024-07-28 10:11:12');
      expect(encoding.value, '2024:07:28 10:11:12');
    });

    test('fills in the time of a timestamp without one', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.dateTimeOriginal, '2024-07-28');
      expect(encoding.value, '2024:07:28 00:00:00');
    });

    test('fills in the missing seconds of a timestamp', () {
      final ExifValueEncoding encoding = ExifValueCodec.encode(
          ExifFields.dateTimeOriginal, '2024-07-28 10:11');
      expect(encoding.value, '2024:07:28 10:11:00');
    });

    test('rejects a date that does not exist', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.dateTimeOriginal, '2024-02-31');
      expect(encoding.isValid, isFalse);
    });

    test('rejects a timestamp in the wrong order', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.dateTimeOriginal, '28/07/2024');
      expect(encoding.isValid, isFalse);
    });

    test('keeps the sign of a coordinate', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.latitude, '-6.9271');
      expect(encoding.value, '-6.9271');
    });

    test('rejects a coordinate outside of its range', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.latitude, '100');
      expect(encoding.isValid, isFalse);
      expect(encoding.error, contains('between'));
    });

    test('allows the full range of a longitude', () {
      final ExifValueEncoding encoding =
          ExifValueCodec.encode(ExifFields.longitude, '-180');
      expect(encoding.value, '-180.0');
    });
  });

  group('ExifValueCodec.matches', () {
    test('compares rationals by their value', () {
      expect(
        ExifValueCodec.matches(
            ExifFields.exposureTime, '14/5', '28/10'),
        isTrue,
      );
    });

    test('compares whole numbers by their value', () {
      expect(ExifValueCodec.matches(ExifFields.orientation, '6', '6'), isTrue);
      expect(ExifValueCodec.matches(ExifFields.orientation, '6', '8'), isFalse);
    });

    test('reports a value that was not written at all', () {
      expect(ExifValueCodec.matches(ExifFields.make, 'Canon', null), isFalse);
    });

    test('compares coordinates with a tolerance', () {
      expect(
        ExifValueCodec.matches(ExifFields.latitude, '6.9271', 6.9271),
        isTrue,
      );
    });
  });
}
