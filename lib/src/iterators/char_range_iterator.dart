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
  /// Asserts that [start] and [end] are single-character strings.
  CharRangeIterator(
    this.start,
    this.end, {
    this.step = 1,
    this.inclusive = false,
  }) : assert(start.length == 1, "'start' must be a single character"),
       assert(end.length == 1, "'end' must be a single character"),
       super.checked(start, end, step, inclusive: inclusive);

  @override
  final String start;

  @override
  final String end;

  @override
  final int step;

  @override
  final bool inclusive;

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
