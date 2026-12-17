# PROTOCOL-PHI API documentation

**PROTOCOL-PHI is a specification to follow.** Its generic interface is
the spec you follow to define your own custom quantum systems with
[OPEN-BLACKFIRE][], so your own code uses both packages: your system
depends on `open-blackfire` and `protocol-phi`, and your package uses
`protocol-phi`, defines a subclass of `quantum-system` and gives it methods
on the gates and measurements it supports. OPEN-BLACKFIRE's own IBM Quantum
back end is written the same way: its package uses `c2cl` and
`protocol-phi`, and the `open-blackfire` system depends on `protocol-phi`.

[OPEN-BLACKFIRE]: https://thephoeron.github.io/open-blackfire/

PROTOCOL-PHI defines the classes and the generic functions for the quantum
functors, gates and measurements, and no methods, except one on each
alternate gate name that passes its arguments on to the main name. A
custom quantum system starts like this:

```lisp
(asdf:defsystem "my-qpu"
  :depends-on ("open-blackfire" "protocol-phi")
  :components ((:file "my-qpu")))

(defpackage #:my-qpu
  (:use #:c2cl #:protocol-phi))
(in-package #:my-qpu)

(defclass my-qpu (quantum-system)
  ()
  (:metaclass blackfire-class))

(defmethod hadamard ((system my-qpu) qubit)
  ;; Apply a Hadamard gate to QUBIT on your hardware or simulator.
  (list 'hadamard qubit))

(h (make-instance 'my-qpu) 0)
=> (HADAMARD 0)
```

`h` is the alternate name of `hadamard`, so the call reaches the method on
`hadamard`. OPEN-BLACKFIRE's `blackfire` package exports nothing yet, so
the examples on these pages load PROTOCOL-PHI alone.

Every exported symbol of the `protocol-phi` package (nickname `phi`) has
an entry on one of these pages. Each entry gives:

- its **kind** (class or generic function);
- its **syntax**: lambda list, or superclasses and slots;
- what it stands for: for a gate, its qubits, its parameters in the order
  of the lambda list, and its standard definition with a source;
- the **conditions it signals**;
- an **example**, run against the library.

A self-test checks that every exported symbol has an entry with an
example. Each page's examples run in order in a fresh image with
PROTOCOL-PHI loaded, and the values (`=>`) shown are what they gave on
SBCL 2.6.11.

| Page | Covers |
|---|---|
| [Classes](classes.md) | The metaclass `blackfire-class` and the classes a custom quantum system builds on, ending with `quantum-system` |
| [Quantum functors](functors.md) | `adjoint`, `controlled` and the other higher-order functions over quantum operators |
| [One-qubit gates](one-qubit-gates.md) | The general unitary `U`, the Pauli gates, Hadamard, the parameterized unitaries and rotations, the phase gates T and S and their adjoints |
| [Multi-qubit gates](multi-qubit-gates.md) | CNOT, controlled phase, SWAP and √SWAP, the controlled Pauli and Hadamard gates, Toffoli, Fredkin, Ising, and the universal gates of Deutsch and Barenco |
| [Measurement](measurement.md) | Measurement and non-demolition measurement |

Conventions used on every page:

- Symbols are written without a package prefix. Examples run in the
  package `my-qpu`, which uses `c2cl` and `protocol-phi`, as above.
- The methods in the examples only record the call, so that each example
  shows which method ran and what it received. A real quantum system's
  methods apply the gate.
- Your package can't define its own function or macro named by a symbol
  that `protocol-phi` exports, such as `x`, `h`, `m` or `id`, because that
  symbol names PROTOCOL-PHI's generic function. Binding one as a lexical
  variable is fine.
- "Signals" lists what PROTOCOL-PHI signals itself, which is nothing. A
  call that no method covers signals an error through
  `no-applicable-method`, and a call with the wrong number of arguments
  signals a `program-error` in safe code, as the standard specifies.
  CLISP 2.49.93+ doesn't signal for extra arguments to a generic function
  with six or more required parameters (issue 4); the entries for those
  gates say so.
- A gate's qubits come first, then its parameters. Where the lambda list
  doesn't say which qubit is the control, the entry says so, and the
  implementation decides.
- Where no standard gate matches an entry, the entry describes the
  interface only, and says so.
- An alternate gate name is a `###` entry under its main gate. It is a
  separate generic function with exactly its main gate's lambda list, and
  its method on `quantum-system` calls the main gate with the same
  arguments. A method you define on the alternate name for your own class
  is more specific, so it runs instead.

---

PROTOCOL-PHI logo, the letter phi as a Bloch sphere, drawn as SVG by Claude (Anthropic) for this project, orchestrated by "the Phoeron" Colin J.E. Lupton.

Copyright &copy; 2022--2026, "the Phoeron" Colin J.E. Lupton

Back to [//thephoeron.github.io/](https://thephoeron.github.io/)
