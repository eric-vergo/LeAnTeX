/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSansMath-Regular.otf`

The font file `NewCMSansMath-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSansMath-Regular.otf` as Base64 text. -/
@[noinline] def newCMSansMathRegularText : String :=
  include_str "../.lake/build/fonts/NewCMSansMath-Regular.otf.b64"

/-- The font file `NewCMSansMath-Regular.otf`. -/
def newCMSansMathRegular : Embedded :=
  Embedded.ofBase64 "NewCMSansMath-Regular.otf"
    (include_str "../.lake/build/fonts/NewCMSansMath-Regular.otf.sha256") newCMSansMathRegularText

end LeAnTeX.Fonts
