/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Fonts and Metrics" =>
%%%
tag := "fonts"
htmlSplit := .never
%%%

LeAnTeX uses three types of font data, from three sources:

:::table +header
* * What
  * Where it comes from
  * Used by
* * The glyph metrics and font parameters of KaTeX
  * compiled into the library (tables made from the source of KaTeX 0.19.1)
  * the KaTeX-compatible layout
* * OpenType fonts: New Computer Modern, or any fonts the caller reads
  * files read at run time with `LeAnTeX.OpenType` (New Computer Modern is in the repository), or
    the values of the library `LeAnTeXFonts`
  * the text layer (metrics, ligatures, kerning), the back ends (outlines)
* * TeX font metric (TFM) files of Computer Modern, the AMS and Euler fonts
  * the TeX installation of the user, read at run time (not in the repository)
  * the TeX-rule layout
:::

# New Computer Modern
%%%
tag := "fonts-ncm"
%%%

{file}`fonts/newcomputermodern` contains 29 font files of New Computer Modern (package version
8.1.1), without changes. These are the files of the package that are under the GUST Font
License. The manifest {file}`fonts/MANIFEST.tsv` lists each file with its size and SHA-256. The
command `lake test` compares each file with the manifest. {ref "licences"}[Licenses] gives the
license and the files.

{name}`LeAnTeX.Backend.Fonts.load` reads the font files from a folder. It reads the text fonts
for the resolver of the text layer. It reads the math fonts (`NewCMMath-Book.otf`,
`NewCMMath-Bold.otf`) to draw formulas. The text layer selects the file for a font as the
`fontspec` files of the package do ({name}`LeAnTeX.Text.newComputerModernFace`):

```lean (name := faceEx)
#eval [({} : LeAnTeX.Text.FontKey), { shape := .italic }, { bold := true },
    { shape := .slanted }, { family := .mono }, { size := 7 * 65536 }]
  |>.map fun k =>
    let f := LeAnTeX.Text.newComputerModernFace k
    (f.file, f.slant)
```

```leanOutput faceEx
[("NewCM10-Book", 0), ("NewCM10-BookItalic", 0), ("NewCM10-Bold", 0), ("NewCM10-Book", 250), ("NewCMMono10-Book", 0),
  ("NewCM08-Book", 0)]
```

Each pair is the file (without `.otf`) and the slant that is applied to it, in thousandths.
{ref "back-ends-faces"}[Drawing KaTeX's Faces] tells which file draws each KaTeX face in a
formula.

# The OpenType Reader
%%%
tag := "fonts-opentype"
%%%

{name}`LeAnTeX.OpenType.Font.read` reads an OpenType font from its bytes, in pure Lean. It reads
these data:

* metrics and character maps
* CFF and TrueType outlines
* ligatures and pair kerning
* the constants and size variants of the `MATH` table.

The text layer can use all fonts through its resolver. The back ends draw formulas with New
Computer Modern Math, unless you give them a different `FontSet`.

{quoteSection "docs/opentype.md" "What it reads"}

# TeX Font Metrics
%%%
tag := "fonts-tfm"
%%%

The TeX-rule layout must have the metric files that LaTeX uses for formulas:

* `cmmi`, `cmsy`, `cmr`, `cmex` and their bold forms at each design size
* `msam`, `msbm`, `eufm` and `eufb`, for `amssymb` and `\mathfrak`.

These files are not part of LeAnTeX. {name}`LeAnTeX.TeXMath.readTfmDirs` finds them in the
folders that you give. It reads each file and checks it as TeX checks a file. It returns the
files that pass, and the reasons for the files that it refuses.
`LeAnTeX.TeXMath.mathTfmNames` lists the names that it looks for. The layout scales the sizes
with the arithmetic of TeX (`store_scaled`).

A character of a metric font has no outline in LeAnTeX. The back ends draw the character with
the glyph of New Computer Modern Math that shows the same symbol. The glyph is at the position that
the TeX metrics give. A letter or a digit has its natural size. All other symbols are scaled and
moved so that their ink fills the ink box of the character of TeX.

{quoteSection "docs/math-boxes.md" "The metrics"}
