/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM08-Italic.otf`

The font file `NewCM08-Italic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM08-Italic.otf` as Base64 text. -/
@[noinline] def newCM08ItalicText : String :=
  include_str "../.lake/build/fonts/NewCM08-Italic.otf.b64"

/-- The font file `NewCM08-Italic.otf`. -/
def newCM08Italic : Embedded :=
  Embedded.ofBase64 "NewCM08-Italic.otf"
    (include_str "../.lake/build/fonts/NewCM08-Italic.otf.sha256") newCM08ItalicText

end LeAnTeX.Fonts
