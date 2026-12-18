#lang racket/base

;; The keyboard player: a window that turns computer-keyboard presses into live
;; MIDI (CoreMIDI, straight to the IAC bus -> GrandOrgue).  Its map is
;; programmart/keyboard's realized data (see keyboard-draw.rkt for the shape):
;; a key's notes sound while it is held, its full_midi is sent on press.

(require racket/class racket/gui/base racket/list
         "live-midi.rkt" "keyboard-draw.rkt")
(provide open-keyboard-string open-keyboard)

(define (open-keyboard-string s) (open-keyboard (read (open-input-string s))))

;; racket key code -> our key name: the character typed (so shift+z is "Z"),
;; or the key's name ("f1", "left")
(define (key-name code)
  (cond [(char? code) (string code)]
        [(symbol? code) (symbol->string code)]
        [else #f]))

(define (open-keyboard data #:on-close [on-close-thunk #f])
  (define-values (title out-port keys) (apply values (cdr data)))
  (define keymap (for/hash ([k (in-list keys)]) (values (car k) (cdr k))))
  (define (k-notes k) (car (hash-ref keymap k)))
  (define (k-fulls k) (cadr (hash-ref keymap k)))

  (define out (midi-out-open out-port))
  (define (send! msgs) (when (and out (pair? msgs)) (midi-out-send! out msgs)))

  (define held (make-hash))   ; key -> #t while down (ignores auto-repeat)
  (define (press! k)
    (when (and (hash-has-key? keymap k) (not (hash-has-key? held k)))
      (hash-set! held k #t)
      (send! (k-fulls k))
      (send! (for/list ([n (in-list (k-notes k))])
               (list (+ #x90 (sub1 (cadr n))) (car n) (caddr n))))
      (refresh!)))
  (define (release! k)
    (when (hash-has-key? held k)
      (hash-remove! held k)
      (send! (for/list ([n (in-list (k-notes k))])
               (list (+ #x80 (sub1 (cadr n))) (car n) 0)))
      (refresh!)))
  (define (release-all!)
    (for ([k (in-list (hash-keys held))]) (release! k)))
  (define chans
    (remove-duplicates (for*/list ([k (in-list keys)] [n (in-list (k-notes (car k)))]) (cadr n))))
  (define (panic!)
    (release-all!)
    (send! (for/list ([ch (in-list chans)]) (list (+ #xB0 (sub1 ch)) 123 0))))

  (define-values (width height) (keyboard-size data))
  (define header
    (format "~a  →  ~a   (esc = all notes off)"
            title (if out (midi-out-name out) "NO MIDI DESTINATION")))
  (define frame
    (new (class frame%
           (super-new)
           ;; all notes off and close (the preview calls this before opening another)
           (define/public (shutdown) (panic!) (send this show #f))
           (define/augment (on-close) (panic!) (when on-close-thunk (on-close-thunk))))
         [label (format "Keys — ~a" title)] [width width] [height height]))
  (define canvas
    (new (class canvas%
           (super-new)
           (define/override (on-char e)
             (define code (send e get-key-code))
             (cond
               [(and (send e get-meta-down) (memv code '(#\w #\q)))
                ;; same as closing the window (so a performance holding on it advances)
                (panic!) (send frame show #f) (when on-close-thunk (on-close-thunk))]
               [(send e get-meta-down) (void)]
               [(eq? code 'release)
                ;; let go of the key and its shifted partner, so releasing shift
                ;; first doesn't strand the note
                (define k (key-name (send e get-key-release-code)))
                (when k
                  (release! k)
                  (define p (shift-partner k))
                  (when p (release! p)))]
               [else
                (define k (key-name code))
                (cond
                  [(and (equal? k "escape") (not (hash-has-key? keymap "escape"))) (panic!)]
                  [k (press! k)])]))
           ;; switching away mid-note would strand it: let everything go
           (define/override (on-focus on?) (unless on? (release-all!))))
         [parent frame]
         [min-width width] [min-height height]
         [paint-callback (lambda (c dc)
                           (draw-keyboard dc data (lambda (k) (hash-has-key? held k)) header))]))
  (define (refresh!) (queue-callback (lambda () (send canvas refresh)) #f))

  (send frame show #t)
  (send canvas focus)
  frame)
