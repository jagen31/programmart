#lang rhombus/scribble/manual

@(import:
    "programmart_eval.rhm" open
    facade/scribblings/art_doc open
    meta_label:
      rhombus open
      pict.Pict
      tonart4 open
      programmart open
      programmart/midimap open
      programmart/strudel open
      programmart/audio open
      programmart/keyboard open)

@(def ev = make_programmart_eval())
@(def tonart_doc = ModulePath 'lib("tonart4/scribblings/tonart4.scrbl")')

@title(~tag: "control"){Controllers and Keyboards}

These libraries make instruments to play during a concert. Both are most
useful with an organ; see the @secref(~doc: tonart_doc, "organ") chapter
of Tonart's manual.

@section(~tag: "midimap"){MIDI Controllers}

@docmodule(programmart/midimap)

@doc(
  art.embedding 'midimap:
                   $form
                   ...'
  art.coordinate 'input $channel $program'
){

 A @rhombus(midimap, ~at facade/af) says what the buttons of a MIDI
 controller do. The @rhombus(input, ~at facade/af) coordinate is a
 button, by the channel and number of the program change message that it
 sends. When the button is pressed, the
 @rhombus(full_midi, ~at facade/af) forms with that coordinate are sent.

}

@doc(
  art.rewriter 'rewrite_in_midimap:
                  $form
                  ...'
){

 Runs the @rhombus(form)s inside each
 @rhombus(midimap, ~at facade/af). Use it to convert registrations to
 MIDI messages, with @rhombus(interpret_registration, ~at facade/af) and
 @rhombus(registration_to_midi, ~at facade/af).

}

@doc(
  art.realizer 'draw_midimap'
){

 Produces a @rhombus(Pict, ~annot) with a box for each button, which
 lists the organ @rhombus(stop, ~at facade/af)s that it uses.

@examples(
  ~eval: ev
  ~defn:
    define_art buttons:
      midimap:
        at [input 1 0]:
          stop Gt principal8
          stop Gt octave4
          stop Ped subbass16
        at [input 1 1]:
          stop Sw celeste8
  ~repl:
    realize draw_midimap: buttons
)

}

@doc(
  art.realizer 'midi_router'
){

 Produces Strudel code that listens for the buttons and sends their
 messages. A program that is realized with
 @rhombus(program_strudeler, ~at facade/af) already includes this code.

}

@doc(
  art.object 'in_port $name'
  art.object 'out_port $name'
){

 The MIDI ports to use, by name. By default, the messages of every input
 are received, and messages are sent to the first output.

}

@section(~tag: "keymap"){The Computer Keyboard}

@docmodule(programmart/keyboard)

@doc(
  art.embedding 'keymap:
                   $form
                   ...'
  art.coordinate 'kb_key $key'
){

 A @rhombus(keymap, ~at facade/af) says what the keys of the computer's
 keyboard do. The @rhombus(kb_key, ~at facade/af) coordinate is a key,
 a string with the character that the key types, such as
 @rhombus("a") or @rhombus("<"), or with its name, such as
 @rhombus("f1") or @rhombus("left").

 A @rhombus(note, ~at facade/af) or @rhombus(midi, ~at facade/af) form
 sounds while its key is held. A @rhombus(full_midi, ~at facade/af) form
 is sent when its key is pressed. The channel of a note comes from the
 @rhombus(channel, ~at facade/af) or organ
 @rhombus(manual, ~at facade/af) that surrounds it, and is otherwise 1.

@examples(
  ~eval: ev
  ~repl:
    realize program_png_pict:
      at [section keys]:
        keymap:
          at [kb_key "a"]: note c 0 4
          at [kb_key "s"]: note d 0 4
          at [kb_key "d"]: note e 0 4
)

}

@doc(
  art.rewriter 'rewrite_in_keymap:
                  $form
                  ...'
){

 Runs the @rhombus(form)s inside each @rhombus(keymap, ~at facade/af),
 like @rhombus(rewrite_in_midimap, ~at facade/af).

}

@doc(
  art.realizer 'keyboard_player'
  art.realizer 'keymap_data'
  fun open_keyboard(map :: String)
){

 The @rhombus(keyboard_player, ~at facade/af) realizer opens a window
 that plays the keymap while it has the keyboard's focus. Esc stops all
 notes, unless the keymap uses it. The notes go to the
 @rhombus(out_port, ~at facade/af), or else to an IAC bus, which connects
 programs to each other. This works only on Mac OS; on other systems the
 window opens, but there is nothing to send the notes to.

 The @rhombus(keymap_data, ~at facade/af) realizer produces the keymap as
 a string, and @rhombus(open_keyboard) opens a window for it.

}

@close_eval(ev)
