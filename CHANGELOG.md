# Changelog

All notable changes to PROTOCOL-PHI are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [1.1.0] - 2026-12-17

### Added

- `square-root-of-swap` is exported. Version 1.0.0 defined it as the
  register form of `sqrt-swap`, like every other alternate gate name, but
  left it out of the export list. It is a new public name, so this is a minor
  release. None of OPEN-BLACKFIRE's dependencies exports a symbol of that
  name, so packages that use PROTOCOL-PHI alongside them gain no conflict.
- A test suite, `protocol-phi/test`, written with
  [cl-falsify](https://github.com/thephoeron/cl-falsify): 15 tests that
  check the interface against the published API and check that an
  implementation written against it receives its calls unchanged. Run it
  with `(asdf:test-system "protocol-phi")`.
- `t/tools/coverage.lisp` (sb-cover report) and
  `t/tools/deliberate-breaks.lisp` (breaks the library on purpose to show
  that the tests notice).
- Continuous integration on GitHub Actions, on seven Common Lisp
  implementations (see the README).

### Fixed

- The `VERSION` file held `1.0.0` without quotes, which reads as a symbol,
  so ASDF warned that the version specifier was invalid and gave the system
  no version. It now holds a string.
- Docstrings that write TeX lost their backslashes, because a backslash
  escapes the next character in a Lisp string: `rotation`'s read
  `R_{phi}`, and `pi/8`, `t-dagger`, `pi/4`, `sdg` and `d-theta` likewise.
  The backslashes are now doubled, so `(documentation 'phi:rotation
  'function)` contains `R_{\phi}`.
- A doubled full stop in `pauli-x`'s docstring.
- The licence comment at the top of each source file pointed to
  `open-blackfire/LICENSE`; it now points to `protocol-phi/LICENSE`.

No generic function, lambda list or class changed.

## [1.0.0] - 2022-03-25

First release.
