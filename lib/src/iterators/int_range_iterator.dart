import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/range_iterator.dart';

/// {@template int_range_iterator}
/// A [RangeIterator] over a contiguous sequence of [int] values in the
/// interval `[start, end)`, advancing by [step].
///
/// When [step] is positive, the range ascends from [start] toward [end]
/// (which must be `>= start`). When [step] is negative, the range descends
/// from [start] toward [end] (which must be `<= start`). An empty range
/// (`start == end`) is allowed and yields no elements.
/// {@endtemplate}
class IntRangeIterator extends RangeIterator<int> {
  /// {@macro int_range_iterator}
  ///
  /// [start] and [end] are [Bound]s; pass [InclusiveBound] for [end] to
  /// include it in the range.
  IntRangeIterator(StartBound<int> start, EndBound<int> end, {this.step = 1})
    : super.checked(start, end, step);

  @override
  final int step;

  @override
  int advance(int? current) => current == null ? start : current + step;

  /// Renders this range in half-open notation, e.g. `[2..6)` or `[6..2:-1)`.
  @override
  String toString() => step == 1 ? '[$start..$end)' : '[$start..$end:$step)';
}
