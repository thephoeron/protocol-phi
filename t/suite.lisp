;;;; t/suite.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package #:protocol-phi-test)

;;; The cl-falsify suites for PROTOCOL-PHI.  Run them with
;;; (asdf:test-system "protocol-phi") or (cl-falsify:run 'protocol-phi-test:all).
;;;
;;; PROTOCOL-PHI is an interface: generic functions with no methods, and
;;; the classes an implementation specializes them on.  So the tests check
;;; the interface itself against the published API (the tables below, the
;;; API of release 1.0.0 plus the export added in 1.1.0), and check that an
;;; implementation written against it gets what it expects: its methods are
;;; found and called with the arguments given, its subclasses can be made,
;;; and a call the implementation doesn't cover signals an error.
;;;
;;; Property tests run 150 trials and ask for a failure rate below 1/50:
;;; (trials-needed 1/50) is 149 failure-free trials at the default 95%
;;; confidence.  A pass corroborates a claim; it never proves it.

(defsuite all :documentation "Every test of PROTOCOL-PHI.")
(defsuite known-answers :parent all
  :documentation "The interface compared with its published API.")
(defsuite properties :parent all
  :documentation "Claims about implementations of the interface, tested on drawn calls and classes.")
(defsuite hardening :parent all
  :documentation "Wrong calls, strangers and misuse.")

;;; The published API.  Each entry is a generic function's name and its
;;; lambda list, in the order of generic-api.lisp.  Version 1.0.0 had all of
;;; them; 1.1.0 exported SQUARE-ROOT-OF-SWAP, which 1.0.0 defined but left
;;; out of the export list.

(eval-when (:compile-toplevel :load-toplevel :execute)
;; Needed at compile time by DEFINE-RECORDING-METHODS below.
(defparameter +generic-functions+
  '(;; Quantum functors
    (phi:adjoint (quantum-function &rest args))
    (phi:controlled (quantum-function &rest args))
    (phi:hermitian (quantum-function &rest args))
    (phi:quantum-chaotic (quantum-function &rest args))
    (phi:doubled (quantum-function &rest args))
    (phi:double-controlled (quantum-function &rest args))
    (phi:controlled-adjoint (quantum-function &rest args))
    ;; Quantum operators
    (phi:u (quantum-system qubit theta phi lamda))
    (phi:unitary (quantum-system quantum-register theta phi lamda))
    (phi:pauli-x (quantum-system qubit))
    (phi:x (quantum-system quantum-register))
    (phi:qnot (quantum-system qubit))
    (phi:quantum-not (quantum-system quantum-register))
    (phi:pauli-y (quantum-system qubit))
    (phi:y (quantum-system quantum-register))
    (phi:pauli-z (quantum-system qubit))
    (phi:z (quantum-system quantum-register))
    (phi:cnot (quantum-system qubit[0] qubit[1]))
    (phi:controlled-not (quantum-system quantum-register))
    (phi:square-root-of-not (quantum-system qubit))
    (phi:srn (quantum-system quantum-register))
    (phi:nand (quantum-system qubit[0] qubit[1] qubit[2]))
    (phi:hadamard (quantum-system qubit))
    (phi:h (quantum-system quantum-register))
    (phi:u-theta (quantum-system qubit theta))
    (phi:controlled-phase (quantum-system qubit[0] qubit[1] alpha))
    (phi:cphase (quantum-system quantum-register alpha))
    (phi:u2 (quantum-system qubit phi theta psi alpha))
    (phi:swap (quantum-system qubit[0] qubit[1]))
    (phi:id (quantum-system qubit))
    (phi:u[0] (quantum-system qubit gamma))
    (phi:u[1] (quantum-system qubit lamda))
    (phi:u[2] (quantum-system qubit phi lamda))
    (phi:u[3] (quantum-system qubit theta phi lamda))
    (phi:rotation (quantum-system qubit phi))
    (phi:r[x] (quantum-system qubit theta))
    (phi:r[y] (quantum-system qubit theta))
    (phi:r[z] (quantum-system qubit phi))
    (phi:t-gate (quantum-system quantum-register))
    (phi:pi/8 (quantum-system qubit))
    (phi:adjoint-pi/8 (quantum-system quantum-register))
    (phi:t-dagger (quantum-system qubit))
    (phi:tdg (quantum-system quantum-register))
    (phi:s-gate (quantum-system quantum-register))
    (phi:pi/4 (quantum-system qubit))
    (phi:sdg (quantum-system qubit))
    (phi:s-dagger (quantum-system quantum-register))
    (phi:adjoint-pi/4 (quantum-system quantum-register))
    (phi:sqrt-swap (quantum-system qubit[0] qubit[1]))
    (phi:square-root-of-swap (quantum-system quantum-register))
    (phi:controlled-pauli-x (quantum-system control target))
    (phi:cx (quantum-system quantum-register))
    (phi:controlled-pauli-y (quantum-system control target))
    (phi:cy (quantum-system quantum-register))
    (phi:controlled-pauli-z (quantum-system control target))
    (phi:cz (quantum-system quantum-register))
    (phi:controlled-hadamard (quantum-system control target))
    (phi:ch (quantum-system quantum-register))
    (phi:toffoli (quantum-system qubit[0] qubit[1] qubit[2]))
    (phi:ccnot (quantum-system qubit[0] qubit[1] qubit[2]))
    (phi:fredkin (quantum-system qubit))
    (phi:cswap (quantum-system qubit))
    (phi:ising (quantum-system qubit[0] qubit[1] phi))
    (phi:d-theta (quantum-system qubit[0] qubit[1] qubit[2] theta))
    (phi:deutsch (quantum-system quantum-register theta))
    (phi:b[3] (quantum-system qubit[0] qubit[1] phi alpha theta))
    (phi:barenco (quantum-system quantum-register phi alpha theta))
    (phi:measure (quantum-system quantum-register))
    (phi:m (quantum-system quantum-register))
    (phi:non-demolition-measurement (quantum-system quantum-register))
    (phi:ndm (quantum-system quantum-register))))

;;; The classes: name, metaclass, direct superclasses and direct slots
;;; (name and declared type).

(defparameter +classes+
  '((phi:blackfire-class cl:standard-class (standard-class) ())
    (phi:blackfire-object phi:blackfire-class (standard-object) ())
    (phi:quantum-object phi:blackfire-class (phi:blackfire-object) ())
    (phi:quantum-state phi:blackfire-class (phi:quantum-object) ())
    (phi:quantum-state-space phi:blackfire-class (phi:quantum-object) ((states t) (index t)))
    (phi:quantum-operator phi:blackfire-class (phi:quantum-object) ())
    (phi:quantum-operation phi:blackfire-class (phi:quantum-object)
     ((operator phi:quantum-operator) (arguments (vector phi:quantum-state *))))
    (phi:quantum-system phi:blackfire-class (phi:quantum-object)
     ((state-space phi:quantum-state-space) (operations (vector phi:quantum-operation *))))))

