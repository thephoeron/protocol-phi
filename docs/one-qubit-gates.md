# One-qubit gates

Gates that act on one qubit: the general unitary `U`, the Pauli gates and
quantum NOT, √NOT, Hadamard, the identity, the parameterized unitaries
`u[0]` to `u[3]`, the rotations, and the phase gates T and S with their
adjoints. Each takes the quantum system, then the qubit, then its
parameters, which are angles in radians.

Matrices are written row by row in the computational basis |0⟩, |1⟩.
Sources:

- **OpenQASM 2.0**: A. W. Cross, L. S. Bishop, J. A. Smolin and
  J. M. Gambetta, "Open Quantum Assembly Language", arXiv:1707.03429v2
  (2017), equation 2 and its standard header `qelib1.inc`. No journal
  version was found.
- **Gate list**: Wikipedia, "List of quantum logic gates", in its version of
  November 2026.
- **Barenco et al.**: A. Barenco et al., "Elementary gates for quantum
  computation", Phys. Rev. A 52, 3457 (1995), doi:10.1103/PhysRevA.52.3457,
  arXiv:quant-ph/9503016v1. Only the arXiv version was read; whether the
  published version differs wasn't checked.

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

## U

**Kind:** generic function. **Syntax:** `(u quantum-system qubit theta phi lamda)`

The general one-qubit unitary of OpenQASM 2.0, U(θ, φ, λ) =
R_z(φ) R_y(θ) R_z(λ). THETA, PHI and LAMDA are θ, φ and λ, in that order
(`lamda` is spelt without a B, as in the lambda list). Any one-qubit gate
is U(θ, φ, λ) for some angles, up to a global phase. OpenQASM 3.0 writes U
as [[cos(θ/2), −e^{iλ} sin(θ/2)], [e^{iφ} sin(θ/2), e^{i(φ+λ)} cos(θ/2)]],
which differs from the 2.0 gate by a global phase (Gate list).

```lisp
(defmethod u ((system circuit-recorder) qubit theta phi lamda)
  (record system 'u qubit theta phi lamda))
(u *qpu* 0 pi 0 pi)
=> (U 0 3.141592653589793d0 0 3.141592653589793d0)
```

### unitary

**Kind:** generic function, alternate name of `u`. **Syntax:**
`(unitary quantum-system qubit theta phi lamda)`

Its method on `quantum-system` calls `(u quantum-system qubit theta phi lamda)`.

```lisp
(unitary *qpu* 0 pi 0 pi)
=> (U 0 3.141592653589793d0 0 3.141592653589793d0)
```

## pauli-x

**Kind:** generic function. **Syntax:** `(pauli-x quantum-system qubit)`

The Pauli-X gate, the bit flip: X = [[0, 1], [1, 0]]. OpenQASM 2.0's `x`.

```lisp
(defmethod pauli-x ((system circuit-recorder) qubit)
  (record system 'pauli-x qubit))
(pauli-x *qpu* 0)
=> (PAULI-X 0)
```

### x

**Kind:** generic function, alternate name of `pauli-x`. **Syntax:** `(x quantum-system qubit)`

Its method on `quantum-system` calls `(pauli-x quantum-system qubit)`.

```lisp
(x *qpu* 0)
=> (PAULI-X 0)
```

## qnot

**Kind:** generic function. **Syntax:** `(qnot quantum-system qubit)`

The quantum NOT gate, which is the same operation as Pauli-X. It is a
generic function of its own, not an alternate name of `pauli-x`: its
docstring says it is defined in full for the advantages in debugging, so
an implementation gives it a method of its own, which may call the
`pauli-x` method.

```lisp
(defmethod qnot ((system circuit-recorder) qubit)
  (record system 'qnot qubit))
(qnot *qpu* 0)
=> (QNOT 0)
```

### quantum-not

**Kind:** generic function, alternate name of `qnot`. **Syntax:** `(quantum-not quantum-system qubit)`

Its method on `quantum-system` calls `(qnot quantum-system qubit)`.

```lisp
(quantum-not *qpu* 0)
=> (QNOT 0)
```

## pauli-y

**Kind:** generic function. **Syntax:** `(pauli-y quantum-system qubit)`

The Pauli-Y gate: Y = [[0, −i], [i, 0]]. OpenQASM 2.0's `y`.

