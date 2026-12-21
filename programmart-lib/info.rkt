#lang info

(define collection "programmart")

(define version "0.1")

(define deps
  '("base"
    "danceart-lib"
    "draw-lib"
    "facade-lib"
    "gui-lib"
    "htdp-lib"
    "rhombus-draw-lib"
    "rhombus-lib"
    "rhombus-pict-lib"
    "scribble-lib"
    "tonart4-lib"))
(define build-deps '("rackunit-lib"))

(define pkg-desc "implementation (no documentation) part of \"programmart\" -- concert programs for facade, in Rhombus (experimental)")

(define license 'MIT)
