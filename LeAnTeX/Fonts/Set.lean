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

* `LeAnTeX.Fonts.ofEmbedded`: the fonts of a list of embedded files, or the reason that there
  are none.
* `LeAnTeX.Fonts.verifiedIdentity`: a text that names the files and their hashes, after the
  bytes of each file were checked.
-/

namespace LeAnTeX.Fonts

/-- The fonts of the embedded files `files`.

* A file that the text layer can name (`LeAnTeX.Text.newComputerModernFiles`) is a text font.
  The resolver gives it for the font keys that New Computer Modern maps to it.
* All files are fonts of the back ends, under their names.

The result is an error if the bytes of a file are not those that its hash describes
(`Embedded.bytes`), or if LeAnTeX cannot read a file as a font. There are then no fonts: the
result never has a font from bytes that were not checked.

A font key whose file is not in `files` has no font: text that uses it is an error of
`LeAnTeX.Text.typeset`, as it is when the file is missing from a directory. -/
def ofEmbedded (files : List Embedded) : Except String Backend.Fonts := do
  let mut table : Std.HashMap String ByteArray := {}
  for f in files do
    table := table.insert f.name (← f.bytes.get)
  let text := Text.newComputerModernFiles.filter fun n => files.any (·.name == n ++ ".otf")
  let other := (files.map (·.name)).filter fun n => !text.any (· ++ ".otf" == n)
  let (fonts, problems) := Backend.Fonts.ofBytes (table[·]?) text other
  if !problems.isEmpty then throw (", ".intercalate problems.toList)
  return fonts

/-- The version of the New Computer Modern package that the font files come from. -/
def packageVersion : String := "8.1.1"

/-- A text that identifies font files: the package version, and the name and SHA-256 of each
file in the order of the list. The result is an error if the bytes of a file do not have the
hash that the file carries, so the text always describes the bytes that the program uses. A
program that records which fonts drew a picture records this text. -/
def verifiedIdentity (files : List Embedded) : Except String String := do
  let mut parts : Array String := #[]
  for f in files do
    -- `bytes` is an error unless the SHA-256 of the bytes is `f.sha256`
    let _ ← f.bytes.get
    parts := parts.push s!"{f.name} {f.sha256}"
  return s!"New Computer Modern {packageVersion}: " ++ ", ".intercalate parts.toList

end LeAnTeX.Fonts
