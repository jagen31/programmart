#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      pict.Pict
      tonart4 open
      programmart open
      programmart/script open
      programmart/song open
      programmart/resources open
      programmart/midimap open
      programmart/keyboard open
      programmart/dance open
      programmart/scribble open)

@(def ev = make_programmart_eval())
@(def scribble_doc = ModulePath 'lib("scribblings/scribble/scribble.scrbl")')

@title(~tag: "print"){Printed Programs}

@docmodule(programmart/scribble)

The @rhombusmodname(programmart/scribble) library realizes a program as
a document for @docref(scribble_doc), with a colored block for each
section.

A section that has notes is shown with a score, which requires LilyPond.
The images are written to a directory inside the current directory, and
LilyPond does not run again for a score that has not changed.

@doc(
  art.realizer 'program_scribbler'
){

 Produces a string of Scribble source for a program. Each section shows
 the following, in the order of their @rhombus(index, ~at facade/af)
 coordinates, and those without an index last:

 @itemlist(

  @item{each @rhombus(script, ~at facade/af) and
   @rhombus(song, ~at facade/af);}

  @item{a score of all of the section's notes, including those inside
   @rhombus(music, ~at facade/af) and other embeddings, with the
   section's @rhombus(image, ~at facade/af)s above the staves---or only
   the images, if it has no notes;}

  @item{each @rhombus(text, ~at facade/af) and
   @rhombus(program_rule, ~at facade/af);}

  @item{a picture of the section's @rhombus(midimap, ~at facade/af) and
   its @rhombus(keymap, ~at facade/af).}

 )

 A section that has none of these is left out, unless it has a title and
 there are other sections inside it. The images are written to
 @filepath{program-scores}.

@examples(
  ~eval: ev
  ~defn:
    fun after_setup(source):
      // the document, without the definitions at the start
      rkt.#{regexp-replace}(rkt.#{regexp}("^.*?(?=@title)"), source, "")
  ~repl:
    println(after_setup(realize program_scribbler:
                          program_title "An Evening"
                          at [section welcome]:
                            art_title "Welcome"
                            bg "goldenrod"
                            script:
                              line Host "Good evening."))
)

}

@doc(
  fun render_scribble_html(source :: String, dir :: String, name :: String)
    :: String
){

 Writes @rhombus(source), the result of
 @rhombus(program_scribbler, ~at facade/af), to a file called
 @rhombus(name) in the directory @rhombus(dir), and runs
 @exec{raco scribble} to make an HTML page beside it. The result is the
 path of the page.

@rhombusblock(
  render_scribble_html(realize program_scribbler: concert,
                       "pages", "concert")
)

}

@doc(
  art.realizer 'program_png_pict'
){

 Produces a @rhombus(Pict, ~annot) of the printed program. The images are
 written to @filepath{repl-picts}.

@examples(
  ~eval: ev
  ~repl:
    realize program_png_pict:
      program_title "An Evening"
      at [section welcome]:
        art_title "Welcome"
        bg "goldenrod"
        script:
          line Host "Good evening."
)

}

@doc(
  art.realizer 'program_pict'
){

 Produces a @rhombus(Pict, ~annot) of the structure of a program: its
 sections, their scripts, and the notes of each voice. It does not use
 LilyPond, so it is a quick way to check a program that has music.

@examples(
  ~eval: ev
  ~repl:
    realize program_pict:
      program_title "An Evening"
      at [section round]:
        art_title "A Round"
        script:
          line Host "Please join in."
        at [voice first]:
          consecutive [1, note c 0 4] [1, note d 0 4] [2, note e 0 4]
)

}

@doc(
  art.rewriter 'programs_to_images'
){

 Replaces each @rhombus(art_program, ~at facade/af) with an
 @rhombus(image, ~at facade/af) of its alternative named
 @rhombus(html, ~datum), so that a printed program can be a part of
 another work. An @rhombus(art_program, ~at facade/af) without that
 alternative is removed. The images are written to
 @filepath{gestalt-embeds}.

}

@close_eval(ev)
