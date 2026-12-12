/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-Regular.otf`

The font file `NewCMSans10-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-Regular.otf` as Base64 text. -/
@[noinline] def newCMSans10RegularText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-Regular.otf.b64"

/-- The font file `NewCMSans10-Regular.otf`. -/
@[noinline] def newCMSans10Regular : Embedded :=
  Embedded.ofBase64 "NewCMSans10-Regular.otf"
    "ca267604ebd4b51562f263df4206a2ce25f71fb46701a438e145139295f567f0" newCMSans10RegularText

end LeAnTeX.Fonts
