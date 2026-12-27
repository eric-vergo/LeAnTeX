/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import VersoManual
import LeAnTeXManual.Meta
import LeAnTeXFonts.Figure

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Labels, Built-in Fonts and Pieces" =>
%%%
tag := "labels"
htmlSplit := .never
%%%

A program that draws figures sets many short texts: titles, the names of axes, the texts of
nodes. This chapter shows how such a program uses LeAnTeX:

* The fonts are values of the program. The program reads no font file.
* A function gives the box of a label in scaled points, and its display list.
* Each glyph and each group of a formula is a piece with a name, a box and an outline.

The functions of this chapter have no effects. Their results depend on their arguments only.
The design note {file}`docs/design/pure-fonts-and-parts.md` gives the measurements and the
reasons.

# Built-in Fonts
%%%
tag := "labels-fonts"
%%%

The library `LeAnTeXFonts` contains the font files of {file}`fonts/newcomputermodern` as
values. It has one module for each file. A program contains the bytes of a font only if it
imports the module of that font, or a module of a set that contains the font.

::::fontSets
:::table +header
* * Import
  * Value
  * Files
  * Size in a program
* * `LeAnTeXFonts`
  * {name}`LeAnTeX.Fonts.builtin`
  * the default set: four roman text fonts of the 10-point design and two math fonts
  * 7.1 MB
* * `LeAnTeXFonts.Small`
  * `LeAnTeX.Fonts.builtinSmall`
  * the default set and the two roman fonts of the 8-point design
  * 8.9 MB
* * `LeAnTeXFonts.Figure`
  * `LeAnTeX.Fonts.builtinFigure`
  * the set above, the six sans-serif text fonts and the sans-serif math font
  * 15.1 MB
* * `LeAnTeXFonts.Sans`
  * `LeAnTeX.Fonts.builtinSans`
  * the default set and the sans-serif fonts; formulas are drawn with the sans-serif math font
  * 13.2 MB
* * `LeAnTeXFonts.Mono`
  * `LeAnTeX.Fonts.builtinMono`
  * the default set and the four typewriter fonts
  * 10.3 MB
* * `LeAnTeXFonts.Full`
  * `LeAnTeX.Fonts.builtinFull`
  * all the fonts above
  * 18.4 MB
:::
::::

Each value is a `Thunk` of a result: the fonts, or an error. The program decodes, checks and
reads the fonts when it first uses the value.

If a label uses a font that the set does not contain, {name}`LeAnTeX.typesetLabel` gives an
error. It does not use a different font. These are the only inputs that the default set cannot
set:

:::table +header
* * Input
  * Set that you must have
* * roman text of 8 points or less (`\tiny`, `\scriptsize`, `\footnotesize`, or a style with
    such a size)
  * `builtinSmall`, `builtinFigure` or `builtinFull`
* * sans-serif text (`\textsf`, `\sffamily`, or the sans-serif family in the style)
  * `builtinFigure`, `builtinSans` or `builtinFull`
* * typewriter text (`\texttt`, `\ttfamily`, or the typewriter family in the style)
  * `builtinMono` or `builtinFull`
:::

All formulas, with their exponents and their alphabets (`\mathsf`, `\mathtt`, `\mathbb`,
`\mathcal`), and roman text above 8 points in each shape and weight, are set with the default
set. A program that draws figures and does not know its labels uses `builtinSmall` or
`builtinFigure`.

A character that no font of the set has (for example a Chinese character) is drawn as a
box, and the label has a warning for it ({name}`LeAnTeX.Label.warnings`).

## The Manifest Check
%%%
tag := "labels-manifest"
%%%

The bytes of a built-in font are the bytes of its file. Two checks make sure of this.

The first check is a step of the build:

1. The program `leantex-embed` reads each font file and {file}`fonts/MANIFEST.tsv`.
2. It compares the size and the SHA-256 of each file with the manifest. It also looks for font
   files that the manifest does not list.
3. If all is correct, it writes the bytes of each file as Base64 text into the build folder.
   If not, it stops with an error and writes nothing.
4. Each module of `LeAnTeXFonts` includes the text of its file.

The manifest and all files of the font folder are inputs of this step. Thus Lake does the step
again when you change, add or remove one of them. `lake test` makes seven such changes on a
copy of a built tree and makes sure that each build of the step fails. The script
{file}`tools/font-tamper-check.sh` makes the same changes and builds the whole library each
time.

The second check is in the program. The source of each module contains the SHA-256 of the
manifest for its file. When a program first reads the bytes of a font, it calculates their
SHA-256 and compares it with that value. If the two are different, or if the text is not
Base64, there are no bytes: the set gives an error and no fonts. Thus a text that was changed
in the build folder after the first check cannot become a font.

