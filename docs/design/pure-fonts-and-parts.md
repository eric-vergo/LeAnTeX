# Built-in fonts, measured labels and the pieces of a label

LeAnTeX as a label engine for a program that draws figures: the fonts are values of the
program, a label is measured and typeset by a function without effects, and each glyph and
group of a formula has a name. This note gives the design, the measurements it rests on, and
its limits. The measurements are from one machine (Apple M2 Ultra, macOS, Lean 4.36.0).

## Fonts as values of the program

### The form

Each font file of `fonts/newcomputermodern/` has a module in the library `LeAnTeXFonts`
(`LeAnTeXFonts.NewCM10Book` for `NewCM10-Book.otf`). The module holds the bytes of the file as
a Base64 string literal and, in its source, the SHA-256 that the manifest gives for the file.
It gives a `LeAnTeX.Fonts.Embedded`: the file name, that SHA-256, and the checked bytes as a
`Thunk (Except String ByteArray)`. The bytes are those of the file. No font is subset, renamed
or changed.

The sets are modules too. A program has the bytes of a font only if it imports the module of
the font or of a set with it.

| Module | Value | Files | In a program |
|---|---|---|---|
| `LeAnTeXFonts` (`LeAnTeXFonts.Default`) | `LeAnTeX.Fonts.builtin` | `NewCM10-Book`, `-BookItalic`, `-Bold`, `-BoldItalic`, `NewCMMath-Book`, `NewCMMath-Bold` (6 files, 5.3 MB) | 7.1 MB |
| `LeAnTeXFonts.Small` | `builtinSmall` | the default set and the 8-point designs `NewCM08-Book`, `-BookItalic` (8 files) | 8.9 MB |
| `LeAnTeXFonts.Figure` | `builtinFigure` | the set above, the six files of New Computer Modern Sans and `NewCMSansMath-Regular` (15 files) | 15.1 MB |
| `LeAnTeXFonts.Sans` | `builtinSans` | the default set and the seven sans-serif files; formulas drawn with the sans-serif math font (13 files) | 13.2 MB |
| `LeAnTeXFonts.Mono` | `builtinMono` | the default set and the four files of New Computer Modern Mono (10 files) | 10.3 MB |
| `LeAnTeXFonts.Full` | `builtinFull` | all of the above: the 18 files that `Fonts.load` reads, and the sans math font | 18.4 MB |
| `LeAnTeXFonts.All` | `allFiles` | all 29 files (the tests use it) | |

Each `builtin…` value is a `Thunk (Except String Backend.Fonts)`: the fonts, or the reason that
there are none.

The loaders that read files stay. `Fonts.load dir` reads the files and calls the same function
without effects, `Fonts.ofBytes`, that the built-in sets call. `lake test` compares the two on
2,674 labels: the box, the display list, the SVG picture and the parts are equal, text for
text.

The default set is not the set that `Fonts.load` reads. `Fonts.load` reads 18 files (roman in
two design sizes, sans serif, typewriter, and two math fonts). The default set has the six
files that a label in the roman family at more than 8 points uses. A font key that has no file
in a set has no font, and text that uses it is an error, as when the file is missing from a
directory. LeAnTeX does not put another font in its place. These are the only inputs that the
default set cannot set (`lake test` checks the list):

| Input | Set |
|---|---|
| roman text of 8 pt or less (`\tiny`, `\scriptsize`, `\footnotesize`, a style of such a size) | `builtinSmall`, `builtinFigure`, `builtinFull` |
| sans-serif text (`\textsf`, the sans-serif family) | `builtinFigure`, `builtinSans`, `builtinFull` |
| typewriter text (`\texttt`, the typewriter family) | `builtinMono`, `builtinFull` |

All formulas (with exponents of each level, and `\mathsf`, `\mathtt`, `\mathbb`, `\mathcal`,
which are faces of the math fonts) and roman text above 8 pt are set with the default set. A
program that draws figures from labels that it does not know (PILean) uses `builtinSmall`, or
`builtinFigure` if a theme can ask for sans-serif text.

