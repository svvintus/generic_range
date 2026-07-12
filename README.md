# Range

[![style: very good analysis][very_good_analysis_badge]][very_good_analysis_link]
[![Powered by Mason](https://img.shields.io/endpoint?url=https%3A%2F%2Ftinyurl.com%2Fmason-badge)](https://github.com/felangel/mason)
[![License: MIT][license_badge]][license_link]

A Dart range implementation supporting `int` and single-character `String` sequences with configurable step, including descending ranges.

## Features

- **Int ranges** — half-open `[start, end)` sequences of `int` values with an optional `step`.
- **Char ranges** — half-open `[start, end)` sequences of single-character `String` values, advancing by code units.
- **Custom step** — positive steps ascend, negative steps descend. Step must not be zero.
- **Iterable API** — `Range` mixes in `Iterable<T>`, so `toList`, `map`, `where`, `for-in`, `contains`, and friends work out of the box.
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

// Empty range: []
Range.ints(5, 5).toList();
```

### Char ranges

```dart
// ['a', 'b', 'c', 'd', 'e']
Range.chars('a', 'f').toList();

// With a custom step: ['a', 'c', 'e', 'g', 'i']
Range.chars('a', 'k', step: 2).toList();

// Descending: ['f', 'e', 'd', 'c', 'b']
Range.chars('f', 'a', step: -1).toList();
```

### Direct iterator use

`IntRangeIterator` and `CharRangeIterator` implement `Iterator<T>` and can be consumed directly:

```dart
final range = IntRangeIterator(0, 3);
while (range.moveNext()) {
  print(range.current); // 0, 1, 2
}
```

Each iterator is single-use; create a new instance to traverse the range again.

## Architecture

- `RangeIterator<T>` — abstract base combining `Iterator<T>` with `Comparable` bounds and a `num step`. Provides shared validation via the `RangeIterator.checked` constructor.
- `IntRangeIterator` — `RangeIterator<int>` over a contiguous `[start, end)` interval.
- `CharRangeIterator` — `RangeIterator<String>` over single-character values, advancing by UTF-16 code units.
- `Range<T, E>` — an `Iterable<T>` wrapper that delegates iteration to a `RangeIterator`, with `Range.ints` and `Range.chars` static factories.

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
