/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta
import LeAnTeXFonts

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Labels, Built-in Fonts and Parts" =>
%%%
tag := "labels"
htmlSplit := .never
%%%

A program that draws figures sets many short texts: titles, the names of axes, the texts of
nodes. This chapter shows how such a program uses LeAnTeX:

* The fonts are values of the program. The program reads no font file.
* A function gives the box of a label in scaled points, and its display list.
* Each glyph and each group of a formula has a name, a box and an outline.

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

:::table +header
* * Import
  * Value
  * Files
* * `LeAnTeXFonts`
  * {name}`LeAnTeX.Fonts.builtin`
  * the default set: four roman text fonts of the 10-point design and two math fonts
* * `LeAnTeXFonts.Small`
  * `LeAnTeX.Fonts.builtinSmall`
  * the default set and the two roman fonts of the 8-point design
* * `LeAnTeXFonts.Sans`
  * `LeAnTeX.Fonts.builtinSans`
  * the default set, the six sans-serif text fonts and the sans-serif math font
* * `LeAnTeXFonts.Mono`
  * `LeAnTeX.Fonts.builtinMono`
  * the default set and the four typewriter fonts
* * `LeAnTeXFonts.Full`
  * `LeAnTeX.Fonts.builtinFull`
  * all the fonts above
:::

Each value is a `Thunk`. The program decodes and reads the fonts when it first uses the
value. The default set adds 7 MB to a program.

If a label uses a font that the set does not contain, {name}`LeAnTeX.typesetLabel` gives an
error. It does not use a different font. For example, the default set has no sans-serif font
and no font of the 8-point design. Text of 8 points or less (`\tiny`, `\scriptsize`) must have
the 8-point design.

## The Manifest Check
%%%
tag := "labels-manifest"
%%%

The bytes of a built-in font are the bytes of its file. The build makes sure of this:

1. The program `leantex-embed` reads each font file and {file}`fonts/MANIFEST.tsv`.
2. It compares the size and the SHA-256 of each file with the manifest.
3. If all files agree, it writes the bytes of each file as Base64 text into the build folder.
   If one file does not agree, it stops with an error and writes nothing.
4. Each module of `LeAnTeXFonts` includes the text of its file.

Lake does these steps again when a font file, the manifest or the program changes. The command
`lake test` compares each built-in font with its file and with the manifest again.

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

The complete, unmodified package is available at https://ctan.org/pkg/newcomputermodern.

The authors of the fonts give no support for this program or for this copy of the fonts.
```

{name}`LeAnTeX.Fonts.noticeFor` adds the names of the files. `LeAnTeX.Fonts.licenseTexts`
contains the two license texts. {ref "licences"}[Licenses] gives the license of the fonts.

# The Box of a Label
%%%
tag := "labels-box"
%%%

{name}`LeAnTeX.typesetLabel` sets a text on one line at its natural width. The text can
contain formulas in `$…$`. The result is a {name}`LeAnTeX.Label`. It contains:

* `box`: the width, the height and the depth of the label, as whole numbers of scaled points
  ({name}`LeAnTeX.BoxSp`)
* `list`: the display list, with the baseline origin of the first line at `(0, 0)`.

{name}`LeAnTeX.measureLabel` gives only the box.

```lean (name := boxEx)
open LeAnTeX in
#eval (measureLabel Fonts.builtin.get "Area under $f(x) = \\frac{1}{1+x^2}$").toOption
```

```leanOutput boxEx
some { width := 6797520, height := 553850, depth := 264327 }
```

One point is 65536 scaled points. Thus this label is 103.7 pt wide.

The box is the box that TeX gives to the line. It is not the box of the ink. The width is the
width of the widest line. The height is the height of the first line. The depth is the distance
from the first baseline to the bottom of the last line. A label has more than one line only if
it contains `\\`.

A {name}`LeAnTeX.LabelStyle` sets the size of the font in scaled points, the family (roman,
sans serif, typewriter) and bold. It also sets the limits on the work
({name}`LeAnTeX.Label.settings`). With these limits, a label from a source that you do not
trust has a bounded cost.

# The Parts of a Label
%%%
tag := "labels-parts"
%%%

{name}`LeAnTeX.Label.parts` gives the parts of a typeset label, from left to right. A part is
a leaf or a group:

* A leaf is one item of the display list: a glyph, a rule (for example the bar of a fraction),
  a path picture (for example a radical sign) or an image.
* A group is a node of a formula that draws more than one item: a fraction, a base with its
  exponent, the material of `\htmlId`.

Each part ({name}`LeAnTeX.Label.Part`) has these data:

* `id`: its name. Each part of a label has a different name.
* `kind` and `node`: the type of the part, and the KaTeX type of its node.
* `source` and `text`: the range of its source in the text of the label, and that source text.
* `box`: its box in scaled points.
* `items`: the range of items of the display list that it covers.
* `outline`: the outline of a leaf, as a path with coordinates in scaled points.
* `color`: the color that the formula gave to a leaf.
* `parent`: the index of the group that contains the part.

The outline of a glyph is the outline that the SVG back end draws: the same font, size and
position. The outline of each glyph is a separate path. The holes of a glyph (for example the
hole of an `o`) are subpaths, as in the font.

## Names
%%%
tag := "labels-names"
%%%

The `id` of a part is the first of these three names that no part before it has:

1. The tag. `\htmlId{name}{…}` gives the name `name` to its material.
2. The source text. The first part with a given source text has that text as its `id`. The
   second part with that text has `text#2`, the third has `text#3`.
