#!/usr/bin/env -S sbcl --script

(require :uiop)

(defparameter *ws-chars* '(#\Space #\Tab #\Newline #\Return))

(defun whitespace-p (ch)
  (member ch *ws-chars*))

(defun trim-ws (str)
  (string-trim *ws-chars* str))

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

(defun find-top-level-version (json)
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
                       (return-from find-top-level-version
                         (values old-ver val-pos after-val))))
                   (setf i next-i)))))
          (otherwise (incf i)))))
    (error "Top-level \"version\" key not found in package.json")))

(defun validate-version (ver label)
  (when (zerop (length ver))
    (error "~A version is empty" label))
  (when (or (find #\" ver) (find #\\ ver))
    (error "Invalid character in ~A version: ~S" label ver))
  ver)

(defun split-string (str sep)
  (loop with len = (length str)
        with start = 0
        for pos = (position sep str :start start)
        collect (subseq str start (or pos len))
        while pos
        do (setf start (1+ pos))))

(defun all-digits-p (s)
  (and (> (length s) 0)
       (every #'digit-char-p s)))

(defun parse-version-part (part)
  (if (all-digits-p part)
      (parse-integer part)
      part))

(defun parse-version (ver)
  (let* ((no-build (subseq ver 0 (or (position #\+ ver) (length ver))))
         (dash-pos (position #\- no-build))
         (core-str (if dash-pos (subseq no-build 0 dash-pos) no-build))
         (pre-str (when dash-pos (subseq no-build (1+ dash-pos))))
         (core-parts (mapcar #'parse-version-part (split-string core-str #\.)))
         (pre-parts (when pre-str
                      (mapcar #'parse-version-part (split-string pre-str #\.)))))
    (values core-parts pre-parts)))

(defun compare-part (a b)
  (cond
    ((and (integerp a) (integerp b))
     (cond ((> a b) 1) ((< a b) -1) (t 0)))
    ((and (integerp a) (stringp b)) -1)
    ((and (stringp a) (integerp b)) 1)
    (t
     (cond ((string> a b) 1) ((string< a b) -1) (t 0)))))

(defun compare-versions (v1 v2)
  (multiple-value-bind (c1 p1) (parse-version v1)
    (multiple-value-bind (c2 p2) (parse-version v2)
      (let ((max-core (max (length c1) (length c2))))
        (loop for i below max-core
              for a = (if (< i (length c1)) (nth i c1) 0)
              for b = (if (< i (length c2)) (nth i c2) 0)
              for cmp = (compare-part a b)
              unless (zerop cmp)
                do (return-from compare-versions cmp)))
      (cond
        ((and (null p1) (null p2)) 0)
        ((null p1) 1)
        ((null p2) -1)
        (t
         (let ((min-pre (min (length p1) (length p2))))
           (loop for i below min-pre
                 for a = (nth i p1)
                 for b = (nth i p2)
                 for cmp = (compare-part a b)
                 unless (zerop cmp)
                   do (return-from compare-versions cmp))
           (cond
             ((> (length p1) (length p2)) 1)
             ((< (length p1) (length p2)) -1)
             (t 0))))))))

(defun write-utf8-file (path content)
  (with-open-file (stream path
                          :direction :output
                          :if-exists :supersede
                          :external-format :utf-8)
    (write-string content stream)))

(defun main ()
  (handler-case
      (let* ((root (uiop:ensure-directory-pathname (uiop:getcwd)))
             (ver-path (uiop:subpathname root ".version"))
             (pkg-path (uiop:subpathname root "package.json")))
        (unless (uiop:file-exists-p ver-path)
          (error ".version not found; run this script from the repository root"))
        (unless (uiop:file-exists-p pkg-path)
          (error "package.json not found; run this script from the repository root"))
        (let* ((raw-dot-ver (uiop:read-file-string ver-path))
               (dot-ver (validate-version (trim-ws raw-dot-ver) ".version"))
               (raw-json (uiop:read-file-string pkg-path)))
          (multiple-value-bind (raw-pkg-ver val-pos after-val)
              (find-top-level-version raw-json)
            (let* ((pkg-ver (validate-version (trim-ws raw-pkg-ver) "package.json"))
                   (target-ver (if (>= (compare-versions dot-ver pkg-ver) 0)
                                   dot-ver
                                   pkg-ver))
                   (dot-changed nil)
                   (pkg-changed nil))
              (unless (string= raw-dot-ver target-ver)
                (write-utf8-file ver-path target-ver)
                (setf dot-changed t))
              (unless (string= raw-pkg-ver target-ver)
                (let ((updated-json (concatenate 'string
                                                 (subseq raw-json 0 (1+ val-pos))
                                                 target-ver
                                                 (subseq raw-json (1- after-val)))))
                  (write-utf8-file pkg-path updated-json)
                  (setf pkg-changed t)))
              (cond
                ((and (not dot-changed) (not pkg-changed))
                 (format t "already in sync at version ~A~%" target-ver))
                (t
                 (when dot-changed
                   (format t "updated .version: ~A -> ~A~%" dot-ver target-ver))
                 (when pkg-changed
                   (format t "updated package.json: ~A -> ~A~%" pkg-ver target-ver))))))))
    (error (e)
      (format *error-output* "~&sync-version: ~A~%" e)
      (uiop:quit 1))))

(main)
