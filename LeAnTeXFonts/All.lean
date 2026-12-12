/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXFonts.Full
import LeAnTeXFonts.NewCM08Italic
import LeAnTeXFonts.NewCM08Regular
import LeAnTeXFonts.NewCM10Italic
import LeAnTeXFonts.NewCMMathRegular
import LeAnTeXFonts.NewCMMono10Italic
import LeAnTeXFonts.NewCMMono10Regular
import LeAnTeXFonts.NewCMSans08Oblique
import LeAnTeXFonts.NewCMSans08Regular
import LeAnTeXFonts.NewCMSans10Oblique
import LeAnTeXFonts.NewCMSans10Regular

/-!
# Every font file, built in

All the font files of `fonts/newcomputermodern/`, one module for each file. The files of the
Regular weight are here only: LeAnTeX does not set text in them, and a program has their bytes
only if it imports this module or theirs. The tests compare each embedded file with the file on
disk and with the manifest.

## Main definitions

* `LeAnTeX.Fonts.allFiles`: the files, in the order of `fonts/MANIFEST.tsv`.
-/

namespace LeAnTeX.Fonts

/-- Every embedded font file, in the order of the manifest. -/
def allFiles : List Embedded :=
  [newCM08Book, newCM08BookItalic, newCM08Italic, newCM08Regular, newCM10Bold,
    newCM10BoldItalic, newCM10Book, newCM10BookItalic, newCM10Italic, newCMMathBold,
    newCMMathBook, newCMMathRegular, newCMMono10Bold, newCMMono10BoldOblique, newCMMono10Book,
    newCMMono10BookItalic, newCMMono10Italic, newCMMono10Regular, newCMSans08Book,
    newCMSans08BookOblique, newCMSans08Oblique, newCMSans08Regular, newCMSans10Bold,
    newCMSans10BoldOblique, newCMSans10Book, newCMSans10BookOblique, newCMSans10Oblique,
    newCMSans10Regular, newCMSansMathRegular]

end LeAnTeX.Fonts