3. The position in the formula: `@` and the path of the part, for example `@0.frac.num.1`.

A path starts with the index of the top-level node. Each step down adds the type of the node
and the role of the child (`0.frac.num` is the numerator of the first node). A child of a
group in braces adds only its index (`0.frac.num.1` is the second node of that numerator). An
item that a group draws itself has the path of the group, then `/` and an index. The bar of a
fraction is such an item.

These properties are always true:

* The same text and style give the same names.
* The names of one label are different from each other.
* The names do not depend on the fonts.

How a name changes when you change the label:

* A tag does not change, unless a part before it gets the same tag.
* A name from the source text changes only if you add or remove a part with the same source
  text before it.
* A name from the position changes if you add or remove a node before it in its group.

Thus, give a tag to a part that an animation must find after the formula changes.

## A Worked Example
%%%
tag := "labels-example"
%%%

This example sets a formula, lists its parts, and gets one part by its name.

```lean (name := partsEx)
open LeAnTeX in
#eval do
  let fonts := Fonts.builtin.get
  let .ok label := typesetLabel fonts "$\\htmlId{lhs}{a^2+b^2} = c^2$" | return
  let parts := label.parts fonts
  for p in parts do
    IO.println s!"{p.id}: {repr p.kind}, items {p.items}, path {p.path}"
  -- one part by its name, with its box and the start of its outline
  let some c := Label.Part.find? parts "c" | return
  IO.println s!"c: box {c.box.xMin} {c.box.yMin} {c.box.xMax} {c.box.yMax}"
  IO.println (c.pathData.take 40)
```

```leanOutput partsEx
lhs: LeAnTeX.Label.PartKind.group, items (0, 5), path 0
a^2: LeAnTeX.Label.PartKind.group, items (0, 2), path 0.html.0
a: LeAnTeX.Label.PartKind.glyph, items (0, 1), path 0.html.0.supsub.base
2: LeAnTeX.Label.PartKind.glyph, items (1, 2), path 0.html.0.supsub.sup
+: LeAnTeX.Label.PartKind.glyph, items (2, 3), path 0.html.1
b^2: LeAnTeX.Label.PartKind.group, items (3, 5), path 0.html.2
b: LeAnTeX.Label.PartKind.glyph, items (3, 4), path 0.html.2.supsub.base
2#2: LeAnTeX.Label.PartKind.glyph, items (4, 5), path 0.html.2.supsub.sup
=: LeAnTeX.Label.PartKind.glyph, items (5, 6), path 1
c^2: LeAnTeX.Label.PartKind.group, items (6, 8), path 2
c: LeAnTeX.Label.PartKind.glyph, items (6, 7), path 2.supsub.base
2#3: LeAnTeX.Label.PartKind.glyph, items (7, 8), path 2.supsub.sup
c: box 2854092 -289669 3109027 7209
M3042180 -212992 C3042180 -196608 305070
```

The group `lhs` has its name from `\htmlId`. The three exponents have the same source text,
thus their names are `2`, `2#2` and `2#3`. The last two lines show the box of the letter `c` and
the start of its outline, in scaled points.

These functions find parts:

* {name}`LeAnTeX.Label.Part.find?` gives the part with a given `id`.
* {name}`LeAnTeX.Label.Part.withText` gives all parts with a given source text.
* {name}`LeAnTeX.Label.Part.topLevel` gives the parts that are in no group.
* {name}`LeAnTeX.Label.Part.children` and {name}`LeAnTeX.Label.Part.leaves` give the parts of
  a group.
* {name}`LeAnTeX.Label.Part.matching` gives the parts that two labels have in common. It makes
  pairs of the parts with the same `id`, for names from a tag or from the source text. A
  program that changes one formula into a different formula keeps these parts.

`\htmlId` and `\htmlData` are permitted in a label, and they draw nothing. The other HTML
commands are refused, as in all formulas without `trust`.
