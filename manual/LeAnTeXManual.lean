/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta
import LeAnTeXManual.GettingStarted
import LeAnTeXManual.FirstProgramCheck
import LeAnTeXManual.Guide
import LeAnTeXManual.Agreement
import LeAnTeXManual.Proofs
import LeAnTeXManual.Api
import LeAnTeXManual.Licences

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "LeAnTeX" =>
%%%
tag := "leantex"
authors := ["Eric Vergo", "Claude (Anthropic)"]
%%%

LeAnTeX is a TeX typesetter written in Lean 4. It uses only the Lean libraries `Init` and
`Std`. LeAnTeX has these parts:

* a math parser and a math layout, ported from KaTeX 0.19.1
* a second math layout that follows the rules of TeX, with the metrics of the fonts that LaTeX
  uses
* a text layer that breaks paragraphs into lines and hyphenates words with the algorithms of TeX
* a document layer for the LaTeX `article` class
* an OpenType font reader
* back ends that write SVG, HTML and MathML.

```lean
open LeAnTeX.Backend in
def titleSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts r#"\int_{-\infty}^{\infty} e^{-x^2}\,dx = \sqrt{\pi}"#
    { math := true }
```

:::svgOf titleSvg
Typeset by LeAnTeX when this manual was built, from the source above.
:::

The manual is built from the repository. When the manual is built, these steps occur:

* Lean compiles each Lean example.
* LeAnTeX typesets each picture.
* The lists of supported features are quoted from the documents in the repository.
* The agreement figures are shown next to the output of the test driver in the same build.

The manual has these chapters:

* {ref "getting-started"}[Getting Started] adds LeAnTeX to a project. Then it typesets a
  formula, a paragraph and a document.
* {ref "guide"}[Guide] has a chapter for each part: math, text, documents, fonts, back ends,
  macros and untrusted input.
* {ref "agreement"}[Agreement with TeX and KaTeX] gives the figures. It also tells what was
  compared and on which inputs.
* {ref "proofs"}[What Is Proved] lists the theorems. For each theorem, it tells what the
  theorem proves and what it does not prove.
* {ref "api-reference"}[API Reference] shows each module of the library `LeAnTeX`, with its
  declarations and their docstrings. The modules of `LeAnTeXFonts` have no page.
  {ref "labels"}[Labels, Built-in Fonts and Pieces] describes them.
* {ref "licences"}[Licenses] quotes the notices of the repository.

The prose of this manual and the docstrings on its API pages use ASD-STE100 Simplified
Technical English, with American spelling. Code, commands, file names, identifiers and quoted
text do not change.

{include 1 LeAnTeXManual.GettingStarted}

{include 1 LeAnTeXManual.Guide}

{include 1 LeAnTeXManual.Agreement}

{include 1 LeAnTeXManual.Proofs}

{include 1 LeAnTeXManual.Api}

{include 1 LeAnTeXManual.Licences}
