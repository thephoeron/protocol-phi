;;;; t/docs.lisp

;;;; Copyright (c) 2022--2026, "the Phoeron" Colin J.E. Lupton <thephoeron@protonmail.com>
;;;; Released under the MIT License. See protocol-phi/LICENSE for more information.

(in-package #:protocol-phi-test)

;;; The documentation can't fall behind the API: every external symbol of
;;; PROTOCOL-PHI has an entry in docs/ with an example, and every alternate
;;; gate name's entry sits under its main gate's.  The format follows
;;; cl-falsify's docs and their self-test.
;;;
;;; An entry is a "## " or "### " heading whose section holds a "**Kind:**"
;;; line; its heading names its symbols, separated by commas.  A section
;;; runs to the next heading of either level.  A "### " entry may rely on an
;;; example in the "## " entry it sits under.  (Whether each example gives
;;; the values the page shows was checked when the docs were written, by
;;; running every page's examples in order in a fresh image; that needs an
;;; image per page, so it isn't part of this suite.)

(defsuite docs :parent all
  :documentation "The API documentation in docs/ against the package.")

(defun docs-directory ()
  (asdf:system-relative-pathname "protocol-phi" "docs/"))

(defun heading-level (line)
  (cond ((and (>= (length line) 4) (string= "### " line :end2 4)) 3)
        ((and (>= (length line) 3) (string= "## " line :end2 3)) 2)))

(defun heading-names (line)
  "The symbol names a heading lists, upcased: backslashes dropped, each
comma-separated item's first word."
  (let ((text (remove #\\ (subseq line (if (= (heading-level line) 3) 4 3)))))
    (loop for item in (uiop:split-string text :separator ",")
          for word = (first (uiop:split-string (string-trim " `" item) :separator " "))
          when (plusp (length word)) collect (string-upcase (string-trim "`" word)))))

(defun docs-sections (path)
  "Each heading of the page at PATH as (level names text parent-text
parent-names), where TEXT runs to the next heading, and PARENT-TEXT and
PARENT-NAMES are those of the enclosing \"## \" section."
  (let ((lines (uiop:split-string (uiop:read-file-string path :external-format uiop:*utf-8-external-format*)
                                  :separator '(#\Newline)))
        (sections '())
        (current nil)
        (parent-text "")
        (parent-names '()))
    (flet ((finish ()
             (when current
               (destructuring-bind (level names body) current
                 (let ((text (format nil "~{~A~%~}" (reverse body))))
                   (when (= level 2) (setf parent-text text parent-names names))
                   (push (if (= level 3)
                             (list level names text parent-text parent-names)
                             (list level names text "" '()))
                         sections))))))
      (dolist (line lines)
        (let ((level (heading-level line)))
          (if level
              (progn (finish) (setf current (list level (heading-names line) '())))
              (when current (push line (third current))))))
      (finish))
    (nreverse sections)))

(defun docs-entries (paths)
  "A hash table from each documented name to (has-example parent-names)."
  (let ((entries (make-hash-table :test 'equal)))
    (dolist (path paths entries)
      (dolist (section (docs-sections path))
        (destructuring-bind (level names text parent-text parent-names) section
          (when (search "**Kind:**" text)
            (let ((example (or (search "```lisp" text)
                               (and (= level 3) (search "**Kind:**" parent-text)
                                    (search "```lisp" parent-text)))))
              (dolist (name names)
                (setf (gethash name entries)
                      (list (or (first (gethash name entries)) (and example t))
                            parent-names))))))))))

(defun docs-coverage (entries)
  "Three lists of names: exported symbols without an entry, those whose
entry has no example, and alternate names whose entry isn't under their
main gate's."
  (let ((missing '()) (no-example '()) (misplaced '()))
    (do-external-symbols (s :protocol-phi)
      (let ((entry (gethash (symbol-name s) entries)))
        (cond ((null entry) (push (symbol-name s) missing))
              ((not (first entry)) (push (symbol-name s) no-example)))))
    (loop for (alias main) in +alternate-names+
          for entry = (gethash (symbol-name alias) entries)
          unless (and entry (member (symbol-name main) (second entry) :test #'string=))
            do (push (symbol-name alias) misplaced))
    (values (sort missing #'string<) (sort no-example #'string<) (sort misplaced #'string<))))

(deftest docs-cover-exports
    (:suite docs
     :claim "Every exported symbol has a docs entry with an example, and every alternate name's entry is under its main gate's")
  ;; Not PROBE-FILE, which CLISP refuses for a directory.
  (unless (uiop:directory-exists-p (docs-directory))
    (skip-test "docs/ isn't next to the system"))
  (multiple-value-bind (missing no-example misplaced)
      (docs-coverage (docs-entries (uiop:directory-files (docs-directory) "*.md")))
    (expect-equal '() missing :description "exported symbols without an entry")
    (expect-equal '() no-example :description "entries without an example")
    (expect-equal '() misplaced :description "alternate names not under their main gate")))

(deftest docs-check-catches
    (:suite docs
     :claim "The check finds a missing entry, a missing example and a misplaced alternate name")
  ;; The parser on a page written here, so the check itself can fail.
  (let ((path (merge-pathnames (format nil "protocol-phi-docs-~D.md" (random 1000000000))
                               (uiop:temporary-directory))))
    (unwind-protect
         (progn
           (with-open-file (s path :direction :output :if-exists :supersede
                                   :external-format uiop:*utf-8-external-format*)
             (format s "# Page~%~%## hadamard~%~%**Kind:** generic function.~%~%```lisp~%(h)~%```~%~%### h, `x`~%~%**Kind:** generic function.~%~%## pauli-y~%~%**Kind:** generic function.~%~%### q-gate~%~%See elsewhere.~%"))
           (let ((sections (docs-sections path)))
             (expect-equal '((2 ("HADAMARD")) (3 ("H" "X")) (2 ("PAULI-Y")) (3 ("Q-GATE")))
                           (mapcar (lambda (s) (list (first s) (second s))) sections)
                           :description "headings and their names")
             (expect-equal '("HADAMARD") (fifth (second sections))
                           :description "a ### entry knows its ## entry")
             (expect (not (search "**Kind:**" (third (fourth sections))))
                     "a pointer without **Kind:** isn't an entry"))
           (let ((entries (docs-entries (list path))))
             (multiple-value-bind (missing no-example misplaced) (docs-coverage entries)
               (expect (member "PAULI-X" missing :test #'string=) "PAULI-X has no entry here")
               (expect (not (member "HADAMARD" missing :test #'string=)) "HADAMARD has one")
               (expect-equal '("PAULI-Y") no-example :description "PAULI-Y's entry has no example")
               (expect (not (member "H" misplaced :test #'string=)) "H is under HADAMARD")
               (expect (member "X" misplaced :test #'string=) "X is not under PAULI-X"))))
      (delete-file path))))
