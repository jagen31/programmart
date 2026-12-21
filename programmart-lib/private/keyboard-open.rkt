#lang racket/base

;; Loads the player window only when it is opened, so that a program with a
;; keymap can be compiled and realized without a display or a MIDI system.

(require racket/lazy-require)
(lazy-require ["keyboard-window.rkt" (open-keyboard-string)])
(provide open-keyboard-string)
