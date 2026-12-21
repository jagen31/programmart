#lang rhombus/scribble/manual

@(import:
    facade/scribblings/art_doc open
    "programmart_eval.rhm" open
    meta_label:
      rhombus open
      tonart4 open
      danceart open
      programmart open
      programmart/scribble open
      programmart/dance open)

@title(~tag: "dance"){Dances}

@docmodule(programmart/dance)

Dances are written with the
@hyperlink("https://github.com/jagen31/here-come-the-dudes"){danceart}
library, where
@rhombus(arm_diagram, ~at facade/af) is a pose. Its two arguments are the
positions of the left and right arms, as hours on a clock, and the
@rhombus(facing, ~at facade/af) coordinate says which way the dancer
faces.

@doc(
  art.rewriter 'arm_diagram_to_image'
){

 Replaces each @rhombus(arm_diagram, ~at facade/af) with an
 @rhombus(image, ~at facade/af) of a dancer in that pose, which is shown
 above the notes that it goes with in a score. The images are written to
 @filepath{dance-figures}.

@rhombusblock(
  realize program_png_pict:
    at [section dance]:
      art_title "A Dance"
      consecutive [1, note c 0 4] [1, note e 0 4] [2, note g 0 4]
      consecutive [1, arm_diagram 7.5 4.5] [1, arm_diagram 9 3] [2, arm_diagram 10.5 1.5]
    arm_diagram_to_image
)

@(picture("dance.png"))

}
