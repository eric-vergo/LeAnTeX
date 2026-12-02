/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open LeAnTeXManual

#doc (Manual) "Licenses" =>
%%%
tag := "licences"
htmlSplit := .never
%%%

The LeAnTeX code is released under the Apache License 2.0. Some parts of the code come from
KaTeX. The repository also contains fonts, hyphenation patterns and recorded data, each under
its own terms.

This page quotes the notices of the repository as they are committed: {file}`THIRD-PARTY.md`,
the license files and the font manifest. Thus, this page says no more and no less than these
notices. The full license texts are at the end of the page.

# Derived from KaTeX
%%%
tag := "licences-katex"
%%%

{quoteSection "THIRD-PARTY.md" "Derived from KaTeX"}

The file {file}`LICENSE-KaTeX` (below) contains the full MIT license of KaTeX.

# Data from KaTeX's Fonts
%%%
tag := "licences-katex-fonts"
%%%

{quoteSection "THIRD-PARTY.md" "Data from KaTeX's fonts"}

# New Computer Modern
%%%
tag := "licences-ncm"
%%%

{quoteSection "THIRD-PARTY.md" "Fonts: New Computer Modern"}

The table shows the files as the manifest lists them, with their sizes, checksums and
licenses. The command `lake test` compares each file with the manifest.

{tsvTable "fonts/MANIFEST.tsv"}

{quoteSection "fonts/README.md" "Which files, and why"}

# Hyphenation Patterns
%%%
tag := "licences-patterns"
%%%

{quoteSection "THIRD-PARTY.md" "Hyphenation patterns"}

The module documentation of each pattern module contains the notice of its source file. The
pattern modules are {api}`LeAnTeX.Data.HyphenEnglish` and {api}`LeAnTeX.Data.HyphenEnUs`.

# TeX's Metric Files and Other Sources
%%%
tag := "licences-other"
%%%

{quoteSection "THIRD-PARTY.md" "The TeX-rule math layout"}

{quoteSection "THIRD-PARTY.md" "The text and document layers"}

{quoteSection "THIRD-PARTY.md" "Recorded from TeX and from fonts"}

{quoteSection "THIRD-PARTY.md" "Other corpora"}

# Files That the Website Serves
%%%
tag := "licences-site"
%%%

The website of this manual also serves files that are not in the LeAnTeX repository. Verso
copies these files into the site when it builds the manual. They are KaTeX 0.16.22 (its script,
its style sheet and its 60 font files), Popper.js and Tippy.js. They are also the files of the
search box and the files of Verso. The table gives the source and the license of each file.

{quoteSection "THIRD-PARTY.md" "Files on the manual's website"}

The license texts of the scripts follow. Verso records these texts with the files. The file
{file}`LICENSE-KaTeX-fonts` (in the next section) contains the SIL Open Font License of the
KaTeX fonts. The file {file}`LICENSE` (in the next section) contains the Apache License 2.0. This
license is also the license of Verso. The file {file}`LICENSE-vscode-lean4` (in the next section)
is the license file of vscode-lean4. It holds the same terms of the Apache License 2.0, without the
appendix.

{licenseInfo}

# License Texts
%%%
tag := "licences-texts"
%%%

{fileText "LICENSE"}

{fileText "LICENSE-KaTeX"}

{fileText "LICENSE-KaTeX-fonts"}

{fileText "LICENSE-vscode-lean4"}

{fileText "fonts/GUST-FONT-LICENSE.txt"}

{fileText "fonts/LPPL-1.3c.txt"}

{fileText "fonts/newcomputermodern/License.txt"}
