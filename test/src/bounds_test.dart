// Not required for test files
// ignore_for_file: prefer_const_constructors
import 'package:range_generic/src/bounds.dart';
import 'package:test/test.dart';

void main() {
  group('Bound', () {
    group('factory', () {
      test('returns an ExclusiveBound', () {
        expect(Bound(5), isA<ExclusiveBound<int>>());
      });

      test('is const-constructible via ExclusiveBound', () {
        const bound = ExclusiveBound<int>(5);
        expect(bound.value, 5);
      });
    });

    group('value', () {
      test('exposes the value of an exclusive bound', () {
        expect(ExclusiveBound<int>(7).value, 7);
      });

      test('exposes the value of an inclusive bound', () {
        expect(InclusiveBound<int>(7).value, 7);
      });
    });

    group('isReachableFrom', () {
      test('ascending: reachable when end value >= start value', () {
        expect(
          ExclusiveBound<int>(10).isReachableFrom(ExclusiveBound<int>(0), 1),
          isTrue,
        );
        expect(
          ExclusiveBound<int>(10).isReachableFrom(ExclusiveBound<int>(10), 1),
          isTrue,
        );
      });

      test('ascending: unreachable when end value < start value', () {
        expect(
          ExclusiveBound<int>(2).isReachableFrom(ExclusiveBound<int>(6), 1),
          isFalse,
        );
      });

      test('descending: reachable when end value <= start value', () {
        expect(
          ExclusiveBound<int>(0).isReachableFrom(ExclusiveBound<int>(10), -1),
          isTrue,
        );
        expect(
          ExclusiveBound<int>(0).isReachableFrom(ExclusiveBound<int>(0), -1),
          isTrue,
        );
      });

      test('descending: unreachable when end value > start value', () {
        expect(
          ExclusiveBound<int>(6).isReachableFrom(ExclusiveBound<int>(2), -1),
          isFalse,
        );
      });

      test('ignores inclusivity: equal values are always reachable', () {
        // An empty range (start == end) is reachable regardless of bound kind.
        expect(
          InclusiveBound<int>(5).isReachableFrom(ExclusiveBound<int>(5), 1),
          isTrue,
        );
        expect(
          ExclusiveBound<int>(5).isReachableFrom(InclusiveBound<int>(5), -1),
          isTrue,
        );
        expect(
          InclusiveBound<int>(5).isReachableFrom(InclusiveBound<int>(5), 1),
          isTrue,
        );
      });

      test('works with String bounds', () {
        expect(
          ExclusiveBound<String>('f').isReachableFrom(
            ExclusiveBound<String>('a'),
            1,
          ),
          isTrue,
        );
        expect(
          ExclusiveBound<String>('a').isReachableFrom(
            ExclusiveBound<String>('f'),
            1,
          ),
          isFalse,
        );
      });

      test('works with Duration bounds', () {
        expect(
          ExclusiveBound<Duration>(
            Duration(seconds: 5),
          ).isReachableFrom(ExclusiveBound<Duration>(Duration.zero), 1),
          isTrue,
        );
        expect(
          ExclusiveBound<Duration>(
            Duration.zero,
          ).isReachableFrom(
            ExclusiveBound<Duration>(Duration(seconds: 5)),
            -1,
          ),
          isTrue,
        );
      });
    });
  });

  group('ExclusiveBound<int>', () {
    final bound = ExclusiveBound<int>(5);

    group('compareTo against a bare T', () {
      test('reports an equal point as before the bound (-1)', () {
        expect(bound.compareTo(5), -1);
      });

      test('reports a greater point as past the bound (< 0)', () {
        expect(bound.compareTo(6), lessThan(0));
      });

      test('reports a lesser point as before the bound (> 0)', () {
        expect(bound.compareTo(4), greaterThan(0));
      });
    });

    group('compareTo against a Bound<T>', () {
      test('reports an equal exclusive bound as before (-1)', () {
        expect(bound.compareTo(ExclusiveBound<int>(5)), -1);
      });

      test('reports an equal inclusive bound as before (-1)', () {
        expect(bound.compareTo(InclusiveBound<int>(5)), -1);
      });

      test('reports a greater exclusive bound as past (< 0)', () {
        expect(bound.compareTo(ExclusiveBound<int>(6)), lessThan(0));
      });

      test('reports a lesser inclusive bound as before (> 0)', () {
        expect(bound.compareTo(InclusiveBound<int>(4)), greaterThan(0));
      });
    });

    test('toString renders with a closing parenthesis', () {
      expect(bound.toString(), '5)');
    });
  });

  group('InclusiveBound<int>', () {
    final bound = InclusiveBound<int>(5);

    group('compareTo against a bare T', () {
      test('reports an equal point as at the bound (0)', () {
        expect(bound.compareTo(5), 0);
      });

      test('reports a greater point as past the bound (< 0)', () {
        expect(bound.compareTo(6), lessThan(0));
      });

      test('reports a lesser point as before the bound (> 0)', () {
        expect(bound.compareTo(4), greaterThan(0));
      });
    });

    group('compareTo against a Bound<T>', () {
      test('reports an equal inclusive bound as at (0)', () {
        expect(bound.compareTo(InclusiveBound<int>(5)), 0);
      });

      test('reports an equal exclusive bound as at (0)', () {
        expect(bound.compareTo(ExclusiveBound<int>(5)), 0);
      });

      test('reports a greater exclusive bound as past (< 0)', () {
        expect(bound.compareTo(ExclusiveBound<int>(6)), lessThan(0));
      });

      test('reports a lesser inclusive bound as before (> 0)', () {
        expect(bound.compareTo(InclusiveBound<int>(4)), greaterThan(0));
      });
    });

    test('toString renders with a closing bracket', () {
      expect(bound.toString(), '5]');
    });
  });

  group('inclusive vs exclusive at equal value', () {
    final exclusive = ExclusiveBound<int>(5);
    final inclusive = InclusiveBound<int>(5);

    test('exclusive reports the inclusive point as before (-1)', () {
      expect(exclusive.compareTo(inclusive), -1);
    });

    test('inclusive reports the exclusive point as at (0)', () {
      expect(inclusive.compareTo(exclusive), 0);
    });
  });

  group('Comparable contract', () {
    test('sign is consistent with ordering for exclusive', () {
      final bound = ExclusiveBound<int>(5);
      // Before the bound (lesser point) -> positive.
      expect(bound.compareTo(4).isNegative, isFalse);
      // Equal point is shifted to -1 (before).
      expect(bound.compareTo(5).isNegative, isTrue);
      // Past the bound (greater point) -> negative.
      expect(bound.compareTo(6).isNegative, isTrue);
    });

    test('sign is consistent with ordering for inclusive', () {
      final bound = InclusiveBound<int>(5);
      expect(bound.compareTo(4).isNegative, isFalse);
      expect(bound.compareTo(5), 0); // equal stays at 0
      expect(bound.compareTo(6).isNegative, isTrue);
    });

    test('unequal points compare consistently across bound kinds', () {
      final exclusive = ExclusiveBound<int>(5);
      final inclusive = InclusiveBound<int>(5);
      // Both agree on strict ordering.
      expect(exclusive.compareTo(6).sign, inclusive.compareTo(6).sign);
      expect(exclusive.compareTo(4).sign, inclusive.compareTo(4).sign);
    });
  });

  group('compareTo type handling', () {
    test('throws a TypeError when given an unrelated Object', () {
      expect(
        () => ExclusiveBound<int>(5).compareTo('not an int'),
        throwsA(isA<TypeError>()),
      );
      expect(
        () => InclusiveBound<int>(5).compareTo('not an int'),
        throwsA(isA<TypeError>()),
      );
    });

    test('accepts an int compared against an int bound', () {
      expect(ExclusiveBound<int>(5).compareTo(5), lessThan(0));
      expect(InclusiveBound<int>(5).compareTo(5), 0);
    });
  });

  group('with other Comparable types', () {
    group('String bounds', () {
      final exclusive = ExclusiveBound<String>('m');
      final inclusive = InclusiveBound<String>('m');

      test('exclusive shifts equality to lessThan(0)', () {
        expect(exclusive.compareTo('m'), lessThan(0));
      });

      test('inclusive reports equality as 0', () {
        expect(inclusive.compareTo('m'), 0);
      });

      test('ordering follows lexicographic comparison', () {
        // Before the bound (lesser point) -> positive; past (greater) -> negative.
        expect(exclusive.compareTo('a'), greaterThan(0));
        expect(exclusive.compareTo('z'), lessThan(0));
        expect(inclusive.compareTo('a'), greaterThan(0));
        expect(inclusive.compareTo('z'), lessThan(0));
      });

      test('toString renders the value with the bound marker', () {
        expect(exclusive.toString(), 'm)');
        expect(inclusive.toString(), 'm]');
      });
    });

    group('Duration bounds', () {
      final exclusive = ExclusiveBound<Duration>(Duration(seconds: 5));
      final inclusive = InclusiveBound<Duration>(Duration(seconds: 5));

      test('exclusive shifts equality to lessThan(0)', () {
        expect(
          exclusive.compareTo(const Duration(seconds: 5)),
          lessThan(0),
        );
      });

      test('inclusive reports equality as 0', () {
        expect(
          inclusive.compareTo(const Duration(seconds: 5)),
          0,
        );
      });

      test('ordering follows Duration comparison', () {
        // Before the bound (lesser point) -> positive; past (greater) -> negative.
        expect(
          exclusive.compareTo(const Duration(seconds: 4)),
          greaterThan(0),
        );
        expect(
          exclusive.compareTo(const Duration(seconds: 6)),
          lessThan(0),
        );
        expect(
          inclusive.compareTo(const Duration(seconds: 4)),
          greaterThan(0),
        );
        expect(
          inclusive.compareTo(const Duration(seconds: 6)),
          lessThan(0),
        );
      });
    });

    group('StartBound', () {
      test('wraps another bound and exposes its value', () {
        final start = StartBound(ExclusiveBound<int>(5));
        expect(start.value, 5);
      });

      test('is always inclusive at equality', () {
        expect(StartBound(ExclusiveBound<int>(5)).compareTo(5), 0);
        expect(StartBound(InclusiveBound<int>(5)).compareTo(5), 0);
      });

      test(
        'orders the same way as the underlying value for unequal points',
        () {
          final start = StartBound(ExclusiveBound<int>(5));
          expect(start.compareTo(4), greaterThan(0));
          expect(start.compareTo(6), lessThan(0));
        },
      );

      test('delegates isReachableFrom to the wrapped bound', () {
        final start = StartBound(ExclusiveBound<int>(10));
        expect(start.isReachableFrom(ExclusiveBound<int>(0), 1), isTrue);
        expect(start.isReachableFrom(ExclusiveBound<int>(20), 1), isFalse);
      });

      test('renders with an opening bracket', () {
        expect(StartBound(ExclusiveBound<int>(5)).toString(), '[5');
      });
    });

    group('EndBound', () {
      test('wraps an exclusive bound and exposes its value', () {
        final end = EndBound(ExclusiveBound<int>(10));
        expect(end.value, 10);
        expect(end.compareTo(10), lessThan(0));
      });

      test('wraps an inclusive bound and preserves its equality semantics', () {
        final end = EndBound(InclusiveBound<int>(10));
        expect(end.compareTo(10), 0);
      });

      test(
        'orders the same way as the underlying bound for unequal points',
        () {
          final exclusiveEnd = EndBound(ExclusiveBound<int>(10));
          final inclusiveEnd = EndBound(InclusiveBound<int>(10));
          expect(exclusiveEnd.compareTo(8), greaterThan(0));
          expect(exclusiveEnd.compareTo(12), lessThan(0));
          expect(inclusiveEnd.compareTo(8), greaterThan(0));
          expect(inclusiveEnd.compareTo(12), lessThan(0));
        },
      );

      test('delegates isReachableFrom to the wrapped bound', () {
        final end = EndBound(ExclusiveBound<int>(0));
        expect(end.isReachableFrom(ExclusiveBound<int>(10), -1), isTrue);
        expect(end.isReachableFrom(ExclusiveBound<int>(-5), -1), isFalse);
      });

      test('renders using the wrapped bound notation', () {
        expect(EndBound(ExclusiveBound<int>(10)).toString(), '10)');
        expect(EndBound(InclusiveBound<int>(10)).toString(), '10]');
      });
    });
  });
}
