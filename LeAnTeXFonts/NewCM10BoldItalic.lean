/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-BoldItalic.otf`

The font file `NewCM10-BoldItalic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-BoldItalic.otf` as Base64 text. -/
@[noinline] def newCM10BoldItalicText : String :=
  include_str "../.lake/build/fonts/NewCM10-BoldItalic.otf.b64"

/-- The font file `NewCM10-BoldItalic.otf`. -/
@[noinline] def newCM10BoldItalic : Embedded :=
  Embedded.ofBase64 "NewCM10-BoldItalic.otf"
    "fb53f43500c8ffbcc6dfdea5a519961d475543174ea2a0dcbe16c08510299fdf" newCM10BoldItalicText

end LeAnTeX.Fonts
