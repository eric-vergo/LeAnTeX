/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-Italic.otf`

The font file `NewCM10-Italic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-Italic.otf` as Base64 text. -/
@[noinline] def newCM10ItalicText : String :=
  include_str "../.lake/build/fonts/NewCM10-Italic.otf.b64"

/-- The font file `NewCM10-Italic.otf`. -/
def newCM10Italic : Embedded :=
  Embedded.ofBase64 "NewCM10-Italic.otf"
    (include_str "../.lake/build/fonts/NewCM10-Italic.otf.sha256") newCM10ItalicText

end LeAnTeX.Fonts
