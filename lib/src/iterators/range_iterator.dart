import 'package:meta/meta.dart';

/// {@template range_iterator}
/// A [RangeIterator] combines [Iterator] iteration semantics with
/// [Comparable] ordering, allowing a range to be iterated once and ordered
/// relative to the elements it contains.
///
/// Concrete implementations describe how values advance between a lower and an
/// upper bound by implementing [advance]. The [moveNext] and [current]
/// machinery lives here.
/// {@endtemplate}
abstract class RangeIterator<T extends Comparable<Object>>
    implements Iterator<T> {
  /// {@macro range_iterator}
  ///
  /// Validates that [step] is not zero and that [end] is reachable from
  /// [start] given the sign of [step].
  RangeIterator.checked(
    T start,
    T end,
    num step, {
    this.inclusive = false,
  }) : assert(step != 0, 'step should be positive or negative'),
       assert(
         step > 0 ? end.compareTo(start) >= 0 : end.compareTo(start) <= 0,
         "'end' is not reachable from 'start' with the given step",
       );

  /// The inclusive lower bound of this range.
  T get start;

  /// The exclusive or inclusive upper bound of this range, depending on
  /// [inclusive].
  T get end;

  /// The gap the iterator moves on each turn, expressed as a [num].
  /// Concrete implementations use [int] for code-unit or integer steps.
  num get step;

  /// Whether [end] is included in the range.
  final bool inclusive;

  /// The most recently advanced-to value, or `null` before the first
  /// [moveNext] or after exhaustion.
  T? _current;

  /// Computes the next value from [current] (`null` on the first call).
  ///
  /// Only subclasses of [RangeIterator] should override this; it is called by
  /// [moveNext] and not meant for external use.
  @protected
  T advance(T? current);

  /// Whether [value] has reached or passed [end], respecting [inclusive] and
  /// the sign of [step].
  bool _isDone(T value) {
    final comparison = value.compareTo(end);
    if (step > 0) {
      return inclusive ? comparison > 0 : comparison >= 0;
    }
    return inclusive ? comparison < 0 : comparison <= 0;
  }

  /// Throws a [StateError] before the first [moveNext] or after exhaustion,
  /// matching the [Iterator] contract that [current] is undefined until
  /// [moveNext] returns `true`.
  @override
  T get current {
    final current = _current;
    if (current == null) {
      throw StateError('No current element: moveNext() must be called first.');
    }
    return current;
  }

  /// Advances via [advance] from [start] on the first call, then by [step]
  /// thereafter, stopping when [end] is reached. The stop direction depends on
  /// the sign of [step], and whether [end] is included depends on [inclusive].
  @override
  bool moveNext() {
    final next = advance(_current);
    if (_isDone(next)) {
      _current = null;
      return false;
    }
    _current = next;
    return true;
  }
}
