;;;; t/package.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package :cl-user)

;;; The test package does not use PROTOCOL-PHI: its one-letter exports (X,
;;; Y, Z, H, M, U) would shadow the test code's own variables.  Library
;;; symbols are written with the PHI: prefix.

(defpackage #:protocol-phi-test
  (:use #:closer-common-lisp #:cl-falsify)
  (:export #:all #:+generic-functions+ #:+classes+))
