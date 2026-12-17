;;;; t/tools/check-doc-examples.lisp
;;;;
;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.
;;;;
;;;; From the repository root, one page per fresh SBCL:
;;;;   for p in docs/*.md; do sbcl --script t/tools/check-doc-examples.lisp $p; done
;;;;
;;;; Run the ```lisp blocks of one docs page, in order, in this (fresh)
;;;; image with PROTOCOL-PHI loaded, and compare each value shown on a
;;;; "=> " line with what the form before it returned.  Consecutive "=> "
;;;; lines are that form's multiple values.  Prints one line per check and
;;;; a summary; exits 1 if anything differs or signals.

(load (merge-pathnames "quicklisp/setup.lisp" (user-homedir-pathname)))
(push (uiop:getcwd) asdf:*central-registry*)
(ql:quickload "protocol-phi" :silent t)

(defun slurp (p)
  (with-open-file (s p :external-format :utf-8)
    (let ((str (make-string (file-length s))))
      (subseq str 0 (read-sequence str s)))))

(defun lines (text)
  (loop with start = 0
        for nl = (position #\Newline text :start start)
        collect (subseq text start (or nl (length text)))
        while nl do (setf start (1+ nl))))

(defun blocks (text)
  "Each ```lisp block of TEXT as a list of its lines."
  (let ((out '()) (current nil) (inside nil))
    (dolist (line (lines text))
      (cond ((and (not inside) (string= (string-trim " " line) "```lisp"))
             (setf inside t current '()))
            ((and inside (string= (string-trim " " line) "```"))
             (push (reverse current) out) (setf inside nil))
            (inside (push line current))))
    (reverse out)))

(defvar *checked* 0)
(defvar *failed* 0)

(defun run-buffer (buffer expected)
  "Evaluate the forms in BUFFER; compare the last one's values with EXPECTED."
  (let ((values '()) (pos 0))
    (handler-case
        (loop (multiple-value-bind (form next) (read-from-string buffer nil :eof :start pos)
                (when (eq form :eof) (return))
                (setf pos next values (multiple-value-list (eval form)))))
      (error (e)
        (incf *failed*)
        (format t "~&SIGNALLED ~A: ~A~%   in: ~A~%" (type-of e) e (string-trim '(#\Newline #\Space) buffer))
        (return-from run-buffer)))
    (when expected
      (incf *checked*)
      (let ((got (let ((*print-pretty* nil) (*print-case* :upcase))
                   (mapcar #'prin1-to-string values))))
        (if (equal got expected)
            (format t "~&ok   ~{~A~^ ~}~%" got)
            (progn (incf *failed*)
                   (format t "~&DIFF expected ~S~%     got      ~S~%   in: ~A~%"
                           expected got (string-trim '(#\Newline #\Space) buffer))))))))

(let ((page (first (uiop:command-line-arguments)))
      (*package* (find-package :cl-user)))
  (dolist (block (blocks (slurp page)))
    (let ((buffer (make-string-output-stream)) (expected '()) (pending nil))
      (flet ((flush ()
               (when pending
                 (run-buffer (get-output-stream-string buffer) (reverse expected))
                 (setf expected '() pending nil))))
        (dolist (line block)
          (if (and (>= (length line) 3) (string= "=> " line :end2 3))
              (progn (push (subseq line 3) expected) (setf pending t))
              (progn (flush) (write-line line buffer))))
        (flush)
        (let ((rest (get-output-stream-string buffer)))
          (when (plusp (length (string-trim '(#\Newline #\Space) rest)))
            (run-buffer rest nil))))))
  (format t "~&~A: ~D values checked, ~D problems~%" page *checked* *failed*)
  (uiop:quit (if (zerop *failed*) 0 1)))
