/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Math" =>
%%%
tag := "math"
htmlSplit := .never
%%%

LeAnTeX has two math layouts. The two layouts use the same parser, but they have different
purposes:

* The *KaTeX-compatible layout* ({name}`LeAnTeX.layout`) is a port of KaTeX 0.19.1, with the KaTeX
  font metrics compiled into the library. On each case of the committed corpora that a Lean string
  can hold (all but one), it accepts or rejects the input as KaTeX does, with the message of
  KaTeX, and it builds the box tree of KaTeX within the tolerances of {file}`docs/layout.md`. This
  is tested, not proved. {ref "agreement"}[Agreement with TeX and KaTeX] gives the figures. This
  layout reads no file at run time. It sets a formula that is not part of a text or a document,
  for example in the `math := true` mode of the back ends or in the formula preview of an editor.
* The *TeX-rule layout* ({name}`LeAnTeX.TeXMath.mlistToHlist`) follows the rules of TeX
  (*The TeXbook*, Appendix G). It uses the metrics of the fonts that LaTeX uses. It reads these
  metrics at run time from the Computer Modern metric (TFM) files of a TeX installation. The
  text and document layers use this layout when they have these files. A formula in a paragraph
  is material for the line breaker and the page builder. Lines and pages can agree with TeX only if
  the boxes of the formulas agree with the boxes of TeX.

# The Parser
%%%
tag := "math-parser"
%%%

{name}`LeAnTeX.parse` is a port of the KaTeX lexer, macro expander and parser. It has the full
function list of KaTeX, its environments, its built-in macros and its error messages.

The parser takes {name}`LeAnTeX.Settings`. These settings are the options of KaTeX with the
KaTeX defaults (display mode, user macros, `strict`, `trust`, `throwOnError`, `maxSize`, and
others). The settings also have two limits that only LeAnTeX has: `maxTokens` and `maxNesting`
(see {ref "untrusted"}[Untrusted Input]). The parser returns the parse tree or the error. It also
returns the warnings that the strict mode of KaTeX prints:

```lean (name := strictWarn)
#eval (LeAnTeX.parse "\\text{é}").warnings
```

```leanOutput strictWarn
#[]
```

```lean (name := strictErr)
#eval match (LeAnTeX.parse "x^1^2").result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput strictErr
"KaTeX parse error: Double superscript at position 4: x^1^̲2"
```

Some commands write a link, a class, an id, a style or an image into the output: `\href`,
`\url`, `\includegraphics` and the `\html…` commands. As in KaTeX, if `trust` is not set, the
parser does not make the link. It parses the formula and draws the name of the command in the
error color:

```lean (name := trustEx)
#eval match (LeAnTeX.parse "\\href{https://example.org}{x}").result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput trustEx
"parsed"
```

With the setting `refuseUntrusted`, such a command is an error. The parser checks the setting
after it expands the macros. Thus a macro (`\def`, `\newcommand`, `\let`, a macro of the
settings) or a group does not hide the command:

```lean (name := refuseEx)
#eval match (LeAnTeX.parse "\\def\\h{\\href}\\h{https://example.org}{x}"
    { refuseUntrusted := true }).result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput refuseEx
"KaTeX parse error: \\href is not permitted here: it writes a link, a class, an id, a style or an image into the output, and the settings refuse such commands at position 8: \\def\\h{\\̲h̲r̲e̲f̲}\\h{https://exa…"
```

The settings of a label turn `refuseUntrusted` on.

# The KaTeX-Compatible Layout
%%%
tag := "math-katex"
%%%

{name}`LeAnTeX.layout` parses a formula and lays it out into a box tree of the form that KaTeX
uses: spans, symbols and SVG images, with classes, heights, depths, widths and style properties.
The tests compare these with KaTeX. Lengths are integers of TeX scaled points (2⁻¹⁶ pt, ten points
to the em). Products and quotients are rounded to the nearest unit by integer arithmetic. Thus,
the result does not depend on the computer. KaTeX calculates with floating-point numbers, thus the
numbers are compared with a tolerance.

{name}`LeAnTeX.DisplayList.ofBox` evaluates the part of the KaTeX style sheet that the trees
use. It returns the display list, which has these items:

* glyphs at their positions (a glyph is a character of one of the twenty KaTeX faces, at a
  size)
* rules
* SVG paths
* the regions that map positions back to the source.

