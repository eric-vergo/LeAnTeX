/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Base64
import LeAnTeX.Fonts.Sha256

/-!
# An embedded font file

A font file whose bytes are part of the program. Each module of the library `LeAnTeXFonts`
holds one file of `fonts/newcomputermodern/` in this form: the name of the file, the SHA-256
that `fonts/MANIFEST.tsv` gives for it (written in the source of the module), and the bytes as
Base64 text (written by the build).

The bytes are checked before they are used. `Embedded.bytes` decodes the text and compares the
SHA-256 of the result with the hash of the module. If the text is not Base64, or if the hash is
different, the value is an error, and there are no bytes. Thus a program cannot read a font
from bytes that are not those of the manifest, also if a file of the build directory was
changed after the build wrote it.

## Main definitions

* `LeAnTeX.Fonts.Embedded`: the name of the file, its SHA-256 and its checked bytes.
* `LeAnTeX.Fonts.Embedded.ofBase64`: an embedded file from its Base64 text.

## Implementation notes

The bytes are a `Thunk`. A compiled program decodes and checks the text the first time that it
reads the bytes, and not when it starts.
-/

namespace LeAnTeX.Fonts

/-- A font file that is part of the program. -/
structure Embedded where
  /-- The name of the file (`NewCM10-Book.otf`). Display lists and font sets name the font by
  this name. -/
  name : String
  /-- The SHA-256 that the bytes must have, as 64 hexadecimal digits: the value in
  `fonts/MANIFEST.tsv`. -/
  sha256 : String
  /-- The bytes of the file, or the reason that there are none: the text is not Base64, or the
  bytes do not have the hash `sha256`. -/
  bytes : Thunk (Except String ByteArray)

/-- An embedded file from the Base64 text of its bytes and the SHA-256 that the bytes must
have. -/
def Embedded.ofBase64 (name sha256 text : String) : Embedded :=
  { name, sha256, bytes := Thunk.mk fun _ =>
      match Base64.decode? text with
      | none => .error s!"{name}: the embedded text is not Base64"
      | some b =>
        if Fonts.sha256 b == sha256 then .ok b
        else .error s!"{name}: the embedded bytes do not have the SHA-256 {sha256}" }

end LeAnTeX.Fonts
