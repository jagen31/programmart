#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    meta_label:
      rhombus open
      tonart4 open
      programmart open
      programmart/script open
      programmart/scribble open
      programmart/audio open
      programmart/strudel open)

@(def ev = make_programmart_eval())

@title(~tag: "overview"){Overview}

This chapter builds a short concert to introduce the main parts of
Programmart.

@section(~tag: "overview-sections"){Sections}

A program that uses Programmart starts like this:

@rhombusblock(
  #,(@tt{@"#"lang rhombus/and_meta})
  import:
    tonart4 open
    programmart open
    programmart/script open
    programmart/scribble open
)

A concert is divided into sections, and the
@rhombus(section, ~at facade/af) coordinate says which one a form
belongs to. A section can have a title, a script, and music, among other
things. Using @rhombus(ix__, ~at facade/af) puts the forms in it in
order:

@examples(
  ~eval: ev
  ~defn:
    define_art concert:
      program_title "An Evening of Art"
      ix__:
        at [section welcome]:
          art_title "Welcome"
          script:
            line Host "Good evening, and welcome."
            stage_direction "the audience is seated"
        at [section round]:
          art_title "A Round"
          script:
            line Host "Please join in."
          music:
            tempo 90
            consecutive [1, note c 0 4] [1, note d 0 4] [1, note e 0 4] [1, note c 0 4]
  ~repl:
    println(realize program_text: concert)
)

@section(~tag: "overview-coordinates"){Separate Parts}

Since a form says where it belongs, the parts of a concert can be
written separately. These colors are not part of the concert, but each
one finds its section when the two are used together:

@examples(
  ~eval: ev
  ~defn:
    define_art colors:
      at [section welcome]: bg "goldenrod"
      at [section round]: bg "lightblue"
  ~repl:
    println(realize program_html:
              concert
              colors)
)

@section(~tag: "overview-realizing"){Print and Performance}

The @rhombus(program_png_pict, ~at facade/af) realizer from
@rhombusmodname(programmart/scribble) shows the printed program. A
section's music is shown as a score:

@rhombusblock(
  realize program_png_pict:
    concert
    colors
)

@(picture("concert.png"))

The same concert can be performed. The
@rhombus(program_performer, ~at facade/af) realizer from
@rhombusmodname(programmart/audio) produces a list of the things that
happen, in order, for a player to follow:

@examples(
  ~eval: ev
  ~repl:
    realize program_performer:
      concert
      rewrite_nested: note_to_tone
)

And @rhombus(program_strudeler, ~at facade/af) from
@rhombusmodname(programmart/strudel) produces code to paste into
Strudel, with a scene for each section.

@close_eval(ev)