{name}`LeAnTeX.Fonts.verifiedIdentity` gives a text with the name and the SHA-256 of each file
of a set, or an error if a file fails the second check. A program that records which fonts
drew a picture records this text.

The functions that read font files ({name}`LeAnTeX.Backend.Fonts.load`) stay. They call the
same function as the built-in sets ({name}`LeAnTeX.Backend.Fonts.ofBytes`). Thus the two give
the same result for the same files.

## The License Notice
%%%
tag := "labels-notice"
%%%

A program with built-in fonts gives copies of the font files to each person who receives the
program. The license of the fonts makes this a distribution of a part of the package. Such a
program must be able to show {name}`LeAnTeX.Fonts.notice`:

```lean (name := noticeEx)
#eval IO.println LeAnTeX.Fonts.notice
```

```leanOutput noticeEx
This program contains font files of New Computer Modern, version 8.1.1, by Antonis Tsolomitis. The files are a selection of the files of the package. Each file is unmodified and has its own name. The selection of files is the only change to the package.

The fonts are distributed under the GUST Font License, version 1.0, which is the LaTeX Project Public License, version 1.3c or later.

The complete, unmodified package is available at https://ctan.org/pkg/newcomputermodern. Version 8.1.1, as CTAN published it, is kept at https://github.com/eric-vergo/LeAnTeX/releases/download/fonts-newcm-8.1.1/newcomputermodern.zip (SHA-256 9cc2e55835ab9adac227ccf1b8ed68bc0f73845489ea3533b88a1f56bd05d79a).

The authors of the fonts give no support for this program or for this copy of the fonts.
```

{name}`LeAnTeX.Fonts.noticeFor` adds the names of the files. `LeAnTeX.Fonts.licenseTexts`
contains the two license texts and the package's statement of its licenses (`License.txt`). {ref "licences"}[Licenses] gives the license of the fonts.

# The Box of a Label
%%%
tag := "labels-box"
%%%

{name}`LeAnTeX.typesetLabel` sets a text. The text can contain formulas in `$…$` and displayed
formulas in `$$…$$`. The result is a {name}`LeAnTeX.Label`. It contains:

* `box`: the width, the height and the depth of the label, as whole numbers of scaled points
  ({name}`LeAnTeX.BoxSp`)
* `list`: the display list, with the baseline origin of the first line at `(0, 0)`
* `warnings`: the warnings.

{name}`LeAnTeX.measureLabel` gives only the box. {name}`LeAnTeX.typesetMath` sets one formula
that you give without `$…$`, in text style or in display style.

```lean (name := boxEx)
open LeAnTeX in
#eval do
  let .ok fonts := Fonts.builtin.get | return none
  return (measureLabel fonts "Area under $f(x) = \\frac{1}{1+x^2}$").toOption
```

```leanOutput boxEx
some { width := 6797520, height := 553850, depth := 264327 }
```

One point is 65536 scaled points. Thus this label is 103.7 pt wide.

The box is the box that TeX gives to the label. It is not the box of the ink. The height is the
height of the first line. The depth is the distance from the first baseline to the bottom of
the last line.

A {name}`LeAnTeX.LabelStyle` sets the size of the font in scaled points, the family (roman,
sans serif, typewriter), bold, and the width:

* Without a width, the label has its natural width: the width of its widest line. A line ends
  only where the text ends it (`\\`, `\break`, an empty line, a displayed formula). LeAnTeX
  does not break a line at a different place, also if the line is longer than `\hsize`.
  Material that TeX centers or sets flush right (`\centering`, `\raggedleft`, `\hfill`, a
  displayed formula) is placed in that width.
* The natural width can be 0 (`\rlap{x}`, `\phantom{}`, an empty label). It can also be less
  than 0, when a negative space pulls material back: `a\hspace{-2em}b` has the width -618660
  sp. The box has this width, and the ink is outside the box. A program that places labels
  must accept a width of 0 or less. The SVG and HTML pictures of such a label have the size 0
  and their padding.
* A line with a natural width of `\maxdimen` (16383.99998 pt) or more, or of `-\maxdimen` or
  less, is an error.
* With a width, the text is a paragraph of that width. TeX's line breaker breaks its lines,
  and the width of the box is the width that you gave.

The style also sets limits on the work ({name}`LeAnTeX.Label.settings`): on the length of the
source, the tokens, the nesting and the steps of the line breaker. These limits do not bound the
time or the memory of all stages. For a label from a source that you do not trust, use also a
time-out and a memory limit of your own ({ref "untrusted"}[Untrusted Input]).

These labels are errors: a label with a size that is not positive, and a label with a formula
that contains `\\` outside an environment.

# The Pieces of a Label
%%%
tag := "labels-parts"
%%%

