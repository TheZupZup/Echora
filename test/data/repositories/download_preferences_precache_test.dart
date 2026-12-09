import 'package:flutter_test/flutter_test.dart';
import 'package:linthra/core/repositories/download_preferences.dart';

void main() {
  group('sanitizePrecacheCount', () {
    test('keeps an in-range value', () {
      expect(sanitizePrecacheCount(2), 2);
      expect(sanitizePrecacheCount(7), 7);
      expect(sanitizePrecacheCount(42), 42);
      expect(sanitizePrecacheCount(kMinPrecacheCount), kMinPrecacheCount);
      expect(sanitizePrecacheCount(kMaxPrecacheCount), kMaxPrecacheCount);
    });

    test('restores the default for a below-minimum or junk value', () {
      expect(sanitizePrecacheCount(0), kDefaultPrecacheCount);
      expect(sanitizePrecacheCount(-5), kDefaultPrecacheCount);
    });

    test('caps an above-maximum value at the max (never thousands)', () {
      expect(sanitizePrecacheCount(kMaxPrecacheCount + 1), kMaxPrecacheCount);
      expect(sanitizePrecacheCount(9999), kMaxPrecacheCount);
      expect(sanitizePrecacheCount(1000000), kMaxPrecacheCount);
    });
  });
}
