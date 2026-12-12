/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMath-Book.otf`

The font file `NewCMMath-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMath-Book.otf` as Base64 text. -/
@[noinline] def newCMMathBookText : String :=
  include_str "../.lake/build/fonts/NewCMMath-Book.otf.b64"

/-- The font file `NewCMMath-Book.otf`. -/
@[noinline] def newCMMathBook : Embedded :=
  Embedded.ofBase64 "NewCMMath-Book.otf"
    "2ea09ebc9167b1e1a66f31390dc917f2d4004ecfca72d51b28010e4ad6becd95" newCMMathBookText

end LeAnTeX.Fonts
