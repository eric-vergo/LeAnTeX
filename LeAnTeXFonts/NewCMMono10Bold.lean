/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-Bold.otf`

The font file `NewCMMono10-Bold.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-Bold.otf` as Base64 text. -/
@[noinline] def newCMMono10BoldText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-Bold.otf.b64"

/-- The font file `NewCMMono10-Bold.otf`. -/
def newCMMono10Bold : Embedded :=
  Embedded.ofBase64 "NewCMMono10-Bold.otf"
    (include_str "../.lake/build/fonts/NewCMMono10-Bold.otf.sha256") newCMMono10BoldText

end LeAnTeX.Fonts
