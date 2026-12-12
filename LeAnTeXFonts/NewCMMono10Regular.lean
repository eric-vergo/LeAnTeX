/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-Regular.otf`

The font file `NewCMMono10-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-Regular.otf` as Base64 text. -/
@[noinline] def newCMMono10RegularText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-Regular.otf.b64"

/-- The font file `NewCMMono10-Regular.otf`. -/
@[noinline] def newCMMono10Regular : Embedded :=
  Embedded.ofBase64 "NewCMMono10-Regular.otf"
    "1a1582279205c4307407a2da27b646a6ef9381fe35aeecfe783a1bb8e13b5977" newCMMono10RegularText

end LeAnTeX.Fonts
