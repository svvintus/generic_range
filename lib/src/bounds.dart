/// {@template bound}
/// A single [Comparable] bound point of a range.
///
/// A [Bound] is a [Comparable] that orders itself against either a point value
/// of type [T] or another [Bound<T>]: [compareTo] returns negative when the
/// other side lies *before* the bound (toward the range interior / included
/// side), zero when *at* it, and positive when *past* it (on the excluded
/// side). The two concrete implementations differ only in how they treat a
/// point equal to [value]:
///
/// - [ExclusiveBound] reports such a point as *before* the bound, so an
///   iterator continues past it.
/// - [InclusiveBound] reports such a point as *at* the bound, so the iterator
///   stops after yielding it.
///
/// Because inclusivity is encoded in [compareTo], callers can distinguish the
/// two cases by comparison sign alone. The [Bound] constructor returns an
/// [ExclusiveBound], so callers that don't need an inclusive end can keep using
/// `Bound(v)`.
/// {@endtemplate}
abstract interface class Bound<T extends Comparable<Object>>
    implements Comparable<Object> {
  /// {@macro bound}
  factory Bound(T value) => ExclusiveBound<T>(value);

  /// The boundary value.
  T get value;

  /// Whether this bound is reachable from [other] along [direction] (`+1`
  /// ascending, `-1` descending), comparing the raw [value]s.
  ///
  /// Returns `true` when [other]'s [value] precedes or equals this bound's
  /// [value] in the iteration [direction]. Inclusivity is intentionally
  /// ignored: an empty range (equal values) is always reachable, regardless
  /// of whether the bounds are [ExclusiveBound] or [InclusiveBound].
  bool isReachableFrom(Bound<T> other, int direction);
}

/// Whether [value] precedes or equals [other] in [direction] (`+1` ascending,
/// `-1` descending).
bool _reachable<T extends Comparable<Object>>(
  T value,
  T other,
  int direction,
) {
  final comparison = value.compareTo(other);
  return direction > 0 ? comparison >= 0 : comparison <= 0;
}

/// Resolves [other] to a [T] point value for comparison.
///
/// Accepts either a [Bound<T>] (whose [Bound.value] is used) or a bare [T].
/// Throws a [TypeError] if [other] is neither.
T _unwrap<T extends Comparable<Object>>(Object other) {
  if (other is Bound<T>) return other.value;
  return other as T;
}

/// {@template exclusive_bound}
/// A [Bound] whose [value] is excluded from the range.
///
/// [compareTo] shifts equality to `-1`, so a point equal to [value] is
/// reported as *before* the bound instead of *at* it. The excluded point is
/// therefore treated as part of the range interior, and only a point strictly
/// past [value] is reported as past the bound.
/// {@endtemplate}
class ExclusiveBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro exclusive_bound}
  const ExclusiveBound(this.value);

  @override
  final T value;

  @override
  int compareTo(Object other) {
    final comparison = value.compareTo(_unwrap<T>(other));
    return comparison == 0 ? -1 : comparison;
  }

  @override
  bool isReachableFrom(Bound<T> other, int direction) =>
      _reachable(value, other.value, direction);

  @override
  String toString() => '$value)';
}

/// {@template inclusive_bound}
/// A [Bound] whose [value] is included in the range.
///
/// [compareTo] returns the plain [Comparable] ordering against [value], so a
/// point equal to [value] is reported as *at* the bound (zero) rather than
/// past it.
/// {@endtemplate}
class InclusiveBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro inclusive_bound}
  const InclusiveBound(this.value);

  @override
  final T value;

  @override
  int compareTo(Object other) => value.compareTo(_unwrap<T>(other));

  @override
  bool isReachableFrom(Bound<T> other, int direction) =>
      _reachable(value, other.value, direction);

  @override
  String toString() => '$value]';
}

/// {@template start_bound}
/// A [Bound] that marks the start (first element) of a range.
///
/// The start of a range is always inclusive, so [compareTo] reports a point
/// equal to [value] as *at* the bound (`0`) rather than before it. It wraps
/// another [Bound] and delegates its [value] and [isReachableFrom] to that
/// bound.
/// {@endtemplate}
class StartBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro start_bound}
  const StartBound(this._bound);

  /// The underlying bound whose [value] is used.
  final Bound<T> _bound;

  @override
  T get value => _bound.value;

  @override
  int compareTo(Object other) {
    final comparison = value.compareTo(_unwrap<T>(other));
    return comparison == 0 ? 0 : comparison;
  }

  @override
  bool isReachableFrom(Bound<T> other, int direction) =>
      _bound.isReachableFrom(other, direction);

  @override
  String toString() => '[$value';
}

/// {@template end_bound}
/// A [Bound] that marks the end (last element) of a range.
///
/// It wraps another [Bound] and delegates [compareTo] to it, preserving the
/// wrapped bound's inclusivity semantics. This lets [Range] construction use
/// the same [ExclusiveBound] / [InclusiveBound] choice while making the
/// bound's role explicit.
/// {@endtemplate}
class EndBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro end_bound}
  const EndBound(this._bound);

  /// The underlying bound whose [value] and inclusivity are used.
  final Bound<T> _bound;

  @override
  T get value => _bound.value;

  @override
  int compareTo(Object other) => _bound.compareTo(other);

  @override
  bool isReachableFrom(Bound<T> other, int direction) =>
      _bound.isReachableFrom(other, direction);

  @override
  String toString() => _bound.toString();
}
