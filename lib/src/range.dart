import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/char_range_iterator.dart';
import 'package:range_generic/src/iterators/double_range_iterator.dart';
import 'package:range_generic/src/iterators/duration_range_iterator.dart';
import 'package:range_generic/src/iterators/int_range_iterator.dart';
import 'package:range_generic/src/iterators/range_iterator.dart';

/// {@template range}
/// Dart simple generic range implementation
/// {@endtemplate}
class Range<T extends Comparable<Object>, E extends RangeIterator<T>>
    with Iterable<T> {
  /// {@macro range}
  Range(this._range);

  /// Creates a [Range] over [int] values in the interval `[start, end)`,
  /// advancing by [step]. When [inclusive] is `true`, [end] is included.
  static Range<int, IntRangeIterator> ints(
    int start,
    int end, {
    int step = 1,
    bool inclusive = false,
  }) {
    return Range<int, IntRangeIterator>(
      IntRangeIterator(
        StartBound(Bound(start)),
        EndBound(inclusive ? InclusiveBound(end) : Bound(end)),
        step: step,
      ),
    );
  }

  /// Creates a [Range] over [double] values in the interval `[start, end)`,
  /// advancing by [step]. When [inclusive] is `true`, [end] is included.
  ///
  /// Note: floating-point accumulation may yield values with minor rounding
  /// error; callers needing exact arithmetic should prefer [ints].
  static Range<double, DoubleRangeIterator> doubles(
    double start,
    double end, {
    double step = 1,
    bool inclusive = false,
  }) {
    return Range<double, DoubleRangeIterator>(
      DoubleRangeIterator(
        StartBound(Bound(start)),
        EndBound(inclusive ? InclusiveBound(end) : Bound(end)),
        step: step,
      ),
    );
  }

  /// Creates a [Range] over [Duration] values in the interval
  /// `[start, end)`, advancing by [step]. When [inclusive] is `true`, [end] is
  /// included.
  static Range<Duration, DurationRangeIterator> durations(
    Duration start,
    Duration end, {
    Duration step = const Duration(seconds: 1),
    bool inclusive = false,
  }) {
    return Range<Duration, DurationRangeIterator>(
      DurationRangeIterator(
        StartBound(Bound(start)),
        EndBound(inclusive ? InclusiveBound(end) : Bound(end)),
        step: step,
      ),
    );
  }

  /// Creates a [Range] over single-character [String] values in the interval
  /// `[start, end)`, advancing by [step] code units. When [inclusive] is
  /// `true`, [end] is included.
  static Range<String, CharRangeIterator> chars(
    String start,
    String end, {
    int step = 1,
    bool inclusive = false,
  }) {
    return Range<String, CharRangeIterator>(
      CharRangeIterator(
        StartBound(Bound(start)),
        EndBound(inclusive ? InclusiveBound(end) : Bound(end)),
        step: step,
      ),
    );
  }

  @override
  Iterator<T> get iterator => _range;

  final E _range;
}
