/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-Bold.otf`

The font file `NewCMMono10-Bold.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-Bold.otf` as Base64 text. -/
@[noinline] def newCMMono10BoldText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-Bold.otf.b64"

/-- The font file `NewCMMono10-Bold.otf`. -/
@[noinline] def newCMMono10Bold : Embedded :=
  Embedded.ofBase64 "NewCMMono10-Bold.otf"
    "f651c3856b8dd5b8483b855e583e8e831f078ae60d39861c6142ecc9df1f34c4" newCMMono10BoldText

end LeAnTeX.Fonts
