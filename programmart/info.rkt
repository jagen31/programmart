#lang info

(define collection 'multi)

(define version "0.1")

(define deps
  '("programmart-lib"
    "programmart-doc"))
(define build-deps '())

(define implies '("programmart-lib"
                  "programmart-doc"))

(define pkg-desc "Concert programs for facade, in Rhombus (experimental) -- the metapackage")

(define license 'MIT)
