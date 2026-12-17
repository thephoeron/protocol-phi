# Multi-qubit gates

Gates that act on two or three qubits: CNOT, quantum NAND, controlled
phase, SWAP and √SWAP, the controlled Pauli and Hadamard gates, Toffoli,
Fredkin, the Ising XX gate, and the universal gates of Deutsch and
Barenco. Each takes the quantum system, then its qubits, then its
parameters, which are angles in radians.

Matrices are written row by row in the computational basis, with the
qubits in the order of the lambda list: |00⟩, |01⟩, |10⟩, |11⟩ for two.
Where the lambda list names its qubits `qubit[0]`, `qubit[1]` and
`qubit[2]`, it doesn't say which are controls and which is the target; the
entry says how the standard gate is usually written, and an
implementation documents its own choice. The controlled Pauli and Hadamard
gates name theirs `control` and `target`.

Sources:

- **OpenQASM 2.0**: A. W. Cross, L. S. Bishop, J. A. Smolin and
  J. M. Gambetta, "Open Quantum Assembly Language", arXiv:1707.03429v2
  (2017), and its standard header `qelib1.inc`. No journal version was
  found.
- **Gate list**: Wikipedia, "List of quantum logic gates", in its version of
  November 2026.
- **Deutsch**: D. Deutsch, "Quantum computational networks", Proc. R. Soc.
  Lond. A (1989). The definition below is taken from the Gate list; the
  paper itself wasn't read.
- **Barenco**: A. Barenco, "A universal two-bit gate for quantum
  computation", Proc. R. Soc. Lond. A (1995),
  doi:10.1098/rspa.1995.0066, arXiv:quant-ph/9505016v1. Only the arXiv
  version was read; whether the published version differs wasn't checked.

The examples on this page share these definitions:

```lisp
(defpackage #:my-qpu (:use #:c2cl #:protocol-phi))
(in-package #:my-qpu)

(defclass circuit-recorder (quantum-system)
  ((instructions :initform '() :accessor instructions))
  (:metaclass blackfire-class))

(defun record (system &rest instruction)
  "Record INSTRUCTION as applied to SYSTEM, and return it."
  (push instruction (instructions system))
  instruction)

(defvar *qpu* (make-instance 'circuit-recorder))
```

---

## cnot

**Kind:** generic function. **Syntax:** `(cnot quantum-system qubit[0] qubit[1])`

The controlled NOT: it flips the target when the control is 1,
|a, b⟩ → |a, a ⊕ b⟩ with the control first. The lambda list doesn't name
the control; `controlled-pauli-x`, the same gate, does. OpenQASM 2.0's
`cx`.

```lisp
(defmethod cnot ((system circuit-recorder) qubit[0] qubit[1])
  (record system 'cnot qubit[0] qubit[1]))
(cnot *qpu* 0 1)
=> (CNOT 0 1)
```

### controlled-not

**Kind:** generic function, alternate name of `cnot`. **Syntax:**
`(controlled-not quantum-system qubit[0] qubit[1])`

Its method on `quantum-system` calls `(cnot quantum-system qubit[0] qubit[1])`.

```lisp
(controlled-not *qpu* 0 1)
=> (CNOT 0 1)
```

## nand

**Kind:** generic function. **Syntax:** `(nand quantum-system qubit[0] qubit[1] qubit[2])`

Interface only: a three-qubit quantum NAND, by its docstring. NAND isn't
reversible on two bits, so a quantum NAND needs a third qubit to hold the
result. One way to compute it is a Toffoli gate whose target starts as
|1⟩, which leaves NOT(a AND b) there; PROTOCOL-PHI doesn't say which
construction or which qubit holds the result.

```lisp
(defmethod nand ((system circuit-recorder) qubit[0] qubit[1] qubit[2])
  (record system 'nand qubit[0] qubit[1] qubit[2]))
(nand *qpu* 0 1 2)
=> (NAND 0 1 2)
```

## controlled-phase