(defun gf-name (entry) (first entry))
(defun gf-lambda-list (entry) (second entry))
(defun functor-p (entry) (eq (first (gf-lambda-list entry)) (quote quantum-function))))

(defun gf-required-count (entry)
  (or (position '&rest (gf-lambda-list entry)) (length (gf-lambda-list entry))))

(defun gf-rest-p (entry) (and (member '&rest (gf-lambda-list entry)) t))

(defun names-of (lambda-list)
  "LAMBDA-LIST with each symbol replaced by its name, so lists from
different packages compare with EQUAL."
  (mapcar (lambda (s) (if (symbolp s) (symbol-name s) s)) lambda-list))

;;; Generators

(defun generic-functions ()
  (make-generator (lambda (prng) (nth (prng-below prng (length +generic-functions+)) +generic-functions+))
                  "the published generic functions"))

(defparameter +argument-pool+
  (list 0 1 7 -3 1/2 0.25d0 pi #c(0 1) :ket-0 :ket-1 "q0" #(0 1) '(0 1) nil t)
  "Values passed as qubits, registers and angles.  The interface puts no
type on them, so an implementation's method must receive each unchanged.")

(defun arguments (count)
  (make-generator (lambda (prng)
                    (loop repeat count collect (nth (prng-below prng (length +argument-pool+)) +argument-pool+)))
                  (format nil "~D argument~:P from the pool" count)))

;;; A recording implementation: one method on every generic function, which
;;; returns the call it received.  The gates are specialized on
;;; RECORDING-SYSTEM, the functors on RECORDING-OPERATOR, both defined with
;;; the library's metaclass, as an implementation's own classes would be.

(defclass recording-system (phi:quantum-system) () (:metaclass phi:blackfire-class))
(defclass recording-operator (phi:quantum-operator) () (:metaclass phi:blackfire-class))

(defmacro define-recording-methods ()
  `(progn
     ,@(loop for entry in +generic-functions+
             collect (let* ((ll (gf-lambda-list entry))
                            (rest (rest ll)))
                       (if (functor-p entry)
                           `(defmethod ,(gf-name entry) ((f recording-operator) &rest args)
                              (list* :called ',(gf-name entry) f args))
                           `(defmethod ,(gf-name entry) ((s recording-system) ,@rest)
                              (list :called ',(gf-name entry) s ,@rest)))))))

(define-recording-methods)

(defun recorder-for (entry)
  (make-instance (if (functor-p entry) 'recording-operator 'recording-system)))
