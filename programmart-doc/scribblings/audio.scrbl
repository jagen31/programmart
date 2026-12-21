#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      tonart4 open
      tonart4/rsound open
      programmart open
      programmart/script open
      programmart/midimap open
      programmart/keyboard open
      programmart/audio open)

@(def ev = make_programmart_eval())
@(def tonart_doc = ModulePath 'lib("tonart4/scribblings/tonart4.scrbl")')

@title(~tag: "audio"){Performances}

@docmodule(programmart/audio)

The @rhombusmodname(programmart/audio) library realizes a program as a
@deftech{timeline}, a list of what happens in a performance, and
realizes music as a program for
@hyperlink("https://chuck.stanford.edu"){ChucK}.

@section(~tag: "timelines"){Timelines}

@doc(
  art.realizer 'program_performer'
){

 Produces a @tech{timeline} for a program, which is a pair list of
 events. Each event is a pair list that starts with a string:

 @itemlist(

  @item{@rhombus(PairList["mark", title]) is the start of a section.}

  @item{@rhombus(PairList["speak", speaker, words]) and
   @rhombus(PairList["direct", words]) are a
   @rhombus(line, ~at facade/af) and a
   @rhombus(stage_direction, ~at facade/af).}

  @item{@rhombus(PairList["music", make_sound, seconds]) is music. The
   @rhombus(make_sound) function takes no arguments and returns a sound
   for @rhombus(play), so that each sound is made only when it is
   needed.}

  @item{@rhombus(PairList["midi", source, seconds]) is a ChucK program
   that plays the section's @rhombus(midi, ~at facade/af) and
   @rhombus(full_midi, ~at facade/af) forms.}

  @item{@rhombus(PairList["slide", paths]) has the images of a section
   with a @rhombus(slideshow, ~at facade/af).}

  @item{@rhombus(PairList["midimap", section]) and
   @rhombus(PairList["keys", map]) are for a section with a
   @rhombus(midimap, ~at facade/af) or a
   @rhombus(keymap, ~at facade/af). The @rhombus(map) is an argument for
   @rhombus(open_keyboard).}

 )

 Within a section, scripts and @rhombus(music, ~at facade/af)
 embeddings are in the order of their @rhombus(index, ~at facade/af)
 coordinates. Embeddings with the same index play together.

 The music is made of @rhombus(tone, ~at facade/af)s, so notes must be
 converted first with @rhombus(note_to_tone, ~at facade/af). The speed
 comes from the section's first @rhombus(tempo, ~at facade/af), then the
 program's first, and is otherwise 120. The
 @rhombus(volume, ~at facade/af) that surrounds a tone applies to it.

@examples(
  ~eval: ev
  ~defn:
    define_art opening:
      at [section opening]:
        art_title "Opening"
        ix__:
          script:
            line Host "Listen."
          music:
            tempo 60
            at [interval 0 2]: note a 0 4
          script:
            line Host "Thank you."
  ~repl:
    realize program_performer:
      opening
      rewrite_nested: note_to_tone
)

 A player is a loop over the events. This one uses the
 @rhombus(play) function from @rhombusmodname(tonart4/rsound):

@rhombusblock(
  for (event in timeline):
    match event
    | PairList["mark", title]: println("== " +& title)
    | PairList["speak", speaker, words]: println(speaker +& ": " +& words)
    | PairList["direct", words]: println("(" +& words +& ")")
    | PairList["music", make_sound, seconds]: play(make_sound())
    | ~else: #void
)

}

@doc(
  art.realizer 'program_chuck'
){

 Like @rhombus(program_performer, ~at facade/af), but each
 @rhombus("music") event has a ChucK program, a string, in place of the
 function that makes a sound.

}

@section(~tag: "chuck"){Music for ChucK}

@doc(
  art.realizer 'music_chuck'
  art.realizer 'music_chuck_midi'
){

 Produces a ChucK program that plays the music in a context. The
 @rhombus(music_chuck, ~at facade/af) realizer plays
 @rhombus(tone, ~at facade/af)s with a sawtooth wave and also sends
 @rhombus(midi, ~at facade/af) and @rhombus(full_midi, ~at facade/af)
 messages, and @rhombus(music_chuck_midi, ~at facade/af) only sends the
 messages. They go to the MIDI port called
 @tt{IAC Driver Bus 1}, which connects programs to each other on Mac OS.

 The channel of a @rhombus(midi, ~at facade/af) form comes from the
 @rhombus(channel, ~at facade/af) that surrounds it, and is otherwise 1.

@examples(
  ~eval: ev
  ~repl:
    println(realize music_chuck:
              tempo 60
              at [interval 0 1]: note a 0 4
              note_to_tone)
)

}

@close_eval(ev)
