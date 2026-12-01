/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Arith
import LeAnTeX.TeXMath.Tfm
import LeAnTeX.TeXMath.Node
import LeAnTeX.TeXMath.Font
import LeAnTeX.TeXMath.Noad
import LeAnTeX.TeXMath.MList
import LeAnTeX.TeXMath.Setup
import LeAnTeX.TeXMath.Data.MathCodes
import LeAnTeX.TeXMath.Front
import LeAnTeX.TeXMath.Display
import LeAnTeX.TeXMath.Files
import LeAnTeX.TeXMath.Proofs

/-!
# The TeX-rule math layout

A second math layout, beside the KaTeX-compatible one. It uses the rules of TeX
(*The TeXbook*, Appendix G) and the metrics of the fonts that LaTeX uses. The text and document
layers use this layout, because their boxes must be the boxes of TeX (`docs/math-boxes.md`).

* `LeAnTeX.TeXMath.Tfm`: TeX font metric files.
* `LeAnTeX.TeXMath.mlistToHlist`: changes a math list into boxes.
* `LeAnTeX.TeXMath.MathFontSet`: the math fonts of LaTeX at one size.
* `LeAnTeX.TeXMath.toMathList`: changes the parse tree into the math list of TeX.
* `LeAnTeX.TeXMath.readTfmDirs`: reads the metric files from a TeX installation.
-/
