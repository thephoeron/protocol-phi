;;;; t/properties.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package #:protocol-phi-test)

(deftest implementations-receive-their-calls
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "A method on any published generic function is called with exactly the arguments given, unchanged")
  (with-factors ((entry (generic-functions))
                 (extra (integers 0 3)))
    (let* ((receiver (recorder-for entry))
           (count (+ (1- (gf-required-count entry)) (if (gf-rest-p entry) extra 0)))
           (args (draw (arguments count)))
           (result (apply (gf-name entry) receiver args)))
      (observe :generic-function (gf-name entry))
      (expect-equal (list* :called (gf-name entry) receiver args) result :test #'eq-tree
                    :description "the method saw the receiver and arguments, each the same object"))))

(deftest alternate-names-pass-on
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "An alternate name called on a QUANTUM-SYSTEM with methods only on the main names reaches the main gate with the same receiver and arguments, unchanged")
  (with-factors ((pair (alternate-names)))
    (destructuring-bind (alias main) pair
      (let* ((receiver (make-instance 'main-only-system))
             (args (draw (arguments (1- (gf-required-count (assoc alias +generic-functions+))))))
             (result (handler-case (apply alias receiver args) (error () :signalled))))
        (observe :alternate-name alias)
        ;; Recorded as a prediction, not left to signal: the condition's
        ;; message names the fresh receiver, so a replay couldn't match it.
        (when (expect (not (eq result :signalled))
                      (format nil "~S reaches a method on a QUANTUM-SYSTEM" alias))
          (expect-equal (list* :main main receiver args) result :test #'eq-tree
                        :description "the main gate's method saw the receiver and arguments, each the same object"))))))

(defun eq-tree (a b)
  "EQUAL, but leaves compared with EQL, so a copied string or vector fails."
  (cond ((and (consp a) (consp b)) (and (eq-tree (car a) (car b)) (eq-tree (cdr a) (cdr b))))
        (t (eql a b))))

(defun protocol-classes ()
  (one-of (mapcar #'first (rest +classes+))))

(deftest subclasses-made-with-the-metaclass
    (:suite properties :trials 150 :evidence (:max-failure-rate 1/50)
     :claim "A chain of BLACKFIRE-CLASS classes on any protocol class or on STANDARD-OBJECT can be defined and instantiated, and its instances are of every class in the chain")
  (with-factors ((base (one-of (cons 'standard-object (mapcar #'first (rest +classes+)))))
                 (depth (integers 1 3)))
    (let ((chain (list (find-class base))))
      ;; A refused definition is recorded as a failed prediction, not as an
      ;; error, because the error's message names a fresh class and so would
      ;; differ on replay.
      (unless (expect (handler-case
                          (dotimes (i depth t)
                            (push (ensure-class (make-symbol (format nil "SUB-~D" i))
                                                :metaclass 'phi:blackfire-class
                                                :direct-superclasses (list (first chain)))
                                  chain))
                        (error () nil))
                      "every class in the chain can be defined")
        (return-from subclasses-made-with-the-metaclass))
      (let ((instance (make-instance (first chain))))
        (expect (eq (find-class 'phi:blackfire-class) (class-of (first chain))) "the leaf's metaclass is BLACKFIRE-CLASS")
        (dolist (class chain)
          (expect (typep instance class) (format nil "an instance of ~A" (class-name class))))
        (expect (eq (not (eq base 'standard-object)) (typep instance 'phi:blackfire-object))
                "the instance is a BLACKFIRE-OBJECT exactly when its chain starts at a protocol class")))))
