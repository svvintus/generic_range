import 'package:range_generic/src/iterators/char_range_iterator.dart';
import 'package:range_generic/src/iterators/double_range_iterator.dart';
import 'package:range_generic/src/iterators/duration_range_iterator.dart';
import 'package:range_generic/src/iterators/int_range_iterator.dart';
import 'package:range_generic/src/range.dart';

/// {@template range_extension}
/// Convenience extensions for creating [Range]s directly from a start value
/// via the `to` method, e.g. `1.to(3)`, `'a'.to('f')`, or
/// `Duration.seconds(1).to(Duration.seconds(3))`.
/// {@endtemplate}

/// Extension on [int] enabling `start.to(end)` syntax for [Range.ints].
extension IntRangeExtension on int {
  /// Creates an exclusive [Range] from this value to [end] (exclusive) with
  /// the default step of `1`.
  ///
  /// Example:
  /// ```dart
  /// 1.to(4); // [1, 2, 3]
  /// ```
  Range<int, IntRangeIterator> to(int end) => Range.ints(this, end);
}

/// Extension on [double] enabling `start.to(end)` syntax for [Range.doubles].
extension DoubleRangeExtension on double {
  /// Creates an exclusive [Range] from this value to [end] (exclusive) with
  /// the default step of `1`.
  ///
  /// Example:
  /// ```dart
  /// 0.0.to(2.0); // [0.0, 1.0]
  /// ```
  Range<double, DoubleRangeIterator> to(double end) => Range.doubles(this, end);
}

/// Extension on [String] enabling `start.to(end)` syntax for [Range.chars].
///
/// Both [this] and [end] must be single-character strings.
extension CharRangeExtension on String {
  /// Creates an exclusive [Range] from this character to [end] (exclusive)
  /// with the default step of `1` code unit.
  ///
  /// Example:
  /// ```dart
  /// 'a'.to('f'); // [a, b, c, d, e]
  /// ```
  Range<String, CharRangeIterator> to(String end) => Range.chars(this, end);
}

/// Extension on [Duration] enabling `start.to(end)` syntax for
/// [Range.durations].
extension DurationRangeExtension on Duration {
  /// Creates an exclusive [Range] from this [Duration] to [end] (exclusive)
  /// with the default step of `1 second`.
  ///
  /// Example:
  /// ```dart
  /// Duration(seconds: 1).to(Duration(seconds: 4)); // [1s, 2s, 3s]
  /// ```
  Range<Duration, DurationRangeIterator> to(Duration end) =>
      Range.durations(this, end);
}
