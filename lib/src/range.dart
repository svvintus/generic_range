import 'package:range_generic/src/iterators/char_range_iterator.dart';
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
  }) => Range<int, IntRangeIterator>(
    IntRangeIterator(start, end, step: step, inclusive: inclusive),
  );

  /// Creates a [Range] over single-character [String] values in the interval
  /// `[start, end)`, advancing by [step] code units. When [inclusive] is
  /// `true`, [end] is included.
  static Range<String, CharRangeIterator> chars(
    String start,
    String end, {
    int step = 1,
    bool inclusive = false,
  }) => Range<String, CharRangeIterator>(
    CharRangeIterator(start, end, step: step, inclusive: inclusive),
  );

  @override
  Iterator<T> get iterator => _range;

  final E _range;
}
