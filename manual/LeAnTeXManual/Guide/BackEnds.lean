/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Back Ends" =>
%%%
tag := "back-ends"
htmlSplit := .never
%%%

Each layer makes a display list ({name}`LeAnTeX.DisplayList`). The display list has glyphs,
rules, paths and images at their positions, in TeX scaled points. It does not assume a method
to draw them. Two back ends draw the display list, and a third back end writes the structure of
a formula:

* *SVG* ({name}`LeAnTeX.Backend.svgDocument`) draws glyphs as outlines. It defines each glyph
  one time in the picture and places it by reference. The picture does not use a font file and
  looks the same on all systems.
* *HTML* ({name}`LeAnTeX.Backend.htmlDocument`) writes text as text. The browser sets the text
  in the web fonts at the positions of TeX. Formulas are inline SVG.
* *MathML* ({name}`LeAnTeX.Backend.mathML`) writes the parse tree of a formula as MathML Core,
  for screen readers next to a picture. It does not draw.

{name}`LeAnTeX.Backend.render` runs the layers and a back end in one call. The program
`leantex-render` does the same from the command line:

```
lake exe leantex-render FILE.tex OUT.svg                 # SVG
lake exe leantex-render --html FILE.tex OUT.html         # HTML
lake exe leantex-render --math FORMULA.tex OUT.svg       # one formula in display mode
lake exe leantex-render --document FILE.tex OUTDIR       # a whole document
```

# SVG
%%%
tag := "back-ends-svg"
%%%

{quoteSection "docs/back-ends.md" "SVG"}

# HTML
%%%
tag := "back-ends-html"
%%%

This example writes a paragraph as an HTML page. The frame below shows the page that `render`
wrote. The frame runs no script. You can select and search the text of the page:

```lean
open LeAnTeX.Backend in
def mixedHtml (fonts : Fonts) : Except (Nat × String) String :=
  render fonts r#"Text is text in the HTML back end: \emph{this sentence}
can be selected, copied and searched, while a formula such as
$\int_0^1 x^2\,dx = \frac{1}{3}$ is an inline SVG picture whose
alternative text is its source."#
    { html := true, fontUrl := "../fonts" }
```

:::htmlOf mixedHtml (height := 110)
The page that `mixedHtml` returned, without changes. The site contains the font files that the
page loads.
:::

The start of the text of the page:

{htmlSourceOf mixedHtml (lines := 12)}

{quoteSection "docs/back-ends.md" "HTML"}

# Drawing KaTeX's Faces with New Computer Modern
%%%
tag := "back-ends-faces"
%%%

{quoteSection "docs/back-ends.md" "Fonts"}

# MathML
%%%
tag := "back-ends-mathml"
%%%

```lean (name := mathmlEx)
#eval match LeAnTeX.Backend.mathML "x^2" with
  | .ok m => m
  | .error e => e
```

```leanOutput mathmlEx
"<math xmlns=\"http://www.w3.org/1998/Math/MathML\"><semantics><mrow><msup><mrow><mi>x</mi></mrow><mrow><mn>2</mn></mrow></msup></mrow><annotation encoding=\"application/x-tex\">x^2</annotation></semantics></math>"
```

{quoteSection "docs/back-ends.md" "MathML"}

# What the Back Ends Do Not Do
%%%
tag := "back-ends-not"
%%%

{quoteSection "docs/back-ends.md" "Not implemented"}
