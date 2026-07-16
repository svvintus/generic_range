/// {@template bound}
/// A single [Comparable] bound point of a range.
///
/// Holds a [value] and whether that value is included in the range. The base
/// [Bound] is exclusive by default; [InclusiveBound] marks [value] as
/// included.
/// {@endtemplate}
class Bound<T extends Comparable<Object>> {
  /// {@macro bound}
  const Bound(this.value);

  /// The boundary value.
  final T value;

  /// Whether [value] is included in the range. Overridden by
  /// [InclusiveBound] to return `true`.
  bool get isInclusive => false;

  @override
  String toString() => '$value)';
}

/// {@template inclusive_bound}
/// A [Bound] whose [value] is included in the range.
/// {@endtemplate}
class InclusiveBound<T extends Comparable<Object>> extends Bound<T> {
  /// {@macro inclusive_bound}
  const InclusiveBound(super.value);

  @override
  bool get isInclusive => true;

  @override
  String toString() => '$value]';
}
