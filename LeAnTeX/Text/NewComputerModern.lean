/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.Typeset

/-!
# New Computer Modern's files

The New Computer Modern OpenType file that the text layer uses for a font. The choice is the
same as that of the package's own `fontspec` files (`NewCM10-Book.fontspec`,
`NewCMSans10-Book.fontspec`, `NewCMMono10-Book.fontspec`) for its default, the Book weight:

* **Optical sizes.** The roman and sans upright and italic shapes come in 8-point and 10-point
  designs. Sizes up to 8 points take the 8-point design, and larger sizes take the 10-point
  design. Bold and typewriter have only the 10-point design.
* **Shapes.** Roman italic is `BookItalic`. Sans italic is its oblique. Typewriter italic is
  `BookItalic` (bold: `BoldOblique`). **Slanted** is the upright font with a slant of 0.25
  drawn onto it (`FakeSlant=0.25`). **Small capitals** are the `smcp` feature of the upright
  font.
* **Bold** is `Bold` (the package has one bold weight), with `BoldItalic` (roman) or
  `BoldOblique` (sans, typewriter).

The folder `fonts/newcomputermodern/` of the repository holds these files (the fonts under the
GUST Font License). LeAnTeX never uses `NewCM10-Regular`, the one roman file under a different
license. The other files of the Regular weight are the alternative of the package to the Book
weight, which is the default.

## Main definitions

* `NcmFace`, `newComputerModernFace`: the file, slant and small capitals for a font key.
* `newComputerModernFiles`: all files that a key can name.
* `newComputerModernResolver`: a `FontResolver` over fonts read from those files.
* `newComputerModernInfos`: the fonts of those files, from their bytes.
* `loadNewComputerModern`: those files read from a directory.
-/

namespace LeAnTeX.Text

/-- A font of New Computer Modern for a key. It has the file (without `.otf`), the slant to
draw onto it (in thousandths), and if small capitals are wanted. -/
structure NcmFace where
  /-- The file name without `.otf`. -/
  file : String
  /-- The slant, in thousandths (250 for the slanted shape). -/
  slant : Int := 0
  /-- `true` if the text is set in small capitals. -/
  smallCaps : Bool := false
  deriving BEq, Repr, Inhabited

/-- `true` if a size (sp) takes the 8-point design: up to and including 8 points. -/
def ncmSmall (size : Int) : Bool := size ≤ 8 * 65536

/-- The New Computer Modern font for a key (see the module docstring). -/
def newComputerModernFace (k : FontKey) : NcmFace :=
  let opt := fun (base : String) => if ncmSmall k.size then s!"{base}08" else s!"{base}10"
  match k.family, k.bold, k.shape with
  | .roman, false, .upright => ⟨opt "NewCM" ++ "-Book", 0, false⟩
  | .roman, false, .italic => ⟨opt "NewCM" ++ "-BookItalic", 0, false⟩
  | .roman, false, .slanted => ⟨opt "NewCM" ++ "-Book", 250, false⟩
  | .roman, false, .caps => ⟨opt "NewCM" ++ "-Book", 0, true⟩
  | .roman, true, .upright => ⟨"NewCM10-Bold", 0, false⟩
  | .roman, true, .italic => ⟨"NewCM10-BoldItalic", 0, false⟩
  | .roman, true, .slanted => ⟨"NewCM10-Bold", 250, false⟩
  | .roman, true, .caps => ⟨"NewCM10-Bold", 0, true⟩
  | .sans, false, .upright => ⟨opt "NewCMSans" ++ "-Book", 0, false⟩
  | .sans, false, .italic => ⟨opt "NewCMSans" ++ "-BookOblique", 0, false⟩
  | .sans, false, .slanted => ⟨opt "NewCMSans" ++ "-Book", 250, false⟩
  | .sans, false, .caps => ⟨opt "NewCMSans" ++ "-Book", 0, true⟩
  | .sans, true, .upright => ⟨"NewCMSans10-Bold", 0, false⟩
  | .sans, true, .italic => ⟨"NewCMSans10-BoldOblique", 0, false⟩
  | .sans, true, .slanted => ⟨"NewCMSans10-Bold", 250, false⟩
  | .sans, true, .caps => ⟨"NewCMSans10-Bold", 0, true⟩
  | .mono, false, .upright => ⟨"NewCMMono10-Book", 0, false⟩
  | .mono, false, .italic => ⟨"NewCMMono10-BookItalic", 0, false⟩
  | .mono, false, .slanted => ⟨"NewCMMono10-Book", 250, false⟩
  | .mono, false, .caps => ⟨"NewCMMono10-Book", 0, true⟩
  | .mono, true, .upright => ⟨"NewCMMono10-Bold", 0, false⟩
  | .mono, true, .italic => ⟨"NewCMMono10-BoldOblique", 0, false⟩
  | .mono, true, .slanted => ⟨"NewCMMono10-Bold", 250, false⟩
  | .mono, true, .caps => ⟨"NewCMMono10-Bold", 0, true⟩

