/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Default
import LeAnTeXFonts.NewCMSans08Book
import LeAnTeXFonts.NewCMSans08BookOblique
import LeAnTeXFonts.NewCMSans10Book
import LeAnTeXFonts.NewCMSans10BookOblique
import LeAnTeXFonts.NewCMSans10Bold
import LeAnTeXFonts.NewCMSans10BoldOblique
import LeAnTeXFonts.NewCMSansMathRegular

/-!
# The sans-serif fonts, built in

The text faces of New Computer Modern Sans (Book, Book Oblique, Bold, Bold Oblique, with the
eight-point designs of the first two) and the sans-serif math font.

## Main definitions

* `LeAnTeX.Fonts.sansFiles`: the seven files.
* `LeAnTeX.Fonts.builtinSans`: the default fonts with these seven, and with the sans-serif
  faces for the formulas that the back ends draw (`LeAnTeX.Backend.Fonts.sans`).
-/

namespace LeAnTeX.Fonts

/-- The files of the sans-serif fonts. -/
def sansFiles : List Embedded :=
  [newCMSans08Book, newCMSans08BookOblique, newCMSans10Book, newCMSans10BookOblique,
    newCMSans10Bold, newCMSans10BoldOblique, newCMSansMathRegular]

/-- The default fonts with the sans-serif fonts. The back ends draw formulas with the
sans-serif math font. -/
def builtinSans : Thunk (Except String Backend.Fonts) :=
  Thunk.mk fun _ => (ofEmbedded (defaultFiles ++ sansFiles)).map (·.sans)

end LeAnTeX.Fonts
