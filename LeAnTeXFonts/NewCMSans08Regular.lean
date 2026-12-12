/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans08-Regular.otf`

The font file `NewCMSans08-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans08-Regular.otf` as Base64 text. -/
@[noinline] def newCMSans08RegularText : String :=
  include_str "../.lake/build/fonts/NewCMSans08-Regular.otf.b64"

/-- The font file `NewCMSans08-Regular.otf`. -/
@[noinline] def newCMSans08Regular : Embedded :=
  Embedded.ofBase64 "NewCMSans08-Regular.otf"
    "6cb4da400688c0ddbf413e1612833fb49bbcdcbfbce7e41875dec1f9c546184f" newCMSans08RegularText

end LeAnTeX.Fonts
