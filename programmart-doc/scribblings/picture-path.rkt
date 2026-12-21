#lang racket/base

(require racket/runtime-path)
(provide picture-path)

(define-runtime-path pictures "pictures")
(define (picture-path name) (build-path pictures name))
