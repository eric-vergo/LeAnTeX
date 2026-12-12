/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Set
import LeAnTeXFonts.NewCM10Book
import LeAnTeXFonts.NewCM10BookItalic
import LeAnTeXFonts.NewCM10Bold
import LeAnTeXFonts.NewCM10BoldItalic
import LeAnTeXFonts.NewCMMathBook
import LeAnTeXFonts.NewCMMathBold

/-!
# The default fonts, built in

The default font set of LeAnTeX as a value of the program: the four text faces of New Computer
Modern in the ten-point design (Book, Book Italic, Bold, Bold Italic) and the two math fonts
(Book and Bold). A program that uses `LeAnTeX.Fonts.builtin` reads no font file.

The other sets are in their own modules, and a program has their bytes only if it imports
them: the eight-point designs (`LeAnTeXFonts.Small`), the sans-serif fonts
(`LeAnTeXFonts.Sans`), the typewriter fonts (`LeAnTeXFonts.Mono`), and all files that
`LeAnTeX.Backend.Fonts.load` reads (`LeAnTeXFonts.Full`).

## Main definitions

* `LeAnTeX.Fonts.defaultFiles`: the six files.
* `LeAnTeX.Fonts.builtin`: the fonts of the six files, for typesetting and drawing.

## Implementation notes

`builtin` is a `Thunk`: the fonts are decoded and read the first time that a program uses
them. With these fonts, a font key of a family or a size that has no file among the six has no
font (`LeAnTeX.Fonts.ofEmbedded`).
-/

namespace LeAnTeX.Fonts

/-- The files of the default set. -/
def defaultFiles : List Embedded :=
  [newCM10Book, newCM10BookItalic, newCM10Bold, newCM10BoldItalic, newCMMathBook,
    newCMMathBold]

/-- The default fonts (see the module docstring). -/
def builtin : Thunk (Except String Backend.Fonts) :=
  Thunk.mk fun _ => ofEmbedded defaultFiles

end LeAnTeX.Fonts
