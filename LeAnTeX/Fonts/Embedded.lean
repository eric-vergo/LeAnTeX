/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Base64

/-!
# An embedded font file

A font file whose bytes are part of the program. Each module of the library `LeAnTeXFonts`
holds one file of `fonts/newcomputermodern/` in this form. The bytes are those of the file,
without change. The build writes them as Base64 text and compares their SHA-256 with
`fonts/MANIFEST.tsv` first (`docs/design/pure-fonts-and-parts.md`).

## Main definitions

* `LeAnTeX.Fonts.Embedded`: the name of the file, its SHA-256 and its bytes.
* `LeAnTeX.Fonts.Embedded.ofBase64`: an embedded file from its Base64 text.

## Implementation notes

The bytes are a `Thunk`. A compiled program decodes the text the first time that it reads the
bytes, and not when it starts.
-/

namespace LeAnTeX.Fonts

/-- A font file that is part of the program. -/
structure Embedded where
  /-- The name of the file (`NewCM10-Book.otf`). Display lists and font sets name the font by
  this name. -/
  name : String
  /-- The SHA-256 of the bytes, as 64 hexadecimal digits: the value in `fonts/MANIFEST.tsv`. -/
  sha256 : String
  /-- The bytes of the file. -/
  bytes : Thunk ByteArray

/-- An embedded file from the Base64 text of its bytes. The bytes are empty if the text is not
Base64. The text that the build writes is always Base64. -/
def Embedded.ofBase64 (name sha256 text : String) : Embedded :=
  { name, sha256, bytes := Thunk.mk fun _ => (Base64.decode? text).getD ByteArray.empty }

end LeAnTeX.Fonts
