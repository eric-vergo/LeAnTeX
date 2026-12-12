/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Embedded
import LeAnTeX.Fonts.Sha256
import LeAnTeX.Backend.Setup

/-!
# Fonts from embedded files

The fonts for typesetting and drawing (`LeAnTeX.Backend.Fonts`) from font files that are part
of the program. The result is the result of `LeAnTeX.Backend.Fonts.ofBytes` on the bytes of the
files, and `LeAnTeX.Backend.Fonts.load` gives that same result for the same files in a
directory.

## Main definitions

* `LeAnTeX.Fonts.ofEmbedded`: the fonts of a list of embedded files.
* `LeAnTeX.Fonts.identity`: a text that names the files and their hashes.
* `LeAnTeX.Fonts.verified`: `true` if the bytes of a file have the hash that the file carries.
-/

namespace LeAnTeX.Fonts

/-- The fonts of the embedded files `files`, with the files that LeAnTeX cannot read.

* A file that the text layer can name (`LeAnTeX.Text.newComputerModernFiles`) is a text font.
  The resolver gives it for the font keys that New Computer Modern maps to it.
* All files are fonts of the back ends, under their names.

A font key whose file is not in `files` has no font: text that uses it is an error of
`LeAnTeX.Text.typeset`, as it is when the file is missing from a directory. -/
def ofEmbedded (files : List Embedded) : Backend.Fonts × Array String :=
  let bytes := fun (n : String) => (files.find? (·.name == n)).map (·.bytes.get)
  let text := Text.newComputerModernFiles.filter fun n => files.any (·.name == n ++ ".otf")
  let other := (files.map (·.name)).filter fun n => !text.any (· ++ ".otf" == n)
  Backend.Fonts.ofBytes bytes text other

/-- The version of the New Computer Modern package that the font files come from. -/
def packageVersion : String := "8.1.1"

/-- A text that identifies font files: the package version, and the name and SHA-256 of each
file in the order of the list. A program that records which fonts drew a picture records this
text. -/
def identity (files : List Embedded) : String :=
  s!"New Computer Modern {packageVersion}: " ++
    ", ".intercalate (files.map fun f => s!"{f.name} {f.sha256}")

/-- `true` if the SHA-256 of the bytes of the file is the hash that the file carries. -/
def verified (f : Embedded) : Bool := sha256 f.bytes.get == f.sha256

end LeAnTeX.Fonts
