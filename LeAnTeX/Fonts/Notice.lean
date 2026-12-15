/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Set

/-!
# The license notice of the built-in fonts

A program that has font files of New Computer Modern in it (the library `LeAnTeXFonts`) gives
copies of those files to each person who receives the program. The fonts are under the GUST
Font License, which is the LaTeX Project Public License, version 1.3c or later. Under that
license, a part of the package is a modified version of the package, and a modified version is
distributed with a statement of the change, without a suggestion of support by its authors, and
with the place of the complete package (clause 6, `fonts/LPPL-1.3c.txt`).

This module holds that statement, the two license texts and the package's statement of its
licenses (`License.txt`), so that a program can print them (for example for a `--licenses`
option) or write them beside the files that it installs, as an exported page has them beside its
fonts.
`docs/font-licence-summary.md` gives the reading of the license that this module follows.

## Main definitions

* `LeAnTeX.Fonts.notice`: the statement, for a program with any of the font files in it.
* `LeAnTeX.Fonts.noticeFor`: the statement with the names of the files.
* `LeAnTeX.Fonts.gustFontLicense`, `LeAnTeX.Fonts.lppl`, `LeAnTeX.Fonts.packageLicense`: the
  texts of the licenses, as the files `fonts/GUST-FONT-LICENSE.txt`, `fonts/LPPL-1.3c.txt` and
  `fonts/newcomputermodern/License.txt` have them.
* `LeAnTeX.Fonts.licenseTexts`: the three texts with their file names.
-/

namespace LeAnTeX.Fonts

/-- Where the complete, unmodified package is: its page on CTAN, which serves the newest version. -/
def packageUrl : String := "https://ctan.org/pkg/newcomputermodern"

/-- Where the complete, unmodified package of the version of these files (`packageVersion`) is
kept: the archive that CTAN served for it, as a file of a release of LeAnTeX. CTAN serves only the
newest version, so this is the address that still gives the package these files came from. -/
def archiveUrl : String :=
  "https://github.com/eric-vergo/LeAnTeX/releases/download/fonts-newcm-8.1.1/newcomputermodern.zip"

/-- The SHA-256 of the archive at `archiveUrl`. -/
def archiveSha256 : String := "9cc2e55835ab9adac227ccf1b8ed68bc0f73845489ea3533b88a1f56bd05d79a"

/-- The statement that goes with font files of New Computer Modern in a program, with the
sentence `which` that says which files they are. -/
def noticeWith (which : String) : String :=
  s!"This program contains font files of New Computer Modern, version {packageVersion}, by \
    Antonis Tsolomitis. {which} Each file is unmodified and has its own name. The selection of \
    files is the only change to the package.\n\n\
    The fonts are distributed under the GUST Font License, version 1.0, which is the LaTeX \
    Project Public License, version 1.3c or later.\n\n\
    The complete, unmodified package is available at {packageUrl}. Version {packageVersion}, \
    as CTAN published it, is kept at {archiveUrl} (SHA-256 {archiveSha256}).\n\n\
    The authors of the fonts give no support for this program or for this copy of the fonts.\n"

/-- The statement that a program with font files of New Computer Modern in it must be able to
show: which package and version the files come from, that they are an unmodified selection,
the names of the licenses, where the complete package is (`packageUrl`, and the archive of this
version, `archiveUrl`), and that the authors of the fonts give no support for the program. -/
def notice : String := noticeWith "The files are a selection of the files of the package."

/-- `notice` with the names of the files `files`. -/
def noticeFor (files : List Embedded) : String :=
  noticeWith s!"The files are a selection of the files of the package: \
    {", ".intercalate (files.map (·.name))}."

/-- The text of the GUST Font License, version 1.0 (`fonts/GUST-FONT-LICENSE.txt`). -/
@[noinline] def gustFontLicense : String := include_str "../../fonts/GUST-FONT-LICENSE.txt"

/-- The text of the LaTeX Project Public License, version 1.3c (`fonts/LPPL-1.3c.txt`). -/
@[noinline] def lppl : String := include_str "../../fonts/LPPL-1.3c.txt"

/-- The package's statement of its licenses (`fonts/newcomputermodern/License.txt`): which of its
fonts are under the GUST Font License and which are not, and the text of the GNU General Public
License that the others are under. -/
@[noinline] def packageLicense : String :=
  include_str "../../fonts/newcomputermodern/License.txt"

/-- The license texts with the names of their files: the GUST Font License, the LaTeX Project
Public License, and the package's statement of its licenses. A program with font files of the
package in it writes or shows these beside `notice`, as an exported page puts the three files
beside its fonts. -/
def licenseTexts : List (String × String) :=
  [("GUST-FONT-LICENSE.txt", gustFontLicense), ("LPPL-1.3c.txt", lppl),
    ("License.txt", packageLicense)]

end LeAnTeX.Fonts