### How the bytes get in, and the manifest check

The candidates, measured:

| Candidate | Result |
|---|---|
| A term elaborator `include_bytes%` in a module that imports `Lean` | Refused. A program that imports a font module then links the Lean elaborator: 106 MB for a program that prints one line, against 2.4 MB. A `meta import` (module system of Lean 4.36) gives the same 106 MB, because the object file of the font module still refers to the elaborator's module. It also breaks the rule that LeAnTeX's libraries import `Init` and `Std` only. |
| A `ByteArray` literal | Lean 4.36 has none. An array literal of bytes makes one term for each byte. |
| A `Nat` literal turned into bytes | Refused. The C code holds a large number as decimal text (2.4 times the size), reads it when the program starts, also when no font is used, and there is no fast way from a number to a byte array. |
| A Base64 string literal, written by the build and read with `include_str` | Chosen. `include_str` is built into Lean, so a font module imports no elaborator. The `.olean`, the C file and the object file are each 1.34 times the font (the size of the Base64 text). |

There are two checks: one when the texts are written, and one when the bytes are read.

**The check of the build.**

1. The program `leantex-embed` (`LeAnTeXEmbed.lean`, compiled, it imports only the SHA-256,
   Base64 and manifest modules of LeAnTeX) reads `fonts/MANIFEST.tsv` and each font file. It
   compares the size and the SHA-256 of each file with its manifest row. If all agree, it
   writes `.lake/build/fonts/NAME.b64`, and removes the text of each font that is not listed.
   It fails and writes nothing if a file is different or missing, if the manifest has a name
   two times, or if the font folder has a font file that the manifest does not list (also with
   another extension such as `.OTF` or `.ttf`, and in a folder below).
2. The Lake target `fontText` runs the program. Its inputs are the program, the manifest and
   every file below `fonts/newcomputermodern/`. When one of them changes, or a file is added
   or removed, the target runs again, also on a tree that is already built. The library
   `LeAnTeXFonts` needs the target, so no font module compiles before the check.
   `lake test` makes seven such changes on a copy of a built tree and checks that each build
   of the target fails; `tools/font-tamper-check.sh` makes the same changes and builds the
   whole library.
3. A font module includes its text with `include_str`.

**The check of the program.** Lake does not look at the texts in the build directory again, so
the first check does not see a text that is changed after it was written. For that, the source
of each font module has the SHA-256 of the manifest for its file (a test compares each of the
29 with the manifest). `Embedded.bytes` decodes the text and compares the SHA-256 of the result
with that value. If they are different, or if the text is not Base64, the value is an error
and there are no bytes: `ofEmbedded` and each `builtin…` value are then an error, and never
fonts. `LeAnTeX.Fonts.verifiedIdentity` gives the names and hashes of a set only after this
check, for a program that records which fonts drew a picture.

`lake test` compares each embedded file with the file on disk and with the manifest, checks
that a changed text (one changed character, other bytes, not Base64) gives no bytes, no fonts
and no identity, and runs `leantex-embed` on nine wrong font folders. It compares the SHA-256
of the library with `/usr/bin/shasum` where that program is.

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
| Compiled program, the default set ready | 830 ms for the six files with glyph boxes (1.5 s for the 18 files of `Fonts.load`) | 195 ms the first time (135 ms of it the SHA-256 of 5.3 MB), then nothing; `builtinFigure`: 270 ms more. Each file is decoded and checked one time for the program, also when several sets have it |
| `#eval` with the libraries loaded as compiled code | no such path | the same 195 ms the first time in a file, then nothing |
| `#eval` interpreted | 19.9 s for the six files (40 s for the 18) | 2.9 s for each `#eval` before the bytes were checked; the interpreted SHA-256 adds to it (not measured again) |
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
pays 195 ms one time. The cost is that a project which imports the built-in fonts compiles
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

