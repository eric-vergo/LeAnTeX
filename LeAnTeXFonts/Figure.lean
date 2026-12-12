/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Small
import LeAnTeXFonts.Sans

/-!
# The fonts for figures, built in

The set for the labels of figures: the default set, the eight-point designs and the sans-serif
fonts (15 files, 11.3 MB; 15.1 MB in a program). With it, a label can be roman or sans serif at each size. Only the
typewriter family has no font.

## Main definitions

* `LeAnTeX.Fonts.figureFiles`: the files.
* `LeAnTeX.Fonts.builtinFigure`: their fonts. Formulas are drawn with the roman math fonts
  (`LeAnTeX.Backend.Fonts.sans` changes that).
-/

namespace LeAnTeX.Fonts

/-- The files of the default, eight-point and sans-serif sets. -/
def figureFiles : List Embedded := defaultFiles ++ smallFiles ++ sansFiles

/-- The fonts of `figureFiles`. -/
def builtinFigure : Thunk (Except String Backend.Fonts) :=
  Thunk.mk fun _ => ofEmbedded figureFiles

end LeAnTeX.Fonts
