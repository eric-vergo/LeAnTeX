/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSansMath-Regular.otf`

The font file `NewCMSansMath-Regular.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSansMath-Regular.otf` as Base64 text. -/
@[noinline] def newCMSansMathRegularText : String :=
  include_str "../.lake/build/fonts/NewCMSansMath-Regular.otf.b64"

/-- The font file `NewCMSansMath-Regular.otf`. -/
@[noinline] def newCMSansMathRegular : Embedded :=
  Embedded.ofBase64 "NewCMSansMath-Regular.otf"
    "2976236474e4e92ea68d9140c5b05fa1b98818a0a4a30cf8881c4c45ca951fd3" newCMSansMathRegularText

end LeAnTeX.Fonts
