/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-BookOblique.otf`

The font file `NewCMSans10-BookOblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-BookOblique.otf` as Base64 text. -/
@[noinline] def newCMSans10BookObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-BookOblique.otf.b64"

/-- The font file `NewCMSans10-BookOblique.otf`. -/
@[noinline] def newCMSans10BookOblique : Embedded :=
  Embedded.ofBase64 "NewCMSans10-BookOblique.otf"
    "378f5065ac20e0b64655a4cc50dd0fa9547a30f374c84a6361218d82a069f874" newCMSans10BookObliqueText

end LeAnTeX.Fonts
