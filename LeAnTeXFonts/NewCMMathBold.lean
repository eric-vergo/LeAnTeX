/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMath-Bold.otf`

The font file `NewCMMath-Bold.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMath-Bold.otf` as Base64 text. -/
@[noinline] def newCMMathBoldText : String :=
  include_str "../.lake/build/fonts/NewCMMath-Bold.otf.b64"

/-- The font file `NewCMMath-Bold.otf`. -/
@[noinline] def newCMMathBold : Embedded :=
  Embedded.ofBase64 "NewCMMath-Bold.otf"
    "c6c0e060da57d4f44274705afb956013047231dc62be5a4b02a351ab0dc43f2f" newCMMathBoldText

end LeAnTeX.Fonts