```lisp
(defmethod pauli-y ((system circuit-recorder) qubit)
  (record system 'pauli-y qubit))
(pauli-y *qpu* 0)
=> (PAULI-Y 0)
```

### y

**Kind:** generic function, alternate name of `pauli-y`. **Syntax:** `(y quantum-system qubit)`

Its method on `quantum-system` calls `(pauli-y quantum-system qubit)`.

```lisp
(y *qpu* 0)
=> (PAULI-Y 0)
```

## pauli-z

**Kind:** generic function. **Syntax:** `(pauli-z quantum-system qubit)`

The Pauli-Z gate, the phase flip: Z = [[1, 0], [0, −1]]. OpenQASM 2.0's
`z`.

```lisp
(defmethod pauli-z ((system circuit-recorder) qubit)
  (record system 'pauli-z qubit))
(pauli-z *qpu* 0)
=> (PAULI-Z 0)
```

### z

**Kind:** generic function, alternate name of `pauli-z`. **Syntax:** `(z quantum-system qubit)`

Its method on `quantum-system` calls `(pauli-z quantum-system qubit)`.

```lisp
(z *qpu* 0)
=> (PAULI-Z 0)
```

## square-root-of-not

**Kind:** generic function. **Syntax:** `(square-root-of-not quantum-system qubit)`

The square root of NOT, √X = ½[[1+i, 1−i], [1−i, 1+i]]: applied twice, it
is Pauli-X (Gate list).

```lisp
(defmethod square-root-of-not ((system circuit-recorder) qubit)
  (record system 'square-root-of-not qubit))
(square-root-of-not *qpu* 0)
=> (SQUARE-ROOT-OF-NOT 0)
```

### srn

**Kind:** generic function, alternate name of `square-root-of-not`.
**Syntax:** `(srn quantum-system qubit)`

Its method on `quantum-system` calls `(square-root-of-not quantum-system qubit)`.

```lisp
(srn *qpu* 0)
=> (SQUARE-ROOT-OF-NOT 0)
```

## hadamard

**Kind:** generic function. **Syntax:** `(hadamard quantum-system qubit)`

The Hadamard gate: H = (1/√2)[[1, 1], [1, −1]], which takes |0⟩ to
(|0⟩ + |1⟩)/√2. OpenQASM 2.0's `h`.

```lisp
(defmethod hadamard ((system circuit-recorder) qubit)
  (record system 'hadamard qubit))
(hadamard *qpu* 0)
=> (HADAMARD 0)
```

### h

**Kind:** generic function, alternate name of `hadamard`. **Syntax:** `(h quantum-system qubit)`

Its method on `quantum-system` calls `(hadamard quantum-system qubit)`.

```lisp
(h *qpu* 0)
=> (HADAMARD 0)
```

## u-theta

**Kind:** generic function. **Syntax:** `(u-theta quantum-system qubit theta)`

Interface only. Its docstring calls it the one-qubit U(θ) rotation gate,
and no standard gate goes by that name, so an implementation says which
rotation by THETA it is.

```lisp
(defmethod u-theta ((system circuit-recorder) qubit theta)
  (record system 'u-theta qubit theta))
(u-theta *qpu* 0 pi)
=> (U-THETA 0 3.141592653589793d0)
```

## u2

**Kind:** generic function. **Syntax:** `(u2 quantum-system qubit phi theta psi alpha)`

Interface only. Its docstring calls it the generalized rotation gate. It
takes four angles, which is what a general one-qubit unitary needs: a
phase and three rotation angles (Barenco et al., lemma 4.1). PROTOCOL-PHI
doesn't say how PHI, THETA, PSI and ALPHA map onto them, so an
implementation documents its own reading. This isn't OpenQASM 2.0's `u2`,
which takes two angles: that is `u[2]`.

**Signals:** nothing itself. `u2` has six required parameters, so CLISP
2.49.93+ doesn't signal for extra arguments to it (issue 4).

```lisp
(defmethod u2 ((system circuit-recorder) qubit phi theta psi alpha)
  (record system 'u2 qubit phi theta psi alpha))
(u2 *qpu* 0 0 pi 0 0)
=> (U2 0 0 3.141592653589793d0 0 0)
```

## id

**Kind:** generic function. **Syntax:** `(id quantum-system qubit)`

