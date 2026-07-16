// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/char_range_iterator.dart';
import 'package:test/test.dart';

void main() {
  group('CharRangeIterator', () {
    group('construction', () {
      test('can be instantiated', () {
        expect(CharRangeIterator(Bound('a'), Bound('f')), isNotNull);
      });

      test('preserves start, end, and step', () {
        final range = CharRangeIterator(Bound('a'), Bound('f'));
        expect(range.start, 'a');
        expect(range.end, 'f');
        expect(range.step, 1);

        final stepped = CharRangeIterator(Bound('a'), Bound('f'), step: 2);
        expect(stepped.step, 2);
      });

      test('asserts when start is not a single character', () {
        expect(
          () => CharRangeIterator(Bound('ab'), Bound('f')),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is not a single character', () {
        expect(
          () => CharRangeIterator(Bound('a'), Bound('fg')),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when step is zero', () {
        expect(
          () => CharRangeIterator(Bound('a'), Bound('f'), step: 0),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a positive step', () {
        expect(
          () => CharRangeIterator(Bound('f'), Bound('a'), step: 1),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a negative step', () {
        expect(
          () => CharRangeIterator(Bound('a'), Bound('f'), step: -1),
          throwsA(isA<AssertionError>()),
        );
      });
    });

    group('iteration', () {
      List<String> toList(CharRangeIterator range) {
        final result = <String>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('yields the half-open interval [start, end)', () {
        expect(toList(CharRangeIterator(Bound('a'), Bound('f'))), [
          'a',
          'b',
          'c',
          'd',
          'e',
        ]);
      });

      test('is empty when start == end', () {
        expect(toList(CharRangeIterator(Bound('m'), Bound('m'))), isEmpty);
      });

      test('yields a single element when end follows start by one', () {
        expect(toList(CharRangeIterator(Bound('a'), Bound('b'))), ['a']);
      });

      test('supports an uppercase range', () {
        expect(toList(CharRangeIterator(Bound('A'), Bound('E'))), [
          'A',
          'B',
          'C',
          'D',
        ]);
      });

      test('length can be computed by consuming the iterator', () {
        final range = CharRangeIterator(Bound('a'), Bound('f'));
        var count = 0;
        while (range.moveNext()) {
          count++;
        }
        expect(count, 5);
      });
    });

    group('step', () {
      List<String> toList(CharRangeIterator range) {
        final result = <String>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('positive step skips values between increments', () {
        expect(
          toList(CharRangeIterator(Bound('a'), Bound('k'), step: 2)),
          ['a', 'c', 'e', 'g', 'i'],
        );
      });

      test('positive step stops before end at a non-aligned value', () {
        expect(
          toList(CharRangeIterator(Bound('a'), Bound('j'), step: 2)),
          ['a', 'c', 'e', 'g', 'i'],
        );
      });

      test('negative step descends toward end', () {
        expect(
          toList(CharRangeIterator(Bound('f'), Bound('a'), step: -1)),
          ['f', 'e', 'd', 'c', 'b'],
        );
      });

      test('negative step skips values between decrements', () {
        expect(
          toList(CharRangeIterator(Bound('k'), Bound('a'), step: -2)),
          ['k', 'i', 'g', 'e', 'c'],
        );
      });

      test('negative step stops before end at a non-aligned value', () {
        expect(
          toList(CharRangeIterator(Bound('j'), Bound('a'), step: -2)),
          ['j', 'h', 'f', 'd', 'b'],
        );
      });

      test('step larger than the interval yields only start', () {
        expect(toList(CharRangeIterator(Bound('a'), Bound('c'), step: 5)), [
          'a',
        ]);
      });
    });

    group('iterator contract', () {
      test('current throws StateError before moveNext', () {
        final range = CharRangeIterator(Bound('a'), Bound('d'));
        expect(() => range.current, throwsStateError);
      });

      test('current throws StateError after exhaustion', () {
        final range = CharRangeIterator(Bound('a'), Bound('c'))
          ..moveNext()
          ..moveNext();
        expect(range.moveNext(), isFalse);
        expect(() => range.current, throwsStateError);
      });

      test('moveNext returns false for an empty range', () {
        expect(CharRangeIterator(Bound('m'), Bound('m')).moveNext(), isFalse);
      });

      test('moveNext advances current one step at a time', () {
        final range = CharRangeIterator(Bound('a'), Bound('d'));

        expect(range.moveNext(), isTrue);
        expect(range.current, 'a');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'b');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'c');

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by step on each call', () {
        final range = CharRangeIterator(Bound('a'), Bound('k'), step: 3);

        expect(range.moveNext(), isTrue);
        expect(range.current, 'a');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'd');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'g');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'j');

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by a negative step', () {
        final range = CharRangeIterator(Bound('f'), Bound('a'), step: -1);

        expect(range.moveNext(), isTrue);
        expect(range.current, 'f');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'e');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'd');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'c');

        expect(range.moveNext(), isTrue);
        expect(range.current, 'b');

        expect(range.moveNext(), isFalse);
      });
    });

    group('inclusive', () {
      List<String> toList(CharRangeIterator range) {
        final result = <String>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('includes end when inclusive is true', () {
        expect(
          toList(CharRangeIterator(Bound('a'), InclusiveBound('f'))),
          ['a', 'b', 'c', 'd', 'e', 'f'],
        );
      });

      test('descending inclusive includes end', () {
        expect(
          toList(CharRangeIterator(Bound('f'), InclusiveBound('a'), step: -1)),
          ['f', 'e', 'd', 'c', 'b', 'a'],
        );
      });

      test('inclusive with step includes end when aligned', () {
        expect(
          toList(CharRangeIterator(Bound('a'), InclusiveBound('k'), step: 2)),
          ['a', 'c', 'e', 'g', 'i', 'k'],
        );
      });

      test('inclusive with step does not include end when not aligned', () {
        expect(
          toList(CharRangeIterator(Bound('a'), InclusiveBound('j'), step: 2)),
          ['a', 'c', 'e', 'g', 'i'],
        );
      });

      test('empty range with inclusive yields a single element', () {
        expect(toList(CharRangeIterator(Bound('m'), InclusiveBound('m'))), [
          'm',
        ]);
      });

      test('inclusive descending with step includes end when aligned', () {
        expect(
          toList(CharRangeIterator(Bound('k'), InclusiveBound('a'), step: -2)),
          ['k', 'i', 'g', 'e', 'c', 'a'],
        );
      });

      test('default inclusive is false', () {
        expect(CharRangeIterator(Bound('a'), Bound('f')).inclusive, isFalse);
      });
    });

    group('toString', () {
      test('renders in half-open notation when step is 1', () {
        expect(CharRangeIterator(Bound('a'), Bound('f')).toString(), '[a..f)');
      });

      test('renders an empty range when step is 1', () {
        expect(CharRangeIterator(Bound('m'), Bound('m')).toString(), '[m..m)');
      });

      test('includes the step when it is not 1', () {
        expect(
          CharRangeIterator(Bound('a'), Bound('k'), step: 2).toString(),
          '[a..k:2)',
        );
      });

      test('includes a negative step', () {
        expect(
          CharRangeIterator(Bound('f'), Bound('a'), step: -1).toString(),
          '[f..a:-1)',
        );
      });
    });
  });
}
