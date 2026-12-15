#!/usr/bin/env -S sbcl --script

(require :uiop)

(defun collect-ls-files (dir)
  (when (uiop:directory-exists-p dir)
    (append
     (remove-if-not (lambda (p) (string= (pathname-type p) "ls"))
                    (uiop:directory-files dir))
     (mapcan #'collect-ls-files (uiop:subdirectories dir)))))

(defun strip-trailing-slash (s)
  (if (> (length s) 1)
      (string-right-trim "/" s)
      s))

(defun compile-ls-file (file root dist-dir)
  (let* ((rel (uiop:enough-pathname file root))
         (rel-dir (uiop:pathname-directory-pathname rel))
         (out-dir (uiop:merge-pathnames* rel-dir dist-dir))
         (cmd (list "lsc" "-c" "--no-header"
                    "-o" (strip-trailing-slash (uiop:native-namestring out-dir))
                    (uiop:native-namestring file))))
    (ensure-directories-exist out-dir)
    (multiple-value-bind (out err code)
        (uiop:run-program cmd
                          :output :interactive
                          :error-output :interactive
                          :ignore-error-status t)
      (declare (ignore out err))
      (unless (zerop code)
        (format *error-output* "~&build: failed to compile ~A (exit ~D)~%"
                (uiop:native-namestring rel) code)
        (uiop:quit code)))))

(defun main ()
  (let* ((root (uiop:ensure-directory-pathname (uiop:getcwd)))
         (entry (uiop:subpathname root "main.ls"))
         (dist-dir (uiop:subpathname root "dist/")))
    (unless (uiop:file-exists-p entry)
      (format *error-output* "~&build: main.ls not found; run this script from the repository root.~%")
      (uiop:quit 1))

    (when (uiop:directory-exists-p dist-dir)
      (uiop:delete-directory-tree dist-dir :validate t :if-does-not-exist :ignore))
    (ensure-directories-exist dist-dir)

    (let ((files (append (list entry)
                         (collect-ls-files (uiop:subpathname root "lib/"))
                         (collect-ls-files (uiop:subpathname root "src/")))))
      (dolist (file files)
        (format t "compiling ~A~%" (uiop:native-namestring (uiop:enough-pathname file root)))
        (compile-ls-file file root dist-dir))
      (format t "built ~D file~:P into ./dist~%" (length files)))))

(main)
