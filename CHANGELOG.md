# Changelog

All notable changes to PROTOCOL-PHI are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [2.0.0] - 2026-12-17

### Changed (breaking)

- `fredkin` and `cswap` take the three qubits of the Fredkin
  (controlled-SWAP) gate, `(quantum-system qubit[0] qubit[1] qubit[2])`,
  as `toffoli` does. In 1.0.0 they took one qubit.
- Each alternate gate name takes exactly its main name's lambda list,
  parameter names included. In 1.0.0 most took one `quantum-register` in
  place of the main name's qubits, so `controlled-not`, `cphase`,
  `square-root-of-swap`, `cx`, `cy`, `cz`, `ch`, `deutsch` and `barenco`
  took fewer arguments than `cnot`, `controlled-phase`, `sqrt-swap`,
  `controlled-pauli-x`, `controlled-pauli-y`, `controlled-pauli-z`,
  `controlled-hadamard`, `d-theta` and `b[3]`. `unitary`, `x`,
  `quantum-not`, `y`, `z`, `srn`, `h`, `t-gate`, `adjoint-pi/8`, `tdg`,
  `s-gate`, `s-dagger` and `adjoint-pi/4` kept their argument count and
  renamed the parameter to `qubit`.
- Every other gate's qubits and parameters were checked against published
  definitions and are unchanged (see the pull request for the sources).

Methods written for the 1.0.0 lambda lists of these generic functions no
longer have congruent lambda lists, so this is a major release.

### Added

- Each of the 26 alternate gate names has a method on `quantum-system`
  that calls its main gate with the same arguments, so an implementation
  needs methods on the main names only. A method an implementation defines
  on an alternate name for its own subclass of `quantum-system` is more
  specific, so it runs instead.
- `square-root-of-swap` is exported. Version 1.0.0 defined it as the
  alternate name of `sqrt-swap`, but left it out of the export list. None
  of OPEN-BLACKFIRE's dependencies exports a symbol of that name, so
  packages that use PROTOCOL-PHI alongside them gain no conflict.
- A test suite, `protocol-phi/test`, written with
  [cl-falsify](https://github.com/thephoeron/cl-falsify): 20 tests that
  check the interface against the published API, check that an
  implementation written against it receives its calls unchanged, and
  check that the API documentation covers every exported symbol. Run it
  with `(asdf:test-system "protocol-phi")`.
- `t/tools/coverage.lisp` (sb-cover report),
  `t/tools/deliberate-breaks.lisp` (breaks the library on purpose to show
  that the tests notice) and `t/tools/check-doc-examples.lisp` (runs a
  docs page's examples and compares the values shown).
- API documentation in `docs/`, in the style of cl-falsify's: an entry
  for every exported symbol with its kind, syntax, what it stands for (for
  a gate, its qubits, parameters and standard definition with a source),
  what it signals, and an example whose values were checked on SBCL. It
  opens by saying that PROTOCOL-PHI's generic interface is the spec for
  custom quantum systems built with OPEN-BLACKFIRE, so user code uses both
  packages.
- A project logo for the documentation site,
  `docs/assets/images/protocol-phi-logo.svg`, with a 192 px PNG that the
  site shows.
- Continuous integration on GitHub Actions, on seven Common Lisp
  implementations (see the README).

### Changed

- The documentation site in `docs/` uses the Minimal theme for GitHub
  Pages, pinned to its latest release, v0.2.0, in place of the Hacker
  theme.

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

No class changed, and every main gate still has no methods.

## [1.0.0] - 2022-03-25

First release.
