/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans08-Book.otf`

The font file `NewCMSans08-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans08-Book.otf` as Base64 text. -/
@[noinline] def newCMSans08BookText : String :=
  include_str "../.lake/build/fonts/NewCMSans08-Book.otf.b64"

/-- The font file `NewCMSans08-Book.otf`. -/
def newCMSans08Book : Embedded :=
  Embedded.ofBase64 "NewCMSans08-Book.otf"
    (include_str "../.lake/build/fonts/NewCMSans08-Book.otf.sha256") newCMSans08BookText

end LeAnTeX.Fonts
