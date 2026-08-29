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
    StartBound<T> start,
    EndBound<T> end,
    num step,
  ) : _start = start,
      _end = end,
      assert(step != 0, 'step should be positive or negative'),
      assert(
        end.isReachableFrom(start, step > 0 ? 1 : -1),
        "'end' is not reachable from 'start' with the given step",
      );

  /// The lower bound of this range.
  final StartBound<T> _start;

  /// The upper bound of this range.
  final EndBound<T> _end;

  /// The inclusive lower bound value of this range.
  T get start => _start.value;

  /// The upper bound value of this range.
  T get end => _end.value;

  /// Whether [end] is included in the range.
  bool get inclusive => _end.compareTo(end) == 0;

  /// The gap the iterator moves on each turn, expressed as a [num].
  /// Concrete implementations use [int] for code-unit or integer steps.
  num get step;

  /// The iteration direction: `+1` when [step] is positive, `-1` when negative.
  int get _direction => step > 0 ? 1 : -1;

  /// The most recently advanced-to value, or `null` before the first
  /// [moveNext] or after exhaustion.
  T? _current;

  /// Computes the next value from [current] (`null` on the first call).
  ///
  /// Only subclasses of [RangeIterator] should override this; it is called by
  /// [moveNext] and not meant for external use.
  @protected
  T advance(T? current);

  /// Whether [value] has reached or passed [_end].
  ///
  /// Comparisons are oriented to the iteration direction: the later value in
  /// the direction is compared against the earlier one. That keeps the sign
  /// consistent (positive means past the bound) for both ascending and
  /// descending ranges. Whether the bound value itself is included is
  /// determined by the bound's own `compareTo` against its value: `0` for
  /// inclusive, `-1` for exclusive.
  bool _isDone(T value) {
    final direction = _direction;
    final comparison = direction > 0
        ? value.compareTo(_end.value)
        : _end.value.compareTo(value);
    final endInclusive = _end.compareTo(_end.value) == 0;
    return comparison > 0 || (comparison == 0 && !endInclusive);
  }

  /// Whether [value] lies within the bounds of this range.
  ///
  /// The start is always inclusive; the end boundary respects [_end]'s
  /// inclusivity. Comparisons are oriented to the iteration direction so the
  /// same sign threshold works for both ascending and descending ranges.
  /// This is a pure bounds check — it does not consume the iterator.
  bool contains(T value) {
    final dir = _direction;
    final startComparison = dir > 0
        ? value.compareTo(start)
        : start.compareTo(value);
    final endComparison = dir > 0
        ? value.compareTo(_end.value)
        : _end.value.compareTo(value);
    final endInclusive = _end.compareTo(_end.value) == 0;
    return startComparison >= 0 &&
        (endComparison < 0 || (endComparison == 0 && endInclusive));
  }

  /// Whether every element of [other] lies within the bounds of this range,
  /// based solely on the [start] and [end] of both ranges.
  ///
  /// This is a pure bounds check using [Comparable.compareTo] — it does not
  /// consume either iterator and ignores [step] and iteration direction.
  ///
  /// `other.start` and `other.end` are each checked against this range's
  /// bounds. When `other`'s end bound is exclusive the last element of `other`
  /// is strictly before/after `other.end`, so `other.end` need not itself be
  /// contained.
  bool containsRange(RangeIterator<T> other) {
    if (!contains(other.start)) return false;
    return !other.inclusive || contains(other.end);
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
  /// on the sign of [step], and whether [end] is included is encoded in
  /// [_end]'s `Bound.compareTo`.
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
