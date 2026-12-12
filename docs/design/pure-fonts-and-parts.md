# Built-in fonts, measured labels and the parts of a label

LeAnTeX as a label engine for a program that draws figures: the fonts are values of the
program, a label is measured and typeset by a function without effects, and each glyph and
group of a formula has a name. This note gives the design, the measurements it rests on, and
its limits. The measurements are from one machine (Apple M2 Ultra, macOS, Lean 4.36.0).

## Fonts as values of the program

### The form

Each font file of `fonts/newcomputermodern/` has a module in the library `LeAnTeXFonts`
(`LeAnTeXFonts.NewCM10Book` for `NewCM10-Book.otf`). The module holds the bytes of the file as
a Base64 string literal, and gives a `LeAnTeX.Fonts.Embedded`: the file name, its SHA-256 and
its bytes as a `Thunk ByteArray`. The bytes are those of the file. No font is subset, renamed
or changed.

The sets are modules too. A program has the bytes of a font only if it imports the module of
the font or of a set with it.

| Module | Value | Files |
|---|---|---|
| `LeAnTeXFonts` (`LeAnTeXFonts.Default`) | `LeAnTeX.Fonts.builtin` | `NewCM10-Book`, `-BookItalic`, `-Bold`, `-BoldItalic`, `NewCMMath-Book`, `NewCMMath-Bold` (5.3 MB) |
| `LeAnTeXFonts.Small` | `builtinSmall` | the default set and the 8-point designs `NewCM08-Book`, `-BookItalic` |
| `LeAnTeXFonts.Sans` | `builtinSans` | the default set, the six files of New Computer Modern Sans and `NewCMSansMath-Regular` |
| `LeAnTeXFonts.Mono` | `builtinMono` | the default set and the four files of New Computer Modern Mono |
| `LeAnTeXFonts.Full` | `builtinFull` | all of the above: the 18 files that `Fonts.load` reads, and the sans math font |
| `LeAnTeXFonts.All` | `allFiles` | all 29 files (the tests use it) |

The loaders that read files stay. `Fonts.load dir` reads the files and calls the same function
without effects, `Fonts.ofBytes`, that the built-in sets call. `lake test` compares the two on
2,674 labels: the box, the display list, the SVG picture and the parts are equal, text for
text.

The default set is not the set that `Fonts.load` reads. `Fonts.load` reads 18 files (roman in
two design sizes, sans serif, typewriter, and two math fonts). The default set has the six
files that a label in the roman family at more than 8 points uses. A font key that has no file
in a set has no font, and text that uses it is an error, as when the file is missing from a
directory. LeAnTeX does not put another font in its place.

### How the bytes get in, and the manifest check

The candidates, measured:

| Candidate | Result |
|---|---|
| A term elaborator `include_bytes%` in a module that imports `Lean` | Refused. A program that imports a font module then links the Lean elaborator: 106 MB for a program that prints one line, against 2.4 MB. A `meta import` (module system of Lean 4.36) gives the same 106 MB, because the object file of the font module still refers to the elaborator's module. It also breaks the rule that LeAnTeX's libraries import `Init` and `Std` only. |
| A `ByteArray` literal | Lean 4.36 has none. An array literal of bytes makes one term for each byte. |
| A `Nat` literal turned into bytes | Refused. The C code holds a large number as decimal text (2.4 times the size), reads it when the program starts, also when no font is used, and there is no fast way from a number to a byte array. |
| A Base64 string literal, written by the build and read with `include_str` | Chosen. `include_str` is built into Lean, so a font module imports no elaborator. The `.olean`, the C file and the object file are each 1.34 times the font (the size of the Base64 text). |

The build does this:

1. The program `leantex-embed` (`LeAnTeXEmbed.lean`, compiled, it imports only the SHA-256 and
   Base64 modules of LeAnTeX) reads `fonts/MANIFEST.tsv` and each font file. It compares the
   size and the SHA-256 of each file with its manifest row. If all agree, it writes
   `.lake/build/fonts/NAME.b64` and `NAME.sha256`. If a file is different, missing or not in
   the manifest, it fails and writes nothing.
2. The Lake target `fontText` runs the program. Its inputs are the program, the manifest and
   the font files, so it runs again when one of them changes. The library `LeAnTeXFonts` needs
   the target, so no font module compiles before the check, and each compiles again after a
   change.
