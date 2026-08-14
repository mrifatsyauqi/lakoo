import 'package:flutter_test/flutter_test.dart';
import 'package:lakoo/core/utils/slug.dart';

void main() {
  group('slugify', () {
    test('should lowercase and hyphenate spaces', () {
      expect(slugify('Budi Fashion'), 'budi-fashion');
    });

    test('should collapse consecutive non-alphanumeric characters', () {
      expect(slugify('Budi  --  Fashion!!'), 'budi-fashion');
    });

    test('should trim leading and trailing hyphens', () {
      expect(slugify('  -Budi Fashion- '), 'budi-fashion');
    });

    test('should keep digits', () {
      expect(slugify('Toko 24 Jam'), 'toko-24-jam');
    });

    test('should return an empty string for input with no valid characters',
        () {
      expect(slugify('!!!'), '');
    });
  });
}
