import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/range_iterator.dart';

/// {@template double_range_iterator}
/// A [RangeIterator] over a contiguous sequence of [double] values in the
/// interval `[start, end)`, advancing by [step].
///
/// When [step] is positive, the range ascends from [start] toward [end]
/// (which must be `>= start`). When [step] is negative, the range descends
/// from [start] toward [end] (which must be `<= start`). An empty range
/// (`start == end`) is allowed and yields no elements.
///
/// Note: floating-point accumulation means yielded values may carry minor
/// rounding error; callers needing exact arithmetic should prefer
/// `IntRangeIterator`.
/// {@endtemplate}
class DoubleRangeIterator extends RangeIterator<double> {
  /// {@macro double_range_iterator}
  ///
  /// [start] and [end] are [Bound]s; pass [InclusiveBound] for [end] to
  /// include it in the range.
  DoubleRangeIterator(
    StartBound<double> start,
    EndBound<double> end, {
    this.step = 1,
  }) : super.checked(start, end, step);

  @override
  final double step;

  @override
  double advance(double? current) => current == null ? start : current + step;

  /// Renders this range in half-open notation, e.g. `[2.0..6.0)` or
  /// `[6.0..2.0:-1.0)`.
  @override
  String toString() => step == 1 ? '[$start..$end)' : '[$start..$end:$step)';
}
