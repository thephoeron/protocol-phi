# Classes

The metaclass and the classes a custom quantum system builds on. Every
class here has the metaclass `blackfire-class`, and so must every class
you define that inherits from one of them. Your quantum system is a
subclass of `quantum-system`; the other classes are there for its parts,
if you want them.

None of the slots below has an initarg, an initform or an accessor, and
their names are internal to `protocol-phi`, so an implementation reaches
them with `slot-value` and the `protocol-phi::` prefix, or defines slots
of its own. Whether a slot's declared type is checked depends on the
implementation and its safety settings.

The examples on this page share these definitions:

```lisp
(defpackage #:my-qpu (:use #:c2cl #:protocol-phi))
(in-package #:my-qpu)
```

---

## blackfire-class

**Kind:** class (a metaclass). **Syntax:** superclass `standard-class`; no
slots.

The metaclass of every PROTOCOL-PHI class. Its method on
`validate-superclass` accepts any `standard-class` as a superclass, so a
class with this metaclass can also inherit from your ordinary classes.
The reverse is refused: a class with the default metaclass,
`standard-class`, can't inherit from a PROTOCOL-PHI class, so a subclass
must name `blackfire-class` as its metaclass.

**Signals:** nothing itself. Defining or instantiating a `standard-class`
subclass of a PROTOCOL-PHI class signals an error from
`validate-superclass`. ABCL 1.9.2 never calls `validate-superclass`, so it
accepts that subclass (issue 3).

```lisp
(class-name (class-of (find-class 'quantum-system)))
=> BLACKFIRE-CLASS
(defclass logger () ((log :initform '() :accessor log-of)))
(defclass logged-system (quantum-system logger) () (:metaclass blackfire-class))
(log-of (make-instance 'logged-system))
=> NIL
(handler-case (progn (defclass plain-system (quantum-system) ())
                     (make-instance 'plain-system)
                     :accepted)
  (error () :refused))
=> :REFUSED
```

## blackfire-object

**Kind:** class. **Syntax:** superclass `standard-object`; metaclass
`blackfire-class`; no slots.

The root of PROTOCOL-PHI's classes.

```lisp
(mapcar #'class-name (class-direct-superclasses (find-class 'blackfire-object)))
=> (STANDARD-OBJECT)
```

## quantum-object

**Kind:** class. **Syntax:** superclass `blackfire-object`; metaclass
`blackfire-class`; no slots.

The superclass of the quantum classes below.

```lisp
(mapcar #'class-name (class-direct-subclasses (find-class 'quantum-object)))
=> (QUANTUM-SYSTEM QUANTUM-OPERATION QUANTUM-OPERATOR QUANTUM-STATE-SPACE QUANTUM-STATE)
```

## quantum-state

**Kind:** class. **Syntax:** superclass `quantum-object`; metaclass
`blackfire-class`; no slots.

A state of a quantum system. The `arguments` of a `quantum-operation` are
declared to be quantum states.

```lisp
(defclass qubit-state (quantum-state)
  ((amplitudes :initarg :amplitudes :reader amplitudes))
  (:metaclass blackfire-class))
(amplitudes (make-instance 'qubit-state :amplitudes #(1 0)))
=> #(1 0)
```

## quantum-state-space

**Kind:** class. **Syntax:** superclass `quantum-object`; metaclass
`blackfire-class`; slots `protocol-phi::states` and `protocol-phi::index`,
with no declared type.

The space of states a quantum system can be in. The slot of a
`quantum-system` named `protocol-phi::state-space` is declared to hold
one.

```lisp
(mapcar #'slot-definition-name (class-direct-slots (find-class 'quantum-state-space)))
=> (PROTOCOL-PHI::STATES PROTOCOL-PHI::INDEX)
```

## quantum-operator

**Kind:** class. **Syntax:** superclass `quantum-object`; metaclass
`blackfire-class`; no slots.

A quantum operator. The `operator` of a `quantum-operation` is declared to
be one.

```lisp
(subtypep 'quantum-operator 'quantum-object)
=> T
=> T
```

## quantum-operation

**Kind:** class. **Syntax:** superclass `quantum-object`; metaclass
`blackfire-class`; slots `protocol-phi::operator`, of type
`quantum-operator`, and `protocol-phi::arguments`, of type
`(vector quantum-state *)`.

An operator applied to the states it acts on.

```lisp
(mapcar #'slot-definition-type (class-direct-slots (find-class 'quantum-operation)))
=> (QUANTUM-OPERATOR (VECTOR QUANTUM-STATE *))
(let ((operation (make-instance 'quantum-operation)))
  (setf (slot-value operation 'protocol-phi::operator) (make-instance 'quantum-operator))
  (typep (slot-value operation 'protocol-phi::operator) 'quantum-operator))
=> T
```

## quantum-system

**Kind:** class. **Syntax:** superclass `quantum-object`; metaclass
`blackfire-class`; slots `protocol-phi::state-space`, of type
`quantum-state-space`, and `protocol-phi::operations`, of type
`(vector quantum-operation *)`.

The class your custom quantum system inherits from, and the first argument
of every gate and measurement. The alternate gate names' pass-on methods
are specialized on it, so every subclass gets them.

```lisp
(defclass my-qpu (quantum-system) () (:metaclass blackfire-class))
(mapcar #'slot-definition-name (class-direct-slots (find-class 'quantum-system)))
=> (PROTOCOL-PHI::STATE-SPACE PROTOCOL-PHI::OPERATIONS)
(typep (make-instance 'my-qpu) 'quantum-object)
=> T
```
