import 'package:meta/meta.dart';
import 'package:range_generic/src/bounds.dart';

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
    Bound<T> start,
    Bound<T> end,
    num step,
  ) : _start = start,
      _end = end,
      assert(step != 0, 'step should be positive or negative'),
      assert(
        step > 0
            ? end.value.compareTo(start.value) >= 0
            : end.value.compareTo(start.value) <= 0,
        "'end' is not reachable from 'start' with the given step",
      );

  /// The lower bound of this range.
  final Bound<T> _start;

  /// The upper bound of this range.
  final Bound<T> _end;

  /// The inclusive lower bound value of this range.
  T get start => _start.value;

  /// The upper bound value of this range.
  T get end => _end.value;

  /// Whether [end] is included in the range.
  bool get inclusive => _end.isInclusive;

  /// The gap the iterator moves on each turn, expressed as a [num].
  /// Concrete implementations use [int] for code-unit or integer steps.
  num get step;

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

  /// Whether [value] lies within the bounds of this range, respecting
  /// [inclusive] and the sign of [step].
  ///
  /// This is a pure bounds check using [Comparable.compareTo] — it does not
  /// consume the iterator.
  bool contains(T value) {
    final startCmp = value.compareTo(start);
    final endCmp = value.compareTo(end);
    if (step > 0) {
      return startCmp >= 0 && (inclusive ? endCmp <= 0 : endCmp < 0);
    }
    return startCmp <= 0 && (inclusive ? endCmp >= 0 : endCmp > 0);
  }

  /// Whether every element of [other] lies within the bounds of this range,
  /// based solely on the [start] and [end] of both ranges.
  ///
  /// This is a pure bounds check using [Comparable.compareTo] — it does not
  /// consume either iterator and ignores [step] and iteration direction.
  ///
  /// [other.start] and [other.end] are each checked against this range's
  /// bounds. When [other.inclusive] is `false` the last element of [other]
  /// is strictly before/after [other.end], so [other.end] need not itself be
  /// contained.
  bool containsRange(RangeIterator<T> other) {
    if (!contains(other.start)) return false;
    return other.inclusive ? contains(other.end) : true;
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
  /// thereafter, stopping when [end] is reached. The stop direction depends
  /// on the sign of [step], and whether [end] is included depends on [inclusive].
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
