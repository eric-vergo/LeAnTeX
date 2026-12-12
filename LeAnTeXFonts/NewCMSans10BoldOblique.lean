/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-BoldOblique.otf`

The font file `NewCMSans10-BoldOblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-BoldOblique.otf` as Base64 text. -/
@[noinline] def newCMSans10BoldObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-BoldOblique.otf.b64"

/-- The font file `NewCMSans10-BoldOblique.otf`. -/
def newCMSans10BoldOblique : Embedded :=
  Embedded.ofBase64 "NewCMSans10-BoldOblique.otf"
    (include_str "../.lake/build/fonts/NewCMSans10-BoldOblique.otf.sha256") newCMSans10BoldObliqueText

end LeAnTeX.Fonts
