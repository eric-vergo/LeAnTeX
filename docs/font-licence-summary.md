# The font licence, on one page

For the owner. This is a reading of the licence files in `fonts/`, not legal advice. Each
statement names the file and the clause it rests on. The last section lists what is not
certain.

## The facts

- The fonts are New Computer Modern, package version 8.1.1, by Antonis Tsolomitis
  (`fonts/newcomputermodern/README`). The repository holds 29 of the package's font files, each
  byte for byte the file of the package (`fonts/MANIFEST.tsv`, checked by `lake test`).
- The package's `License.txt` says: all fonts are under the GUST licence except
  `NewCM10-Regular`, the `NewCMUncial` files and the `NewCM*Devanagari` files, which are under
  GPL 3 or later with the Font and Distribution Exceptions. None of the excepted files is in the
  repository, and a test refuses them anywhere in it.
- The GUST Font License, version 1.0 (`fonts/GUST-FONT-LICENSE.txt`), says the work may be
  distributed and modified under the LaTeX Project Public License, version 1.3c or later
  (`fonts/LPPL-1.3c.txt`). It adds one clause that it marks "requested, but not legally
  required": derived works change the names of the fonts and their files. No file here is
  modified, so there is nothing to rename.
- LPPL clause 2: a complete, unmodified copy may be distributed, and "distribution of only part
  of the Work is considered modification of the Work". So every copy of a selection of the font
  files is a Derived Work, also when no file is changed.
- LPPL clause 6: someone who is not the maintainer may distribute a Derived Work if (a) a
  replacement component says that it is modified where the original identifies itself to the
  user; (b) each component has a prominent notice of the changes, or a prominent reference to a
  file distributed with it that has a complete log of them; (c) nothing implies that the
  authors support the Derived Work; (d) the complete, unmodified Work, or information sufficient
  to get it, goes with it.
- LPPL clause 7: a Compiled Work made from a Derived Work may be distributed if the Derived
  Work is distributed to all its recipients and clause 6 is met.
- LPPL clause 1: "the act of running the Work is not restricted". LPPL clause 9: distribution
  in an alternative format from which the Work is produced by a process does not relax the
  licence.

## What each kind of distribution needs, and what is done

| Case | What the licence asks | What LeAnTeX and PILean do |
|---|---|---|
| (i) The repository (and each clone of it, as a Lake dependency) | It holds a selection of the package, so clause 6: say what changed (b), imply no support (c), say where the complete package is (d). | `fonts/README.md` says that the files are an unmodified selection, which files and why, and gives the CTAN address. `fonts/GUST-FONT-LICENSE.txt`, `fonts/LPPL-1.3c.txt` and the package's own `README` and `License.txt` are beside the fonts. `THIRD-PARTY.md` repeats it. |
| (ii) A compiled program with the fonts in it (`LeAnTeXFonts`) | The program hands the bytes of the selected files to each recipient, in another format (Base64 text inside the binary; clause 9 says the format changes nothing). So clause 6 again, and clause 7 if the binary counts as a Compiled Work: the recipients must be able to see the notice and to get the files. | `LeAnTeX.Fonts.notice` (and `noticeFor`, with the file names) is the clause 6 statement: package and version, unmodified selection, the licence names, the CTAN address, no support from the authors. `LeAnTeX.Fonts.licenseTexts` holds both licence texts. `LeAnTeX.Fonts.Embedded.bytes` gives the exact bytes of each file, so a program can write the files out. A program that is given to other people must show the notice (PILean: `PILean.Text.fontNotice` and `pilean-info --licences`, planned in package C2). LeAnTeX's own programs read the fonts from files and embed nothing. |
| (iii) Output files with glyph outlines (SVG, PDF, PNG) | The licence texts say nothing about documents made with the fonts. Clause 1 leaves "running the Work" outside the licence. My reading: a picture of set text is a result of using the fonts, not a copy of the Work, so the licence asks nothing of it. | The SVG back end writes outlines of the glyphs that a picture shows and no font file. PNG output is pixels. Nothing is written into the output about the fonts. See the uncertain points. |
| (iv) A web site that serves them | Pictures (SVG, PNG): as (iii). Pages that load the font files themselves (`@font-face`): the site distributes a selection of the files, so clause 6. | `leantex-render` copies, with the font files that an HTML page uses, `GUST-FONT-LICENSE.txt`, `LPPL-1.3c.txt`, the package's `License.txt` and a `README.txt` with the clause 6 statement (tested by `lake test`). The manual's site has a Licenses page with the same texts. |

## What is not certain

1. **Whether a binary with embedded fonts needs more than the notice.** Clause 7 asks that the
   Derived Work be "distributed to all recipients of the Compiled Work". The binary contains the
   exact bytes of the files, and the notice says where the complete package is. I read that as
   enough. A stricter reading wants the font files themselves beside the binary, or a way to
   write them out. If you want the stricter reading covered, a released program gets an option
   that writes the embedded files and the licence texts to a folder; the library already gives
   what such an option needs.
2. **Whether output with outlines (SVG paths, a font subset inside a PDF) is a copy of part of
   the Work.** The licence texts do not say. The practice of the TeX world is that documents
   set in GUST-licensed fonts (Latin Modern, TeX Gyre) are distributed freely with the fonts
   embedded, and the licence makes no claim on them. If you want to be careful, add one line to
   the site and to a figure's metadata: the name of the fonts, the licence and the CTAN
   address. PILean does not write a PDF with embedded font programs today; when it does, this
   point must be looked at again.
3. **Clause 6(a)** speaks of a component that "identifies itself to the user when used
   interactively" with LaTeX. A font file does not do that, and no file is modified. I read
   6(a) as met by the unchanged files and the notice. I did not find a statement of the
   maintainer on it.
4. **"Version 1.3c or later".** The texts here are 1.3c. I did not compare with a later
   version of the LPPL.
5. **The request to rename** applies to derived fonts. If the fonts are ever subset or
   converted (for example to WOFF2 for the web), the files are modified: the request then
   applies, and clause 6(b) needs a log of the change. Nothing in the repository does this
   today.
6. I read only the files in `fonts/`. I did not read the package's documentation
   (`doc/newcm-doc.tex`), which `fonts/README.md` cites for the same licence statement, and I
   did not check CTAN for a newer package version.
