/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Sha256
import LeAnTeX.Fonts.Base64
import LeAnTeX.Fonts.Embedded
import LeAnTeX.Fonts.Set
import LeAnTeX.Fonts.Manifest
import LeAnTeX.Fonts.Notice

/-!
# Fonts as values of the program

The support for font files that are part of a program: their form (`Embedded`), the fonts that
LeAnTeX reads from them (`ofEmbedded`), their identity and their license notice. The bytes
themselves are in the library `LeAnTeXFonts`, one module for each font file, so that a program
has the bytes of a font only if it imports the module of that font.
-/
