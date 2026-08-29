// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/double_range_iterator.dart';
import 'package:test/test.dart';

void main() {
  group('DoubleRangeIterator', () {
    group('construction', () {
      test('can be instantiated', () {
        expect(DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(10.0))), isNotNull);
      });

      test('preserves start, end, and step', () {
        final range = DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0)));
        expect(range.start, 2);
        expect(range.end, 6);
        expect(range.step, 1);

        final stepped = DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(10.0)), step: 0.5);
        expect(stepped.step, 0.5);
      });

      test('asserts when step is zero', () {
        expect(
          () => DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(10.0)), step: 0),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a positive step', () {
        expect(
          () => DoubleRangeIterator(StartBound(Bound(6.0)), EndBound(Bound(2.0)), step: 1),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a negative step', () {
        expect(
          () => DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0)), step: -1),
          throwsA(isA<AssertionError>()),
        );
      });
    });

    group('iteration', () {
      List<double> toList(DoubleRangeIterator range) {
        final result = <double>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('yields the half-open interval [start, end)', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0)))), [
          2,
          3,
          4,
          5,
        ]);
      });

      test('is empty when start == end', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(5.0)), EndBound(Bound(5.0)))), isEmpty);
      });

      test('yields a single element when end - start <= step', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(3.0)), EndBound(Bound(4.0)))), [3]);
      });

      test('supports a range starting at a negative value', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(-3.0)), EndBound(Bound(2.0)))), [
          -3,
          -2,
          -1,
          0,
          1,
        ]);
      });

      test('length can be computed by consuming the iterator', () {
        final range = DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0)));
        var count = 0;
        while (range.moveNext()) {
          count++;
        }
        expect(count, 4);
      });

      test('supports fractional values', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(1.5)), EndBound(Bound(4.5)))),
          [1.5, 2.5, 3.5],
        );
      });
    });

    group('step', () {
      List<double> toList(DoubleRangeIterator range) {
        final result = <double>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('default step is 1', () {
        final range = DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0)));
        expect(range.step, 1);
        expect(toList(range), [2, 3, 4, 5]);
      });

      test('fractional step skips values between increments', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(2.0)), step: 0.5)),
          [0, 0.5, 1, 1.5],
        );
      });

      test('fractional step stops before end at a non-aligned value', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(2.2)), step: 0.5)),
          [0, 0.5, 1, 1.5, 2],
        );
      });

      test('negative step descends toward end', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(6.0)), EndBound(Bound(2.0)), step: -1)),
          [6, 5, 4, 3],
        );
      });

      test('negative fractional step skips values between decrements', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(0.0)), step: -0.5)),
          [2, 1.5, 1, 0.5],
        );
      });

      test(
        'negative fractional step stops before end at a non-aligned value',
        () {
          final result = toList(
            DoubleRangeIterator(StartBound(Bound(2.2)), EndBound(Bound(0.0)), step: -0.5),
          );
          expect(result.length, 5);
          expect(result[0], closeTo(2.2, 1e-9));
          expect(result[1], closeTo(1.7, 1e-9));
          expect(result[2], closeTo(1.2, 1e-9));
          expect(result[3], closeTo(0.7, 1e-9));
          expect(result[4], closeTo(0.2, 1e-9));
        },
      );

      test('step larger than the interval yields only start', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(3.0)), step: 5)), [
          0,
        ]);
      });
    });

    group('iterator contract', () {
      test('current throws StateError before moveNext', () {
        final range = DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(3.0)));
        expect(() => range.current, throwsStateError);
      });

      test('current throws StateError after exhaustion', () {
        final range = DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(2.0)))
          ..moveNext()
          ..moveNext();
        expect(range.moveNext(), isFalse);
        expect(() => range.current, throwsStateError);
      });

      test('moveNext returns false for an empty range', () {
        expect(DoubleRangeIterator(StartBound(Bound(5.0)), EndBound(Bound(5.0))).moveNext(), isFalse);
      });

      test('moveNext advances current one step at a time', () {
        final range = DoubleRangeIterator(StartBound(Bound(10.0)), EndBound(Bound(12.0)));

        expect(range.moveNext(), isTrue);
        expect(range.current, 10);

        expect(range.moveNext(), isTrue);
        expect(range.current, 11);

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by a fractional step on each call', () {
        final range = DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(1.0)), step: 0.25);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.25);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.5);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.75);

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by a negative fractional step', () {
        final range = DoubleRangeIterator(StartBound(Bound(1.0)), EndBound(Bound(0.0)), step: -0.25);

        expect(range.moveNext(), isTrue);
        expect(range.current, 1);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.75);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.5);

        expect(range.moveNext(), isTrue);
        expect(range.current, 0.25);

        expect(range.moveNext(), isFalse);
      });
    });

    group('inclusive', () {
      List<double> toList(DoubleRangeIterator range) {
        final result = <double>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('includes end when inclusive is true', () {
        expect(
          toList(DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(InclusiveBound(6.0)))),
          [2, 3, 4, 5, 6],
        );
      });

      test('descending inclusive includes end', () {
        expect(
          toList(
            DoubleRangeIterator(StartBound(Bound(6.0)), EndBound(InclusiveBound(2.0)), step: -1),
          ),
          [6, 5, 4, 3, 2],
        );
      });

      test('inclusive with fractional step includes end when aligned', () {
        expect(
          toList(
            DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(InclusiveBound(2.0)), step: 0.5),
          ),
          [0, 0.5, 1, 1.5, 2],
        );
      });

      test(
        'inclusive with fractional step does not include end when not aligned',
        () {
          expect(
            toList(
              DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(InclusiveBound(2.2)), step: 0.5),
            ),
            [0, 0.5, 1, 1.5, 2],
          );
        },
      );

      test('empty range with inclusive yields a single element', () {
        expect(toList(DoubleRangeIterator(StartBound(Bound(5.0)), EndBound(InclusiveBound(5.0)))), [
          5,
        ]);
      });

      test(
        'inclusive descending with fractional step includes end when aligned',
        () {
          expect(
            toList(
              DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(InclusiveBound(0.0)), step: -0.5),
            ),
            [2, 1.5, 1, 0.5, 0],
          );
        },
      );

      test('default inclusive is false', () {
        expect(DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(5.0))).inclusive, isFalse);
      });
    });

    group('toString', () {
      test('renders in half-open notation when step is 1', () {
        expect(
          DoubleRangeIterator(StartBound(Bound(2.0)), EndBound(Bound(6.0))).toString(),
          '[2.0..6.0)',
        );
      });

      test('renders an empty range when step is 1', () {
        expect(
          DoubleRangeIterator(StartBound(Bound(5.0)), EndBound(Bound(5.0))).toString(),
          '[5.0..5.0)',
        );
      });

      test('includes the step when it is not 1', () {
        expect(
          DoubleRangeIterator(StartBound(Bound(0.0)), EndBound(Bound(2.0)), step: 0.5).toString(),
          '[0.0..2.0:0.5)',
        );
      });

      test('includes a negative step', () {
        expect(
          DoubleRangeIterator(StartBound(Bound(6.0)), EndBound(Bound(2.0)), step: -1).toString(),
          '[6.0..2.0:-1.0)',
        );
      });
    });
  });
}
