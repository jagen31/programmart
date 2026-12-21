#lang info

(define collection "programmart")

(define version "0.1")

(define deps
  '("base"))
(define build-deps
  '("danceart-lib"
    "facade-doc"
    "facade-lib"
    "pict-lib"
    "programmart-lib"
    "rhombus"
    "rhombus-lib"
    "rhombus-pict"
    "rhombus-pict-lib"
    "rhombus-scribble-lib"
    "scribble-doc"
    "tonart4-doc"
    "tonart4-lib"))

(define scribblings
  '(("scribblings/programmart.scrbl" (multi-page) ("Rhombus Libraries"))))

;; needs LilyPond; run it by hand to make pictures/
(define compile-omit-paths '("scribblings/pictures.rhm"))
(define test-omit-paths '("scribblings/pictures.rhm"))

(define pkg-desc "documentation part of \"programmart\" -- concert programs for facade, in Rhombus (experimental)")

(define license 'MIT)
