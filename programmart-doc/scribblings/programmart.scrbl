#lang rhombus/scribble/manual

@(import:
    meta_label:
      rhombus open
      programmart open)

@(def facade_doc = ModulePath 'lib("facade/scribblings/facade.scrbl")')
@(def tonart_doc = ModulePath 'lib("tonart4/scribblings/tonart4.scrbl")')

@title(~category: #'#{other-library}){Programmart: Concert Programs in Rhombus (Experimental)}

@docmodule(programmart)

@bold{This library is experimental.} Any part of its interface may change
or be removed in a later version, without an attempt at compatibility.
This manual describes version 0.1.

The @rhombusmodname(programmart) library is a language for concert
programs, built with @rhombusmodname(facade). A concert is a program of
sections that hold music, scripts, songs, and dances. The same concert
can be realized as a printed program with its scores, as a performance,
or as code for the Strudel live-coding environment.

This manual assumes some familiarity with facade's programs,
coordinates, rewriters, and realizers, which are introduced in the
@secref(~doc: facade_doc, "overview") chapter of facade's manual. Music
is written with @rhombusmodname(tonart4), which is described in
@docref(tonart_doc). The @rhombusmodname(programmart) module also
provides everything from @rhombusmodname(facade).

Making an image of a score requires
@hyperlink("https://lilypond.org"){LilyPond}. The parts of the library
that send MIDI messages directly from Racket work only on Mac OS.

@table_of_contents()

@include_section("overview.scrbl")
@include_section("programs.scrbl")
@include_section("scripts.scrbl")
@include_section("tables.scrbl")
@include_section("print.scrbl")
@include_section("audio.scrbl")
@include_section("strudel.scrbl")
@include_section("control.scrbl")
@include_section("dance.scrbl")
