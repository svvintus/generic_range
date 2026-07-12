# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [0.1.0+1] - 2026-07-12

### Added

- `RangeIterator<T extends Comparable<Object>>` abstract base class that
  combines `Iterator` iteration semantics with `Comparable` ordering.
  - `start`, `end`, `step`, and `inclusive` accessors.
  - Centralized `moveNext` and `current` machinery in the base class.
  - `@protected` `advance(T? current)` extension point for subclasses.
  - `RangeIterator.checked` validating constructor asserting that `step` is
    not zero and that `end` is reachable from `start` given the sign of `step`.
  - Private `_isDone(T value)` check honoring `inclusive` and the sign of
    `step`.
- `IntRangeIterator` over a contiguous sequence of `int` values.
- `CharRangeIterator` over single-character `String` values, advancing on
  UTF-16 code units.
- `Range<T, E>` `Iterable`-mixing wrapper exposing the range as an
  `Iterable<T>` with `iterator` delegating to the wrapped `RangeIterator`.
  - `Range.ints(start, end, {step, inclusive})` static factory.
  - `Range.chars(start, end, {step, inclusive})` static factory.
- Half-open `[start, end)` interval by default, with opt-in `inclusive: true`
  to include `end`.
- Ascending (positive `step`) and descending (negative `step`) iteration.
- `toString` rendering in half-open notation, e.g. `[2..6)`, `[6..2:-1)`,
  `[a..f)`, `[f..a:-1)`.
- Full unit test suite covering construction, iteration, step behavior,
  `inclusive` semantics, iterator contract, and `toString` for
  `IntRangeIterator`, `CharRangeIterator`, and `Range`.
- `package:meta` as a direct dependency for the `@protected` annotation.

[0.1.0]: https://github.com/svvintus/generic_range/releases/tag/v0.1.0
