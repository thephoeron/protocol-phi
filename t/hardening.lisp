;;;; t/hardening.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package #:protocol-phi-test)

;;; The interface has no methods, so a call that no implementation covers
;;; must end in an error, never return a value.  The tests predict ERROR,
;;; not a narrower type: CLHS 7.6.6 has NO-APPLICABLE-METHOD signal an error
;;; of unspecified type, and implementations differ for a wrong argument
;;; count (SBCL signals a PROGRAM-ERROR, ECL a SIMPLE-ERROR).

(defclass bare-system (phi:quantum-system) () (:metaclass phi:blackfire-class)
  (:documentation "A quantum system with no methods: an implementation that covers nothing."))

(defparameter +strangers+
  (list nil 42 -1.5d0 "qubit" :ket-0 #(0 1) '(0 . 1) #\q (make-instance 'standard-object))
  "Objects that are no implementation's receiver.")

(deftest uncovered-calls-signal
    (:suite hardening :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "A published generic function called on a receiver no method covers signals an error")
  (with-factors ((entry (generic-functions))
                 (receiver (one-of (list* :bare :base +strangers+))))
    (let* ((object (case receiver
                     (:bare (make-instance 'bare-system))
                     (:base (make-instance (if (functor-p entry) 'phi:quantum-operator 'phi:quantum-system)))
                     (t receiver)))
           (args (draw (arguments (1- (gf-required-count entry))))))
      (expect-signals error (apply (gf-name entry) object args)))))

(defmacro define-spread-call (name limit)
  `(defun ,name (function arguments)
     "Call FUNCTION on ARGUMENTS with one direct FUNCALL.  CLISP 2.49.93+'s
APPLY drops extra arguments to a function with six or more required
parameters instead of signalling (issue 4), so wrong counts go through
FUNCALL, which every implementation checks."
     (ecase (length arguments)
       ,@(loop for n from 0 to limit
               collect `(,n (funcall function
                                     ,@(loop for i below n collect `(nth ,i arguments))))))))

(define-spread-call spread-call 12)

(deftest wrong-argument-counts-signal
    (:suite hardening :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "A published generic function called with too few arguments, or too many when it takes no &REST, signals an error even on a receiver its method covers")
  (with-factors ((entry (generic-functions)))
    (let* ((required (gf-required-count entry))
           (wrong (append (loop for n below required collect n)
                          (unless (gf-rest-p entry) (list (+ required 1) (+ required 2)))))
           (count (draw (one-of wrong)))
           (args (if (zerop count) (quote ()) (cons (recorder-for entry) (draw (arguments (1- count)))))))
      (observe :argument-count count)
      (expect-signals error (spread-call (gf-name entry) args)))))

(deftest plain-subclasses-are-refused
    (:suite hardening
     :claim "A STANDARD-CLASS class can't inherit from a protocol class: subclasses must name BLACKFIRE-CLASS as their metaclass (this records 1.0.0's behaviour).  ABCL 1.9.2 never calls VALIDATE-SUPERCLASS (issue 3), so there the subclass is accepted, and this test records that instead")
  (loop for (name) in (rest +classes+)
        do #-abcl
           (expect-signals error
                           (make-instance (ensure-class (make-symbol "PLAIN")
                                                        :metaclass 'standard-class
                                                        :direct-superclasses (list name)))
                           :description (format nil "a STANDARD-CLASS subclass of ~S" name))
           #+abcl
           (expect (typep (make-instance (ensure-class (make-symbol "PLAIN")
                                                       :metaclass 'standard-class
                                                       :direct-superclasses (list name)))
                          name)
                   (format nil "ABCL accepts a STANDARD-CLASS subclass of ~S" name))))

(deftest blackfire-class-is-a-standard-class
    (:suite hardening
     :claim "BLACKFIRE-CLASS is a subclass of STANDARD-CLASS, so slot access, MAKE-INSTANCE and CHANGE-CLASS work on its instances as on standard objects")
  (expect (subtypep 'phi:blackfire-class 'standard-class))
  (let* ((space (make-instance 'phi:quantum-state-space)))
    (expect (not (slot-boundp space 'phi::states)) "a slot with no initform starts unbound")
    (setf (slot-value space 'phi::states) '(:ket-0 :ket-1))
    (expect-equal '(:ket-0 :ket-1) (slot-value space 'phi::states))
    (change-class space 'phi:quantum-state)
    (expect (typep space 'phi:quantum-state) "CHANGE-CLASS moves it to another protocol class")))