`LeAnTeX.typesetLabel fonts text style` sets a label (text with formulas in `$…$` or
`$$…$$`) and gives a `Label`: the box as whole numbers of scaled points (`BoxSp`: width,
height, depth), the display list, the fonts and the warnings. `measureLabel` gives the box
alone. `typesetMath fonts tex display style` sets one formula that is given without `$…$`, in
text style or in display style. All are functions without effects.

- The style gives the size of the font in sp, the family (roman, sans serif, typewriter),
  bold, an optional paragraph width, and the limits on the work (`Label.settings`). A size or
  a width that is not positive is an error.
- **Natural width.** Without a width, the lines end only where the text ends them: the line
  breaker takes only the forced breaks (`Params.forcedOnly`: `\\`, `\break`, a penalty of
  -10000 or less) and the ends of paragraphs, also where a line is longer than `\hsize`. The
  label is set two times with these lines: first in TeX's greatest length, to find the natural
  width of the widest line, then in that width (0 if it is less). So material that TeX places
  with glue that stretches without limit (`\centering`, `\raggedleft`, `\hfill`, a displayed
  formula) is placed in the natural width, and no position is near `\maxdimen`. The width of
  the box and of the display list is the natural width, whatever its sign: `\rlap{x}` and
  `\phantom{}` give 0, `a\hspace{-2em}b` gives -618660 sp. The SVG and HTML back ends give such
  a list a picture of the size 0 (and the padding), never a negative size. A line whose natural
  width is `\maxdimen` or more, or `-\maxdimen` or less, is an error.
- **Paragraph width.** With a width, the text is one paragraph of that width, broken by TeX's
  line breaker (no hyphenation by default). The box has the given width.
- The box is the box of TeX: the height of the first line, the depth from the first baseline
  to the bottom of the last line. It is not the box of the ink. Baselines are 1.2 times the
  size apart.
- A formula that breaks lines with `\\` outside an environment is an error: the text layer
  puts such a formula on one baseline. An environment (`aligned`) is set correctly.
- The text layer does not keep which items of a formula are reflected (`\reflectbox`).
  `typesetLabel` puts these ranges back into `DisplayList.mirrored`.
- `Label.warnings` has the warnings of the text layer and one warning for each character that
  no font of the set has (it is drawn as the missing-glyph box). A font is never replaced by
  another, so there is no warning of a replaced font.

## The pieces of a label

`Label.pieces label` gives the glyphs and the groups of a label. The name is "piece" because
`LeAnTeX.Part` and `DisplayList.parts` are the unbreakable parts of a formula. The module
docstring of `LeAnTeX/Backend/Pieces.lean` is the reference for the fields, the id rules and
what is stable. This section gives the reasons.

### How the pieces are found

A display list has the source range of the innermost parse node of each item. That is not
enough to name pieces: a macro gives two nodes the same range, a function node of KaTeX
(`\frac`) has no range, the list does not say which node is in which, and the layout joins
adjacent symbols into one box that has the range of the first.

`Label.pieces` lays each formula out a second time. Before the layout, it replaces the
location of each node of the parse tree with the number of the node. The layout carries
locations to the items without reading them, so each item of the second layout names its node
exactly. For a run of joined symbols, the box now keeps the location of each character
(`Box.charLocs`), and the second layout asks for them (`DisplayOptions.charSources`). The
second layout must give the same items as the first (the same number, kinds, faces and
characters); if it does not, the formula has leaves without groups. In the test corpus each of
2,338 formulas has its tree. The display list of the normal path did not change, and no
baseline moved.

Thus the pieces follow the source, not the boxes of the layout: `ab` is two leaves, `100` is a
group `100` of three leaves, the letters of `\text{ab}` are leaves of the group of the text.
`lake test` checks on 400 generated formulas that each symbol of the source is exactly one leaf
and that the source ranges of the leaves do not overlap.

Three settings of the parser, all off by default, serve the labels and their pieces:

- `Settings.htmlIds` accepts `\htmlId` and `\htmlData` without `trust`. The label settings
  turn it on.
