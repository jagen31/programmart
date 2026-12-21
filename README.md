# programmart

**Experimental:** any part of the interface may change or be removed,
without an attempt at compatibility.

A language for concert programs in Rhombus, built with
[facade](https://github.com/jagen31/facade).

A concert is a program of sections that hold music, scripts, songs, and
dances. Realizers turn it into a printed program with its scores, a
performance, or code for [Strudel](https://strudel.cc). The music is
written with [tonart4](https://github.com/jagen31/tonart4).

```
#lang rhombus/and_meta
import:
  tonart4 open
  programmart open
  programmart/script open
  programmart/scribble open

define_art concert:
  program_title "An Evening of Art"
  at [section round]:
    art_title "A Round"
    script:
      line Host "Please join in."
    music:
      consecutive [1, note c 0 4] [1, note d 0 4] [1, note e 0 4] [1, note c 0 4]

define_art colors:
  at [section round]: bg "lightblue"

realize program_png_pict:
  concert
  colors
```

Making images of scores requires [LilyPond](https://lilypond.org).
Sending MIDI messages directly from Racket works only on Mac OS.

## Documentation

The manual, *Programmart: Concert Programs in Rhombus (Experimental)*, is at
<https://docs.racket-lang.org/programmart/>. To read it locally, install
the package and run `raco docs programmart`.

## Installing

```
raco pkg install programmart
```

To work on a checkout instead:

```
raco pkg install --link programmart-lib/ programmart-doc/ programmart/
raco test programmart-lib/tests
```

The repository holds three packages: `programmart-lib` (the library),
`programmart-doc` (the manual), and `programmart`, which installs both.

The manual's pictures of scores are in
`programmart-doc/scribblings/pictures`. After changing one of those
examples, run `pictures.rhm` there, which needs LilyPond, and commit the
new pictures.

## License

MIT; see [LICENSE.md](LICENSE.md).