```lean
open LeAnTeX.Backend in
def cdSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts (r#"\begin{CD} A @>f>> B \\ @VgVV @VVhV \\ C @>>k> D"# ++
    r#"\end{CD} \quad \begin{pmatrix} a & b \\ c & d \end{pmatrix} \quad"# ++
    r#"|x| = \begin{cases} x & x \ge 0 \\ -x & x < 0 \end{cases}"#) { math := true }
```

:::svgOf cdSvg
A commutative diagram, a matrix and a case split, laid out by the KaTeX-compatible layout and
drawn with New Computer Modern Math.
:::


The back ends draw the KaTeX faces with New Computer Modern Math. They do not use the fonts of
KaTeX, because LeAnTeX does not include these fonts. Each face maps a character to the Unicode
mathematical character that it represents. The larger delimiters are the size variants of the
math font. A symbol is scaled and moved so that its ink fills the ink box of the KaTeX character.
The positions come from KaTeX, and the shapes come from New Computer Modern.
{ref "back-ends"}[Back Ends] lists the places where the positions and the shapes do not align.

# The TeX-Rule Layout
%%%
tag := "math-tex"
%%%

The TeX-rule layout changes the tree of the parser into a math list
({name}`LeAnTeX.TeXMath.toMathList`), as LaTeX does with `amsmath` and `amssymb`. Each symbol has
the math code that LaTeX gives it. Then the layout converts the list into boxes with the rules of
Appendix G. It uses the rounding of TeX, and the six places where the boxes of LuaTeX are
different from the boxes of TeX82.

The result is compared with LuaLaTeX on a corpus of formulas, not proved. Each box that this layout
builds there has the width, the height and the depth of TeX, and its characters and rules are at
the places of TeX. The full list of nodes is the list of TeX for 9,942 of the 13,338 boxes. The
other lists are different in fields that nothing draws, or in their nesting.
{ref "agreement-math-boxes"}[Formula Boxes] gives the details.

Pure Lean code reads and checks the metric files ({name}`LeAnTeX.TeXMath.Tfm`). If a file fails
a check, the layout refuses the file and does not use it.

*The metric files are not part of LeAnTeX.* A program reads them from its TeX installation
with {name}`LeAnTeX.TeXMath.readTfmDirs`. Then it gives them in
`LeAnTeX.Text.Settings.mathTfms`. The command `leantex-render --document --tfm DIR` does the
same. Without the metric files, the KaTeX-compatible layout sets each formula of a paragraph or
document. The boxes of this layout are the boxes of KaTeX, not of TeX. The samples of this
manual are built in this way: the build reads no file of a TeX installation.

## When Each Layout Is Used
%%%
tag := "math-which"
%%%

:::table +header
* * Where the formula is
  * Metric files given
  * Layout
* * A formula on its own (`render … { math := true }`, `LeAnTeX.layout`)
  * yes or no
  * KaTeX-compatible
* * In text or a document (`$…$`, `\[…\]`, `equation`, `align`, …)
  * no
  * KaTeX-compatible, every formula
* * In text or a document
  * yes
  * TeX-rule. For a formula that the TeX-rule layout refuses: KaTeX-compatible, with a warning
:::

A formula from the KaTeX-compatible layout is one box in the paragraph. No line break occurs in
this box. A formula from the TeX-rule layout is a list of nodes in the paragraph. The paragraph can
break in the formula after a relation or a binary operation, as in TeX.

## Fallbacks and Their Warnings
%%%
tag := "math-fallback"
%%%

The TeX-rule layout does not build all constructs that the parser accepts. If the TeX-rule
layout refuses a formula, the KaTeX-compatible layout sets the formula. The warnings of the
document count these formulas. For the first three, the warnings give the character offsets and
the reasons ({name}`LeAnTeX.Text.fallbackWarning`). The offsets are in
`LeAnTeX.Doc.DocResult.mathFallbacks`. This is the warning for two refused formulas:

```lean (name := fallbackEx)
#eval LeAnTeX.Text.fallbackWarning #[(120, "\\over"), (348, "\\boldsymbol")]
```

```leanOutput fallbackEx
some
  "2 formulas set by the KaTeX-compatible layout, which the TeX-rule layout refused: at character 120 (\\over), at character 348 (\\boldsymbol)"
```

The formula-box document lists the refused constructs:

{quoteSection "docs/math-boxes.md" "The front end"}

{ref "agreement"}[Agreement with TeX and KaTeX] gives the figures for the two layouts: how many
formulas, against which recordings, and with what result.