**Kind:** generic function. **Syntax:** `(controlled-phase quantum-system qubit[0] qubit[1] alpha)`

The controlled phase shift by ALPHA: diag(1, 1, 1, e^{iα}) (Gate list).
It multiplies |11⟩ by e^{iα} and leaves the other states alone, so it is
the same gate whichever qubit is called the control. OpenQASM 2.0 builds
it as `cu1(λ)`.

```lisp
(defmethod controlled-phase ((system circuit-recorder) qubit[0] qubit[1] alpha)
  (record system 'controlled-phase qubit[0] qubit[1] alpha))
(controlled-phase *qpu* 0 1 pi)
=> (CONTROLLED-PHASE 0 1 3.141592653589793d0)
```

### cphase

**Kind:** generic function, alternate name of `controlled-phase`.
**Syntax:** `(cphase quantum-system qubit[0] qubit[1] alpha)`

Its method on `quantum-system` calls
`(controlled-phase quantum-system qubit[0] qubit[1] alpha)`.

```lisp
(cphase *qpu* 0 1 pi)
=> (CONTROLLED-PHASE 0 1 3.141592653589793d0)
```

## swap

**Kind:** generic function. **Syntax:** `(swap quantum-system qubit[0] qubit[1])`

Swaps the states of the two qubits: |a, b⟩ → |b, a⟩, the matrix
[[1, 0, 0, 0], [0, 0, 1, 0], [0, 1, 0, 0], [0, 0, 0, 1]].

```lisp
(defmethod swap ((system circuit-recorder) qubit[0] qubit[1])
  (record system 'swap qubit[0] qubit[1]))
(swap *qpu* 0 1)
=> (SWAP 0 1)
```

## sqrt-swap

**Kind:** generic function. **Syntax:** `(sqrt-swap quantum-system qubit[0] qubit[1])`

The square root of SWAP: applied twice, it is SWAP. Its matrix is
[[1, 0, 0, 0], [0, (1+i)/2, (1−i)/2, 0], [0, (1−i)/2, (1+i)/2, 0],
[0, 0, 0, 1]] (Gate list).

```lisp
(defmethod sqrt-swap ((system circuit-recorder) qubit[0] qubit[1])
  (record system 'sqrt-swap qubit[0] qubit[1]))
(sqrt-swap *qpu* 0 1)
=> (SQRT-SWAP 0 1)
```

### square-root-of-swap

**Kind:** generic function, alternate name of `sqrt-swap`. **Syntax:**
`(square-root-of-swap quantum-system qubit[0] qubit[1])`

Its method on `quantum-system` calls `(sqrt-swap quantum-system qubit[0] qubit[1])`.

```lisp
(square-root-of-swap *qpu* 0 1)
=> (SQRT-SWAP 0 1)
```

## controlled-pauli-x

**Kind:** generic function. **Syntax:** `(controlled-pauli-x quantum-system control target)`

Pauli-X on TARGET when CONTROL is 1: the CNOT gate, under the name that
says which qubit is which. OpenQASM 2.0's `cx`.

```lisp
(defmethod controlled-pauli-x ((system circuit-recorder) control target)
  (record system 'controlled-pauli-x control target))
(controlled-pauli-x *qpu* 0 1)
=> (CONTROLLED-PAULI-X 0 1)
```

### cx

**Kind:** generic function, alternate name of `controlled-pauli-x`.
**Syntax:** `(cx quantum-system control target)`

Its method on `quantum-system` calls `(controlled-pauli-x quantum-system control target)`.

```lisp
(cx *qpu* 0 1)
=> (CONTROLLED-PAULI-X 0 1)
```

## controlled-pauli-y

**Kind:** generic function. **Syntax:** `(controlled-pauli-y quantum-system control target)`

Pauli-Y on TARGET when CONTROL is 1. OpenQASM 2.0's `cy`.