/-- All files that `newComputerModernFace` can name, without `.otf`. -/
def newComputerModernFiles : List String :=
  ["NewCM08-Book", "NewCM08-BookItalic", "NewCM10-Book", "NewCM10-BookItalic", "NewCM10-Bold",
    "NewCM10-BoldItalic", "NewCMSans08-Book", "NewCMSans08-BookOblique", "NewCMSans10-Book",
    "NewCMSans10-BookOblique", "NewCMSans10-Bold", "NewCMSans10-BoldOblique",
    "NewCMMono10-Book", "NewCMMono10-BookItalic", "NewCMMono10-Bold",
    "NewCMMono10-BoldOblique"]

/-- A resolver over fonts read from the New Computer Modern files, by file name without `.otf`.
It gives the font of the key with its slant and small capitals, or `none` if its file is
missing. The name of the font (`FontInfo.name`) is its file name with `.otf`. -/
def newComputerModernResolver (fonts : Std.HashMap String FontInfo) : FontResolver := fun k =>
  let face := newComputerModernFace k
  fonts[face.file]?.map fun i => { i with slant := face.slant, smallCaps := face.smallCaps }

/-- The fonts of the files `names` (without `.otf`), read from their bytes. `bytes` gives the
bytes of a file by its name with `.otf`, or `none` if the file is not there. A file that is
missing or that cannot be read is left out. The second component gives its name and the
reason. -/
def newComputerModernInfos (bytes : String → Option ByteArray)
    (names : List String := newComputerModernFiles) :
    Std.HashMap String FontInfo × Array String := Id.run do
  let mut infos : Std.HashMap String FontInfo := {}
  let mut missing := #[]
  for name in names do
    match bytes (name ++ ".otf") with
    | none => missing := missing.push s!"{name}: not found"
    | some b =>
      match OpenType.Font.read b with
      | .ok f => infos := infos.insert name (FontInfo.ofFont f (name ++ ".otf"))
      | .error e => missing := missing.push s!"{name}: {e.table}: {e.message}"
  return (infos, missing)

/-- The files `names` that are in `dir`, by name, with their bytes. -/
def readFontFiles (dir : System.FilePath) (names : List String) :
    IO (Std.HashMap String ByteArray) := do
  let mut files : Std.HashMap String ByteArray := {}
  for name in names do
    let path := dir / name
    if ← path.pathExists then files := files.insert name (← IO.FS.readBinFile path)
  return files

/-- The files of `newComputerModernFiles` found in `dir` (`fonts/newcomputermodern` in this
repository), read (`newComputerModernInfos`). A file that is missing or that cannot be read is
left out. The second component gives its name and the reason. -/
def loadNewComputerModern (dir : System.FilePath) :
    IO (Std.HashMap String FontInfo × Array String) := do
  let files ← readFontFiles dir (newComputerModernFiles.map (· ++ ".otf"))
  return newComputerModernInfos (files[·]?)

end LeAnTeX.Text
