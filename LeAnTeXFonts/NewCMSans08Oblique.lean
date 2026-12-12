/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans08-Oblique.otf`

The font file `NewCMSans08-Oblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans08-Oblique.otf` as Base64 text. -/
@[noinline] def newCMSans08ObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans08-Oblique.otf.b64"

/-- The font file `NewCMSans08-Oblique.otf`. -/
def newCMSans08Oblique : Embedded :=
  Embedded.ofBase64 "NewCMSans08-Oblique.otf"
    (include_str "../.lake/build/fonts/NewCMSans08-Oblique.otf.sha256") newCMSans08ObliqueText

end LeAnTeX.Fonts