```lisp
(defmethod controlled-pauli-y ((system circuit-recorder) control target)
  (record system 'controlled-pauli-y control target))
(controlled-pauli-y *qpu* 0 1)
=> (CONTROLLED-PAULI-Y 0 1)
```

### cy

**Kind:** generic function, alternate name of `controlled-pauli-y`.
**Syntax:** `(cy quantum-system control target)`

Its method on `quantum-system` calls `(controlled-pauli-y quantum-system control target)`.

```lisp
(cy *qpu* 0 1)
=> (CONTROLLED-PAULI-Y 0 1)
```

## controlled-pauli-z

**Kind:** generic function. **Syntax:** `(controlled-pauli-z quantum-system control target)`

Pauli-Z on TARGET when CONTROL is 1: diag(1, 1, 1, −1), the controlled
phase shift by π, which is the same gate whichever qubit is the control.
OpenQASM 2.0's `cz`.

```lisp
(defmethod controlled-pauli-z ((system circuit-recorder) control target)
  (record system 'controlled-pauli-z control target))
(controlled-pauli-z *qpu* 0 1)
=> (CONTROLLED-PAULI-Z 0 1)
```

### cz

**Kind:** generic function, alternate name of `controlled-pauli-z`.
**Syntax:** `(cz quantum-system control target)`

Its method on `quantum-system` calls `(controlled-pauli-z quantum-system control target)`.

```lisp
(cz *qpu* 0 1)
=> (CONTROLLED-PAULI-Z 0 1)
```

## controlled-hadamard

**Kind:** generic function. **Syntax:** `(controlled-hadamard quantum-system control target)`

The Hadamard gate on TARGET when CONTROL is 1. OpenQASM 2.0's `ch`.

```lisp
(defmethod controlled-hadamard ((system circuit-recorder) control target)
  (record system 'controlled-hadamard control target))
(controlled-hadamard *qpu* 0 1)
=> (CONTROLLED-HADAMARD 0 1)
```

### ch

**Kind:** generic function, alternate name of `controlled-hadamard`.
**Syntax:** `(ch quantum-system control target)`

Its method on `quantum-system` calls `(controlled-hadamard quantum-system control target)`.

```lisp
(ch *qpu* 0 1)
=> (CONTROLLED-HADAMARD 0 1)
```

## toffoli

**Kind:** generic function. **Syntax:** `(toffoli quantum-system qubit[0] qubit[1] qubit[2])`

The Toffoli gate, or doubly controlled NOT: it flips the target when both
controls are 1. Written with the controls first, it swaps |110⟩ and |111⟩
and leaves the other states alone (Gate list). OpenQASM 2.0's `ccx`,
whose target is its third qubit. The lambda list doesn't name the roles.

```lisp
(defmethod toffoli ((system circuit-recorder) qubit[0] qubit[1] qubit[2])
  (record system 'toffoli qubit[0] qubit[1] qubit[2]))
(toffoli *qpu* 0 1 2)
=> (TOFFOLI 0 1 2)
```

### ccnot

**Kind:** generic function, alternate name of `toffoli`. **Syntax:**
`(ccnot quantum-system qubit[0] qubit[1] qubit[2])`

Its method on `quantum-system` calls `(toffoli quantum-system qubit[0] qubit[1] qubit[2])`.

```lisp
(ccnot *qpu* 0 1 2)
=> (TOFFOLI 0 1 2)
```

## fredkin

**Kind:** generic function. **Syntax:** `(fredkin quantum-system qubit[0] qubit[1] qubit[2])`

The Fredkin gate, or controlled SWAP: it swaps the two targets when the
control is 1. Written with the control first, it swaps |101⟩ and |110⟩
and leaves the other states alone (Gate list). The lambda list doesn't
name the roles. Version 1.0.0 gave it one qubit; 2.0.0 gave it these
three.

```lisp
(defmethod fredkin ((system circuit-recorder) qubit[0] qubit[1] qubit[2])
  (record system 'fredkin qubit[0] qubit[1] qubit[2]))
(fredkin *qpu* 0 1 2)
=> (FREDKIN 0 1 2)
```

