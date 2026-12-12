/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM10-Book.otf`

The font file `NewCM10-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM10-Book.otf` as Base64 text. -/
@[noinline] def newCM10BookText : String :=
  include_str "../.lake/build/fonts/NewCM10-Book.otf.b64"

/-- The font file `NewCM10-Book.otf`. -/
@[noinline] def newCM10Book : Embedded :=
  Embedded.ofBase64 "NewCM10-Book.otf"
    "005f9b4e13b2a133df36d4ebfbb8f5fe402854bcb5882deb500b9c0f72b1bb49" newCM10BookText

end LeAnTeX.Fonts
