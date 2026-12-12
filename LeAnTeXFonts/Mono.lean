/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Default
import LeAnTeXFonts.NewCMMono10Book
import LeAnTeXFonts.NewCMMono10BookItalic
import LeAnTeXFonts.NewCMMono10Bold
import LeAnTeXFonts.NewCMMono10BoldOblique

/-!
# The typewriter fonts, built in

The text faces of New Computer Modern Mono (Book, Book Italic, Bold, Bold Oblique).

## Main definitions

* `LeAnTeX.Fonts.monoFiles`: the four files.
* `LeAnTeX.Fonts.builtinMono`: the default fonts with these four.
-/

namespace LeAnTeX.Fonts

/-- The files of the typewriter fonts. -/
def monoFiles : List Embedded :=
  [newCMMono10Book, newCMMono10BookItalic, newCMMono10Bold, newCMMono10BoldOblique]

/-- The default fonts with the typewriter fonts. -/
def builtinMono : Thunk (Except String Backend.Fonts) :=
  Thunk.mk fun _ => ofEmbedded (defaultFiles ++ monoFiles)

end LeAnTeX.Fonts
