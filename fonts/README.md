# Fonts

`newcomputermodern/` holds font files of **New Computer Modern** by Antonis Tsolomitis, package
version 8.1.1, as published on CTAN (<https://ctan.org/pkg/newcomputermodern>), with the
package's `README` and `License.txt`. The archive that CTAN served for 8.1.1 is kept, whole and
unchanged, as a file of the LeAnTeX release `fonts-newcm-8.1.1` (<https://github.com/eric-vergo/LeAnTeX/releases/download/fonts-newcm-8.1.1/newcomputermodern.zip>, SHA-256
`9cc2e55835ab9adac227ccf1b8ed68bc0f73845489ea3533b88a1f56bd05d79a`), since CTAN serves only the newest version. Every file is byte for byte the file of the package:
nothing is renamed, subset or otherwise modified. `MANIFEST.tsv` lists each file with its size,
its SHA-256 and its licence; `lake test` checks every file against it.

## Which files, and why

The package's `License.txt` states: "All fonts are distributed under the GUST license except
NewCM10-Regular, all NewCMUncial, and all NewCM*Devanagari which are distributed with GPL3 or
later plus Font Exception (FE) plus Distribution Exception (DE)". Its documentation
(`doc/newcm-doc.tex`, section "License") says the same. This directory holds only the fonts
under the GUST Font License: the 29 files of the package's `otf/` directory that are not among
those exceptions.

Left out on purpose, and never part of this repository: `NewCM10-Regular.otf`, the six
`NewCMUncial*.otf` files and the five `NewCM*Devanagari*.otf` files (GPL 3 or later with the
Font and Distribution Exceptions); the package's sources (`sfd.txz`, which holds the sources of
those fonts too), its LaTeX support files and its documentation.

One font's own `name` table carries a copyright line without a licence statement
(`NewCM08-BookItalic.otf`); it is covered by `License.txt`'s statement above and is included.

## The GUST Font License

The GUST Font License, version 1.0 of 22 June 2009, is in `GUST-FONT-LICENSE.txt`, as published
at <https://www.gust.org.pl/projects/e-foundry/licenses/GUST-FONT-LICENSE.txt>, unmodified. It is
the LaTeX Project Public License, version 1.3c or later
(`LPPL-1.3c.txt`, copied verbatim from TeX Live), with an added request, not a legal
requirement, that derived works be distributed only after renaming the fonts and their files. The
licence is also published at <https://www.gust.org.pl/projects/e-foundry/licenses> and
<http://tug.org/fonts/licenses/GUST-FONT-LICENSE.txt>, the address each font's copyright notice
gives.

Under the LPPL a distribution of part of a work counts as a modified one; this directory is
therefore a selection of the package's files, marked as such here, with every file unmodified, no
font renamed or presented as anything other than the original, and the complete package
available at the CTAN address above.

## Where they are used

`LeAnTeX.Text.newComputerModernFace` names the file the text layer uses for a font (the Book
weight is the default, as in the package's `newcomputermodern.sty`). The SVG back end draws
glyphs from these files as outlines, so an SVG picture refers to no font file; an HTML page
sets its text in the fonts themselves and loads the files by `@font-face` rules from the
address it is given (`docs/back-ends.md`).

`leantex-render` copies the font files that an exported page uses into the export's `fonts/`
folder. Such a copy is a selection of the package's files, so under the LPPL it is distributed
as a modified version (clause 6): with it go `GUST-FONT-LICENSE.txt`, `LPPL-1.3c.txt`, the
package's `License.txt` and a `README.txt` that says the files are an unmodified selection,
that the authors give no support for the copy, and where the complete package is.

## In a program

The library `LeAnTeXFonts` has one module for each font file here, with the bytes of the file
as a value of the program (`docs/design/pure-fonts-and-parts.md`). The build runs
`leantex-embed` first, which compares each file with `MANIFEST.tsv` and refuses a file that is
different or that the manifest does not list. A program with these modules in it distributes a
selection of the package's files, as an exported page does: `LeAnTeX.Fonts.notice` is the
statement for it, and `docs/font-licence-summary.md` says what the license asks in each case.