### cswap

**Kind:** generic function, alternate name of `fredkin`. **Syntax:**
`(cswap quantum-system qubit[0] qubit[1] qubit[2])`

Its method on `quantum-system` calls `(fredkin quantum-system qubit[0] qubit[1] qubit[2])`.

```lisp
(cswap *qpu* 0 1 2)
=> (FREDKIN 0 1 2)
```

## ising

**Kind:** generic function. **Syntax:** `(ising quantum-system qubit[0] qubit[1] phi)`

The Ising XX coupling gate, R_XX(φ) = exp(−i(φ/2) X⊗X):
[[cos(φ/2), 0, 0, −i sin(φ/2)], [0, cos(φ/2), −i sin(φ/2), 0],
[0, −i sin(φ/2), cos(φ/2), 0], [−i sin(φ/2), 0, 0, cos(φ/2)]] (Gate
list). It is symmetric in its two qubits.

```lisp
(defmethod ising ((system circuit-recorder) qubit[0] qubit[1] phi)
  (record system 'ising qubit[0] qubit[1] phi))
(ising *qpu* 0 1 pi)
=> (ISING 0 1 3.141592653589793d0)
```

## d-theta

**Kind:** generic function. **Syntax:** `(d-theta quantum-system qubit[0] qubit[1] qubit[2] theta)`

Deutsch's gate D(θ) (Deutsch, 1989), a three-qubit gate that is universal
on its own. When the two
controls are 1 it applies [[i cos θ, sin θ], [sin θ, i cos θ]] to the
target, and otherwise it does nothing (Gate list). Written with the
controls first, that is the lower-right block of its matrix.

```lisp
(defmethod d-theta ((system circuit-recorder) qubit[0] qubit[1] qubit[2] theta)
  (record system 'd-theta qubit[0] qubit[1] qubit[2] theta))
(d-theta *qpu* 0 1 2 1)
=> (D-THETA 0 1 2 1)
```

### deutsch

**Kind:** generic function, alternate name of `d-theta`. **Syntax:**
`(deutsch quantum-system qubit[0] qubit[1] qubit[2] theta)`

Its method on `quantum-system` calls
`(d-theta quantum-system qubit[0] qubit[1] qubit[2] theta)`.

```lisp
(deutsch *qpu* 0 1 2 1)
=> (D-THETA 0 1 2 1)
```

## b[3]

**Kind:** generic function. **Syntax:** `(b[3] quantum-system qubit[0] qubit[1] phi alpha theta)`

Barenco's universal two-qubit gate A(φ, α, θ) (Barenco, 1995): a
controlled one-qubit gate that, when the control is 1, applies
[[e^{iα} cos θ, −i e^{i(α−φ)} sin θ], [−i e^{i(α+φ)} sin θ, e^{iα} cos θ]]
to the target. PHI, ALPHA and THETA are φ, α and θ, in the order of the
paper; Wikipedia's gate list writes the same gate BARENCO(α, φ, θ).

**Signals:** nothing itself. `b[3]` has six required parameters, so CLISP
2.49.93+ doesn't signal for extra arguments to it (issue 4).

```lisp
(defmethod b[3] ((system circuit-recorder) qubit[0] qubit[1] phi alpha theta)
  (record system 'b[3] qubit[0] qubit[1] phi alpha theta))
(b[3] *qpu* 0 1 0 0 1)
=> (B[3] 0 1 0 0 1)
```

### barenco

**Kind:** generic function, alternate name of `b[3]`. **Syntax:**
`(barenco quantum-system qubit[0] qubit[1] phi alpha theta)`

Its method on `quantum-system` calls
`(b[3] quantum-system qubit[0] qubit[1] phi alpha theta)`. Like `b[3]`, it
has six required parameters (issue 4).

```lisp
(barenco *qpu* 0 1 0 0 1)
=> (B[3] 0 1 0 0 1)
```
