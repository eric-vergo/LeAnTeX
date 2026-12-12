/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-BoldOblique.otf`

The font file `NewCMSans10-BoldOblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-BoldOblique.otf` as Base64 text. -/
@[noinline] def newCMSans10BoldObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-BoldOblique.otf.b64"

/-- The font file `NewCMSans10-BoldOblique.otf`. -/
@[noinline] def newCMSans10BoldOblique : Embedded :=
  Embedded.ofBase64 "NewCMSans10-BoldOblique.otf"
    "618cc0452bbc3d8ea0d7d2a1031cd09f178d216bf9ad675f4daf8659ea1ef26c" newCMSans10BoldObliqueText

end LeAnTeX.Fonts
