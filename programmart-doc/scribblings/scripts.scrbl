#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      programmart open
      programmart/script open
      programmart/song open
      programmart/audio open
      programmart/scribble open)

@(def ev = make_programmart_eval())

@title(~tag: "scripts"){Scripts and Songs}

@section(~tag: "script"){Scripts}

@docmodule(programmart/script)

@doc(
  art.embedding 'script:
                   $form
                   ...'
  art.object 'line $speaker $words'
  art.object 'stage_direction $words'
){

 A @rhombus(script, ~at facade/af) holds the
 @rhombus(line, ~at facade/af)s that are spoken in a section, and
 directions for what happens around them. A @rhombus(speaker) is an
 identifier, which is shown in capital letters, and the
 @rhombus(words) are a string.

 A section can have several scripts. Placing them and the section's
 @rhombus(music, ~at facade/af) with @rhombus(ix__, ~at facade/af) says
 what order they go in, both in print and in performance.

@examples(
  ~eval: ev
  ~repl:
    realize program_png_pict:
      at [section hymn]:
        art_title "Opening Hymn"
        script:
          line Host "Please rise for the hymn."
          stage_direction "the audience rises"
          line Audience "With pleasure."
)

}

@section(~tag: "song"){Songs}

@docmodule(programmart/song)

@doc(
  art.embedding 'song:
                   $form
                   ...'
  art.object 'verse $words'
  art.object 'refrain $words'
){

 A @rhombus(song, ~at facade/af) holds the words of a song, a line at a
 time. A @rhombus(refrain, ~at facade/af) is shown in italics. The words
 are only in the printed program; to put words on the notes of a score,
 use @rhombus(lyric, ~at facade/af).

@examples(
  ~eval: ev
  ~repl:
    realize program_png_pict:
      at [section waltz]:
        art_title "The Clockmaker's Waltz"
        song:
          verse "When the lamplight leans on the square"
          refrain "and the clock forgets to chime"
)

}

@close_eval(ev)
