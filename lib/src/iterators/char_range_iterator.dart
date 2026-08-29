import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/range_iterator.dart';

/// {@template char_range_iterator}
/// A [RangeIterator] over a contiguous sequence of single-character [String]
/// values in the interval `[start, end)`, advancing by [step] code units.
///
/// Each bound must be a [String] of length exactly `1` (a single UTF-16 code
/// unit). When [step] is positive, the range ascends from [start] toward
/// [end] (which must not precede [start] lexicographically). When [step] is
/// negative, the range descends from [start] toward [end] (which must not
/// follow [start] lexicographically). An empty range (`start == end`) is
/// allowed and yields no elements.
/// {@endtemplate}
class CharRangeIterator extends RangeIterator<String> {
  /// {@macro char_range_iterator}
  ///
  /// [start] and [end] are [Bound]s; pass [InclusiveBound] for [end] to
  /// include it in the range. Asserts that both bound values are single
  /// characters.
  CharRangeIterator(
    StartBound<String> start,
    EndBound<String> end, {
    this.step = 1,
  }) : assert(start.value.length == 1, "'start' must be a single character"),
       assert(end.value.length == 1, "'end' must be a single character"),
       super.checked(start, end, step);

  @override
  final int step;

  @override
  String advance(String? current) {
    if (current == null) return start;
    final nextCode = current.codeUnitAt(0) + step;
    return String.fromCharCode(nextCode);
  }

  /// Renders this range in half-open notation, e.g. `[a..f)` or `[f..a:-1)`.
  @override
  String toString() => step == 1 ? '[$start..$end)' : '[$start..$end:$step)';
}
