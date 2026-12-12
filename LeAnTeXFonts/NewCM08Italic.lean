/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM08-Italic.otf`

The font file `NewCM08-Italic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM08-Italic.otf` as Base64 text. -/
@[noinline] def newCM08ItalicText : String :=
  include_str "../.lake/build/fonts/NewCM08-Italic.otf.b64"

/-- The font file `NewCM08-Italic.otf`. -/
@[noinline] def newCM08Italic : Embedded :=
  Embedded.ofBase64 "NewCM08-Italic.otf"
    "5153481898a26fb60eff2acb3684290e52df3f521d021f8249ab6ec797bcabc5" newCM08ItalicText

end LeAnTeX.Fonts
