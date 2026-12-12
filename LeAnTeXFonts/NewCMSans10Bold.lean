/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-Bold.otf`

The font file `NewCMSans10-Bold.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-Bold.otf` as Base64 text. -/
@[noinline] def newCMSans10BoldText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-Bold.otf.b64"

/-- The font file `NewCMSans10-Bold.otf`. -/
@[noinline] def newCMSans10Bold : Embedded :=
  Embedded.ofBase64 "NewCMSans10-Bold.otf"
    "e92f716dc6db995a407319520a01225afa3cfba94d36fe2d45ed6ecf6554ab6b" newCMSans10BoldText

end LeAnTeX.Fonts