- `Settings.refuseUntrusted` makes a command that writes a link, a class, an id, a style or an
  image into the output (`\href`, `\url`, `\includegraphics`, `\htmlClass`, `\htmlStyle`, and
  `\htmlId` and `\htmlData` without `htmlIds`) an error when `trust` is not set, instead of its
  name drawn in the error color. The parser checks it where it parses the command, after every
  macro expansion, so `\def`, `\newcommand`, `\let`, a macro of the settings, a group or an
  argument of another command does not hide the command. The label settings turn it on.
- `Settings.nodeRanges` gives a function node and a base with scripts the source range of the
  whole construct (`\frac{a}{b}`, `x^2`). KaTeX gives these nodes no location, so the pieces
  would have no source text. Only `Label.pieces` turns it on. With it off, the parse tree is
  that of KaTeX, as the 11,885 corpus cases check.

`\htmlId` reaches the pieces through the parse tree: the tag of a piece is the `id` of its
`html` node. The display list has no field for it.

### Ids

An id is a value of one of three kinds, `tag name`, `text source occurrence` or
`position path`, so ids of two kinds cannot collide. The text forms are `#name`, `source` or
`source#k`, and `@path`; three rules (`~#k` for an empty source text, a `~` before a source
text that starts with `#`, `@` or `~`, and an explicit number after a source text that ends
with `#` and digits) make the text form unique, and `PieceId.ofString` reads each text form back. See the module docstring for
which id a piece gets and for what is stable. In short:

- The same label gives the same ids. The ids of a label are distinct.
- A tag stays when anything else changes, and a tag never changes the id of another piece.
- `x#2` stays while there is one earlier piece with the source text `x`. Material that is
  added after a piece never changes its tag or text id (checked on generated formulas).
- `@0.frac.num.1` changes when the tree before it changes.

The source text of a piece is the text that is written in the label. The text layer gives a
formula to the math layout as tokens put together again (`\alpha^2` becomes `\alpha ^2`), so
`Label.pieces` finds each formula in the text of the label again and maps the ranges back.

For the second parse (`Settings.nodeRanges`), the macro expander gives each token of a macro
body the location of the macro call in the formula, and a prime the location of its `'`. So the
one node that a call makes has the source text of the call: `\neq` (which KaTeX builds from
several boxes) is a group named `\neq`, `\operatorname{lcm}` is a group named by its source,
`f'` has a leaf `'`, and a user macro that gives one symbol is a leaf with the name of the
macro. The limits:

- For a macro with arguments, the range of the call is the name of the macro only
  (`\rlap{x}` is named `\rlap`): the expander does not keep where the last argument ended.
  The arguments keep their own source text.
- If a call makes several nodes side by side (`\def\A{y+y}`), none of them has a source text:
  no one node is the call.
- The pieces inside the group of a call have no source text (their ids are positions).
- A token that `\let` or `\futurelet` gives to a second place keeps the location of the
  first, so the second leaf has no source text.

A node around one leaf with the same source text is not a piece (`\frac12`: the `1` is a leaf,
and a later `1` is `1#2`). An operator with limits is drawn by the node of its scripts in
display style; its leaf is given the name of the operator, so the names agree in both styles.

### Geometry

All lengths are whole numbers of scaled points. The outline of a leaf is the shape that the
SVG back end draws for the item: the font outline, scaled, slanted, reflected and moved as
`pictureParts` does it, rounded to the nearest sp with whole-number arithmetic. A path item
(a radical sign, a stretchy arrow) is read from its SVG path data by `LeAnTeX.Backend.SvgPath`
and mapped from its view box into its rectangle; its clip rectangle is given beside it and is
not applied. The box of a leaf is the box of the control points of its outline, so it can be
larger than the ink of a curve by a small amount. The box of a group is the union of the boxes
of its leaves. An item without ink (a space) is not a piece.

### Matching

`Label.Piece.matchPlan a b` first pairs parts that have the same explicit tag. It then
compares source texts, starting with groups that have the most leaves. A pair reserves its
leaves in both formulas. A group that contains a reserved part cannot move as a whole.

