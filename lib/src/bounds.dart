/// {@template bound}
/// A single [Comparable] bound point of a range.
///
/// A [Bound] holds a [value] and, through [compare], expresses whether a
/// given point lies before, at, or after the bound along an iteration
/// [direction] (`+1` ascending, `-1` descending). The two concrete
/// implementations are [ExclusiveBound] (the point equal to [value] is *at*
/// the bound, excluded from the range) and [InclusiveBound] (that point is
/// just *inside* the bound, included in the range).
///
/// Encoding inclusivity in [compare] lets callers express both cases with a
/// single comparison instead of branching on a boolean. The [Bound]
/// constructor returns an [ExclusiveBound], so callers that don't need an
/// inclusive end can keep using `Bound(v)`.
/// {@endtemplate}
abstract interface class Bound<T extends Comparable<Object>> {
  /// {@macro bound}
  factory Bound(T value) = ExclusiveBound<T>;

  /// The boundary value.
  T get value;

  /// Compares [other] against this bound along [direction] (`+1` ascending,
  /// `-1` descending), returning a [Comparable]-style int: negative when
  /// [other] lies before the bound, zero when at it, positive when after.
  ///
  /// [ExclusiveBound] returns the plain `other.compareTo(value)`, so a point
  /// equal to [value] is reported as *at* the bound. [InclusiveBound] overrides
  /// this so that such a point is reported as just inside the bound (toward
  /// the range start, i.e. `-direction`) instead.
  int compare(T other, int direction);
}

/// {@template exclusive_bound}
/// A [Bound] whose [value] is excluded from the range.
///
/// [compare] returns the plain [Comparable] ordering against [value], so a
/// point equal to [value] is reported as *at* the bound (and therefore past
/// it, for an upper bound in the iteration direction).
/// {@endtemplate}
class ExclusiveBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro exclusive_bound}
  const ExclusiveBound(this.value);

  @override
  final T value;

  @override
  int compare(T other, int direction) => other.compareTo(value);

  @override
  String toString() => '$value)';
}

/// {@template inclusive_bound}
/// A [Bound] whose [value] is included in the range.
///
/// [compare] is overridden so that a point equal to [value] is treated as
/// lying just inside the bound (toward the range start) rather than at it.
/// {@endtemplate}
class InclusiveBound<T extends Comparable<Object>> implements Bound<T> {
  /// {@macro inclusive_bound}
  const InclusiveBound(this.value);

  @override
  final T value;

  @override
  int compare(T other, int direction) {
    final comparison = other.compareTo(value);
    return comparison == 0 ? -direction : comparison;
  }

  @override
  String toString() => '$value]';
}
