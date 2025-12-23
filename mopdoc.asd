;;;; mopdoc.asd --- Add documentation to MOP

(defsystem #:mopdoc
  :author ("凉凉")
  :license "LGPL"
  :version "0.0.0"
  :description "Add documentation to MOP"
  :long-description
  "Load MOPDoc, and read the MOP documentation in LISP with `documentation'. "
  :depends-on (:closer-mop)
  :components ((:file "mopdoc.lisp")))

;;;; mopdoc.asd ends here
