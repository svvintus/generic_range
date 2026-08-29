# Range

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![Powered by Mason](https://img.shields.io/endpoint?url=https%3A%2F%2Ftinyurl.com%2Fmason-badge)](https://github.com/felangel/mason)
[![License: MIT][license_badge]][license_link]

A Dart range implementation supporting `int`, `double`, `Duration`, and single-character `String` sequences with configurable step, inclusive or exclusive end bounds, and descending ranges.

## Features

- **Typed ranges** — built-in factories for `int`, `double`, `Duration`, and single-character `String` sequences.
- **Inclusive or exclusive ends** — pass `inclusive: true` to include the end value: `[start, end]`. Defaults to half-open `[start, end)`.
- **Explicit bound objects** — ranges are built from composable `Bound` types:
  - `Bound(value)` → an `ExclusiveBound` (half-open end, the default).
  - `InclusiveBound(value)` → an end that includes its value.
  - `StartBound(bound)` → marks the range start; the start is always inclusive.
  - `EndBound(bound)` → marks the range end, preserving the wrapped bound's inclusivity.
- **Inclusivity encoded in comparison** — bounds implement `Comparable`, and inclusive vs. exclusive behavior is decided by `compareTo` alone: `0` means the point is at the bound (included), `-1` means the excluded edge. Callers never branch on an `isInclusive` flag.
- **Custom step & descending** — positive steps ascend, negative steps descend. Step must not be zero.
- **Iterable API** — `Range` mixes in `Iterable<T>`, so `toList`, `map`, `where`, `for-in`, `contains`, and friends work out of the box.
- **Fluent syntax** — `1.to(4)`, `'a'.to('f')`, `0.0.to(2.0)`, or `Duration(seconds: 1).to(Duration(seconds: 4))`.
- **Validation** — constructors assert that `end` is reachable from `start` given the sign of `step`.

## Installation 💻

**❗ In order to start using Range you must have the [Dart SDK][dart_install_link] installed on your machine.**

Install via `dart pub add`:

```sh
dart pub add range_generic
```

## Usage

Import the package:

```dart
import 'package:range_generic/range_generic.dart';
```

### Int ranges

```dart
// [2, 3, 4, 5]
for (final i in Range.ints(2, 6)) {
  print(i);
}

// With a custom step: [0, 2, 4, 6, 8]
Range.ints(0, 10, step: 2).toList();

// Descending: [6, 5, 4, 3]
Range.ints(6, 2, step: -1).toList();

// Inclusive end: [2, 3, 4, 5, 6]
Range.ints(2, 6, inclusive: true).toList();

// Inclusive descending: [6, 5, 4, 3, 2]
Range.ints(6, 2, step: -1, inclusive: true).toList();

// Empty range: []
Range.ints(5, 5).toList();
```

### Double ranges

```dart
// [0.0, 0.5, 1.0, 1.5]
Range.doubles(0, 2, step: 0.5).toList();

// Inclusive end: [0.0, 0.5, 1.0, 1.5, 2.0]
Range.doubles(0, 2, step: 0.5, inclusive: true).toList();
```

### Duration ranges

```dart
// [0s, 1s, 2s, 3s]
Range.durations(Duration.zero, Duration(seconds: 4)).toList();

// With a custom step: [0s, 2s, 4s]
Range.durations(
  Duration.zero,
  Duration(seconds: 6),
  step: Duration(seconds: 2),
).toList();
```

### Char ranges

```dart
// ['a', 'b', 'c', 'd', 'e']
Range.chars('a', 'f').toList();

// With a custom step: ['a', 'c', 'e', 'g', 'i']
Range.chars('a', 'k', step: 2).toList();

// Descending: ['f', 'e', 'd', 'c', 'b']
Range.chars('f', 'a', step: -1).toList();

// Inclusive end: ['a', 'b', 'c', 'd', 'e', 'f']
Range.chars('a', 'f', inclusive: true).toList();
```

### Fluent `to` syntax

```dart
1.to(4);                      // [1, 2, 3]
0.0.to(2.0);                  // [0.0, 1.0]
'a'.to('f');                  // [a, b, c, d, e]
Duration(seconds: 1)
  .to(Duration(seconds: 4));  // [1s, 2s, 3s]
```

### Direct iterator use with StartBound and EndBound

Iterators such as `IntRangeIterator` take a `StartBound` and an `EndBound`, each wrapping the inclusivity choice (`Bound(v)` for exclusive, `InclusiveBound(v)` for inclusive):

```dart
// Exclusive end: prints 0, 1, 2
final range = IntRangeIterator(
  StartBound(Bound(0)),
  EndBound(Bound(3)),
);
while (range.moveNext()) {
  print(range.current);
}

// Inclusive end: prints 0, 1, 2, 3
final inclusive = IntRangeIterator(
  StartBound(Bound(0)),
  EndBound(InclusiveBound(3)),
);
while (inclusive.moveNext()) {
  print(inclusive.current);
}
```

Each iterator is single-use; create a new instance to traverse the range again.

## Architecture

- `Bound<T>` — abstract `Comparable` interface encoding whether a point lies before, at, or past a bound, with inclusivity expressed through the comparison result.
- `ExclusiveBound<T>` / `InclusiveBound<T>` — concrete bounds; `Bound(v)` is shorthand for `ExclusiveBound(v)`.
- `StartBound<T>` / `EndBound<T>` — role markers that wrap a `Bound` so the range's start and end are explicit in the type system. The start is always inclusive; the end keeps the wrapped bound's inclusivity.
- `RangeIterator<T>` — abstract base combining `Iterator<T>` with the `StartBound`/`EndBound` pair and a `num step`. Shared validation lives in the `RangeIterator.checked` constructor.
- `IntRangeIterator`, `DoubleRangeIterator`, `CharRangeIterator`, `DurationRangeIterator` — concrete iterators over their respective value types.
- `Range<T, E>` — an `Iterable<T>` wrapper delegating iteration to a `RangeIterator`, with `Range.ints`, `Range.doubles`, `Range.chars`, and `Range.durations` static factories.
- `range_extension.dart` — `start.to(end)` convenience extensions for each supported type.

---

## Continuous Integration 🤖

Range comes with a built-in [GitHub Actions workflow][github_actions_link] powered by [Very Good Workflows][very_good_workflows_link] but you can also add your preferred CI/CD solution.

Out of the box, on each pull request and push, the CI `formats`, `lints`, and `tests` the code. This ensures the code remains consistent and behaves correctly as you add functionality or make changes. The project uses [Very Good Analysis][very_good_analysis_link] for a strict set of analysis options used by our team. Code coverage is enforced using the [Very Good Workflows][very_good_coverage_link].

---

## Running Tests 🧪

To run all unit tests:

```sh
dart pub global activate coverage 1.15.0
dart test --coverage=coverage
dart pub global run coverage:format_coverage --lcov --in=coverage --out=coverage/lcov.info
```

To view the generated coverage report you can use [lcov](https://github.com/linux-test-project/lcov).

```sh
# Generate Coverage Report
genhtml coverage/lcov.info -o coverage/

# Open Coverage Report
open coverage/index.html
```

[dart_install_link]: https://dart.dev/get-dart
[github_actions_link]: https://docs.github.com/en/actions/learn-github-actions
[license_badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license_link]: https://opensource.org/licenses/MIT
[logo_black]: https://raw.githubusercontent.com/VGVentures/very_good_brand/main/styles/README/vgv_logo_black.png#gh-light-mode-only
[logo_white]: https://raw.githubusercontent.com/VGVentures/very_good_brand/main/styles/README/vgv_logo_white.png#gh-dark-mode-only
[mason_link]: https://github.com/felangel/mason
[very_good_analysis_badge]: https://img.shields.io/badge/style-very_good_analysis-B22C89.svg
[very_good_analysis_link]: https://pub.dev/packages/very_good_analysis
[very_good_coverage_link]: https://github.com/marketplace/actions/very-good-coverage
[very_good_ventures_link]: https://verygood.ventures
[very_good_ventures_link_light]: https://verygood.ventures#gh-light-mode-only
[very_good_ventures_link_dark]: https://verygood.ventures#gh-dark-mode-only
[very_good_workflows_link]: https://github.com/VeryGoodOpenSource/very_good_workflows