{name}`LeAnTeX.Label.pieces` gives the pieces of a typeset label, from left to right. A piece
is a leaf or a group:

* A leaf is one item of the display list that has ink: a glyph, a rule (for example the bar of
  a fraction), a path picture (for example a radical sign) or an image.
* A group is a node of a formula that is not one leaf: a fraction, a base with its exponent,
  the material of `\htmlId`.

The pieces follow the source of the formula:

* Each letter, digit and sign of the source is a leaf. This is also true for adjacent letters
  (`ab`) and for the letters of `\text{ab}`.
* A number is a group of its digits: `100` and `3.14` are groups, and each digit is a leaf.
* A space is not a piece.

Each piece ({name}`LeAnTeX.Label.Piece`) has these data:

* `id`: its name ({name}`LeAnTeX.Label.PieceId`). Each piece of a label has a different name.
  `name` is the text form of the `id`.
* `kind` and `node`: the type of the piece, and the KaTeX type of its node.
* `source` and `text`: the range of its source in the text of the label, and that source text.
* `box`: its box in scaled points.
* `items`: the range of items of the display list that it covers.
* `outline`: the outline of a leaf, as a path with coordinates in scaled points.
* `color`: the color that the formula gave to a leaf.
* `parent`: the index of the group that contains the piece.

The outline of a glyph is the outline that the SVG back end draws: the same font, size and
position. The outline of each glyph is a separate path. The holes of a glyph (for example the
hole of an `o`) are subpaths, as in the font.

## Names
%%%
tag := "labels-names"
%%%

There are three types of name. A name of one type is never equal to a name of a different type.

:::table +header
* * Type
  * Meaning
  * Text form
* * tag
  * the name that `\htmlId{name}{…}` gives to its material
  * `#name`
* * source text
  * the source text of the piece, with its number among the pieces with that text
  * `text` for the first, `text#2` for the second
* * position
  * the path of the piece in the formula
  * `@0.frac.num.1`
:::

A piece gets the first of these that applies:

1. A tag, if the piece has one and no piece before it has the same tag.
2. Its source text with its number, if the piece has a source text. The number counts all
   pieces with that text from left to right.
3. Its position.

A path starts with the index of the top-level node. Each step down adds the type of the node
and the role of the child (`0.frac.num` is the numerator of the first node). A child of a
group in braces adds only its index (`0.frac.num.1` is the second node of that numerator). An
item that a group draws itself has the path of the group, then `/` and an index. The bar of a
fraction is such an item.

The text form of a name is unique. Three rules make it so. An empty source text is written
`~#k`, with its number `k`. A source text that starts with `#`, `@` or `~` has `~` before it.
A source text that ends with `#` and digits always has its number.

The library is written to have these properties. They are tested on 2,674 labels and on 400
generated formulas, not proved:

* The same text and style give the same names.
* The names of one label are different from each other.
* The names do not depend on the fonts.

How a name changes when you change the label (also tested, not proved):

* A tag changes only if a piece before it gets the same tag. A tag never changes the name of a
  different piece.
* A name from the source text changes only if you add or remove a piece with the same source
  text before it. Text that you add after a piece does not change the name of the piece.
* A name from the position changes if you add or remove a node before it in its group.

Thus, give a tag to a piece that an animation must find after the formula changes.

## A Worked Example
%%%
tag := "labels-example"
%%%

This example sets a formula, lists its pieces, and gets one piece by its name.

```lean (name := partsEx)
open LeAnTeX in
#eval do
  let .ok fonts := Fonts.builtin.get | return
  let .ok label := typesetMath fonts "\\htmlId{lhs}{a^2+b^2} = c^2" | return
  let pieces := label.pieces
  for p in pieces do
    IO.println s!"{p.name}: {repr p.kind}, items {p.items}, path {p.path}"
  -- one piece by its name, with its box and the start of its outline
  let some c := Label.Piece.named? pieces "c" | return
  IO.println s!"c: box {c.box.xMin} {c.box.yMin} {c.box.xMax} {c.box.yMax}"
  IO.println (c.pathData.take 40)
```

```leanOutput partsEx
#lhs: LeAnTeX.Label.PieceKind.group, items (0, 5), path 0
a^2: LeAnTeX.Label.PieceKind.group, items (0, 2), path 0.html.0
a: LeAnTeX.Label.PieceKind.glyph, items (0, 1), path 0.html.0.supsub.base
2: LeAnTeX.Label.PieceKind.glyph, items (1, 2), path 0.html.0.supsub.sup
+: LeAnTeX.Label.PieceKind.glyph, items (2, 3), path 0.html.1
b^2: LeAnTeX.Label.PieceKind.group, items (3, 5), path 0.html.2
b: LeAnTeX.Label.PieceKind.glyph, items (3, 4), path 0.html.2.supsub.base
2#2: LeAnTeX.Label.PieceKind.glyph, items (4, 5), path 0.html.2.supsub.sup
=: LeAnTeX.Label.PieceKind.glyph, items (5, 6), path 1
c^2: LeAnTeX.Label.PieceKind.group, items (6, 8), path 2
c: LeAnTeX.Label.PieceKind.glyph, items (6, 7), path 2.supsub.base
2#3: LeAnTeX.Label.PieceKind.glyph, items (7, 8), path 2.supsub.sup
c: box 2854092 -289669 3109027 7209
M3042180 -212992 C3042180 -196608 305070
```

