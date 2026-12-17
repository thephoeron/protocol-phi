;;;; t/tools/coverage.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

;;;; Branch coverage of PROTOCOL-PHI under its cl-falsify suite, on SBCL with
;;;; sb-cover.  From the repository root:
;;;;   sbcl --non-interactive --no-userinit --load t/tools/coverage.lisp
;;;; writes an HTML report to ./coverage/.

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(require :sb-cover)
(push (uiop:getcwd) asdf:*central-registry*)
(ql:quickload "cl-falsify" :silent t)
(declaim (optimize sb-cover:store-coverage-data))
(ql:quickload "closer-mop" :silent t)
(asdf:load-system "protocol-phi" :force (quote ("protocol-phi")))
(declaim (optimize (sb-cover:store-coverage-data 0)))
(ql:quickload "protocol-phi/test" :silent t)
(cl-falsify:run 'protocol-phi-test:all)
(sb-cover:report (merge-pathnames "coverage/" (uiop:getcwd)))
(uiop:quit 0)
