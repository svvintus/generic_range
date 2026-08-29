import 'package:range_generic/src/bounds.dart';
import 'package:range_generic/src/iterators/range_iterator.dart';

/// {@template duration_range_iterator}
/// A [RangeIterator] over a contiguous sequence of [Duration] values in the
/// interval `[start, end)`, advancing by [step].
///
/// When [step] is a positive [Duration], the range ascends from [start] toward
/// [end] (which must be `>= start`). When [step] is a negative [Duration], the
/// range descends from [start] toward [end] (which must be `<= start`). An
/// empty range (`start == end`) is allowed and yields no elements.
/// {@endtemplate}
class DurationRangeIterator extends RangeIterator<Duration> {
  /// {@macro duration_range_iterator}
  ///
  /// [start] and [end] are [Bound]s; pass [InclusiveBound] for [end] to
  /// include it in the range.
  DurationRangeIterator(
    StartBound<Duration> start,
    EndBound<Duration> end, {
    Duration step = const Duration(seconds: 1),
  }) : _stepDuration = step,
       super.checked(start, end, step.inMicroseconds);

  /// The [Duration] by which each [moveNext] advances.
  final Duration _stepDuration;

  /// The [Duration] gap the iterator moves on each turn.
  Duration get stepDuration => _stepDuration;

  /// Exposes the step as a [num] (microseconds) for the base class direction
  /// check. Prefer [stepDuration] for the actual [Duration] value.
  @override
  num get step => _stepDuration.inMicroseconds;

  @override
  Duration advance(Duration? current) =>
      current == null ? start : current + _stepDuration;

  /// Renders this range in half-open notation with an explicit step, e.g.
  /// `[0:00:00.000000..0:00:05.000000:0:00:01.000000)` or
  /// `[0:00:10.000000..0:00:00.000000:-0:00:01.000000)`.
  @override
  String toString() => '[$start..$end:$_stepDuration)';
}
