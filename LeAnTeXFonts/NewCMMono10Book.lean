/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMono10-Book.otf`

The font file `NewCMMono10-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMono10-Book.otf` as Base64 text. -/
@[noinline] def newCMMono10BookText : String :=
  include_str "../.lake/build/fonts/NewCMMono10-Book.otf.b64"

/-- The font file `NewCMMono10-Book.otf`. -/
@[noinline] def newCMMono10Book : Embedded :=
  Embedded.ofBase64 "NewCMMono10-Book.otf"
    "d5f2398e5198ea4112270fc6700130170c42c093c5c6af6fc19fe905def8953c" newCMMono10BookText

end LeAnTeX.Fonts
