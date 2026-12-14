# The font license, on one page

For the owner. This is a reading of the license files in `fonts/`, not legal advice. Part A is
what the texts say. Part B is interpretation. Part C is what is done. Part D is for you to
decide.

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
  statement; `licenseTexts` holds both license texts and the package's `License.txt`;
  `Embedded.bytes` gives the exact bytes,
  so a program can write the files out. A program that is given to others must show the notice
  (PILean: `pilean-info --fonts` prints it with the license texts, and writes them with the font
  files into a folder).
- **Exported pages and the manual's site**: with the font files go `GUST-FONT-LICENSE.txt`,
  `LPPL-1.3c.txt`, the package's `License.txt` and a `README.txt` with the statement.
- **Output**: nothing is written into SVG or PNG files about the fonts.

## D. For you to decide

1. **Clause 6(d)(2) and CTAN.** The notice points to CTAN, which serves only the current
   version of the package. When a newer version replaces 8.1.1, the address no longer gives
   "a complete, unmodified copy of the Work" that the files came from. Recommended: keep an
   archive of the complete 8.1.1 package at a place that you control, and name it in the
   notice (`LeAnTeX.Fonts.packageUrl`). Three conditions: the archive must be the whole,
   unchanged CTAN package (a trimmed archive is again a selection, with the duties of clause
   6); it must be kept apart from this repository (the package contains the GPL-licensed fonts
   of A2 and their sources, which the repository excludes by rule and by a test); and whoever
   hosts it distributes those GPL works, under the terms of the GPL. I did not download the
   package and do not know its size.
2. **Clause 7.** If you want the strict reading covered, a released program gets an option
   that writes the embedded font files and the license texts to a folder. The library has what
   the option needs.
3. **Output.** If you want to be careful, add one line to a site and to the metadata of a
   figure: the name of the fonts, the license, the CTAN address. Look at this again before
   PILean writes a PDF with embedded font programs.
4. **A later change of the fonts** (subsetting, WOFF2) is a modification of a file: then the
   rename request and a log of changes (6(b)) apply to that file.
5. Not read: a later version of the LPPL; the documentation of the package
   (`doc/newcm-doc.tex`); a statement of the maintainer on any of these points.
