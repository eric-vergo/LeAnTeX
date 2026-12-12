/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Small
import LeAnTeXFonts.Sans
import LeAnTeXFonts.Mono

/-!
# All fonts that the loaders read, built in

The eighteen files that `LeAnTeX.Backend.Fonts.load` reads from a directory, as a value of the
program, with the sans-serif math font.

## Main definitions

* `LeAnTeX.Fonts.fullFiles`: the files.
* `LeAnTeX.Fonts.builtinFull`: their fonts. For the eighteen files this is the result of
  `LeAnTeX.Backend.Fonts.load` on `fonts/newcomputermodern` (the tests compare the two).
-/

namespace LeAnTeX.Fonts

/-- The files of the default, eight-point, sans-serif and typewriter sets. -/
def fullFiles : List Embedded := defaultFiles ++ smallFiles ++ sansFiles ++ monoFiles

/-- The fonts of `fullFiles`. -/
def builtinFull : Thunk Backend.Fonts := Thunk.mk fun _ => (ofEmbedded fullFiles).1

end LeAnTeX.Fonts