The identity gate, which leaves QUBIT as it is: I = [[1, 0], [0, 1]].
OpenQASM 2.0's `id`, U(0, 0, 0).

```lisp
(defmethod id ((system circuit-recorder) qubit)
  (record system 'id qubit))
(id *qpu* 0)
=> (ID 0)
```

## u[0]

**Kind:** generic function. **Syntax:** `(u[0] quantum-system qubit gamma)`

Interface only. Its docstring says that GAMMA is silently ignored, and
PROTOCOL-PHI says nothing more.

```lisp
(defmethod u[0] ((system circuit-recorder) qubit gamma)
  (record system 'u[0] qubit gamma))
(u[0] *qpu* 0 1)
=> (U[0] 0 1)
```

## u[1]

**Kind:** generic function. **Syntax:** `(u[1] quantum-system qubit lamda)`

OpenQASM 2.0's `u1(λ)`, defined as U(0, 0, λ): the phase gate
[[1, 0], [0, e^{iλ}]], up to a global phase. LAMDA is λ.

```lisp
(defmethod u[1] ((system circuit-recorder) qubit lamda)
  (record system 'u[1] qubit lamda))
(u[1] *qpu* 0 pi)
=> (U[1] 0 3.141592653589793d0)
```

## u[2]

**Kind:** generic function. **Syntax:** `(u[2] quantum-system qubit phi lamda)`

OpenQASM 2.0's `u2(φ, λ)`, defined as U(π/2, φ, λ). PHI and LAMDA are φ
and λ.

```lisp
(defmethod u[2] ((system circuit-recorder) qubit phi lamda)
  (record system 'u[2] qubit phi lamda))
(u[2] *qpu* 0 0 pi)
=> (U[2] 0 0 3.141592653589793d0)
```

## u[3]

**Kind:** generic function. **Syntax:** `(u[3] quantum-system qubit theta phi lamda)`

OpenQASM 2.0's `u3(θ, φ, λ)`, defined as U(θ, φ, λ): the same gate as
`u`, as a separate generic function.

```lisp
(defmethod u[3] ((system circuit-recorder) qubit theta phi lamda)
  (record system 'u[3] qubit theta phi lamda))
(u[3] *qpu* 0 pi 0 pi)
=> (U[3] 0 3.141592653589793d0 0 3.141592653589793d0)
```

## rotation

**Kind:** generic function. **Syntax:** `(rotation quantum-system qubit phi)`

The phase shift R_φ = [[1, 0], [0, e^{iφ}]], which leaves |0⟩ alone and
multiplies |1⟩ by e^{iφ} (Gate list, "phase shift").

```lisp
(defmethod rotation ((system circuit-recorder) qubit phi)
  (record system 'rotation qubit phi))
(rotation *qpu* 0 pi)
=> (ROTATION 0 3.141592653589793d0)
```

## r[x]

**Kind:** generic function. **Syntax:** `(r[x] quantum-system qubit theta)`

The rotation by THETA about the X axis of the Bloch sphere:
R_x(θ) = exp(−iθX/2) = [[cos(θ/2), −i sin(θ/2)], [−i sin(θ/2), cos(θ/2)]]
(Gate list). OpenQASM 2.0's `rx(θ)`, defined as U(θ, −π/2, π/2).

```lisp
(defmethod r[x] ((system circuit-recorder) qubit theta)
  (record system 'r[x] qubit theta))
(r[x] *qpu* 0 pi)
=> (R[X] 0 3.141592653589793d0)
```

## r[y]

**Kind:** generic function. **Syntax:** `(r[y] quantum-system qubit theta)`

The rotation by THETA about the Y axis:
R_y(θ) = exp(−iθY/2) = [[cos(θ/2), −sin(θ/2)], [sin(θ/2), cos(θ/2)]]
(Gate list). OpenQASM 2.0's `ry(θ)`, defined as U(θ, 0, 0).

```lisp
(defmethod r[y] ((system circuit-recorder) qubit theta)
  (record system 'r[y] qubit theta))
(r[y] *qpu* 0 pi)
=> (R[Y] 0 3.141592653589793d0)
```

## r[z]

**Kind:** generic function. **Syntax:** `(r[z] quantum-system qubit phi)`

The rotation by PHI about the Z axis:
R_z(φ) = exp(−iφZ/2) = [[e^{−iφ/2}, 0], [0, e^{iφ/2}]] (Gate list).
OpenQASM 2.0's `rz(φ)` is defined as `u1(φ)`, which is the same gate up
to a global phase.

