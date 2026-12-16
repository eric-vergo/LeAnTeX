# The font license, on one page

This is a reading of the license files in `fonts/`, not legal advice.
Part A is what the texts say. Part B is interpretation. Part C is what is done. Part D is what
stays uncertain.

## A. Certain from the text

1. The fonts are New Computer Modern 8.1.1 by Antonis Tsolomitis. The repository holds 29 of
   its font files, each byte for byte the file of the package (`fonts/MANIFEST.tsv`).
2. `License.txt` of the package: all fonts are under the GUST license, except
   `NewCM10-Regular`, `NewCMUncial*` and `NewCM*Devanagari*` (GPL 3 or later with two
   exceptions). None of those is in the repository; a test refuses them.
3. `GUST-FONT-LICENSE.txt`: the work is under the LPPL, version 1.3c or later. It adds: "it is
   requested, but not legally required, that derived works be distributed only after changing
   the names of the fonts … and that the files … also be given new names."
4. LPPL, definitions: "Modification" is "any procedure that produces a Derived Work under any
   applicable law -- for example, the production of a file containing an original file
   associated with the Work or a significant portion of such a file, either verbatim or with
   modifications and/or translated into another language."
5. LPPL clause 1: "the act of running the Work is not restricted".
6. LPPL clause 2: "Distribution of only part of the Work is considered modification of the
   Work".
7. LPPL clause 6, for a Derived Work: (a) a replacement component identifies itself as
   modified where the original identifies itself to the user; (b) "every component of the
   Derived Work contains prominent notices detailing the nature of the changes to that
   component, or a prominent reference to another file that is distributed as part of the
   Derived Work and that contains a complete and accurate log of the changes"; (c) nothing
   implies support by the authors; (d) with it goes (1) a complete, unmodified copy of the
   Work, or (2) "information that is sufficient to obtain a complete, unmodified copy".
8. LPPL clause 7: a Compiled Work from a Derived Work may be distributed if the Derived Work
   is distributed to all its recipients and clause 6 is met.
9. LPPL clause 9: an alternative format from which the Work is produced by a process does not
   relax the license.
10. LPPL clause 11: the license places no restriction on works that are unrelated to the Work,
    nor on "aggregating such works with the Work by any means".

## B. Interpretation

| Case | My reading | How sure |
|---|---|---|
| The repository, and each clone | A selection of the package, so a Derived Work (A6). Clause 6 applies. | Sure. |
| The rename request (A3) | It literally covers this selection, because the selection is a derived work. It is not binding. Nothing is renamed, because each file is the unchanged original, and a new name would hide that. | The request applies; not following it is permitted. |
| Clause 6(b) | An unchanged font file cannot contain a notice. The notice is in a file beside the fonts (the second half of 6(b)). | Fairly sure. |
| A program with the fonts in it | It contains the files in another format (A9), so it distributes the selection: clause 6. LeAnTeX's own code is unrelated to the fonts and only aggregated with them (A10), so the license asks nothing of that code. Whether the program is also a Compiled Work (A8) is open. | Clause 6: sure. Clause 7: not sure. |
| Output with glyph outlines (SVG, PDF, PNG) | Setting text is running the Work (A5). But A4 names "a file containing … a significant portion of such a file … translated into another language". An SVG with the outlines of a few glyphs holds a small portion of a font file in another form. I read that as not significant, and a PNG as no portion. A PDF with an embedded font subset holds more. | Not sure. The text does not decide it. |
| A web site | Pictures: as output. Pages that load the font files: a selection, clause 6. | Sure for the font files. |

## C. What is done

- **Repository**: `fonts/README.md` says that the files are an unmodified selection, which and
  why, with the CTAN address; both license texts and the package's `README` and `License.txt`
  are beside the fonts.
- **A program** (`LeAnTeXFonts`): `LeAnTeX.Fonts.notice` and `noticeFor` are the clause 6
  statement, with the CTAN page and the archive of this version; `licenseTexts` holds both license texts and the package's `License.txt`;
  `Embedded.bytes` gives the exact bytes,
  so a program can write the files out. A program that is given to others must show the notice
  (PILean: `pilean-info --fonts` prints it with the license texts, and writes them with the font
  files into a folder).
- **Exported pages with fonts that match the manifest and the manual's site**: with the font files go `GUST-FONT-LICENSE.txt`,
  `LPPL-1.3c.txt`, the package's `License.txt` and a `README.txt` with the statement.
- For other font sets the exporter can only identify the supplied files and copy the supplied
  notices for local use. The package statement would claim an origin that the bytes do not
  establish. See *Documents* in `back-ends.md`.
- **Output**: nothing is written into SVG or PNG files about the fonts.
- **The complete package of this version (clause 6(d)(2)).** CTAN serves only the newest version
  of the package. The archive that CTAN served for 8.1.1 (`newcomputermodern.zip`, 34,456,651
  bytes, SHA-256 `9cc2e55835ab9adac227ccf1b8ed68bc0f73845489ea3533b88a1f56bd05d79a`; its 29 font files of this repository have the SHA-256 of
  `fonts/MANIFEST.tsv`) is kept, whole and unchanged, as a file of the LeAnTeX release
  `fonts-newcm-8.1.1`, apart from this repository's tree: https://github.com/eric-vergo/LeAnTeX/releases/download/fonts-newcm-8.1.1/newcomputermodern.zip. The notice names it beside the
  CTAN page (`LeAnTeX.Fonts.archiveUrl`, `archiveSha256`). The archive holds the package's
  GPL-licensed fonts and their sources too, so the release distributes those under the GPL with
  its exceptions.

## D. Uncertain, and kept open

These points stay uncertain; the texts do not decide them:

1. **Clause 7.** Whether a released program is a Compiled Work of the selection, so that its
   recipients must also get the selection itself. A program can write the embedded font files and
   the license texts to a folder (PILean: `pilean-info --fonts DIR`), which covers the strict
   reading.
2. **Output.** Whether an SVG or a PDF with the outlines of many glyphs holds "a significant
   portion" of a font file. Look at this again before PILean writes a PDF with embedded font
   programs.
3. **A later change of the fonts** (subsetting, WOFF2) is a modification of a file: then the
   rename request and a log of changes (6(b)) apply to that file.
4. Not read: a later version of the LPPL; the documentation of the package
   (`doc/newcm-doc.tex`); a statement of the maintainer on any of these points.
