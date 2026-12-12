/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-Italic.otf`

The font file `NewCM10-Italic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-Italic.otf` as Base64 text. -/
@[noinline] def newCM10ItalicText : String :=
  include_str "../.lake/build/fonts/NewCM10-Italic.otf.b64"

/-- The font file `NewCM10-Italic.otf`. -/
@[noinline] def newCM10Italic : Embedded :=
  Embedded.ofBase64 "NewCM10-Italic.otf"
    "a55d07607eec48889b6e7e7d51d7703c3beb915a39690f34fe01b4e2a744a9d6" newCM10ItalicText

end LeAnTeX.Fonts
