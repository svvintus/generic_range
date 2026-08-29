// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/range_generic.dart';
import 'package:range_generic/src/iterators/char_range_iterator.dart';
import 'package:range_generic/src/iterators/double_range_iterator.dart';
import 'package:range_generic/src/iterators/duration_range_iterator.dart';
import 'package:range_generic/src/iterators/int_range_iterator.dart';
import 'package:test/test.dart';

void main() {
  group('Range', () {
    group('construction', () {
      test('can be instantiated from a RangeIterator', () {
        expect(
          Range<int, IntRangeIterator>(
            IntRangeIterator(StartBound(Bound(0)), EndBound(Bound(5))),
          ),
          isNotNull,
        );
      });

      test('iterator delegates to the wrapped RangeIterator', () {
        final range = Range<int, IntRangeIterator>(
          IntRangeIterator(StartBound(Bound(0)), EndBound(Bound(3))),
        );
        expect(range.iterator, isA<IntRangeIterator>());
      });
    });

    group('ints', () {
      test('creates an int range with default step', () {
        final range = Range.ints(2, 6);
        expect(range, isA<Range<int, IntRangeIterator>>());
        expect(range.toList(), [2, 3, 4, 5]);
      });

      test('creates an int range with a custom step', () {
        expect(Range.ints(0, 10, step: 2).toList(), [0, 2, 4, 6, 8]);
      });

      test('creates a descending int range', () {
        expect(Range.ints(6, 2, step: -1).toList(), [6, 5, 4, 3]);
      });

      test('creates an empty int range', () {
        expect(Range.ints(5, 5).toList(), isEmpty);
      });

      test('yields a single element when end - start == 1', () {
        expect(Range.ints(3, 4).toList(), [3]);
      });

      test('can be consumed via for-in', () {
        final range = Range.ints(0, 3);
        final result = <int>[];
        for (final value in range) {
          result.add(value);
        }
        expect(result, [0, 1, 2]);
      });

      test('length reports the element count', () {
        expect(Range.ints(2, 6).length, 4);
      });

      test('contains returns true only within [start, end)', () {
        final range = Range.ints(2, 6);
        expect(range.contains(2), isTrue);
        expect(range.contains(5), isTrue);
        expect(range.contains(6), isFalse);
        expect(range.contains(1), isFalse);
      });

      test('inclusive includes end', () {
        expect(Range.ints(2, 6, inclusive: true).toList(), [2, 3, 4, 5, 6]);
      });

      test('inclusive descending includes end', () {
        expect(
          Range.ints(6, 2, step: -1, inclusive: true).toList(),
          [6, 5, 4, 3, 2],
        );
      });
    });

    group('doubles', () {
      test('creates a double range with default step', () {
        final range = Range.doubles(2, 6);
        expect(range, isA<Range<double, DoubleRangeIterator>>());
        expect(range.toList(), [2, 3, 4, 5]);
      });

      test('creates a double range with a custom step', () {
        expect(
          Range.doubles(0, 2, step: 0.5).toList(),
          [0, 0.5, 1, 1.5],
        );
      });

      test('creates a descending double range', () {
        expect(
          Range.doubles(6, 2, step: -1).toList(),
          [6, 5, 4, 3],
        );
      });

      test('creates an empty double range', () {
        expect(Range.doubles(5, 5).toList(), isEmpty);
      });

      test('yields a single element when end - start <= step', () {
        expect(Range.doubles(3, 4).toList(), [3]);
      });

      test('can be consumed via for-in', () {
        final range = Range.doubles(0, 3);
        final result = <double>[];
        for (final value in range) {
          result.add(value);
        }
        expect(result, [0, 1, 2]);
      });

      test('length reports the element count', () {
        expect(Range.doubles(2, 6).length, 4);
      });

      test('contains returns true only within [start, end)', () {
        final range = Range.doubles(2, 6);
        expect(range.contains(2), isTrue);
        expect(range.contains(5), isTrue);
        expect(range.contains(6), isFalse);
        expect(range.contains(1), isFalse);
      });

      test('inclusive includes end', () {
        expect(
          Range.doubles(2, 6, inclusive: true).toList(),
          [2, 3, 4, 5, 6],
        );
      });

      test('inclusive descending includes end', () {
        expect(
          Range.doubles(6, 2, step: -1, inclusive: true).toList(),
          [6, 5, 4, 3, 2],
        );
      });

      test('inclusive with fractional step includes end when aligned', () {
        expect(
          Range.doubles(0, 2, step: 0.5, inclusive: true).toList(),
          [0, 0.5, 1, 1.5, 2],
        );
      });

      test(
        'inclusive with fractional step does not include end when not aligned',
        () {
          final result = Range.doubles(
            0,
            2.2,
            step: 0.5,
            inclusive: true,
          ).toList();
          expect(result.length, 5);
          expect(result[0], 0);
          expect(result[1], closeTo(0.5, 1e-9));
          expect(result[2], closeTo(1, 1e-9));
          expect(result[3], closeTo(1.5, 1e-9));
          expect(result[4], closeTo(2, 1e-9));
        },
      );
    });

    group('chars', () {
      test('creates a char range with default step', () {
        final range = Range.chars('a', 'f');
        expect(range, isA<Range<String, CharRangeIterator>>());
        expect(range.toList(), ['a', 'b', 'c', 'd', 'e']);
      });

      test('creates a char range with a custom step', () {
        expect(Range.chars('a', 'k', step: 2).toList(), [
          'a',
          'c',
          'e',
          'g',
          'i',
        ]);
      });

      test('creates a descending char range', () {
        expect(Range.chars('f', 'a', step: -1).toList(), [
          'f',
          'e',
          'd',
          'c',
          'b',
        ]);
      });

      test('creates an empty char range', () {
        expect(Range.chars('m', 'm').toList(), isEmpty);
      });

      test('yields a single element when end follows start by one', () {
        expect(Range.chars('a', 'b').toList(), ['a']);
      });

      test('can be consumed via for-in', () {
        final range = Range.chars('a', 'd');
        final result = <String>[];
        for (final value in range) {
          result.add(value);
        }
        expect(result, ['a', 'b', 'c']);
      });

      test('length reports the element count', () {
        expect(Range.chars('a', 'f').length, 5);
      });

      test('contains returns true only within [start, end)', () {
        final range = Range.chars('a', 'f');
        expect(range.contains('a'), isTrue);
        expect(range.contains('e'), isTrue);
        expect(range.contains('f'), isFalse);
        expect(range.contains('A'), isFalse);
      });

      test('inclusive includes end', () {
        expect(
          Range.chars('a', 'f', inclusive: true).toList(),
          ['a', 'b', 'c', 'd', 'e', 'f'],
        );
      });

      test('inclusive descending includes end', () {
        expect(
          Range.chars('f', 'a', step: -1, inclusive: true).toList(),
          ['f', 'e', 'd', 'c', 'b', 'a'],
        );
      });
    });

    group('durations', () {
      test('creates a duration range with default step', () {
        final range = Range.durations(
          Duration.zero,
          Duration(seconds: 4),
        );
        expect(range, isA<Range<Duration, DurationRangeIterator>>());
        expect(range.toList(), [
          Duration.zero,
          Duration(seconds: 1),
          Duration(seconds: 2),
          Duration(seconds: 3),
        ]);
      });

      test('creates a duration range with a custom step', () {
        expect(
          Range.durations(
            Duration.zero,
            Duration(seconds: 6),
            step: Duration(seconds: 2),
          ).toList(),
          [
            Duration.zero,
            Duration(seconds: 2),
            Duration(seconds: 4),
          ],
        );
      });

      test('creates a descending duration range', () {
        expect(
          Range.durations(
            Duration(seconds: 3),
            Duration.zero,
            step: Duration(seconds: -1),
          ).toList(),
          [
            Duration(seconds: 3),
            Duration(seconds: 2),
            Duration(seconds: 1),
          ],
        );
      });

      test('creates an empty duration range', () {
        expect(
          Range.durations(
            Duration(seconds: 5),
            Duration(seconds: 5),
          ).toList(),
          isEmpty,
        );
      });

      test('can be consumed via for-in', () {
        final range = Range.durations(
          Duration.zero,
          Duration(seconds: 3),
        );
        final result = <Duration>[];
        for (final value in range) {
          result.add(value);
        }
        expect(result, [
          Duration.zero,
          Duration(seconds: 1),
          Duration(seconds: 2),
        ]);
      });

      test('length reports the element count', () {
        expect(
          Range.durations(
            Duration.zero,
            Duration(seconds: 5),
          ).length,
          5,
        );
      });

      test('inclusive includes end', () {
        expect(
          Range.durations(
            Duration.zero,
            Duration(seconds: 3),
            inclusive: true,
          ).toList(),
          [
            Duration.zero,
            Duration(seconds: 1),
            Duration(seconds: 2),
            Duration(seconds: 3),
          ],
        );
      });

      test('inclusive descending includes end', () {
        expect(
          Range.durations(
            Duration(seconds: 3),
            Duration.zero,
            step: Duration(seconds: -1),
            inclusive: true,
          ).toList(),
          [
            Duration(seconds: 3),
            Duration(seconds: 2),
            Duration(seconds: 1),
            Duration.zero,
          ],
        );
      });
    });
  });
}
