/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-BookItalic.otf`

The font file `NewCM10-BookItalic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-BookItalic.otf` as Base64 text. -/
@[noinline] def newCM10BookItalicText : String :=
  include_str "../.lake/build/fonts/NewCM10-BookItalic.otf.b64"

/-- The font file `NewCM10-BookItalic.otf`. -/
@[noinline] def newCM10BookItalic : Embedded :=
  Embedded.ofBase64 "NewCM10-BookItalic.otf"
    "d01f6c7b5bcdee2545823f1cf0a35698b9ccff1891a2f79a8e9938e5b8ea561e" newCM10BookItalicText

end LeAnTeX.Fonts
