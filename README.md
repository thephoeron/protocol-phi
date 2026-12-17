# PROTOCOL-PHI

Generic interface for defining virtual quantum systems in Common Lisp. Part of
the [OPEN-BLACKFIRE][] project.

[OPEN-BLACKFIRE]: https://github.com/thephoeron/open-blackfire/

PROTOCOL-PHI is a gate-model, qubit-based interface. It defines generic
functions for the quantum functors, gates and measurements, and the classes an
implementation specializes them on, and no methods: a back end supplies the
methods for its own classes.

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
  also have a second name that takes a quantum register instead of qubits, such
  as `h` for `hadamard` and `controlled-not` for `cnot`. The two names are
  separate generic functions, so an implementation defines a method on each
  name it supports.

An implementation looks like this:

```lisp
(defclass my-simulator (phi:quantum-system) ()
  (:metaclass phi:blackfire-class))

(defmethod phi:hadamard ((system my-simulator) qubit)
  ...)
```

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
with the wrong number of arguments, signals an error. Each test states a
prediction that could be false and records its seed, so any failure can be
replayed. A pass means the predictions survived the trials run: they are
corroborated, not proven.

Two tools live in `t/tools/`: `coverage.lisp` (coverage with sb-cover, report
in `./coverage/`) and `deliberate-breaks.lisp` (breaks the library on purpose,
in a fresh SBCL for each break, to show that the tests notice).

[cl-falsify]: https://github.com/thephoeron/cl-falsify

## Platform Support

CI_TABLE_PLACEHOLDER

## About this release

Release 1.1.0 was prepared by Claude (Anthropic's AI model): it reviewed the
code, fixed the bugs listed in the [changelog](CHANGELOG.md), and wrote the
cl-falsify suite, the CI and this README. It was orchestrated by "the
Phoeron" Colin J.E. Lupton, who wrote PROTOCOL-PHI and maintains it.

## License

Copyright &copy; 2022--2026, "the Phoeron" Colin J.E. Lupton

Released under the MIT License. See [LICENSE](./LICENSE) for more information.
