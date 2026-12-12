/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMSans08-Book.otf`

The font file `NewCMSans08-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the text that this module includes, after it compares
the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`). The hash below is that of the manifest,
and the bytes are checked against it when they are first read.
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMSans08-Book.otf` as Base64 text. -/
@[noinline] def newCMSans08BookText : String :=
  include_str "../.lake/build/fonts/NewCMSans08-Book.otf.b64"

/-- The font file `NewCMSans08-Book.otf`. -/
@[noinline] def newCMSans08Book : Embedded :=
  Embedded.ofBase64 "NewCMSans08-Book.otf"
    "01e2a4399325a8e5744612561b73fa04f8f7053904a79b58fe9998e23bac640c" newCMSans08BookText

end LeAnTeX.Fonts
