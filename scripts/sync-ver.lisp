#!/usr/bin/env -S sbcl --script

(require :uiop)

(defun whitespace-p (ch)
  (member ch '(#\Space #\Tab #\Newline #\Return)))

(defun skip-ws (str pos)
  (loop while (and (< pos (length str))
                   (whitespace-p (char str pos)))
        do (incf pos)
        finally (return pos)))

(defun read-json-string (str start)
  (let ((i (1+ start))
        (len (length str)))
    (loop while (< i len) do
      (let ((ch (char str i)))
        (cond
          ((char= ch #\\) (incf i 2))
          ((char= ch #\") (return-from read-json-string
                            (values (subseq str (1+ start) i) (1+ i))))
          (t (incf i)))))
    (error "Unterminated JSON string at offset ~D" start)))

(defun replace-top-level-version (json new-version)
  (let ((len (length json))
        (i 0)
        (depth 0))
    (loop while (< i len) do
      (let ((ch (char json i)))
        (case ch
          (#\{ (incf depth) (incf i))
          (#\} (decf depth) (incf i))
          (#\"
           (multiple-value-bind (text next-i) (read-json-string json i)
             (let ((after-ws (skip-ws json next-i)))
               (if (and (= depth 1)
                        (string= text "version")
                        (< after-ws len)
                        (char= (char json after-ws) #\:))
                   (let ((val-pos (skip-ws json (1+ after-ws))))
                     (unless (and (< val-pos len)
                                  (char= (char json val-pos) #\"))
                       (error "Top-level \"version\" value is not a JSON string"))
                     (multiple-value-bind (old-ver after-val)
                         (read-json-string json val-pos)
                       (return-from replace-top-level-version
                         (values (concatenate 'string
                                              (subseq json 0 (1+ val-pos))
                                              new-version
                                              (subseq json (1- after-val)))
                                 old-ver))))
                   (setf i next-i)))))
          (otherwise (incf i)))))
    (error "Top-level \"version\" key not found in package.json")))

(defun read-version-file (path)
  (unless (uiop:file-exists-p path)
    (error ".version not found; run this script from the repository root"))
  (let ((ver (string-trim '(#\Space #\Tab #\Newline #\Return)
                          (uiop:read-file-string path))))
    (when (zerop (length ver))
      (error ".version is empty"))
    (when (or (find #\" ver) (find #\\ ver))
      (error "Invalid character in .version: ~S" ver))
    ver))

(defun main ()
  (handler-case
      (let* ((root (uiop:ensure-directory-pathname (uiop:getcwd)))
             (ver-path (uiop:subpathname root ".version"))
             (pkg-path (uiop:subpathname root "package.json"))
             (new-ver (read-version-file ver-path)))
        (unless (uiop:file-exists-p pkg-path)
          (error "package.json not found; run this script from the repository root"))
        (let ((raw-json (uiop:read-file-string pkg-path)))
          (multiple-value-bind (updated old-ver)
              (replace-top-level-version raw-json new-ver)
            (if (string= old-ver new-ver)
                (format t "package.json already at version ~A~%" new-ver)
                (progn
                  (with-open-file (stream pkg-path
                                          :direction :output
                                          :if-exists :supersede
                                          :external-format :utf-8)
                    (write-string updated stream))
                  (format t "synced package.json version: ~A -> ~A~%" old-ver new-ver))))))
    (error (e)
      (format *error-output* "~&sync-version: ~A~%" e)
      (uiop:quit 1))))

(main)
