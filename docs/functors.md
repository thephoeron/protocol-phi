# Quantum functors

Higher-order generic functions over quantum operators. Each takes a quantum
function, such as one of the gate generic functions, and any further
arguments, and its docstring says that it returns a variant of that
operator: its adjoint, a controlled version, and so on. PROTOCOL-PHI
defines what each functor is called and its lambda list,
`(quantum-function &rest args)`; what QUANTUM-FUNCTION may be, what ARGS
mean and how the variant is built are for an implementation to define and
document.

A natural way to write these methods is with an `eql` specializer on a
gate's generic function, as the examples do: a gate's generic function is
the same object every time `#'` names it.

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

(defmethod pauli-x ((system circuit-recorder) qubit)
  (record system 'pauli-x qubit))
(defmethod pi/8 ((system circuit-recorder) qubit)
  (record system 'pi/8 qubit))
(defmethod t-dagger ((system circuit-recorder) qubit)
  (record system 't-dagger qubit))
(defmethod cnot ((system circuit-recorder) qubit[0] qubit[1])
  (record system 'cnot qubit[0] qubit[1]))
(defmethod toffoli ((system circuit-recorder) qubit[0] qubit[1] qubit[2])
  (record system 'toffoli qubit[0] qubit[1] qubit[2]))
```

---

## adjoint

**Kind:** generic function. **Syntax:** `(adjoint quantum-function &rest args)`

The adjoint quantum operator of QUANTUM-FUNCTION, by its docstring: for a
unitary gate U, the gate U†, which undoes it. The adjoint of the T gate
(`pi/8`) is `t-dagger`, and the adjoint of Pauli-X is Pauli-X itself.
Being functions of operators, functors compose.

```lisp
(defmethod adjoint ((gate (eql #'pi/8)) &rest args)
  (declare (ignore args))
  #'t-dagger)
(defmethod adjoint ((gate (eql #'t-dagger)) &rest args)
  (declare (ignore args))
  #'pi/8)
(defmethod adjoint ((gate (eql #'pauli-x)) &rest args)
  (declare (ignore args))
  #'pauli-x)
(funcall (adjoint #'pi/8) *qpu* 0)
=> (T-DAGGER 0)
(eq (adjoint (adjoint #'pi/8)) #'pi/8)
=> T
```

## controlled

**Kind:** generic function. **Syntax:** `(controlled quantum-function &rest args)`

An n-ary controlled quantum operator for QUANTUM-FUNCTION, by its
docstring: the operator applied to its target only when its control
qubits are 1. Controlled Pauli-X is CNOT, and controlled CNOT is the
Toffoli gate. ARGS could carry the number of controls; the example ignores
them.

```lisp
(defmethod controlled ((gate (eql #'pauli-x)) &rest args)
  (declare (ignore args))
  #'cnot)
(defmethod controlled ((gate (eql #'cnot)) &rest args)
  (declare (ignore args))
  #'toffoli)
(funcall (controlled #'pauli-x) *qpu* 0 1)
=> (CNOT 0 1)
```

## double-controlled

**Kind:** generic function. **Syntax:** `(double-controlled quantum-function &rest args)`

The double-controlled variant of QUANTUM-FUNCTION, by its docstring. One
way to define it is as `controlled` applied twice: double-controlled
Pauli-X is the Toffoli gate.

```lisp
(defmethod double-controlled (gate &rest args)
  (declare (ignore args))
  (controlled (controlled gate)))
(funcall (double-controlled #'pauli-x) *qpu* 0 1 2)
=> (TOFFOLI 0 1 2)
```

## controlled-adjoint

**Kind:** generic function. **Syntax:** `(controlled-adjoint quantum-function &rest args)`

The controlled-adjoint variant of QUANTUM-FUNCTION, by its docstring. One
way to define it is as the controlled version of the adjoint.

```lisp
(defmethod controlled-adjoint (gate &rest args)
  (declare (ignore args))
  (controlled (adjoint gate)))
(funcall (controlled-adjoint #'pauli-x) *qpu* 0 1)
=> (CNOT 0 1)
```

## hermitian, quantum-chaotic, doubled

**Kind:** generic functions. **Syntax:** `(hermitian quantum-function &rest args)`,
`(quantum-chaotic quantum-function &rest args)`,
`(doubled quantum-function &rest args)`

Interface only. Their docstrings say that each returns the Hermitian, the
quantum-chaotic or the doubled variant of QUANTUM-FUNCTION, and
PROTOCOL-PHI defines nothing more: no standard operation goes by these
names, so an implementation that defines them says what each variant is.
Until it does, a call signals an error.

**Signals:** nothing itself; a call that no method covers signals an error
through `no-applicable-method`.

```lisp
(handler-case (hermitian #'pauli-x)
  (error () :no-method))
=> :NO-METHOD
(handler-case (doubled #'pauli-x)
  (error () :no-method))
=> :NO-METHOD
(handler-case (quantum-chaotic #'pauli-x)
  (error () :no-method))
=> :NO-METHOD
```
