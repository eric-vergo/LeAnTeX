/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans10-Oblique.otf`

The font file `NewCMSans10-Oblique.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans10-Oblique.otf` as Base64 text. -/
@[noinline] def newCMSans10ObliqueText : String :=
  include_str "../.lake/build/fonts/NewCMSans10-Oblique.otf.b64"

/-- The font file `NewCMSans10-Oblique.otf`. -/
@[noinline] def newCMSans10Oblique : Embedded :=
  Embedded.ofBase64 "NewCMSans10-Oblique.otf"
    "93a03fce2778d459a14747d576803e82d12f653001a2292ef42aac0cb8e20fc7" newCMSans10ObliqueText

end LeAnTeX.Fonts
