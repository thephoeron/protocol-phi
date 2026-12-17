;;;; t/tools/deliberate-breaks.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

;;;; Shows that the tests can fail: for each break, a fresh SBCL loads the
;;;; library and its tests, breaks the library on purpose, and runs the tests
;;;; aimed at the break, which must end falsified.  A last fresh SBCL runs the
;;;; whole suite on the unbroken library, which must pass.  Each break lives
;;;; only in its own child process, so nothing needs restoring.  From the
;;;; repository root:
;;;;   sbcl --non-interactive --no-userinit --load t/tools/deliberate-breaks.lisp

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(push (uiop:getcwd) asdf:*central-registry*)
(ql:quickload "protocol-phi/test" :silent t)   ; so the break forms below can be read
(in-package #:protocol-phi-test)

(defparameter *breaks*
  '(("SWAP is no longer exported"
     (unexport 'phi:swap :protocol-phi)
     (exports-are-the-published-api))
    ("the PHI nickname is gone"
     (rename-package :protocol-phi "PROTOCOL-PHI" '("Q-PHI"))
     (package-names))
    ("FREDKIN goes back to one qubit (1.0.0's lambda list)"
     (progn (fmakunbound 'phi:fredkin)
            (defgeneric phi:fredkin (quantum-system qubit)))
     (generic-functions-have-published-lambda-lists alternate-names-share-lambda-lists))
    ("CX takes one register again (1.0.0's lambda list)"
     (progn (fmakunbound 'phi:cx)
            (defgeneric phi:cx (quantum-system quantum-register)))
     (generic-functions-have-published-lambda-lists alternate-names-share-lambda-lists))
    ("BARENCO's parameters reordered to (alpha phi theta)"
     (progn (fmakunbound 'phi:barenco)
            (defgeneric phi:barenco (quantum-system qubit[0] qubit[1] alpha phi theta)))
     (generic-functions-have-published-lambda-lists alternate-names-share-lambda-lists))
    ("CX's pass-on method is removed"
     (remove-method #'phi:cx (find-method #'phi:cx '() (list (find-class 'phi:quantum-system) (find-class t) (find-class t))))
     (generic-functions-have-published-lambda-lists alternate-names-pass-on))
    ("BARENCO passes PHI and ALPHA on swapped"
     (defmethod phi:barenco ((s phi:quantum-system) q0 q1 phi alpha theta)
       (phi:b[3] s q0 q1 alpha phi theta))
     (alternate-names-pass-on))
    ("H passes on to PAULI-X instead of HADAMARD"
     (defmethod phi:h ((s phi:quantum-system) q) (phi:pauli-x s q))
     (alternate-names-pass-on))
    ("X is the same function as PAULI-X"
     (setf (fdefinition 'phi:x) (fdefinition 'phi:pauli-x))
     (alternate-names-share-lambda-lists))
    ("a default method answers NIL for every receiver"
     (dolist (entry +generic-functions+)
       (let ((ll (gf-lambda-list entry)))
         (eval `(defmethod ,(gf-name entry) ((receiver t) ,@(rest ll))
                  (declare (ignorable ,@(remove '&rest (rest ll))))
                  nil))))
     (uncovered-calls-signal generic-functions-have-published-lambda-lists))
    ("an :AROUND method passes the arguments on reversed"
     (dolist (entry +generic-functions+)
       (unless (functor-p entry)
         (let ((args (rest (gf-lambda-list entry))))
           (eval `(defmethod ,(gf-name entry) :around ((receiver t) ,@args)
                    (call-next-method receiver ,@(reverse args)))))))
     (implementations-receive-their-calls))
    ("ROTATION's docstring loses its backslash again"
     (setf (documentation 'phi:rotation 'function) "R_{phi} Rotation Gate, a.k.a., phase-shift operator.")
     (docstrings-keep-tex-backslashes))
    ("HADAMARD has no docstring"
     (setf (documentation 'phi:hadamard 'function) nil)
     (generic-functions-are-documented))
    ("QUANTUM-STATE inherits from BLACKFIRE-OBJECT, skipping QUANTUM-OBJECT"
     (defclass phi:quantum-state (phi:blackfire-object) () (:metaclass phi:blackfire-class))
     (classes-have-published-structure))
    ("QUANTUM-OPERATION's OPERATOR slot loses its type"
     (defclass phi:quantum-operation (phi:quantum-object)
       ((phi::operator) (phi::arguments :type (vector phi:quantum-state *)))
       (:metaclass phi:blackfire-class))
     (classes-have-published-structure))
    ("VALIDATE-SUPERCLASS method removed"
     (remove-method #'validate-superclass
                    (find-method #'validate-superclass '()
                                 (list (find-class 'phi:blackfire-class) (find-class 'standard-class))))
     (blackfire-class-accepts-standard-superclasses subclasses-made-with-the-metaclass))
    ("STANDARD-CLASS subclasses accepted"
     (defmethod validate-superclass ((class standard-class) (superclass phi:blackfire-class)) t)
     (plain-subclasses-are-refused))
    ("QUANTUM-STATE can't be instantiated"
     (defmethod initialize-instance :before ((object phi:quantum-state) &key) (error "broken"))
     (every-class-makes-an-instance))
    ("every gate takes any number of arguments and answers NIL"
     (dolist (entry +generic-functions+)
       (unless (functor-p entry)
         (fmakunbound (gf-name entry))
         (eval `(defgeneric ,(gf-name entry) (quantum-system &rest arguments)))
         (eval `(defmethod ,(gf-name entry) ((s t) &rest arguments) (declare (ignore arguments)) nil))))
     (wrong-argument-counts-signal))
    ("QUANTUM-STATE-SPACE's STATES slot starts bound to NIL"
     (defclass phi:quantum-state-space (phi:quantum-object)
       ((phi::states :initform nil) (phi::index))
       (:metaclass phi:blackfire-class))
     (blackfire-class-is-a-standard-class))
    ("the system has no version (1.0.0's bug)"
     (setf (asdf:component-version (asdf:find-system "protocol-phi")) nil)
     (system-version-is-semver))
    ("a new export has no docs entry"
     (export (intern "TELEPORT" :protocol-phi) :protocol-phi)
     (docs-cover-exports))
    ("the docs parser reads every heading as \"## \", losing alternate names' main gates"
     (defun heading-level (line)
       (let ((hashes (and (plusp (length line)) (position #\Space line))))
         (and hashes (<= 2 hashes 3) (every (lambda (c) (char= c #\#)) (subseq line 0 hashes)) 2)))
     (docs-cover-exports docs-check-catches))))

(defun child-setup ()
  "Evals that load the library and its tests in a child SBCL.  Each is read
only after the ones before it have run, so later ones can name their packages."
  (list "(load (merge-pathnames \"quicklisp/setup.lisp\" (user-homedir-pathname)))"
        (format nil "(push ~S asdf:*central-registry*)" (namestring (uiop:getcwd)))
        "(ql:quickload \"protocol-phi/test\" :silent t)"
        "(in-package #:protocol-phi-test)"))

(defun child-script (break-form tests)
  "Evals for a child SBCL: load, break, run TESTS, print each verdict."
  (let ((*package* (find-package :cl-user)))
    (append (child-setup)
            (list (format nil "(handler-bind ((warning (function muffle-warning))) ~S)" break-form)
                  (format nil "(dolist (name (quote ~S))
  (format t \"~~&VERDICT ~~A ~~A~~%\" name
          (cl-falsify:result-verdict (first (cl-falsify:report-results (cl-falsify:run name :print nil))))))" tests)
                  "(uiop:quit 0)"))))

(defun run-child (evals)
  (uiop:run-program (list* "sbcl" "--noinform" "--non-interactive" "--no-userinit"
                           (loop for e in evals append (list "--eval" e)))
                    :output :string :error-output :output :ignore-error-status t))

(defun verdicts (output)
  (with-input-from-string (in output)
    (loop for line = (read-line in nil) while line
          when (and (> (length line) 8) (string= "VERDICT " line :end2 8))
            collect (subseq line 8))))

(let ((failures 0) (n 0))
  (dolist (b *breaks*)
    (destructuring-bind (description form tests) b
      (incf n)
      (let* ((vs (verdicts (run-child (child-script form tests))))
             (caught (and vs (every (lambda (v) (search "FALSIFIED" v)) vs) (= (length vs) (length tests)))))
        (unless caught (incf failures))
        (format t "~&~:[NOT CAUGHT~;caught    ~]  ~A~%~{            ~A~%~}" caught description vs))))
  (let* ((output (run-child (append (child-setup)
                                    (list "(format t \"~&VERDICT all ~A~%\" (cl-falsify:report-passed-p (cl-falsify:run (quote protocol-phi-test:all) :print nil)))"
                                          "(uiop:quit 0)"))))
         (clean (equal (verdicts output) '("all T"))))
    (format t "~&~D of ~D breaks caught; unbroken suite ~:[FAILED~;passes~]~%" (- n failures) n clean)
    (uiop:quit (if (and clean (zerop failures)) 0 1))))
