// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/int_range_iterator.dart';
import 'package:test/test.dart';

void main() {
  group('IntRangeIterator', () {
    group('construction', () {
      test('can be instantiated', () {
        expect(
          IntRangeIterator(StartBound(Bound(0)), EndBound(Bound(10))),
          isNotNull,
        );
      });

      test('preserves start, end, and step', () {
        final range = IntRangeIterator(
          StartBound(Bound(2)),
          EndBound(Bound(6)),
        );
        expect(range.start, 2);
        expect(range.end, 6);
        expect(range.step, 1);

        final stepped = IntRangeIterator(
          StartBound(Bound(0)),
          EndBound(Bound(10)),
          step: 2,
        );
        expect(stepped.step, 2);
      });

      test('asserts when step is zero', () {
        expect(
          () => IntRangeIterator(
            StartBound(Bound(0)),
            EndBound(Bound(10)),
            step: 0,
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a positive step', () {
        expect(
          () => IntRangeIterator(
            StartBound(Bound(6)),
            EndBound(Bound(2)),
            step: 1,
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a negative step', () {
        expect(
          () => IntRangeIterator(
            StartBound(Bound(2)),
            EndBound(Bound(6)),
            step: -1,
          ),
          throwsA(isA<AssertionError>()),
        );
      });
    });

    group('iteration', () {
      List<int> toList(IntRangeIterator range) {
        final result = <int>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('yields the half-open interval [start, end)', () {
        expect(
          toList(IntRangeIterator(StartBound(Bound(2)), EndBound(Bound(6)))),
          [2, 3, 4, 5],
        );
      });

      test('is empty when start == end', () {
        expect(
          toList(IntRangeIterator(StartBound(Bound(5)), EndBound(Bound(5)))),
          isEmpty,
        );
      });

      test('yields a single element when end - start == 1', () {
        expect(
          toList(IntRangeIterator(StartBound(Bound(3)), EndBound(Bound(4)))),
          [3],
        );
      });

      test('supports a range starting at a negative value', () {
        expect(
          toList(IntRangeIterator(StartBound(Bound(-3)), EndBound(Bound(2)))),
          [-3, -2, -1, 0, 1],
        );
      });

      test('length can be computed by consuming the iterator', () {
        final range = IntRangeIterator(
          StartBound(Bound(2)),
          EndBound(Bound(6)),
        );
        var count = 0;
        while (range.moveNext()) {
          count++;
        }
        expect(count, 4);
      });
    });

    group('step', () {
      List<int> toList(IntRangeIterator range) {
        final result = <int>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('default step is 1', () {
        final range = IntRangeIterator(
          StartBound(Bound(2)),
          EndBound(Bound(6)),
        );
        expect(range.step, 1);
        expect(toList(range), [2, 3, 4, 5]);
      });

      test('positive step skips values between increments', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(0)),
              EndBound(Bound(10)),
              step: 2,
            ),
          ),
          [0, 2, 4, 6, 8],
        );
      });

      test('positive step stops before end at a non-aligned value', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(0)),
              EndBound(Bound(9)),
              step: 2,
            ),
          ),
          [0, 2, 4, 6, 8],
        );
      });

      test('negative step descends toward end', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(6)),
              EndBound(Bound(2)),
              step: -1,
            ),
          ),
          [6, 5, 4, 3],
        );
      });

      test('negative step skips values between decrements', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(10)),
              EndBound(Bound(0)),
              step: -2,
            ),
          ),
          [10, 8, 6, 4, 2],
        );
      });

      test('negative step stops before end at a non-aligned value', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(9)),
              EndBound(Bound(0)),
              step: -2,
            ),
          ),
          [9, 7, 5, 3, 1],
        );
      });

      test('step larger than the interval yields only start', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(0)),
              EndBound(Bound(3)),
              step: 5,
            ),
          ),
          [0],
        );
      });
    });

    group('iterator contract', () {
      test('current throws StateError before moveNext', () {
        final range = IntRangeIterator(
          StartBound(Bound(0)),
          EndBound(Bound(3)),
        );
        expect(() => range.current, throwsStateError);
      });

      test('current throws StateError after exhaustion', () {
        final range =
            IntRangeIterator(
                StartBound(Bound(0)),
                EndBound(Bound(2)),
              )
              ..moveNext()
              ..moveNext();
        expect(range.moveNext(), isFalse);
        expect(() => range.current, throwsStateError);
      });

      test('moveNext returns false for an empty range', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(5)),
            EndBound(Bound(5)),
          ).moveNext(),
          isFalse,
        );
      });

      test('moveNext advances current one step at a time', () {
        final range = IntRangeIterator(
          StartBound(Bound(10)),
          EndBound(Bound(12)),
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, 10);

        expect(range.moveNext(), isTrue);
        expect(range.current, 11);

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by step on each call', () {
        final range = IntRangeIterator(
          StartBound(Bound(0)),
          EndBound(Bound(10)),
          step: 3,
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, 0);

        expect(range.moveNext(), isTrue);
        expect(range.current, 3);

        expect(range.moveNext(), isTrue);
        expect(range.current, 6);

        expect(range.moveNext(), isTrue);
        expect(range.current, 9);

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by a negative step', () {
        final range = IntRangeIterator(
          StartBound(Bound(6)),
          EndBound(Bound(2)),
          step: -1,
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, 6);

        expect(range.moveNext(), isTrue);
        expect(range.current, 5);

        expect(range.moveNext(), isTrue);
        expect(range.current, 4);

        expect(range.moveNext(), isTrue);
        expect(range.current, 3);

        expect(range.moveNext(), isFalse);
      });
    });

    group('inclusive', () {
      List<int> toList(IntRangeIterator range) {
        final result = <int>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('includes end when inclusive is true', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(2)),
              EndBound(InclusiveBound(6)),
            ),
          ),
          [2, 3, 4, 5, 6],
        );
      });

      test('descending inclusive includes end', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(6)),
              EndBound(InclusiveBound(2)),
              step: -1,
            ),
          ),
          [6, 5, 4, 3, 2],
        );
      });

      test(
        'inclusive with step skips values and includes end when aligned',
        () {
          expect(
            toList(
              IntRangeIterator(
                StartBound(Bound(0)),
                EndBound(InclusiveBound(10)),
                step: 2,
              ),
            ),
            [0, 2, 4, 6, 8, 10],
          );
        },
      );

      test('inclusive with step does not include end when not aligned', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(0)),
              EndBound(InclusiveBound(9)),
              step: 2,
            ),
          ),
          [0, 2, 4, 6, 8],
        );
      });

      test('empty range with inclusive yields a single element', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(5)),
              EndBound(InclusiveBound(5)),
            ),
          ),
          [5],
        );
      });

      test('inclusive descending with step includes end when aligned', () {
        expect(
          toList(
            IntRangeIterator(
              StartBound(Bound(10)),
              EndBound(InclusiveBound(0)),
              step: -2,
            ),
          ),
          [10, 8, 6, 4, 2, 0],
        );
      });

      test('default inclusive is false', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(0)),
            EndBound(Bound(5)),
          ).inclusive,
          isFalse,
        );
      });
    });

    group('toString', () {
      test('renders in half-open notation when step is 1', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(2)),
            EndBound(Bound(6)),
          ).toString(),
          '[2..6)',
        );
      });

      test('renders an empty range when step is 1', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(5)),
            EndBound(Bound(5)),
          ).toString(),
          '[5..5)',
        );
      });

      test('includes the step when it is not 1', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(0)),
            EndBound(Bound(10)),
            step: 2,
          ).toString(),
          '[0..10:2)',
        );
      });

      test('includes a negative step', () {
        expect(
          IntRangeIterator(
            StartBound(Bound(6)),
            EndBound(Bound(2)),
            step: -1,
          ).toString(),
          '[6..2:-1)',
        );
      });
    });
  });
}
