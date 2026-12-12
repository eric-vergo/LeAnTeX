/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-Bold.otf`

The font file `NewCM10-Bold.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-Bold.otf` as Base64 text. -/
@[noinline] def newCM10BoldText : String :=
  include_str "../.lake/build/fonts/NewCM10-Bold.otf.b64"

/-- The font file `NewCM10-Bold.otf`. -/
@[noinline] def newCM10Bold : Embedded :=
  Embedded.ofBase64 "NewCM10-Bold.otf"
    "40b0b32b63655fe802679ee4a14adb29c762a4712095d9c84cf7df7852b5152e" newCM10BoldText

end LeAnTeX.Fonts
