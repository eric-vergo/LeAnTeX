/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans08-BookOblique.otf`

The font file `NewCMSans08-BookOblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans08-BookOblique.otf` as Base64 text. -/
@[noinline] def newCMSans08BookObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans08-BookOblique.otf.b64"

/-- The font file `NewCMSans08-BookOblique.otf`. -/
@[noinline] def newCMSans08BookOblique : Embedded :=
  Embedded.ofBase64 "NewCMSans08-BookOblique.otf"
    "e36ff049d8c05c32c99e172f3629b43153e8bd02b8a7d7b9171b81d2b55c5e83" newCMSans08BookObliqueText

end LeAnTeX.Fonts
