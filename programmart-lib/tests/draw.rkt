#lang racket/base

;; spaces between styled runs of text in a drawn program

(require racket/class rackunit
         programmart/private/dl-draw)

(define (width-of . spans)
  ;; the column after the last one that has ink
  (define bmp (display-list->bitmap `((para left ,@spans))))
  (define w (send bmp get-width))
  (define h (send bmp get-height))
  (define px (make-bytes (* 4 w h)))
  (send bmp get-argb-pixels 0 0 w h px)
  (for*/fold ([m 0]) ([y (in-range h)] [x (in-range w)])
    (if (< (bytes-ref px (+ 1 (* 4 (+ x (* y w))))) 128) (max m (add1 x)) m)))

(define (t s) `(t ,s #f #f #f #f))
(define one-run (width-of (t "HOST. Good")))
(check-= (width-of (t "HOST.") (t " Good")) one-run 2)
(check-= (width-of (t "HOST. ") (t "Good")) one-run 2)
(check-= (width-of (t "HOST. ") (t " Good")) one-run 2)
(check-true (< (width-of (t "HOST.") (t "Good")) (- one-run 4)))
