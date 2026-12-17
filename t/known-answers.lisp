;;;; t/known-answers.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package #:protocol-phi-test)

(defun external-symbols (package)
  (let ((symbols '()))
    (do-external-symbols (s package) (push s symbols))
    symbols))

(deftest exports-are-the-published-api
    (:suite known-answers
     :claim "PROTOCOL-PHI exports every published generic function and class, and nothing else")
  (let ((published (append (mapcar #'gf-name +generic-functions+) (mapcar #'first +classes+)))
        (exported (external-symbols :protocol-phi)))
    (expect-equal 79 (length published) :description "the tables list 71 generic functions and 8 classes")
    (expect-equal '() (set-difference published exported) :description "published but not exported")
    (expect-equal '() (set-difference exported published) :description "exported but not published")))

(deftest package-names
    (:suite known-answers :claim "The package is PROTOCOL-PHI, with the one nickname PHI")
  (let ((package (find-package :protocol-phi)))
    (expect-equal "PROTOCOL-PHI" (package-name package))
    (expect-equal '("PHI") (package-nicknames package))
    (expect (eq package (find-package :phi)))))

(deftest generic-functions-have-published-lambda-lists
    (:suite known-answers
     :claim "Each published name is a generic function with the published lambda list; a main name has no methods of its own, and an alternate name has exactly one, on QUANTUM-SYSTEM")
  (dolist (entry +generic-functions+)
    (let ((name (gf-name entry)))
      (when (expect (and (fboundp name) (typep (fdefinition name) 'generic-function))
                    (format nil "~S is a generic function" name))
        (let ((gf (fdefinition name)))
          (expect-equal (names-of (gf-lambda-list entry))
                        (names-of (generic-function-lambda-list gf))
                        :description (format nil "lambda list of ~S" name))
          (expect-equal (if (assoc name +alternate-names+) '((phi:quantum-system)) '())
                        (mapcar (lambda (m) (mapcar (lambda (s) (and (typep s 'class) (class-name s)))
                                                    (remove (find-class t) (method-specializers m))))
                                (remove-if (lambda (m) (some (lambda (s) (member (and (typep s 'class) (class-name s))
                                                                                 '(recording-system recording-operator
                                                                                   main-only-system)))
                                                             (method-specializers m)))
                                           (generic-function-methods gf)))
                        :description (format nil "~S's own methods, by specializer" name)))))))

(deftest alternate-names-share-lambda-lists
    (:suite known-answers
     :claim "Each alternate name is a separate generic function with exactly its main name's lambda list, parameter names included")
  (loop for (alias main) in +alternate-names+
        do (expect (not (eq (fdefinition alias) (fdefinition main)))
                   (format nil "~S is its own generic function" alias))
           (expect-equal (names-of (generic-function-lambda-list (fdefinition main)))
                         (names-of (generic-function-lambda-list (fdefinition alias)))
                         :description (format nil "lambda list of ~S matches ~S" alias main))))

(deftest alternate-name-methods-take-precedence
    (:suite known-answers
     :claim "An implementation's own method on an alternate name, for its subclass of QUANTUM-SYSTEM, runs instead of the pass-on method")
  (loop for (alias) in +alternate-names+
        do (let* ((entry (assoc alias +generic-functions+))
                  (receiver (make-instance 'recording-system))
                  (args (make-list (1- (gf-required-count entry)) :initial-element :q)))
             (expect-equal (list* :called alias receiver args) (apply alias receiver args)
                           :description (format nil "~S runs the implementation's method" alias)))))

(deftest generic-functions-are-documented
    (:suite known-answers :claim "Every generic function has a non-empty docstring")
  (dolist (entry +generic-functions+)
    (let ((doc (documentation (gf-name entry) 'function)))
      (expect (and (stringp doc) (plusp (length doc)))
              (format nil "~S has a docstring" (gf-name entry))))))

(deftest docstrings-keep-tex-backslashes
    (:suite known-answers
     :claim "Docstrings that write TeX keep their backslashes (1.0.0 lost them: \"R_{phi}\")")
  (loop for (name fragment) in '((phi:rotation "R_{\\phi}")
                                 (phi:pi/8 "{\\pi}/8")
                                 (phi:t-dagger "T^{\\dagger}")
                                 (phi:pi/4 "{\\pi}/4")
                                 (phi:sdg "S^{\\dagger}")
                                 (phi:d-theta "D_{\\theta}"))
        do (expect (search fragment (documentation name 'function))
                   (format nil "~S's docstring contains ~A" name fragment))))

(defun same-type-p (a b)
  (and (subtypep a b) (subtypep b a)))

(deftest classes-have-published-structure
    (:suite known-answers
     :claim "Each published class has the published metaclass, direct superclasses and direct slots with their types")
  (loop for (name metaclass supers slots) in +classes+
        for class = (find-class name nil)
        do (when (expect class (format nil "~S is a class" name))
             (expect-equal metaclass (class-name (class-of class))
                           :description (format nil "metaclass of ~S" name))
             (expect-equal supers (mapcar #'class-name (class-direct-superclasses class))
                           :description (format nil "direct superclasses of ~S" name))
             (let ((direct (class-direct-slots class)))
               (expect-equal (mapcar (lambda (s) (symbol-name (first s))) slots)
                             (mapcar (lambda (s) (symbol-name (slot-definition-name s))) direct)
                             :description (format nil "direct slots of ~S" name))
               (loop for (nil type) in slots
                     for slot in direct
                     do (expect (same-type-p type (slot-definition-type slot))
                                (format nil "slot ~S of ~S has type ~S"
                                        (slot-definition-name slot) name type)))))))

(deftest every-class-makes-an-instance
    (:suite known-answers :claim "MAKE-INSTANCE of each published class other than the metaclass returns an instance of it")
  (loop for (name) in (rest +classes+)
        do (expect (typep (make-instance name) name) (format nil "an instance of ~S" name))))

(deftest blackfire-class-accepts-standard-superclasses
    (:suite known-answers
     :claim "VALIDATE-SUPERCLASS answers true for a BLACKFIRE-CLASS over a STANDARD-CLASS superclass")
  (let ((class (find-class 'phi:quantum-object)))
    (expect (validate-superclass class (find-class 'standard-object)))
    (expect (validate-superclass class (find-class 'phi:blackfire-object)))))

(deftest system-version-is-semver
    (:suite known-answers
     :claim "ASDF reads the system's version from VERSION as a SemVer string (1.0.0's VERSION read as a symbol, so ASDF had no version)")
  (let ((version (asdf:component-version (asdf:find-system "protocol-phi"))))
    (when (expect (stringp version) "the version is a string")
      (expect (uiop:parse-version version nil) "ASDF parses it")
      (expect (= 2 (count #\. version)) "it has three parts")
      (expect-equal version
                    (uiop:read-file-form (asdf:system-relative-pathname "protocol-phi" "VERSION"))
                    :description "it is the VERSION file's form"))))
