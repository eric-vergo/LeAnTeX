/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Default
import LeAnTeXFonts.NewCM08Book
import LeAnTeXFonts.NewCM08BookItalic

/-!
# The eight-point designs, built in

The two text faces of New Computer Modern in the eight-point design (Book and Book Italic).
The text layer sets roman text of eight points or less in them.

## Main definitions

* `LeAnTeX.Fonts.smallFiles`: the two files.
* `LeAnTeX.Fonts.builtinSmall`: the default fonts with these two.
-/

namespace LeAnTeX.Fonts

/-- The files of the eight-point designs. -/
def smallFiles : List Embedded :=
  [newCM08Book, newCM08BookItalic]

/-- The default fonts with the eight-point designs. -/
def builtinSmall : Thunk (Except String Backend.Fonts) :=
  Thunk.mk fun _ => ofEmbedded (defaultFiles ++ smallFiles)

end LeAnTeX.Fonts
