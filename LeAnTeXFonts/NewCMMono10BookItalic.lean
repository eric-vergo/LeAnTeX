/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-BookItalic.otf`

The font file `NewCMMono10-BookItalic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-BookItalic.otf` as Base64 text. -/
@[noinline] def newCMMono10BookItalicText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-BookItalic.otf.b64"

/-- The font file `NewCMMono10-BookItalic.otf`. -/
@[noinline] def newCMMono10BookItalic : Embedded :=
  Embedded.ofBase64 "NewCMMono10-BookItalic.otf"
    "f4b7a13365af080896fd09142866ab24d19ce6d3b72aeaf17cdee86beb4cbd8f" newCMMono10BookItalicText

end LeAnTeX.Fonts