The number in a name such as `x#2` gives the order in one formula. An edit can change
that order. For example, when `x+x^2` changes to `x^2+x`, the power moves as one piece.
The remaining `x` on the left matches the remaining `x` on the right. If a text has more
than one available partner, the plan gives a warning. Use distinct `\htmlId` tags to tell
the occurrences apart. With `ignoreTags`, the matcher skips tags and compares the texts
inside tagged groups.

`Label.Piece.matching a b` gives only the pairs in source order. For an animation, use
the plan. Move the `pairs`, fade out the leaves in `fadeOut`, fade in the leaves in
`fadeIn` and show `warnings` to the author. The caller draws the animation.

### Limits

- Under `\pmb` each glyph is drawn two times (KaTeX's shadow): the node is a group of two
  leaves without source texts.
- A formula whose macros are defined in the text of the label around it, and a formula that the
  TeX-rule layout laid out, have leaves without groups.
- A glyph of the text outside formulas has no source range. Its source text is its character,
  as the font maps the glyph (for a ligature, the ligature character).
- The letters of an operator name (`\sin`, `\operatorname{lcm}`) are leaves of its group
  without source texts: their ids are positions (`@0/1`).

## Using labels from another library

For a library that sets labels with LeAnTeX (PILean):

- **Font set.** Use `LeAnTeX.Fonts.builtinFigure` (`import LeAnTeXFonts.Figure`; 15.1 MB in a
  program): roman and sans-serif text at each size, and all formulas. Only typewriter text
  needs `builtinFull`. The default `builtin` (7.1 MB) cannot set text of 8 pt or less.
- **`Except`.** Each set is a `Thunk (Except String Fonts)`. An error means that the bytes in
  the program are not those of the manifest: treat it as a failed build, not as a label to
  draw in another way. `Fonts.verifiedIdentity figureFiles` is the text for an audit record.
- **Build through Lake.** `LeAnTeXFonts` is precompiled, so `lake build`, `lake lean` and the
  language server load compiled code, and the fonts cost about 0.2 s (default) to 0.5 s
  (figure) one time for each process. A file that is run without Lake's plugins
  (`lake env lean --run`) decodes, checks and reads the fonts with the interpreter for each
  evaluation: tens of seconds.
- **Width.** `LabelStyle.width` gives a paragraph; lines are not hyphenated, and a word that is
  wider than the width gives a warning. Without it the label has its natural width, which can
  be 0 or less than 0 (the ink is then outside the box).
- **`typesetMath … (display := true)`** is the formula in `\displaystyle` on the line of the
  label, with the tight box of the formula. `$$…$$` in `typesetLabel` is TeX's displayed line.
- **Piece ids.** Write `x`, `x#2`, `#name`, `@path`. Give a tag (`\htmlId{name}{…}`) to each
  piece that a theorem or an animation refers to: a tag is the only id that no other edit of
  the formula changes. Wrinkles: a number is a group (`100`) around its digits; a macro with
  arguments is named by its name only; `=` is `=`, and only a source text that starts with
  `#`, `@` or `~` has `~` before it; pieces inside a macro call have position ids.
- **After a new revision** in the `require` line, run `lake update leantex`. Without it, Lake
  keeps building the revision of `lake-manifest.json`. A build with a local path in place of
  the revision needs the same command.

## The size of a clone

Measured on `main` before this change: the pack that a clone downloads is 19.7 MiB. Of the
files at the head of `main`, the fonts take 12.4 MiB of the pack, `fixtures/` 1.6 MiB and
`corpus/` 0.2 MiB: the test data compress well. The working tree is 63 MB, of which
`fixtures/` and `corpus/` are 35 MB.

So a move of the test data to another repository saves 35 MB of disk in each clone and almost
nothing of the download, and the history keeps the old files in any case (it is not
rewritten). The test data stay in the repository. The other choice is a second repository for
the test data, fetched by the test target at a fixed revision.
