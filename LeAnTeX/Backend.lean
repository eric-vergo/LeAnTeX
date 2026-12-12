/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Escape
import LeAnTeX.Backend.Fonts
import LeAnTeX.Backend.Svg
import LeAnTeX.Backend.Setup
import LeAnTeX.Backend.Html
import LeAnTeX.Backend.Render
import LeAnTeX.Backend.Proofs
import LeAnTeX.Backend.Document
import LeAnTeX.Backend.MathML
import LeAnTeX.Backend.SvgPath
import LeAnTeX.Backend.Label
import LeAnTeX.Backend.Pieces

/-!
# Back ends

Display lists drawn as SVG (`LeAnTeX.Backend.Svg`) and written as HTML
(`LeAnTeX.Backend.Html`), with the fonts of `LeAnTeX.Backend.Fonts` (`docs/back-ends.md`).
-/
