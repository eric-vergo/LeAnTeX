/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Fonts
import LeAnTeX.Text.NewComputerModern

/-!
# New Computer Modern for typesetting and drawing

The resolver of the text layer and the font set of the back ends. Both come from one directory
of New Computer Modern files (`fonts/newcomputermodern` in this repository). The files are the
text fonts of `newComputerModernFiles` and the math fonts `NewCMMath-Book.otf` and
`NewCMMath-Bold.otf`.

## Main definitions

* `Fonts`, `Fonts.ofBytes`, `Fonts.load`, `Fonts.sans`.
-/

namespace LeAnTeX.Backend

open LeAnTeX.Text

/-- The fonts for typesetting and drawing: the resolver of the text layer and the font set of
the back ends. -/
structure Fonts where
  /-- The text layer's resolver (`LeAnTeX.Text.typeset`). -/
  resolver : FontResolver
  /-- The back ends' fonts. -/
  set : FontSet

/-- The math fonts read for the back ends. -/
def mathFiles : List String := ["NewCMMath-Book.otf", "NewCMMath-Bold.otf"]

/-- The fonts read from bytes. `bytes` gives the bytes of a file by its name, or `none` if the
file is not there. `text` names the text fonts (without `.otf`), and `math` names the fonts
that are read for the back ends only. The second component names the files that are missing or
that LeAnTeX cannot read. This function reads no file: the result depends on its arguments
only. -/
def Fonts.ofBytes (bytes : String → Option ByteArray)
    (text : List String := newComputerModernFiles) (math : List String := mathFiles) :
    Fonts × Array String :=
  let (infos, missingText) := newComputerModernInfos bytes text
  let base : FontSet := { fonts := infos.fold (fun m _ i => m.insert i.name i.font) {} }
  let (set, missingMath) := FontSet.ofBytes bytes math base
  ({ resolver := newComputerModernResolver infos, set }, missingText ++ missingMath)

/-- The New Computer Modern fonts in `dir`, with the files that are missing or that LeAnTeX
cannot read. The result is `Fonts.ofBytes` of the bytes of the files. -/
def Fonts.load (dir : System.FilePath) : IO (Fonts × Array String) := do
  let files ← readFontFiles dir (newComputerModernFiles.map (· ++ ".otf") ++ mathFiles)
  return Fonts.ofBytes (files[·]?)

/-- The sans-serif math font of New Computer Modern. -/
def sansMathFile : String := "NewCMSansMath-Regular.otf"

/-- The fonts with the sans-serif faces for the formulas that the back ends draw: the
sans-serif math font for the faces of KaTeX, and New Computer Modern Sans for the text faces of
the back ends. A font that the set does not have is not changed. -/
def Fonts.sans (f : Fonts) : Fonts :=
  let pick := fun (name old : String) => if f.set.fonts.contains name then name else old
  { f with set := { f.set with
      math := pick sansMathFile f.set.math
      mathBold := pick sansMathFile f.set.mathBold
      text := pick "NewCMSans10-Book.otf" f.set.text
      italic := pick "NewCMSans10-BookOblique.otf" f.set.italic
      boldItalic := pick "NewCMSans10-BoldOblique.otf" f.set.boldItalic } }

end LeAnTeX.Backend
