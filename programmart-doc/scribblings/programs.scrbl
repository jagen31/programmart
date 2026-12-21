#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      programmart open
      programmart/hymnal open
      programmart/audio open
      programmart/scribble open)

@(def ev = make_programmart_eval())

@title(~tag: "programs"){Sections and Programs}

The forms in this chapter are provided by @rhombusmodname(programmart).

@doc(
  art.coordinate 'section $id ...'
){

 Says which section of a program a form belongs to. A section inside a
 section extends its path: merging @rhombus(section scene) inside
 @rhombus(section act) produces @rhombus(section act scene). When one of
 the two paths is a prefix of the other, the result is the longer one. A
 form is within a section when the section's path is a prefix of the
 form's.

 The order of the sections in a program is the order of their
 @rhombus(index, ~at facade/af) coordinates, which are most easily
 provided by @rhombus(ix__, ~at facade/af). Sections without an index
 come first.

@examples(
  ~eval: ev
  ~repl:
    println(realize program_text:
              at [section act]:
                at [section garden]: art_title "A Garden"
                at [section street]: art_title "A Street")
)

}

@doc(
  art.object 'program_title $title'
  art.object 'art_title $title'
){

 The @rhombus(program_title, ~at facade/af) object is the title of a
 whole program, and @rhombus(art_title, ~at facade/af) is the title of
 the section that it is in. Each @rhombus(title) is a string.

}

@doc(
  art.object 'bg $color'
  art.object 'fg $color'
){

 The colors of a section's background and its text. Each
 @rhombus(color) is a string with the name of a color or a color in the
 form @rhombus("#rrggbb").

}

@doc(
  art.object 'text $words'
){

 A line of text, a string, in the printed program.

}

@doc(
  art.object 'hymn_number $n'
){

 A hymn, by its number. See @secref("hymnal") for how to replace the
 number with a title or a score.

}

@doc(
  art.object 'slideshow'
){

 Shows the @rhombus(image, ~at facade/af)s in a section as slides in a
 performance, in the order of their @rhombus(index, ~at facade/af)
 coordinates. Without it, the images are only in the printed program.

}

@doc(
  art.object 'piece $id'
){

 The name of a piece, for use by a program's own rewriters. The
 realizers in this library ignore it.

}

@section(~tag: "text-html"){Text and HTML}

These realizers show the outline of a program: its titles and hymn
numbers. For a program with its scripts and scores, see
@secref("print").

@doc(
  art.realizer 'program_text'
){

 Produces a string with the title of the program and a line for each
 section.

@examples(
  ~eval: ev
  ~repl:
    println(realize program_text:
              program_title "Songbook"
              at [section opening]:
                art_title "Opening Song"
                hymn_number 8
                hymn_number 9)
)

}

@doc(
  art.realizer 'program_html'
){

 Produces a string of HTML for a page with a block for each section, in
 the section's @rhombus(bg, ~at facade/af) and
 @rhombus(fg, ~at facade/af) colors.

}

@section(~tag: "variants"){Variants}

A part of a program is sometimes different on paper than it is on stage.

@doc(
  art.embedding 'art_program:
                   $name:
                     $form
                     ...
                   ...'
  art.rewriter 'pick_program $name'
){

 The @rhombus(art_program, ~at facade/af) embedding holds alternative
 programs, each with a @rhombus(name). The
 @rhombus(pick_program, ~at facade/af) rewriter replaces each
 @rhombus(art_program, ~at facade/af) with the alternative called
 @rhombus(name), adding the coordinates of the
 @rhombus(art_program, ~at facade/af) to it. If there is none by that
 name, the @rhombus(art_program, ~at facade/af) is removed.

 The @rhombus(form)s are not rewritten until they are picked.

@examples(
  ~eval: ev
  ~defn:
    define_art prelude:
      at [section prelude]:
        art_program:
          print:
            text "Prelude, by the ensemble"
          perform:
            at [interval 0 4]: note c 0 4
  ~repl:
    println(realize dump:
              prelude
              pick_program print)
    println(realize dump:
              prelude
              pick_program perform)
)

}

@doc(
  art.rewriter 'rewrite_in_program:
                  $form
                  ...'
){

 Adds the @rhombus(form)s to the end of every alternative of each
 @rhombus(art_program, ~at facade/af), so that they run when an
 alternative is picked.

@examples(
  ~eval: ev
  ~repl:
    println(realize dump:
              prelude
              rewrite_in_program: transpose 2
              pick_program perform)
)

}

@section(~tag: "program-helpers"){Building Other Realizers}

A realizer for programs can use these meta-time functions. A section is
represented by the list of the symbols in its path.

@doc(
  ~meta
  fun sections_by_index(context :: List.of(Syntax)) :: List.of(List)
  fun expr_section(form :: Syntax) :: List
  fun section_of(form :: Syntax, section :: List) :: Boolean
){

 The @rhombus(sections_by_index) function returns the sections of the
 forms in @rhombus(context), in order. The @rhombus(expr_section)
 function returns the section of a form, or @rhombus([]) for a form that
 is not in one, and @rhombus(section_of) checks whether a form is
 directly in @rhombus(section).

}

@doc(
  ~meta
  fun program_name(context :: List.of(Syntax)) :: maybe(String)
  fun first_string_in(context :: List.of(Syntax), name :: Symbol,
                      section :: List) :: maybe(String)
){

 The @rhombus(program_name) function returns the
 @rhombus(program_title, ~at facade/af) in @rhombus(context). The
 @rhombus(first_string_in) function returns the argument of the first
 object called @rhombus(name) in @rhombus(section). The result is
 @rhombus(#false) if there is none.

@examples(
  ~eval: ev
  ~defn:
    define_realizer titles:
      fun (context):
        for List (s in sections_by_index(context)):
          first_string_in(context, #'art_title, s) || "untitled"
  ~repl:
    realize titles:
      at [section first]: art_title "One"
      at [section second]: text "no title here"
)

}

@close_eval(ev)
