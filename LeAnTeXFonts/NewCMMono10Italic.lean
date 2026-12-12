/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-Italic.otf`

The font file `NewCMMono10-Italic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-Italic.otf` as Base64 text. -/
@[noinline] def newCMMono10ItalicText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-Italic.otf.b64"

/-- The font file `NewCMMono10-Italic.otf`. -/
@[noinline] def newCMMono10Italic : Embedded :=
  Embedded.ofBase64 "NewCMMono10-Italic.otf"
    "974de80c47d467cc9e281d7d540321aee0dafb6fc25a03ad6b5831624e7f3d5e" newCMMono10ItalicText

end LeAnTeX.Fonts
