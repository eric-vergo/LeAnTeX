/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-BoldItalic.otf`

The font file `NewCM10-BoldItalic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-BoldItalic.otf` as Base64 text. -/
@[noinline] def newCM10BoldItalicText : String :=
  include_str "../.lake/build/fonts/NewCM10-BoldItalic.otf.b64"

/-- The font file `NewCM10-BoldItalic.otf`. -/
def newCM10BoldItalic : Embedded :=
  Embedded.ofBase64 "NewCM10-BoldItalic.otf"
    (include_str "../.lake/build/fonts/NewCM10-BoldItalic.otf.sha256") newCM10BoldItalicText

end LeAnTeX.Fonts
