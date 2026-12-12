/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded

/-!
# `NewCMMath-Book.otf`

The font file `NewCMMath-Book.otf` of `fonts/newcomputermodern/` (New Computer Modern),
embedded. The bytes are those of the file, without change (GUST Font License, see
`LeAnTeX.Fonts.notice`). The build writes the two texts that this module includes, after it
compares the file with `fonts/MANIFEST.tsv` (`LeAnTeXEmbed`).
-/

namespace LeAnTeX.Fonts

/-- The bytes of `NewCMMath-Book.otf` as Base64 text. -/
@[noinline] def newCMMathBookText : String :=
  include_str "../.lake/build/fonts/NewCMMath-Book.otf.b64"

/-- The font file `NewCMMath-Book.otf`. -/
def newCMMathBook : Embedded :=
  Embedded.ofBase64 "NewCMMath-Book.otf"
    (include_str "../.lake/build/fonts/NewCMMath-Book.otf.sha256") newCMMathBookText

end LeAnTeX.Fonts
