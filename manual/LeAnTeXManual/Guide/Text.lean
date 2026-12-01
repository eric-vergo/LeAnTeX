/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Text and Line Breaking" =>
%%%
tag := "text"
htmlSplit := .never
%%%

The text layer sets paragraphs of LaTeX source into lines with the algorithms of TeX:

* the hyphenation of Liang, with the patterns of TeX
* the Knuth–Plass line breaker
* the space factor and the interword glue of TeX
* the interline glue of TeX between the lines.

Each length is an integer number of scaled points, calculated with the rounding of TeX.

# Typesetting a Fragment
%%%
tag := "text-typeset"
%%%

{name}`LeAnTeX.Text.typeset` takes a source and a font resolver. The font resolver is a
function from a font key to a font that `LeAnTeX.OpenType` read. The font key is the family,
series, shape and size that LaTeX selects. The function returns a document of lines, or an
error with its position.

The `Fonts.load` function of the back ends builds the resolver for New Computer Modern.
`LeAnTeX.Text.latinModernFile` names the Latin Modern files instead. `Document.toDisplayList`
gives the display list of the lines.

```lean
open LeAnTeX.Backend in
def raggedSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts r#"\hsize=220pt \rightskip=0pt plus 40pt
Stretchable glue at the right of every line lets the margin vary while
the interword spaces stay close to their natural width; the line
breaker still chooses all the breaks of the paragraph together.\par
\hsize=220pt \parindent=0pt \hangindent=30pt \hangafter=1
Hanging indentation: every line after the first is indented by thirty
points, a form often used for lists of references and glossaries."#
```

:::svgOf raggedSvg
Two paragraphs with TeX parameters that the source sets: a stretchable `\rightskip`, and
hanging indentation.
:::

# The Line Breaker
%%%
tag := "line-breaking"
%%%

{name}`LeAnTeX.Text.breakParagraph` is the algorithm of TeX. Its sources are the paper of Knuth
and Plass, *The TeXbook*, and the algorithm that *TeX: The Program* documents. It has these
parts:

* legal breakpoints, badness and fitness classes
* demerits with the adjacent, double-hyphen and final-hyphen terms
* the first pass without hyphenation, the second pass with hyphenation, and the third pass with
  `\emergencystretch`
* looseness, hanging indentation and `\parshape`.

If two breaks are equally good, the line breaker selects one as TeX does.
{name}`LeAnTeX.Text.setLines` builds the lines from the breaks. It rounds their glue settings to
single precision, as LuaTeX stores them.

The line breaker checks its own result before it returns the result. Each break must be a
legal breakpoint or the end, the breaks must increase, and the last break must be the end of
the paragraph. The theorems of {ref "proofs"}[What Is Proved] state these conditions exactly.
They also tell what they do not cover. A comparison with TeX shows that the breaks are the
breaks of TeX. This is not proved.

# Hyphenation
%%%
tag := "hyphenation"
%%%

{name}`LeAnTeX.Text.Patterns.points` applies the patterns of Liang as LuaTeX applies them. It
uses the minima `\lefthyphenmin` and `\righthyphenmin` (2 and 3 by default). The library
contains two sets of patterns:

* the English patterns of plain TeX, which LaTeX uses by default (`Patterns.english`)
* `usenglishmax` from hyph-utf8.

```lean (name := hyphenEx)
#eval LeAnTeX.Text.Patterns.english.points "hyphenation" 2 3
```

```leanOutput hyphenEx
#[2, 6]
```

The result lists the positions of the hyphenation points: `hy-phen-ation`.

# What the Front End Understands
%%%
tag := "text-supported"
%%%

The list below is quoted from the document of the text layer, as it is committed. Thus, the list
is exactly what the code supports:

{quoteSection "docs/text.md" "The front end: what it understands"}

# What It Does Not Do
%%%
tag := "text-unsupported"
%%%

{quoteSection "docs/text.md" "Not implemented, against a full LaTeX"}
