/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM08-Regular.otf`

The font file `NewCM08-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM08-Regular.otf` as Base64 text. -/
@[noinline] def newCM08RegularText : String :=
  include_str "../.lake/build/fonts/NewCM08-Regular.otf.b64"

/-- The font file `NewCM08-Regular.otf`. -/
@[noinline] def newCM08Regular : Embedded :=
  Embedded.ofBase64 "NewCM08-Regular.otf"
    "9c4731ddfd7b46143b6833a7658f1cd8bb15ee393fc63213e9a19aadbf730440" newCM08RegularText

end LeAnTeX.Fonts