The group `#lhs` has its name from `\htmlId`. The three exponents have the same source text,
thus their names are `2`, `2#2` and `2#3`. The last two lines show the box of the letter `c` and
the start of its outline, in scaled points.

These functions find pieces:

* {name}`LeAnTeX.Label.Piece.named?` gives the piece with a given name in its text form.
  {name}`LeAnTeX.Label.Piece.find?` gives the piece with a given `id`.
* {name}`LeAnTeX.Label.Piece.withTag?` gives the piece with a given tag.
* {name}`LeAnTeX.Label.Piece.withText` gives all pieces with a given source text.
* {name}`LeAnTeX.Label.Piece.topLevel` gives the pieces that are in no group.
* {name}`LeAnTeX.Label.Piece.children` and {name}`LeAnTeX.Label.Piece.leaves` give the pieces
  of a group.
* {name}`LeAnTeX.Label.Piece.matchPlan` makes pairs of pieces. Tags have priority. Then
  the function compares source texts, with the largest groups first. A pair uses each leaf
  only once. If there is more than one possible match, show the warning to the author.
  Move the pairs. Fade out the leaves in `fadeOut` and fade in the leaves in `fadeIn`.
* {name}`LeAnTeX.Label.Piece.matching` gives only the pairs. In `x+x^2` and `x^2+x` the
  powers make one pair. The two other letters `x` make a pair even though their numbers
  are different.

Some pieces have names that you do not expect:

* A macro that makes one symbol is one piece with the name of the macro: `\neq` is a group
  with the name `\neq`. The pieces in that group have position names. In `\not=`, the slash
  is a leaf `\not` and the `=` is a leaf `=`.
* The letters of an operator name (`\sin`, `\operatorname{lcm}`) have position names, for
  example `@0/1`. The group has the name of its source.
* A macro with arguments has the name of the macro only: `\rlap{x}` has the name `\rlap`.
* A prime is a piece with the name `'`.
* The `1` of `\frac12` is one leaf. It is not a group and a leaf.
* An operator with limits has its own leaf with the name of the operator (`\sum`), in text
  style and in display style.

`\htmlId` and `\htmlData` are permitted in a label, and they draw nothing. A key of
`\htmlData` must be a name of an attribute: a key with a space, a quote, `>`, `/`, `=` or a
control character is an error, as in KaTeX. The other HTML commands, `\href`, `\url` and
`\includegraphics` are errors in a label, also when a macro or a group hides them
(`refuseUntrusted` in the settings of a label).

# Using Labels from Another Library
%%%
tag := "labels-library"
%%%

Obey these rules when a library sets its labels with LeAnTeX:

* Use the set `LeAnTeX.Fonts.builtinFigure` (import `LeAnTeXFonts.Figure`). It sets roman and
  sans-serif text at each size, and all formulas. It adds 15.1 MB to a program.
* A font set is a result: the fonts, or an error. An error tells you that the bytes in the
  program are not the bytes of the manifest. Stop the build when you get an error. Do not draw
  the label in a different way.
* Build with Lake (`lake build`, `lake lean`, or the language server). Lake then loads the
  compiled library, and the fonts are ready in 0.2 to 0.5 seconds, one time for each process.
  Each font file is decoded and checked one time for each process, also when two sets contain
  it.
  Without Lake (`lake env lean --run`), the interpreter reads the fonts again for each
  evaluation. This can take tens of seconds.
* Set `LabelStyle.width` to get a paragraph. LeAnTeX does not hyphenate the words of a label.
  If a word is wider than the paragraph, the label has a warning.
* `typesetMath` with `display := true` sets the formula in display style on the line of the
  label. Its box is the tight box of the formula. A formula in `$$…$$` in `typesetLabel` is a
  displayed line of TeX, with space above and below it.
* Give a tag (`\htmlId{name}{…}`) to each piece that a theorem or an animation refers to. A
  tag is the only name that a change of a different part of the formula cannot change.
* After you change the revision of LeAnTeX in the `require` line, run `lake update leantex`.
  If you do not, Lake continues to build the revision that `lake-manifest.json` contains.
