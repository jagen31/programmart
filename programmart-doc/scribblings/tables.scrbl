#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      programmart open
      programmart/resources open
      programmart/hymnal open)

@(def ev = make_programmart_eval())

@title(~tag: "tables"){Resources and Hymns}

The contents of a concert can be kept in a table, apart from the
program, which refers to them by name. Rewriters replace a reference
with a title, for print, or with the contents, for performance.

@section(~tag: "resources"){Resources}

@docmodule(programmart/resources)

@doc(
  art.embedding 'resource_row $name $title $author:
                   $form
                   ...'
  art.object 'resource $name'
){

 A @rhombus(resource_row, ~at facade/af) is a row of the table. The
 @rhombus(name) is an identifier, @rhombus(title) and @rhombus(author)
 are strings, and the @rhombus(form)s are its contents. The
 @rhombus(author) can be @rhombus("").

 A @rhombus(resource, ~at facade/af) refers to a row by its name.

}

@doc(
  art.rewriter 'resource_to_title'
  art.rewriter 'resource_to_contents'
  art.rewriter 'drop_resource_rows'
){

 The @rhombus(resource_to_title, ~at facade/af) rewriter replaces each
 @rhombus(resource, ~at facade/af) with a @rhombus(text, ~at facade/af)
 that has the author and the title from its row. The
 @rhombus(resource_to_contents, ~at facade/af) rewriter replaces it with
 the same @rhombus(text, ~at facade/af), followed by a
 @rhombus(program_rule, ~at facade/af) and the contents of the row. The
 result has the coordinates of the @rhombus(resource, ~at facade/af),
 and a reference to a row that does not exist is removed.

 The @rhombus(drop_resource_rows, ~at facade/af) rewriter removes the
 table. Use it after the others, so that its contents are not realized
 as a part of the program.

@examples(
  ~eval: ev
  ~defn:
    define_art library:
      resource_row theme "Main Theme" "A. Composer":
        at [interval 0 2]: note c 0 4
    define_art concert:
      at [section opening]:
        resource theme
  ~repl:
    println(realize dump:
              library
              concert
              resource_to_title
              drop_resource_rows)
    println(realize dump:
              library
              concert
              resource_to_contents
              drop_resource_rows)
)

}

@doc(
  art.object 'program_rule'
){

 A thick line across the printed program.

}

@section(~tag: "hymnal"){A Hymnal}

@docmodule(programmart/hymnal)

A hymnal is a table with numbers instead of names.

@doc(
  art.embedding 'hymn_row $n $title $tune:
                   $form
                   ...'
){

 A row of the hymnal. The @rhombus(n) is a number, @rhombus(title) and
 @rhombus(tune) are strings, and the @rhombus(form)s are the melody.

}

@doc(
  art.rewriter 'hymn_number_to_title'
  art.rewriter 'hymn_number_to_score'
  art.rewriter 'drop_hymn_rows'
){

 The @rhombus(hymn_number_to_title, ~at facade/af) rewriter replaces
 each @rhombus(hymn_number, ~at facade/af) with a
 @rhombus(text, ~at facade/af) that has the hymn's title, and
 @rhombus(hymn_number_to_score, ~at facade/af) replaces it with the
 melody. The @rhombus(drop_hymn_rows, ~at facade/af) rewriter removes
 the hymnal.

@examples(
  ~eval: ev
  ~defn:
    define_art hymnal:
      hymn_row 2 "Come and Hear Our Music" "NETTLETON":
        consecutive [1, note f 1 5] [1, note e 0 5] [2, note d 0 5]
  ~repl:
    println(realize dump:
              hymnal
              at [section opening]: hymn_number 2
              hymn_number_to_score
              drop_hymn_rows)
)

}

@close_eval(ev)
