// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/duration_range_iterator.dart';
import 'package:test/test.dart';

void main() {
  group('DurationRangeIterator', () {
    group('construction', () {
      test('can be instantiated', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration.zero)),
            EndBound(Bound(Duration(seconds: 5))),
          ),
          isNotNull,
        );
      });

      test('preserves start, end, and step', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration(seconds: 2))),
          EndBound(Bound(Duration(seconds: 6))),
        );
        expect(range.start, Duration(seconds: 2));
        expect(range.end, Duration(seconds: 6));
        expect(range.stepDuration, Duration(seconds: 1));

        final stepped = DurationRangeIterator(
          StartBound(Bound(Duration.zero)),
          EndBound(Bound(Duration(seconds: 10))),
          step: Duration(seconds: 2),
        );
        expect(stepped.stepDuration, Duration(seconds: 2));
      });

      test('asserts when step is zero', () {
        expect(
          () => DurationRangeIterator(
            StartBound(Bound(Duration.zero)),
            EndBound(Bound(Duration(seconds: 10))),
            step: Duration.zero,
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a positive step', () {
        expect(
          () => DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 6))),
            EndBound(Bound(Duration(seconds: 2))),
            step: Duration(seconds: 1),
          ),
          throwsA(isA<AssertionError>()),
        );
      });

      test('asserts when end is unreachable with a negative step', () {
        expect(
          () => DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 2))),
            EndBound(Bound(Duration(seconds: 6))),
            step: Duration(seconds: -1),
          ),
          throwsA(isA<AssertionError>()),
        );
      });
    });

    group('iteration', () {
      List<Duration> toList(DurationRangeIterator range) {
        final result = <Duration>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('yields the half-open interval [start, end)', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 1))),
              EndBound(Bound(Duration(seconds: 5))),
            ),
          ),
          [
            Duration(seconds: 1),
            Duration(seconds: 2),
            Duration(seconds: 3),
            Duration(seconds: 4),
          ],
        );
      });

      test('is empty when start == end', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 5))),
              EndBound(Bound(Duration(seconds: 5))),
            ),
          ),
          isEmpty,
        );
      });

      test('yields a single element when end - start == step', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 3))),
              EndBound(Bound(Duration(seconds: 4))),
            ),
          ),
          [Duration(seconds: 3)],
        );
      });

      test('supports a range starting at zero', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(seconds: 3))),
            ),
          ),
          [
            Duration.zero,
            Duration(seconds: 1),
            Duration(seconds: 2),
          ],
        );
      });

      test('length can be computed by consuming the iterator', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration(seconds: 2))),
          EndBound(Bound(Duration(seconds: 6))),
        );
        var count = 0;
        while (range.moveNext()) {
          count++;
        }
        expect(count, 4);
      });

      test('supports sub-second durations', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(milliseconds: 100))),
              EndBound(Bound(Duration(milliseconds: 400))),
              step: Duration(milliseconds: 100),
            ),
          ),
          [
            Duration(milliseconds: 100),
            Duration(milliseconds: 200),
            Duration(milliseconds: 300),
          ],
        );
      });
    });

    group('step', () {
      List<Duration> toList(DurationRangeIterator range) {
        final result = <Duration>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('default step is 1 second', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration(seconds: 2))),
          EndBound(Bound(Duration(seconds: 6))),
        );
        expect(range.stepDuration, Duration(seconds: 1));
        expect(
          toList(range),
          [
            Duration(seconds: 2),
            Duration(seconds: 3),
            Duration(seconds: 4),
            Duration(seconds: 5),
          ],
        );
      });

      test('positive step skips values between increments', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(seconds: 10))),
              step: Duration(seconds: 2),
            ),
          ),
          [
            Duration.zero,
            Duration(seconds: 2),
            Duration(seconds: 4),
            Duration(seconds: 6),
            Duration(seconds: 8),
          ],
        );
      });

      test('positive step stops before end at a non-aligned value', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(seconds: 9))),
              step: Duration(seconds: 2),
            ),
          ),
          [
            Duration.zero,
            Duration(seconds: 2),
            Duration(seconds: 4),
            Duration(seconds: 6),
            Duration(seconds: 8),
          ],
        );
      });

      test('negative step descends toward end', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 6))),
              EndBound(Bound(Duration(seconds: 2))),
              step: Duration(seconds: -1),
            ),
          ),
          [
            Duration(seconds: 6),
            Duration(seconds: 5),
            Duration(seconds: 4),
            Duration(seconds: 3),
          ],
        );
      });

      test('negative step skips values between decrements', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 10))),
              EndBound(Bound(Duration.zero)),
              step: Duration(seconds: -2),
            ),
          ),
          [
            Duration(seconds: 10),
            Duration(seconds: 8),
            Duration(seconds: 6),
            Duration(seconds: 4),
            Duration(seconds: 2),
          ],
        );
      });

      test('step larger than the interval yields only start', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(seconds: 3))),
              step: Duration(seconds: 5),
            ),
          ),
          [Duration.zero],
        );
      });

      test('supports millisecond steps', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(milliseconds: 10))),
              step: Duration(milliseconds: 3),
            ),
          ),
          [
            Duration.zero,
            Duration(milliseconds: 3),
            Duration(milliseconds: 6),
            Duration(milliseconds: 9),
          ],
        );
      });
    });

    group('days', () {
      List<Duration> toList(DurationRangeIterator range) {
        final result = <Duration>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('iterates over whole days', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 1))),
              EndBound(Bound(Duration(days: 5))),
              step: Duration(days: 1),
            ),
          ),
          [
            Duration(days: 1),
            Duration(days: 2),
            Duration(days: 3),
            Duration(days: 4),
          ],
        );
      });

      test('supports a day range starting at zero', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(days: 3))),
              step: Duration(days: 1),
            ),
          ),
          [
            Duration.zero,
            Duration(days: 1),
            Duration(days: 2),
          ],
        );
      });

      test('positive day step skips days between increments', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(Bound(Duration(days: 10))),
              step: Duration(days: 2),
            ),
          ),
          [
            Duration.zero,
            Duration(days: 2),
            Duration(days: 4),
            Duration(days: 6),
            Duration(days: 8),
          ],
        );
      });

      test('negative day step descends toward end', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 6))),
              EndBound(Bound(Duration(days: 2))),
              step: Duration(days: -1),
            ),
          ),
          [
            Duration(days: 6),
            Duration(days: 5),
            Duration(days: 4),
            Duration(days: 3),
          ],
        );
      });

      test('negative day step skips days between decrements', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 10))),
              EndBound(Bound(Duration.zero)),
              step: Duration(days: -2),
            ),
          ),
          [
            Duration(days: 10),
            Duration(days: 8),
            Duration(days: 6),
            Duration(days: 4),
            Duration(days: 2),
          ],
        );
      });

      test('inclusive includes the end day', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 1))),
              EndBound(InclusiveBound(Duration(days: 4))),
              step: Duration(days: 1),
            ),
          ),
          [
            Duration(days: 1),
            Duration(days: 2),
            Duration(days: 3),
            Duration(days: 4),
          ],
        );
      });

      test('inclusive descending includes the end day', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 4))),
              EndBound(InclusiveBound(Duration(days: 1))),
              step: Duration(days: -1),
            ),
          ),
          [
            Duration(days: 4),
            Duration(days: 3),
            Duration(days: 2),
            Duration(days: 1),
          ],
        );
      });

      test('empty day range yields no elements', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 5))),
              EndBound(Bound(Duration(days: 5))),
              step: Duration(days: 1),
            ),
          ),
          isEmpty,
        );
      });

      test('empty day range with inclusive yields a single element', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 5))),
              EndBound(InclusiveBound(Duration(days: 5))),
              step: Duration(days: 1),
            ),
          ),
          [Duration(days: 5)],
        );
      });

      test('day step larger than the interval yields only start', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(days: 0))),
              EndBound(Bound(Duration(days: 3))),
              step: Duration(days: 5),
            ),
          ),
          [Duration(days: 0)],
        );
      });
    });

    group('iterator contract', () {
      test('current throws StateError before moveNext', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration.zero)),
          EndBound(Bound(Duration(seconds: 3))),
        );
        expect(() => range.current, throwsStateError);
      });

      test('current throws StateError after exhaustion', () {
        final range =
            DurationRangeIterator(
                StartBound(Bound(Duration.zero)),
                EndBound(Bound(Duration(seconds: 2))),
              )
              ..moveNext()
              ..moveNext();
        expect(range.moveNext(), isFalse);
        expect(() => range.current, throwsStateError);
      });

      test('moveNext returns false for an empty range', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 5))),
            EndBound(Bound(Duration(seconds: 5))),
          ).moveNext(),
          isFalse,
        );
      });

      test('moveNext advances current one step at a time', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration(seconds: 10))),
          EndBound(Bound(Duration(seconds: 12))),
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 10));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 11));

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by step on each call', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration.zero)),
          EndBound(Bound(Duration(seconds: 10))),
          step: Duration(seconds: 3),
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration.zero);

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 3));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 6));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 9));

        expect(range.moveNext(), isFalse);
      });

      test('moveNext advances by a negative step', () {
        final range = DurationRangeIterator(
          StartBound(Bound(Duration(seconds: 6))),
          EndBound(Bound(Duration(seconds: 2))),
          step: Duration(seconds: -1),
        );

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 6));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 5));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 4));

        expect(range.moveNext(), isTrue);
        expect(range.current, Duration(seconds: 3));

        expect(range.moveNext(), isFalse);
      });
    });

    group('inclusive', () {
      List<Duration> toList(DurationRangeIterator range) {
        final result = <Duration>[];
        while (range.moveNext()) {
          result.add(range.current);
        }
        return result;
      }

      test('includes end when inclusive is true', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 2))),
              EndBound(InclusiveBound(Duration(seconds: 6))),
            ),
          ),
          [
            Duration(seconds: 2),
            Duration(seconds: 3),
            Duration(seconds: 4),
            Duration(seconds: 5),
            Duration(seconds: 6),
          ],
        );
      });

      test('descending inclusive includes end', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 6))),
              EndBound(InclusiveBound(Duration(seconds: 2))),
              step: Duration(seconds: -1),
            ),
          ),
          [
            Duration(seconds: 6),
            Duration(seconds: 5),
            Duration(seconds: 4),
            Duration(seconds: 3),
            Duration(seconds: 2),
          ],
        );
      });

      test('inclusive with step includes end when aligned', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(InclusiveBound(Duration(seconds: 10))),
              step: Duration(seconds: 2),
            ),
          ),
          [
            Duration.zero,
            Duration(seconds: 2),
            Duration(seconds: 4),
            Duration(seconds: 6),
            Duration(seconds: 8),
            Duration(seconds: 10),
          ],
        );
      });

      test('inclusive with step does not include end when not aligned', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration.zero)),
              EndBound(InclusiveBound(Duration(seconds: 9))),
              step: Duration(seconds: 2),
            ),
          ),
          [
            Duration.zero,
            Duration(seconds: 2),
            Duration(seconds: 4),
            Duration(seconds: 6),
            Duration(seconds: 8),
          ],
        );
      });

      test('empty range with inclusive yields a single element', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 5))),
              EndBound(InclusiveBound(Duration(seconds: 5))),
            ),
          ),
          [Duration(seconds: 5)],
        );
      });

      test('inclusive descending with step includes end when aligned', () {
        expect(
          toList(
            DurationRangeIterator(
              StartBound(Bound(Duration(seconds: 10))),
              EndBound(InclusiveBound(Duration.zero)),
              step: Duration(seconds: -2),
            ),
          ),
          [
            Duration(seconds: 10),
            Duration(seconds: 8),
            Duration(seconds: 6),
            Duration(seconds: 4),
            Duration(seconds: 2),
            Duration.zero,
          ],
        );
      });

      test('default inclusive is false', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration.zero)),
            EndBound(Bound(Duration(seconds: 5))),
          ).inclusive,
          isFalse,
        );
      });
    });

    group('toString', () {
      test('always includes the step, even when it is 1s', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 2))),
            EndBound(Bound(Duration(seconds: 6))),
          ).toString(),
          '[0:00:02.000000..0:00:06.000000:0:00:01.000000)',
        );
      });

      test('renders an empty range with the step', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 5))),
            EndBound(Bound(Duration(seconds: 5))),
          ).toString(),
          '[0:00:05.000000..0:00:05.000000:0:00:01.000000)',
        );
      });

      test('includes a custom step', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration.zero)),
            EndBound(Bound(Duration(seconds: 10))),
            step: Duration(seconds: 2),
          ).toString(),
          '[0:00:00.000000..0:00:10.000000:0:00:02.000000)',
        );
      });

      test('includes a negative step', () {
        expect(
          DurationRangeIterator(
            StartBound(Bound(Duration(seconds: 6))),
            EndBound(Bound(Duration(seconds: 2))),
            step: Duration(seconds: -1),
          ).toString(),
          '[0:00:06.000000..0:00:02.000000:-0:00:01.000000)',
        );
      });
    });
  });
}
