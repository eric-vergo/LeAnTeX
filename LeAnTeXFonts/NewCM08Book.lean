/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM08-Book.otf`

The font file `NewCM08-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM08-Book.otf` as Base64 text. -/
@[noinline] def newCM08BookText : String :=
  include_str "../.lake/build/fonts/NewCM08-Book.otf.b64"

/-- The font file `NewCM08-Book.otf`. -/
@[noinline] def newCM08Book : Embedded :=
  Embedded.ofBase64 "NewCM08-Book.otf"
    "dd00447c2bf13d1923dccbc0ee90a0faf7e3a893442463255e170fd8599495fb" newCM08BookText

end LeAnTeX.Fonts
