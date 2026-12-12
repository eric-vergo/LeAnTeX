/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCM08-BookItalic.otf`

The font file `NewCM08-BookItalic.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCM08-BookItalic.otf` as Base64 text. -/
@[noinline] def newCM08BookItalicText : String :=
  include_str "../.lake/build/fonts/NewCM08-BookItalic.otf.b64"

/-- The font file `NewCM08-BookItalic.otf`. -/
@[noinline] def newCM08BookItalic : Embedded :=
  Embedded.ofBase64 "NewCM08-BookItalic.otf"
    "4a2525457c4949320f1158f1060aeca0fb22c7cafe6dc31944ce4c7f07c77ff2" newCM08BookItalicText

end LeAnTeX.Fonts
