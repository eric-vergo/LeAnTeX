/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-BookOblique.otf`

The font file `NewCMSans10-BookOblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-BookOblique.otf` as Base64 text. -/
@[noinline] def newCMSans10BookObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-BookOblique.otf.b64"

/-- The font file `NewCMSans10-BookOblique.otf`. -/
def newCMSans10BookOblique : Embedded :=
  Embedded.ofBase64 "NewCMSans10-BookOblique.otf"
    (include_str "../.lake/build/fonts/NewCMSans10-BookOblique.otf.sha256") newCMSans10BookObliqueText

end LeAnTeX.Fonts
