(defpackage :lem-tests/c-mode
  (:use :cl :rove :lem)
  (:import-from :lem-c-mode
                :calc-indent)
  (:import-from :lem-tests/utilities
                :lines))
(in-package :lem-tests/c-mode)

(defun calc-indents (text)
  "The column c-mode computes for each line of TEXT."
  (with-current-buffers ()
    (let ((buffer (make-buffer "*c-indent-test*" :temporary t)))
      (setf (current-buffer) buffer)
      (insert-string (buffer-point buffer) text)
      (change-buffer-mode buffer 'lem-c-mode:c-mode)
      (with-point ((p (buffer-point buffer)))
        (buffer-start p)
        (loop :collect (calc-indent (copy-point p :temporary))
              :while (line-offset p 1))))))

(defun test-indent (text expected)
  (loop :for actual :in (calc-indents text)
        :for want :in expected
        :for line :from 1
        :do (ok (eql want actual)
                (format nil "Line ~D: expected ~A, got ~A" line want actual))))


(deftest brace-inside-paren
  (testing "a { opened inside ( indents one level from the line that opened it"
           (test-indent (lines "void f(void) {"
                               "    sg_setup(&(sg_desc){"
                               "        .environment.defaults = {"
                               "            .color_format = SG_PIXELFORMAT_RGBA8,"
                               "        },"
                               "        .logger.func = log_sokol"
                               "    });"
                               "}")
                        '(0 4 8 12 8 8 4 0))))

(deftest paren-continuation
  (testing "a line inside"
           (test-indent (lines "void f(void) {"
                               "    foo(1,"
                               "        2);"
                               "}")
                        '(0 4 8 0))))