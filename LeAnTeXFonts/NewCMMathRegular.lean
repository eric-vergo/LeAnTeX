/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMath-Regular.otf`

The font file `NewCMMath-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMath-Regular.otf` as Base64 text. -/
@[noinline] def newCMMathRegularText : String :=
  include_str "../.lake/build/fonts/NewCMMath-Regular.otf.b64"

/-- The font file `NewCMMath-Regular.otf`. -/
@[noinline] def newCMMathRegular : Embedded :=
  Embedded.ofBase64 "NewCMMath-Regular.otf"
    "d66ac1cc91c55c24d3636ae2df1238076debdff51841f9893fc5419cc2df3df7" newCMMathRegularText

end LeAnTeX.Fonts
