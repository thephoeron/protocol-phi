;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package :cl-user)

(defpackage protocol-phi/asdf
  (:use cl asdf uiop))

(in-package :protocol-phi/asdf)

(defsystem protocol-phi
  :name "PROTOCOL-PHI"
  :description "Generic interface for defining virtual quantum systems in Common Lisp."
  :author "\"the Phoeron\" Colin J.E. Lupton"
  :source-control "https://github.com/thephoeron/protocol-phi/"
  :bug-tracker "https://github.com/thephoeron/protocol-phi/issues/"
  :mailto "thephoeron@protonmail.com"
  :version (:read-file-form "VERSION")
  :license "MIT"
  :depends-on (closer-mop)
  :serial t
  :components ((:file "package")
               (:file "quantum-objects")
               (:file "generic-api"))
  :in-order-to ((test-op (test-op "protocol-phi/test"))))

(defsystem protocol-phi/test
  :name "PROTOCOL-PHI/TEST"
  :description "The cl-falsify test suite for PROTOCOL-PHI."
  :author "\"the Phoeron\" Colin J.E. Lupton"
  :mailto "thephoeron@protonmail.com"
  :version (:read-file-form "VERSION")
  :license "MIT"
  :depends-on (protocol-phi closer-mop cl-falsify)
  :serial t
  :pathname "t/"
  :components ((:file "package")
               (:file "suite")
               (:file "known-answers")
               (:file "properties")
               (:file "hardening")
               (:file "docs"))
  :perform (test-op (op c)
             (symbol-call :cl-falsify :test-system "PROTOCOL-PHI-TEST:ALL")))