3. A font module includes its two texts with `include_str`.

Thus the check against the manifest is a step of the build, and a module cannot hold bytes
that the manifest does not describe. `lake test` then compares each embedded file with the file
on disk and with the manifest again, and runs `leantex-embed` on a font with one changed byte,
on a font that the manifest does not list and on a missing font: each is refused.

### Sizes

| | One font (`NewCM10-Book.otf`, 694,392 bytes) | The default set (5,296,592 bytes) |
|---|---|---|
| `.olean` | 937,792 | 7,133,832 |
| C file | 929,967 | 7,087,244 |
| Object file | 928,552 | 7,078,392 |
| Added to a linked program | 0.92 MB (5.33 MB to 6.26 MB) | 7.13 MB (a program that typesets labels: 10.42 MB with fonts from files, 17.54 MB with the default set built in) |

The Base64 text is a `@[noinline]` constant. Without the attribute the compiler copies the
string into each module that uses it (a second copy of 2.8 MB in the first trial).

### Time

| | Fonts read from files, before this change | Built-in fonts |
|---|---|---|
| Compiled program, the default set ready | 830 ms for the six files with glyph boxes (1.5 s for the 18 files of `Fonts.load`) | 60 ms the first time, then nothing |
| `#eval` with the libraries loaded as compiled code | no such path | 68 ms the first time in a file, then nothing |
| `#eval` interpreted | 19.9 s for the six files (40 s for the 18) | 2.9 s for each `#eval` |
| One label typeset and written as SVG | under 2 ms compiled; 10 to 30 ms interpreted | the same |

Two changes give these numbers.

**The boxes of the glyphs are found when they are used.** `FontInfo.ofFont` read the outline of
each glyph of a font for its height and depth, and inverted the character map, when the font
was loaded: 96 % of the load time (791 of 830 ms compiled, 19.2 of 19.9 s interpreted).
`FontInfo.boxes` is now an array of thunks and `FontInfo.chars` a thunk. A label reads the
boxes of the glyphs that it sets. The values are the same (`FontInfo.box`, `FontInfo.charOf?`).

**`LeAnTeXFonts` is a precompiled library** (`precompileModules`). The interpreter of Lean
keeps the value of a constant for one evaluation only, so an interpreted `#eval` decodes and
reads the fonts each time (2.9 s; the Base64 decoding alone is 3.4 s for the default set in the
slowest trial). With `precompileModules`, Lake builds shared libraries for the modules of
`LeAnTeXFonts` and for the library `LeAnTeX` that they import, and loads them into each Lean
process that elaborates a file which imports the fonts. `Fonts.builtin` is then a constant of
compiled code: it is made one time for each process. A Verso page or a file with many `#eval`s
pays 68 ms one time. The cost is that a project which imports the built-in fonts compiles
LeAnTeX's C code and links the shared libraries when it first builds, also when it builds no
program.

The interpreted path stays correct. It is used when Lean runs a file without Lake's plugins
(`lake env lean --run`), and there it costs 2.9 s for each evaluation.

### Build time

A clean build, wall time (processor time in brackets), 24 cores:

| | Before | Now |
|---|---|---|
| `lake build LeAnTeX` | 25 s (57 s) | 31 s (70 s) |
| `lake build` (now also `LeAnTeXFonts`) | 25 s (57 s) | 43 s (134 s) |

The 12 s that `LeAnTeXFonts` adds are the C compilation of LeAnTeX's modules for the shared
library (a project that builds a program compiles them in any case), the program
`leantex-embed`, the 29 texts (25 MB in the build directory), six font modules and the shared
libraries. With LeAnTeX's C code compiled, the font library alone builds in 4 s.

## Labels with measured boxes

`LeAnTeX.typesetLabel fonts text style` sets a label (text with formulas in `$…$`) on one line
at its natural width and gives a `Label`: the box as whole numbers of scaled points (`BoxSp`:
width, height, depth), and the display list. `measureLabel` gives the box alone. Both are
functions without effects.

- The style gives the size of the font in sp, the family (roman, sans serif, typewriter),
  bold, and the limits on the work (`Label.settings`).
- The box is the box of TeX: the width of the widest line, the height of the first line, the
  depth from the first baseline to the bottom of the last line. It is not the box of the ink.
