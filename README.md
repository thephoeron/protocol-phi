# PROTOCOL-PHI

Generic interface for defining virtual quantum systems in Common Lisp. Part of
the [OPEN-BLACKFIRE][] project.

[OPEN-BLACKFIRE]: https://github.com/thephoeron/open-blackfire/

PROTOCOL-PHI is a gate-model, qubit-based interface. It defines generic
functions for the quantum functors, gates and measurements, and the classes an
implementation specializes them on. Its only methods are the ones that pass
an alternate gate name's arguments on to the main name: a back end supplies
the methods for its own classes.

## Documentation

PROTOCOL-PHI's generic interface is the spec you follow to define your own
custom quantum systems with OPEN-BLACKFIRE, so your own code uses both
packages: your system depends on `open-blackfire` and `protocol-phi`, and
your package uses `protocol-phi`. The [API documentation](docs/README.md)
in `docs/` has an entry with an example for every exported symbol, and
gives each gate's qubits, parameters and standard definition with its
source.

## Overview

- **Classes.** `blackfire-class` is the metaclass. `blackfire-object` and its
  subclasses `quantum-object`, `quantum-state`, `quantum-state-space`,
  `quantum-operator`, `quantum-operation` and `quantum-system` are defined with
  it. A class that inherits from one of them must name `blackfire-class` as its
  metaclass too, or the class definition signals an error.
- **Quantum functors.** `adjoint`, `controlled`, `hermitian`, `quantum-chaotic`,
  `doubled`, `double-controlled` and `controlled-adjoint` each take a quantum
  function and any further arguments.
- **Gates and measurements.** Each takes a quantum system first: for example
  `(hadamard system qubit)` and `(cnot system qubit[0] qubit[1])`. Most gates
  also have a second name that takes exactly the same arguments, such as `h`
  for `hadamard` and `controlled-not` for `cnot`. The two names are separate
  generic functions, and the alternate name has a method on `quantum-system`
  that passes its arguments on to the main name, so an implementation needs
  methods on the main names only.

An implementation looks like this:

```lisp
(defclass my-simulator (phi:quantum-system) ()
  (:metaclass phi:blackfire-class))

(defmethod phi:hadamard ((system my-simulator) qubit)
  ...)

(phi:h (make-instance 'my-simulator) 0)   ; calls the HADAMARD method above
```

An implementation can still define its own method on an alternate name for
its class; that method is more specific than the pass-on, so it runs instead.

Calling a gate that no method covers signals an error.

## Installation

PROTOCOL-PHI depends only on [closer-mop][]. Clone it into
`~/quicklisp/local-projects/`, or use it from [Ultralisp][], then:

```lisp
(ql:quickload "protocol-phi")
```

[closer-mop]: https://github.com/pcostanza/closer-mop
[Ultralisp]: https://ultralisp.org/

## Running the Tests

The tests use [cl-falsify][], which is not in Quicklisp yet: clone it into
`~/quicklisp/local-projects/` first. Then:

```lisp
(ql:quickload "protocol-phi/test")
(asdf:test-system "protocol-phi")
```

The known-answer tests compare the package, the generic functions' lambda
lists and docstrings, and the classes' metaclass, superclasses and slots with
the published API. The property tests define a recording implementation, one
method on every generic function, and check over drawn calls that each method
receives exactly the arguments it was given; they also define drawn chains of
subclasses. The hardening tests check that a call no method covers, or a call
with the wrong number of arguments, signals an error. The docs tests check
that every exported symbol has an entry with an example in `docs/`. Each
test states a prediction that could be false and records its seed, so any
failure can be replayed. A pass means the predictions survived the trials run: they are
corroborated, not proven.

Three tools live in `t/tools/`: `coverage.lisp` (coverage with sb-cover,
report in `./coverage/`), `deliberate-breaks.lisp` (breaks the library on
purpose, in a fresh SBCL for each break, to show that the tests notice) and
`check-doc-examples.lisp` (runs a docs page's examples in a fresh SBCL and
compares the values shown).

[cl-falsify]: https://github.com/thephoeron/cl-falsify

## Platform Support

CI runs the test suite on GitHub Actions for every push and pull request that
changes Lisp code, a system definition or the CI itself, on Ubuntu 24.04
(x86-64), with each Lisp installed from its most recent binary release:

| Implementation | Version | Result |
|----------------|---------|--------|
| SBCL | 2.6.11 (sbcl.org binary release) | passes: 20 tests, 765 trials |
| Clozure CL | 1.14 (binary release) | passes: 20 tests, 765 trials |
| ECL | 21.2.1 (Ubuntu's package; ECL publishes no Linux binaries) | passes: 20 tests, 765 trials |
| ABCL | 1.9.2 (abcl.org binary release, on OpenJDK 17.0.21.1) | passes: 20 tests, 765 trials |
| Clasp | 3.0.1-432-g90f0ff882 (the developers' nightly Ubuntu 24.04 package) | passes: 20 tests, 765 trials |
| CLISP | 2.49.93+ (Ubuntu's package 1:2.49.20210628.gitde01f0f-3.1build3) | passes: 20 tests, 765 trials |
| CMUCL | 21f (common-lisp.net binary release) | passes: 20 tests, 765 trials |

Only SBCL's result decides whether a CI run passes; each of the others shows
its own pass or fail. GCL is not tested, because Quicklisp does not support it.

Two implementations differ from the rest, and the suite records it:
ABCL 1.9.2 never calls `VALIDATE-SUPERCLASS`, so it accepts a `STANDARD-CLASS`
subclass of a protocol class that the others refuse (issue 3), and CLISP's
`APPLY` drops extra arguments to a function with six or more required
parameters instead of signalling (issue 4).

Results are from the CI run on 2026-12-17.

## About this release

Release 2.0.0 was prepared by Claude (Anthropic's AI model): it reviewed the
code, fixed the bugs listed in the [changelog](CHANGELOG.md), and wrote the
cl-falsify suite, the CI, this README and the API documentation in
`docs/`. It was orchestrated by "the Phoeron" Colin J.E. Lupton, who wrote
PROTOCOL-PHI and maintains it.

## License

Copyright &copy; 2022--2026, "the Phoeron" Colin J.E. Lupton

Released under the MIT License. See [LICENSE](./LICENSE) for more information.
