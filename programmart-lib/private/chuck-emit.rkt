#lang racket/base

;; ChucK emission for the Art-4 audio stack: turn timed TONES and/or MIDI notes
;; into one ChucK program.  Shared, pure Racket (no art/Rhombus dependency) so
;; both the Rhombus `music_chuck` realizer and the standalone score editor emit
;; identical ChucK -- one source of truth.
;;
;; Two note kinds, mixed freely in one program:
;;   tone event: (vector freq-hz  onset-sec dur-sec gain)       -> SawOsc => dac
;;   midi event: (vector midi-num onset-sec dur-sec chan vel)   -> MidiOut (IAC)
;;
;; Each note is one `spork`ed shred (wait onset, sound, stop), so overlaps are
;; natural polyphony; the main shred sleeps to the last note-off before the VM
;; exits.  MIDI goes to "IAC Driver Bus 1" (the port tonart3's realizer opens);
;; per-note channel is the seam organ registrations drive.

(require racket/list racket/string)

(provide note->midi note->freq chuck-source midi-events->string IAC-DEVICE)

;; serialize midi event vectors [num onset dur chan vel voice] as one
;; "num onset dur chan vel voice" line each (dur #false -> "#f", an instant
;; note-on).  A realizer returns a STRING (syntax-coercible), so this is how the
;; raw events cross from the realize into a player that bakes a MIDI file.
(define (midi-events->string evs)
  (string-join
   (for/list ([v (in-list evs)])
     (format "~a ~a ~a ~a ~a ~a"
             (vector-ref v 0) (vector-ref v 1)
             (if (vector-ref v 2) (vector-ref v 2) "#f")
             (vector-ref v 3) (vector-ref v 4) (vector-ref v 5)))
   "\n"))

(define IAC-DEVICE "IAC Driver Bus 1")

;; note -> MIDI number / frequency.  Matches tonart's 12-TET: C4 = 60, A4 = 440.
(define SEMIS #hasheq((c . 0) (d . 2) (e . 4) (f . 5) (g . 7) (a . 9) (b . 11)))
(define (note->midi letter acc oct)
  (+ (* 12 (+ oct 1)) (hash-ref SEMIS letter 0) acc))
(define (note->freq letter acc oct)
  (* 440.0 (expt 2.0 (/ (- (note->midi letter acc oct) 69) 12.0))))

(define TONE-FN
  (string-append
   "fun void _tone(float f, float g, dur on, dur len) {\n"
   "    on => now;\n"
   "    SawOsc o => dac;\n"
   "    f => o.freq;  g => o.gain;\n"
   "    len => now;\n"
   "    0.0 => o.gain;  o =< dac;\n"
   "}\n"))

(define MNOTE-FN
  (string-append
   "fun void _mnote(int num, int chan, int vel, dur on, dur len) {\n"
   "    on => now;\n"
   "    MidiMsg m;\n"
   "    (0x90 + (chan - 1)) => m.data1;  num => m.data2;  vel => m.data3;\n"
   "    mout.send(m);\n"
   "    len => now;\n"
   "    (0x80 + (chan - 1)) => m.data1;  num => m.data2;  0 => m.data3;\n"
   "    mout.send(m);\n"
   "}\n"))

;; note-ON only, no matching note-off.  Used for `instant` MIDI events: the
;; message is sent and left standing (e.g. an organ stop that latches on
;; note-on and only releases on a note-off we never send).
(define MON-FN
  (string-append
   "fun void _mon(int num, int chan, int vel, dur on) {\n"
   "    on => now;\n"
   "    MidiMsg m;\n"
   "    (0x90 + (chan - 1)) => m.data1;  num => m.data2;  vel => m.data3;\n"
   "    mout.send(m);\n"
   "}\n"))

(define (sec s) (exact->inexact (max 0 s)))
(define (dur-of v) (max 0.03 (vector-ref v 2)))

;; tones: list of (vector freq onset dur gain).  midis: list of (vector num
;; onset dur chan vel).  A midi vector whose dur is #false is an `instant`
;; event: note-ON only, no matching note-off (it latches).  Returns a complete
;; ChucK program (or "" if both empty).
(define (instant? v) (not (vector-ref v 2)))
(define (chuck-source tones midis [device IAC-DEVICE])
  (cond
    [(and (null? tones) (null? midis)) ""]
    [else
     (define held-midis (filter (lambda (v) (not (instant? v))) midis))
     (define inst-midis (filter instant? midis))
     (define tone-sporks
       (for/list ([e (in-list tones)])
         (format "spork ~~ _tone(~a, ~a, ~a::second, ~a::second);"
                 (exact->inexact (vector-ref e 0)) (exact->inexact (vector-ref e 3))
                 (sec (vector-ref e 1)) (sec (dur-of e)))))
     ;; a trailing `// v:VOICE` comment (harmless to ChucK) lets a caller keep or
     ;; drop a note by its source voice -- so voices can be isolated even when
     ;; several share a MIDI channel
     (define (vtag e) (if (> (vector-length e) 5) (format " // v:~a" (vector-ref e 5)) ""))
     ;; MIDI as a single main-shred TIMELINE WALK rather than one spork per note
     ;; fired at t=0.  Sporking every note up front means a big piece builds
     ;; hundreds of shreds in one instant and leaves them all queued, which drifts
     ;; real-time MIDI timing as the piece grows.  Instead the main shred advances
     ;; to each onset (`<delta>::second => now;`) and sporks the note THEN, with
     ;; on=0, so only the few currently-sounding notes are ever live.  Each spork
     ;; keeps its `// v:VOICE` tag (a non-spork `=> now;` line is never filtered),
     ;; so the player's by-voice filter still drops a note without losing its time.
     (define midi-evs
       (sort
        (append
         (for/list ([e (in-list held-midis)])
           (cons (sec (vector-ref e 1))
                 (format "spork ~~ _mnote(~a, ~a, ~a, 0::second, ~a::second);~a"
                         (vector-ref e 0) (vector-ref e 3) (vector-ref e 4)
                         (sec (dur-of e)) (vtag e))))
         (for/list ([e (in-list inst-midis)])
           (cons (sec (vector-ref e 1))
                 (format "spork ~~ _mon(~a, ~a, ~a, 0::second);~a"
                         (vector-ref e 0) (vector-ref e 3) (vector-ref e 4) (vtag e)))))
        < #:key car))
     (define-values (midi-walk last-onset)
       (for/fold ([acc '()] [prev 0.0] #:result (values (reverse acc) prev))
                 ([ev (in-list midi-evs)])
         (values (cons (cdr ev)
                       (cons (format "~a::second => now;" (exact->inexact (max 0.0 (- (car ev) prev))))
                             acc))
                 (car ev))))
     ;; hold long enough for the last note-off (held) / note-on (instant) to flush
     (define hold
       (+ 0.3 (apply max 0.0
                     (append (for/list ([e (in-list tones)])
                               (sec (+ (vector-ref e 1) (dur-of e))))
                             (for/list ([e (in-list held-midis)])
                               (sec (+ (vector-ref e 1) (dur-of e))))
                             (for/list ([e (in-list inst-midis)])
                               (sec (vector-ref e 1)))))))
     (define header
       (append
        (if (null? midis) '()
            (list "MidiOut mout;"
                  (format "if (!mout.open(~s)) { <<< \"could not open MIDI port ~a\" >>>; me.exit(); }"
                          device device)))
        (if (null? tones) '() (list (string-trim TONE-FN)))
        (if (null? held-midis) '() (list (string-trim MNOTE-FN)))
        (if (null? inst-midis) '() (list (string-trim MON-FN)))))
     ;; tones spork at t=0 (on=onset; they go to the dac, no timing pressure), then
     ;; the main shred walks the MIDI timeline, then holds out the final tail
     (string-join
      (append header tone-sporks midi-walk
              (list (format "~a::second => now;" (exact->inexact (max 0.0 (- hold last-onset))))))
      "\n")]))
