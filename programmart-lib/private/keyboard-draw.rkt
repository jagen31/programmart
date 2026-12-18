#lang racket/base

;; Drawing a keyboard map (programmart/keyboard's realized data):
;;   (keyboard TITLE OUT-PORT-OR-#f ((key notes fulls) ...))
;;   notes : ((midi-num chan velocity) ...)
;;   fulls : ((status d1 d2) ...)
;; Shared by the player window (live, with held keys lit) and the scribble
;; realizer (a still PNG of the map).  racket/draw only, no GUI.

(require racket/class racket/draw racket/list racket/file)
(provide keyboard-size draw-keyboard keyboard-png shift-partner)

;; the drawn rows; mapped keys outside them (and not a shifted partner of one)
;; go in an extra row
(define ROWS
  (list (map (lambda (i) (format "f~a" i)) (range 1 13))
        (map string (string->list "`1234567890-="))
        (map string (string->list "qwertyuiop[]\\"))
        (map string (string->list "asdfghjkl;'"))
        (map string (string->list "zxcvbnm,./"))))
(define ROW-INDENT '(0 0 0.5 0.75 1.25))
(define LAYOUT-KEYS (apply append ROWS))

(define NAMES #("C" "C#" "D" "D#" "E" "F" "F#" "G" "G#" "A" "A#" "B"))
(define (note-name n) (format "~a~a" (vector-ref NAMES (modulo n 12)) (- (quotient n 12) 1)))

;; the same physical key with shift toggled (US layout)
(define SHIFT-PAIRS "`~1!2@3#4$5%6^7&8*9(0)-_=+[{]}\\|;:'\",<.>/?")
(define (shift-partner k)
  (cond
    [(not (= 1 (string-length k))) #f]
    [(char-alphabetic? (string-ref k 0))
     (define c (string-ref k 0))
     (string (if (char-upper-case? c) (char-downcase c) (char-upcase c)))]
    [else
     (define i (for/first ([c (in-string SHIFT-PAIRS)] [i (in-naturals)]
                           #:when (char=? c (string-ref k 0))) i))
     (and i (string (string-ref SHIFT-PAIRS (if (even? i) (add1 i) (sub1 i)))))]))

(define CELL 56)
(define GAP 4)
(define TITLE-H 26)

(define (rows-of keys)
  (define other
    (filter (lambda (k) (not (or (member k LAYOUT-KEYS) (member (shift-partner k) LAYOUT-KEYS))))
            (map car keys)))
  (if (null? other)
      (values ROWS ROW-INDENT)
      (values (append ROWS (list other)) (append ROW-INDENT '(0)))))

(define (keyboard-size data)
  (define-values (rows _i) (rows-of (cadddr data)))
  (values (+ GAP (* (+ CELL GAP) 14))
          (+ TITLE-H (* (+ CELL GAP) (length rows)) GAP)))

;; draw the map; `held?` lights keys, `header` is the top line
(define (draw-keyboard dc data held? header)
  (define keys (cadddr data))
  (define keymap (for/hash ([k (in-list keys)]) (values (car k) (cdr k))))
  (define-values (rows indents) (rows-of keys))
  (define (label k)
    (define ns (car (hash-ref keymap k)))
    (define fs (cadr (hash-ref keymap k)))
    (cond
      [(pair? ns)
       (if (null? (cdr ns))
           (note-name (car (car ns)))
           (format "~a+~a" (note-name (car (car ns))) (length (cdr ns))))]
      [(pair? fs) (format "~a msg" (length fs))]
      [else ""]))
  (define small (make-font #:size 10 #:family 'modern))
  (define big (make-font #:size 12 #:weight 'bold))
  (send dc set-smoothing 'aligned)
  (send dc set-font big)
  (send dc set-text-foreground "black")
  (send dc draw-text header GAP 4)
  (for ([row (in-list rows)] [indent (in-list indents)] [ri (in-naturals)])
    (define y (+ TITLE-H (* ri (+ CELL GAP))))
    (for ([k (in-list row)] [ci (in-naturals)])
      (define x (+ GAP (* (+ ci indent) (+ CELL GAP))))
      (define sk (shift-partner k))      ; the shifted binding shares the cell
      (define smapped? (and sk (member k LAYOUT-KEYS) (hash-has-key? keymap sk)))
      (define mapped? (or (hash-has-key? keymap k) smapped?))
      (send dc set-pen (if mapped? "black" "lightgray") (if mapped? 2 1) 'solid)
      (send dc set-brush (cond [(or (held? k) (and smapped? (held? sk))) "orange"]
                               [mapped? (make-color 250 248 235)]
                               [else "white"]) 'solid)
      (send dc draw-rounded-rectangle x y CELL CELL 6)
      (send dc set-text-foreground (if mapped? "black" "gray"))
      (send dc set-font small)
      (send dc draw-text (if (string=? k " ") "space" k) (+ x 4) (+ y 3))
      (when (hash-has-key? keymap k)
        (send dc set-font big)
        (define lbl (label k))
        (define-values (w _h _d _a) (send dc get-text-extent lbl))
        (send dc draw-text lbl (+ x (max 2 (/ (- CELL w) 2))) (+ y (if smapped? 18 24))))
      (when smapped?
        (send dc set-font small)
        (define lbl (format "⇧ ~a" (label sk)))
        (define-values (w _h _d _a) (send dc get-text-extent lbl))
        (send dc draw-text lbl (+ x (max 2 (/ (- CELL w) 2))) (+ y 36))))))

;; the map as a PNG under `dir` (named by content, so unchanged maps reuse it);
;; returns the absolute path
(define (keyboard-png data dir)
  (make-directory* dir)
  (define-values (w h) (keyboard-size data))
  (define bm (make-bitmap w h))
  (define dc (new bitmap-dc% [bitmap bm]))
  (send dc set-background "white")
  (send dc clear)
  (draw-keyboard dc data (lambda (k) #f) (cadr data))
  (define path (path->complete-path
                (build-path dir (format "keymap-~a.png" (abs (equal-hash-code data))))))
  (unless (file-exists? path) (send bm save-file path 'png))
  (path->string path))
