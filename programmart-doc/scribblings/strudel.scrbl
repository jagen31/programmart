#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/strudel open
      danceart open
      programmart open
      programmart/script open
      programmart/midimap open
      programmart/strudel open)

@(def ev = make_programmart_eval())
@(def tonart_doc = ModulePath 'lib("tonart4/scribblings/tonart4.scrbl")')

@title(~tag: "strudel"){Strudel}

@docmodule(programmart/strudel)

The @rhombusmodname(programmart/strudel) library realizes a program as
code for @hyperlink("https://strudel.cc"){Strudel}, a live-coding
environment that runs in a web browser. The music of each section is
converted in the same way as by
@rhombus(music_strudel, ~at facade/af); see the
@secref(~doc: tonart_doc, "strudel") chapter of Tonart's manual. The
library also provides @rhombus(strudel, ~at facade/af),
@rhombus(strudel_suffix, ~at facade/af),
@rhombus(patch, ~at facade/af), and
@rhombus(instrument, ~at facade/af).

@doc(
  art.realizer 'program_strudeler'
){

 Produces a string of Strudel code. Each section has a function that
 starts it and stops the others, named after the section, such as
 @tt{opening_scene}. The first section is playing at the start. To
 switch, call another section's function near the end of the code, and
 evaluate the code again.

 Starting a section also changes what Strudel shows:

 @itemlist(

  @item{the section's @rhombus(tempo, ~at facade/af), or else the
   program's;}

  @item{its @rhombus(bg, ~at facade/af) color, and its
   @rhombus(art_title, ~at facade/af) in its
   @rhombus(fg, ~at facade/af) color;}

  @item{its dance, if the music has
   @rhombus(arm_diagram, ~at facade/af)s, as a strip of figures that
   scrolls with the music;}

  @item{its @rhombus(midimap, ~at facade/af), so that a controller's
   buttons do something different in each section.}

 )

 The scripts are included as comments.

@examples(
  ~eval: ev
  ~defn:
    define_art show:
      at [section opening]:
        art_title "Opening"
        tempo 90
        music:
          instrument "sawtooth"
          at [voice melody]:
            consecutive [1, note c 0 4] [1, note e 0 4]
      at [section drums]:
        strudel "s(\"bd*2\")"
    fun part(source, start):
      // the code from `start` to the end
      rkt.#{substring}(source, rkt.#{caar}(rkt.#{regexp-match-positions}(rkt.#{regexp-quote}(start), source)))
  ~repl:
    println(part(realize program_strudeler: show, "const opening_melody"))
)

 The figures of a dance are images, and Strudel must be able to find
 them. They are written to @filepath{strudel-figures}, and copied to the
 directory named by the @tt{STRUDEL_PUBLIC_IMG} environment variable,
 which should be the @filepath{website/public/img} directory of a
 Strudel that is running on the same computer. If the variable is not
 set, that directory of a Strudel in @filepath{~/git/strudel} is used, if
 there is one.

}

@doc(
  art.object 'strudel_sequence'
  art.object 'strudel_sequence $gap'
  art.object 'strudel_sequence $gap $plays'
){

 Plays all of the sections in order, instead of one at a time. Each
 section plays @rhombus(plays) times, or twice by default, and there are
 at least @rhombus(gap) seconds, or 5 by default, between sections. The
 sequence repeats.

}

@close_eval(ev)
