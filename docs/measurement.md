# Measurement

Measurement and non-demolition measurement. Each takes the quantum system
and a quantum register. PROTOCOL-PHI defines no register class, so what a
register is (a list of qubits, an object of your own) and what the method
returns (the outcomes, or the system) are the implementation's to define
and document.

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

## measure

**Kind:** generic function. **Syntax:** `(measure quantum-system quantum-register)`

Measures QUANTUM-REGISTER. Its docstring calls it a Bell measurement, the
measurement of a pair of qubits in the Bell basis; whether `measure` is
meant for that alone, or for measurement in general, is an open question
in PROTOCOL-PHI 2.0.0, so an implementation says which it does.

```lisp
(defmethod measure ((system circuit-recorder) quantum-register)
  (record system 'measure quantum-register))
(measure *qpu* '(0 1))
=> (MEASURE (0 1))
```

### m

**Kind:** generic function, alternate name of `measure`. **Syntax:** `(m quantum-system quantum-register)`

Its method on `quantum-system` calls `(measure quantum-system quantum-register)`.

```lisp
(m *qpu* '(0 1))
=> (MEASURE (0 1))
```

## non-demolition-measurement

**Kind:** generic function. **Syntax:**
`(non-demolition-measurement quantum-system quantum-register)`

A quantum non-demolition measurement of QUANTUM-REGISTER: one that leaves
the register in the state it reports, so that repeating the measurement
gives the same result.

```lisp
(defmethod non-demolition-measurement ((system circuit-recorder) quantum-register)
  (record system 'non-demolition-measurement quantum-register))
(non-demolition-measurement *qpu* '(0))
=> (NON-DEMOLITION-MEASUREMENT (0))
```

### ndm

**Kind:** generic function, alternate name of `non-demolition-measurement`.
**Syntax:** `(ndm quantum-system quantum-register)`

Its method on `quantum-system` calls
`(non-demolition-measurement quantum-system quantum-register)`.

```lisp
(ndm *qpu* '(0))
=> (NON-DEMOLITION-MEASUREMENT (0))
```