- At the default style the display list is the list that `Text.typeset` gives with no
  indentation and lines of `\maxdimen` (the call that PILean's adapter made). `lake test`
  compares the two for each label of the corpus.

## The parts of a label

`Label.parts fonts label` gives the glyphs and the groups of a label. The module docstring of
`LeAnTeX/Backend/Parts.lean` is the reference for the fields, the id rules and what is stable.
This section gives the reasons.

### How the parts are found

A display list has the source range of the innermost parse node of each item. That is not
enough to name parts: a macro gives two nodes the same range, a function node of KaTeX
(`\frac`) has no range, and the list does not say which node is in which.

`Label.parts` lays each formula out a second time. Before the layout, it replaces the location
of each node of the parse tree with the number of the node. The layout carries locations to
the items without reading them, so each item of the second layout names its node exactly. The
second layout must give the same items as the first (the same number, kinds, faces and
characters); if it does not, the formula has leaves without groups. In the test corpus each of
2,351 formulas has its tree. The display list type did not change, and no baseline moved.

Two settings of the parser, both off by default, serve the parts:

- `Settings.htmlIds` accepts `\htmlId` and `\htmlData` without `trust`. The label settings
  turn it on. The other HTML commands, `\href` and `\includegraphics` stay refused.
- `Settings.nodeRanges` gives a function node and a base with scripts the source range of the
  whole construct (`\frac{a}{b}`, `x^2`). KaTeX gives these nodes no location, so the parts
  would have no source text. Only `Label.parts` turns it on. With it off, the parse tree is
  that of KaTeX, as the 11,885 corpus cases check.

`\htmlId` reaches the parts through the parse tree: the tag of a part is the `id` of its
`html` node. The display list has no field for it.

### Ids

The id of a part is, in this order, its tag, its source text with the number of its
occurrence, or its position. See the module docstring for the exact rules and for what is
stable. In short:

- The same label gives the same ids. The ids of a label are distinct.
- A tag stays when anything else changes.
- `x#2` stays while there is one earlier part with the source text `x`.
- `@0.frac.num.1` changes when the tree before it changes.

The source text of a part is the text that is written in the label. The text layer gives a
formula to the math layout as tokens put together again (`\alpha^2` becomes `\alpha ^2`), so
`Label.parts` finds each formula in the text of the label again and maps the ranges back.

### Geometry

All lengths are whole numbers of scaled points. The outline of a leaf is the shape that the
SVG back end draws for the item: the font outline, scaled, slanted, reflected and moved as
`pictureParts` does it, rounded to the nearest sp with whole-number arithmetic. A path item
(a radical sign, a stretchy arrow) is read from its SVG path data by `LeAnTeX.Backend.SvgPath`
and mapped from its view box into its rectangle; its clip rectangle is given beside it and is
not applied. The box of a part is the box of the control points of its outline, so it can be
larger than the ink of a curve by a small amount.

### Matching

`Label.Part.matching a b` gives the pairs of parts of two labels with the same id, for ids
from a tag or from the source text, largest parts first. It is the base of a morph that keeps
what two formulas have in common. How the parts move is for the caller.

### Limits

- The letters of `\text{…}` that KaTeX joins into one box are leaves of the node of the first
  letter. They have no source text of their own.
- Under `\pmb` each glyph is drawn two times (KaTeX's shadow). The node has two leaves, and the
  items of a group are not consecutive. The same is true for the limits of `\operatorname*`.
- A formula whose macros are defined in the text of the label around it, and a formula that the
  TeX-rule layout laid out, have leaves without groups.
- A glyph of the text outside formulas has no source range. Its source text is its character.

## The size of a clone

Measured on `main` before this change: the pack that a clone downloads is 19.7 MiB. Of the
files at the head of `main`, the fonts take 12.4 MiB of the pack, `fixtures/` 1.6 MiB and
`corpus/` 0.2 MiB: the test data compress well. The working tree is 63 MB, of which
`fixtures/` and `corpus/` are 35 MB.

So a move of the test data to another repository saves 35 MB of disk in each clone and almost
nothing of the download, and the history keeps the old files in any case (it is not
rewritten). The test data stay in the repository in this change. `docs/font-licence-summary.md`
has no part in this; the decision and the other choice (a second repository for the test data,
fetched by the test target at a fixed revision) are in the pull request for the owner.