```lisp
(defmethod r[z] ((system circuit-recorder) qubit phi)
  (record system 'r[z] qubit phi))
(r[z] *qpu* 0 pi)
=> (R[Z] 0 3.141592653589793d0)
```

## pi/8

**Kind:** generic function. **Syntax:** `(pi/8 quantum-system qubit)`

The T gate, T = [[1, 0], [0, e^{iπ/4}]], the phase shift by π/4 (Gate
list). It is called the π/8 gate because, up to a global phase, it is
[[e^{−iπ/8}, 0], [0, e^{iπ/8}]]. OpenQASM 2.0's `t`.

```lisp
(defmethod pi/8 ((system circuit-recorder) qubit)
  (record system 'pi/8 qubit))
(pi/8 *qpu* 0)
=> (PI/8 0)
```

### t-gate

**Kind:** generic function, alternate name of `pi/8`. **Syntax:** `(t-gate quantum-system qubit)`

Its method on `quantum-system` calls `(pi/8 quantum-system qubit)`.

```lisp
(t-gate *qpu* 0)
=> (PI/8 0)
```

## t-dagger

**Kind:** generic function. **Syntax:** `(t-dagger quantum-system qubit)`

T†, the adjoint of the T gate, which undoes it:
T† = [[1, 0], [0, e^{−iπ/4}]]. OpenQASM 2.0's `tdg`, defined as
`u1(−π/4)`.

```lisp
(defmethod t-dagger ((system circuit-recorder) qubit)
  (record system 't-dagger qubit))
(t-dagger *qpu* 0)
=> (T-DAGGER 0)
```

### adjoint-pi/8

**Kind:** generic function, alternate name of `t-dagger`. **Syntax:**
`(adjoint-pi/8 quantum-system qubit)`

Its method on `quantum-system` calls `(t-dagger quantum-system qubit)`.

```lisp
(adjoint-pi/8 *qpu* 0)
=> (T-DAGGER 0)
```

### tdg

**Kind:** generic function, alternate name of `t-dagger`. **Syntax:** `(tdg quantum-system qubit)`

Its method on `quantum-system` calls `(t-dagger quantum-system qubit)`.

```lisp
(tdg *qpu* 0)
=> (T-DAGGER 0)
```

## pi/4

**Kind:** generic function. **Syntax:** `(pi/4 quantum-system qubit)`

The S gate, S = [[1, 0], [0, i]], the phase shift by π/2 and the square
of T (Gate list). Its docstring calls it the π/4 gate, after its form
[[e^{−iπ/4}, 0], [0, e^{iπ/4}]] up to a global phase. OpenQASM 2.0's `s`,
defined as `u1(π/2)`.

```lisp
(defmethod pi/4 ((system circuit-recorder) qubit)
  (record system 'pi/4 qubit))
(pi/4 *qpu* 0)
=> (PI/4 0)
```

### s-gate

**Kind:** generic function, alternate name of `pi/4`. **Syntax:** `(s-gate quantum-system qubit)`

Its method on `quantum-system` calls `(pi/4 quantum-system qubit)`.

```lisp
(s-gate *qpu* 0)
=> (PI/4 0)
```

## sdg

**Kind:** generic function. **Syntax:** `(sdg quantum-system qubit)`

S†, the adjoint of the S gate: S† = [[1, 0], [0, −i]]. OpenQASM 2.0's
`sdg`, defined as `u1(−π/2)`.

```lisp
(defmethod sdg ((system circuit-recorder) qubit)
  (record system 'sdg qubit))
(sdg *qpu* 0)
=> (SDG 0)
```

### s-dagger

**Kind:** generic function, alternate name of `sdg`. **Syntax:** `(s-dagger quantum-system qubit)`

Its method on `quantum-system` calls `(sdg quantum-system qubit)`.

```lisp
(s-dagger *qpu* 0)
=> (SDG 0)
```

### adjoint-pi/4

**Kind:** generic function, alternate name of `sdg`. **Syntax:**
`(adjoint-pi/4 quantum-system qubit)`

Its method on `quantum-system` calls `(sdg quantum-system qubit)`.

```lisp
(adjoint-pi/4 *qpu* 0)
=> (SDG 0)
```
