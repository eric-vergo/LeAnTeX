# Documents

LeAnTeX's document layer typesets whole LaTeX documents of the `article` class into pages by
LaTeX's own constructions: TeX's vertical lists and page builder, LaTeX's output routine with
its floats and footnotes, sectioning, counters, cross-references, the table of contents, lists,
theorems, tables and figures. The tests compare the lines of 193 articles, in four sets, with
LuaLaTeX's recorded pages to the scaled point; 191 agree on every line. All four sets are regression
tests, so these figures say little about other articles. Lines with
a formula are checked by position alone, including when the KaTeX-compatible layout supplies
the formula. See *Agreement with LuaLaTeX* below.

```lean
import LeAnTeX
open LeAnTeX.Doc

match typesetDocument src resolver { images := fun path => myImages[path]? } with
| .ok doc => doc.pages            -- each page: its boxes, where everything goes, its number
                                  -- doc.warnings, doc.stable: what to look at before use
| .error e => …                    -- e.message, e.pos (character offset in the source)
```

```
lake exe leantex-render --document [--external-css] article.tex OUTDIR
```

writes `page-N.svg` per page, `document.svg` (every page in one picture), `document.html` (the
pages as sheets) and `web.html` (one continuous page, no page breaks, floats where they are
given), with the fonts the pages use in `OUTDIR/fonts/` (`docs/back-ends.md`, *Documents*).
`examples/article/article.tex` and `examples/article/` show the result (the test writes that
example with the library, and its HTML loads the fonts from the repository's `fonts/` folder).

## What a document can use

* **Class**: `\documentclass[10pt|11pt|12pt, letterpaper|a4paper]{article}` (one-sided, one
  column; `twocolumn` is an error); the class's page layout, sizes and spacing for each option,
  taken from LuaLaTeX (`fixtures/doc/class/`). Packages: `amsmath`, `amssymb`, `amsthm`,
  `graphicx`, `color`, `xcolor`, `url`, `hyperref`, `verbatim` change what they change here;
  others are reported and ignored. Of the package `float`, the placement `[H]` is here.
* **Structure**: `\title`, `\author` (`\and`), `\date` (`\today` is `Settings.today`: output never
  depends on the clock), `\thanks`, `\maketitle`; `abstract`; `\part`, `\section` … `\subparagraph` with
  starred forms and an optional short title, numbered to the third level; `\appendix`;
  `\tableofcontents`.
* **Counters**: `\newcounter{x}[y]`, `\setcounter`, `\addtocounter`, `\stepcounter`,
  `\refstepcounter`, `\value`, `\the\value`, `\the<x>` (redefinable), `\arabic`, `\roman`,
  `\Roman`, `\alph`, `\Alph`, `\fnsymbol`; `\numberwithin{x}{y}` of amsmath. The page is
  the counter `page`: `\setcounter{page}`, `\thepage` and `\pagenumbering` act on the page
  that they are on, and `\pageref` and the table of contents print what the page prints.
* **References**: `\label`, `\ref`, `\pageref`, `\eqref`, resolved by repeated passes inside the
  engine (no auxiliary files): the front end runs until labels, page numbers and contents stop
  changing, at most eight times. If they still change in the last pass, `DocResult.stable` is
  `false` and a warning says so. An undefined reference prints a bold `??` and is reported in the
  warnings, as is a second label with the same key.
* **Links**: `\url`, `\path`, `\nolinkurl` and `\href` set their text as `url` and `hyperref` do.
  The pages have no link.
* **Colors**: `\textcolor`, `\color` and `\definecolor` with the models `rgb`, `RGB`, `HTML`,
  `gray` and `cmyk`, the base names of `xcolor` and mixtures such as `blue!30!white`. The color
  applies to text, formulas and rules. `\definecolor` is global. A color in a formula is a name
  or `#rrggbb`, and a name that does not exist is the same error as in text. It colors characters,
  rules and radical signs and does not change a box (`docs/math-boxes.md`). In LaTeX a colored part
  is a group: it has no space around a lone `+` or `=`, its spaces do not shrink in a display about
  as wide as the line (so a number can go below the formula there and not here), and `\color` at the
  start of an equation also colors its number. LeAnTeX does none of this. There is no color box in
  text. The names that the options `dvipsnames`, `svgnames` and `x11names` of `xcolor` add are not
  here: such a name is an error, unless `\definecolor` defines it.
* **Lengths**: `\newlength`, `\setlength`, `\addtolength` of user lengths and of the layout's
  (`\parindent`, `\parskip`, `\textwidth`, `\baselineskip`, …).
* **Lists**: `itemize`, `enumerate`, `description` nested to six levels in all, `itemize` and `enumerate` to four each (counted apart, as LaTeX counts them), with the class's labels
  and indents; `\item[label]`.
* **Environments**: `quote`, `quotation`, `verse`, `center`, `flushleft`, `flushright`, `\centering`,
  `\raggedright`, `\raggedleft`, `verbatim`, `\verb`, `\verb*`, `comment`, `\newenvironment`, `\renewenvironment`,
  `\newtheorem` (kernel and `amsthm` styles `plain`, `definition`, `remark`), `proof` with its end
  mark (`\qedsymbol`, `\qedhere`), `equation`, `equation*`, `displaymath`, `\[ \]`, `eqnarray`, and
  `align`, `flalign`, `alignat`, `gather`, `multline` with their starred forms (see *amsmath's
  alignments*).
* **Formulas**: `\DeclareMathOperator` and its starred form.
* **Text**: everything the text layer sets (`docs/text.md`), `\footnote`, `\emph` nesting, accents
  `\'` ``
  \` `` `\^` `\"` `\~` `\=` `\.` `\u` `\v` `\H` `\c` `\r` `\k` (composed through the font when it has the character, else built from the letter and the accent as TeX builds it), `\i`, `\j`, `\aa`, `\ae`, `\oe`, `\o`, `\ss`, `\l` and their capitals, `\rule`, `\hrule`, `\vrule`.
* **Tables**: `tabular` with `l`, `c`, `r`, `p{w}`, `|`, `@{}`, `\hline`, `\multicolumn`, `\\[d]`,
  positions `[t]`, `[c]`, `[b]`.
* **Floats**: `figure`, `table` (and starred) with `[htbp!]` and `[H]`, `\caption`; `\includegraphics` of PNG
  and SVG files with `width`, `height`, `scale` (a positive number) and `keepaspectratio`.
* **Line breaks**: `\linebreak[n]`, `\nolinebreak[n]` (LaTeX's penalties), `\newline`, `\\`.
* **Bibliographies**: `thebibliography{widest}` (an unnumbered section "References" and a list
  whose labels are as wide as `[widest]`, set `\sloppy`, with `\clubpenalty` and
  `\widowpenalty` 4000 and no extra space after a full stop), `\bibitem{key}` (numbered) and
  `\bibitem[label]{key}` (the label flush left), `\cite{key}`, `\cite{a,b}` (`[1, 2]`, the keys
  apart by `,\penalty1000\ `) and `\cite[note]{key}` (`[1, note]`); citations are resolved in the
  same passes as labels; an unknown key prints a bold `?` and is reported. No BibTeX.
* **Pages**: `\newpage`, `\clearpage`, `\pagebreak[n]`, `\nopagebreak[n]`, `\vfill`, `\vskip`,
  `\vspace`, `\smallskip`, `\medskip`, `\bigskip`, `\addvspace`; `\pagestyle` and
  `\thispagestyle` with `plain` (centred page number in the foot) and `empty`; `\pagenumbering`.

An error has the character offset in the source, also after verbatim text. A run goes on after an
undefined command or environment, so that one error names all of them (at most 50). A character
that the font of the text does not have gets a warning, and `Backend.documentWarnings` names each
character of text and formulas that no font has.

## How it works

* **Vertical lists** (`LeAnTeX.Doc.VList`): the front end builds TeX's main vertical list: lines
  with their interline glue (`\baselineskip`, `\lineskip`, `\lineskiplimit`), `\parskip`, the
  penalties between lines (`\interlinepenalty`, `\clubpenalty`, `\widowpenalty`,
  `\displaywidowpenalty`, `\brokenpenalty`), displays with TeX's skips (the short ones when the
  formula starts right of `\predisplaysize`), and material made inside a line (labels,
  footnotes, floats, `\vspace`) after that line, as TeX moves it.
  When a display opens a paragraph, the empty line before it sets the starting depth and
  the display skips. Outside amsmath, `\[` starts this line with a box that is 60 percent
  of the line width. This is also so for a display directly after `\item`. Text after the
  display continues without a paragraph indent.
  A display that is about as wide as the line follows TeX's rules (*TeX: The Program*,
  §1199–§1205). The glue of the formula shrinks to make room for the formula, its number and
  a space of one quad. If it cannot shrink that much, the number goes below the formula, at the
  right. A formula wider than the line shrinks to the line. If that is not enough, the formula
  starts at the left margin, and the warning `overfull display by N sp` tells how far it goes
  over the right margin.
  In verse, `\\` cancels the paragraph skip, including its stretch and shrink.
* **The page builder** (`LeAnTeX.Doc.PageBuilder`) is TeX's (*TeX: The Program* §980–§1028):
  breakpoints, the cost from badness, penalties and insertion penalties, `\topskip`, `\maxdepth`,
  insertions with `\skip`, `\count`, `\dimen`, split by TeX's `vert_break` when they do not fit.
  At the end it clears the last page as `\end{document}` does and goes on until it holds nothing
  more: the rest of a long footnote and every float that waits get their pages. Before it returns,
  it checks that the pages hold the list's boxes in order, the boxes of every footnote in order, and
  every float one time (`buildPages_boxes`, `buildPages_inserts`, `buildPages_floats`). If not, the
  result is an error that names what is not there.
* **The output routine** (`LeAnTeX.Doc.Output`): LaTeX's `\@makecol` and `\@outputpage` for one
  column: footnotes below `\skip\footins` and the footnote rule; top and bottom floats with
  `\floatsep` and `\textfloatsep`; pages of floats with `\@fptop`, `\@fpsep`, `\@fpbot`; the
  column packed to `\textheight` with `\raggedbottom`'s glue; the head and foot at their places.
* **Floats** follow LaTeX's own steps (`\@specialoutput`, `\@addtocurcol`, `\@startcolumn`,
  `\@tryfcolumn`, `\@doclearpage`). A float is a forced break: the output routine takes the page so
  far, finds the place of the float and gives the page back. If the page is too full already, it is
  first put out at its best break, and the float comes after it. The places are: here (`h`, when the page has room for it with `\intextsep`),
  top (`t`, within `topnumber` and `\topfraction`), bottom (`b`, within `bottomnumber` and
  `\bottomfraction`), with `\textfraction` of text left and `totalnumber` floats at most; else
  deferred, a later float of the same type behind an earlier one (no float goes to the top of a
  page that has one of its type in the text or at the bottom); a float with `h` only permits `t` too
  when it is deferred; at each new page a page of
  floats when the deferred ones fill `\floatpagefraction`, then the deferred floats at its top
  or bottom; `\clearpage` and the document's end put out every deferred float and the rest of the
  footnotes. With `!`, the limits on the number of floats and on their part of the page do not
  apply. `[H]` sets the float where it is given, also without the package `float`: the paragraph
  ends, and the box of the float stands in the text with `\intextsep` above and below it. Such a
  float does not go through the output routine. A float has
  `\normalsize`, no indentation, no `\parskip` and `\sloppy`. A float higher than the page has a page
  of its own, with the warning `Float too large for page`. A float in a float or in a footnote is
  LaTeX's error `Not in outer par mode`. Not implemented: two-column floats, `\suppressfloats`,
  `\FloatBarrier`.
* **Footnotes** in a float or in another footnote have a mark but no text on the pages, as in LaTeX.
  LaTeX says nothing; here a warning has the text. A footnote in a table cell or in an `\intertext`
  is on the page. (LaTeX loses its text.)
* **Headings, lists, theorems** are LaTeX's own definitions carried out (`\@startsection`,
  `\@trivlist`, `\list`, `\@item`, `\@begintheorem`, amsthm's `\@thm`, `\@verbatim`), with the
  class's parameters for each size; the levels counted as `\@listdepth` counts them.
* **Tables** are LaTeX's `array` rows: each row a box with the array strut (0.7 and 0.3 of the
  `\baselineskip`), `\tabcolsep` on each side of a cell, `|` rules `\arrayrulewidth` wide on
  the column boundaries, `\hline` rules across, rows touching; `p{w}` cells are `\vtop`
  paragraphs `w` wide, `\sloppy`, the first line with the strut's height and the last with its
  depth; `\multicolumn` widens the last column it spans when it needs more room.

## Agreement with LuaLaTeX

`tools/doc-reference.sh` typesets every document of `corpus/doc/` (written by
`tools/doc-corpus.py` and by hand) with LuaLaTeX and New Computer Modern and records each page's
lines with their positions and text, the text body's vertical list, the counter steps, the labels
and the contents (`fixtures/doc/`). The recorder rounds cumulative stretch and shrink
to the nearest scaled point, with ties away from zero. `lake test` typesets the same documents and compares
(`LeAnTeXTest/DocChecks.lean`, report `parity/DOC.md`): a document agrees when every page has
the same lines in the same order at the same position (left edge and baseline, to the sp) with
the same text, the same labels (their keys, texts and pages), the same counter steps and, when
the document prints a table of contents, the same contents entries (number, title, page). What
is not compared, and is counted where it applies: the text of a line with a formula (our text
of it is its source, LuaLaTeX's the glyphs of the math fonts), which is compared by its
position only; the bibliography's keys, which the recorder does not read; the steps of
counters other than the sectioning, equation, float, footnote and list counters. A private-use
character in either text (a ligature such as `ft`, LuaLaTeX's small capitals) is replaced by
what the fonts' own `liga` and `smcp` tables say it stands for; one they do not know would
match one character and be counted (none is). The test also reports page breaks.

### Page breaks at source positions

For each page after the first in the two held-out sets, `parity/doc-breaks.txt` gives the
document name, one-based page, zero-based character offset and (after `|`) text before the
probe on the first line. A further field such as `1:7` identifies an expected copy on
page 1, line 7 in the table of contents. Both recorders reject missing or extra copies.
This offset is the start of the first piece of source content on that
line. A generated heading number or theorem label can precede it. For a table it is the start
of the first cell. It identifies the content after the break, not a TeX penalty or a location
on the paper.

For reviewed local documents only, run the two commands below. The reference tool inserts
`\rule{0pt}{1sp}` at each offset in a temporary copy, then checks the location of the rule at
shipout. It requires the same recorded pages, including lines, rules and vertical lists, after
removing the marker. It does not write the fixtures in this mode.

```
PROBE_PAGE=2 bash tools/doc-reference.sh --held-out held-01 held-06 held-18
PROBE_PAGE=2 bash tools/doc-reference.sh --held-out-2
```

With the Computer Modern metric files, `lake test` inserts the same probes in LeAnTeX and
requires the same page, first line and preceding text. It checks that the probe changes no
line text, formula flag, position or dimensions. The checks include identical text on different
pages and a misplaced probe on the correct line. The probes cover all 13 breaks in the two
sets. They do not locate every line break within a paragraph.

### Matching by text

The table reports a separate measure based on line text. It does not affect the document
score. The page fixtures alone lack source positions. Thus the test knows the part of the input that a line typesets only from the
text of the line. The test matches the lines of the two outputs in the order of the input.
First, it matches the lines that have the same text (the longest common subsequence). Then,
between two such lines, it matches our lines with a formula to the other lines of LuaLaTeX, in
order. It does this only when the two numbers of lines are equal. The test puts each break in
one of three columns:

* *Confirmed by text*: a text that occurs only one time on the two pages near the break, in
  each output, matches the first lines of the next pages.
* *Matched by count*: only the number of lines between two matched lines pairs the first lines.
  The text of LuaLaTeX for a formula is the glyphs of the math fonts, and the fixture does not
  show which lines have a formula. Thus this pairing is probable, but the test does not show it.
* *Undetermined*: the match uses a text that occurs more than one time on those pages. Thus the
  result is not known.

The test does not compare the position of the line on the page. The checks of the matching use
lists of lines that the test makes and two real documents with known breaks
(`LeAnTeXTest/DocChecks.lean`).

Four sets, which must be read together (`lake test` prints each row; `lake exe leantex-test
--doc-table`, `--doc-table heldout` and `--doc-table heldout-2` print a line per document):

| Set | Documents agreeing | Lines at the same place (to the sp) | Of them with a formula (position only) | Within 1 pt | Page breaks matched by line text: confirmed / matched by count / undetermined, of all |
|---|---|---|---|---|---|
| reference and regression documents: 153 written to cover the features, the math ones included, or to hold a difference that was corrected (tuned on) | 153 / 153 | 5749 / 5749 | 439 | 5749 | 77 / 0 / 45, of 122 |
| fresh documents written blind | 10 / 10 | 398 / 398 | 74 | 398 | 8 / 1 / 1, of 10 |
| first held-out set | 18 / 20 | 466 / 469 | 195 | 467 | 3 / 0 / 0, of 3 |
| second held-out set | 10 / 10 | 400 / 400 | 170 | 400 | 5 / 3 / 2, of 10 |

The fresh documents and both held-out sets were written from a list of the supported
features, without reading the implementation. All have been used to correct the library.
These results measure known documents. They say little about a new article. The source
probes above cover even the five breaks that the text comparison cannot confirm.

These figures require Computer Modern metric files (`docs/math-boxes.md`). Without them
formulas use the KaTeX-compatible layout, which has different metrics. The test driver
reports the missing files and skips the corresponding assertions.

### What the measurements cover

The reference recorder reads the glyph after TeX's substitutions for dashes and quotes,
including in bold text. This matters in `held-01`, `held-14`, `held-15`, `blind-01`, `blind-09`
and `blind-10`. Their recorded text follows the actual glyph. The PDF page drawing streams
for all ten pages of these six documents are byte-identical with component and glyph recording.

For displayed TeX formulas, the comparison uses the first horizontal boxes containing glyphs
in the layout tree. It stops at a glyph-bearing box as LuaLaTeX's shipout recorder does.
The positions come from the rendered tree, including the shifts and glue in a nested fraction,
accent or script (`blind-10`, `blind-02`, `held-15`). The drawing remains one display list.
The probe key includes the formula source, size and dimensions. Conflicting measurements
for one key fail the comparison. These probes establish positions, not glyph identity.

`lake exe leantex-test --show-vlist NAME` prints, for each page, the first node of the text
body's vertical list (glue, box, penalty, kern or rule) where it differs from LuaLaTeX's
recorded list, with the nodes around it; `--dump-vlist NAME` every node side by side;
`--show-paragraphs NAME` every paragraph's horizontal list; `--doc-table [heldout]` a line per
document. `--probes` compares the list parameters (below).

**List parameters.** `tools/list-params.sh` records, at every probe of
`corpus/doc-probe/lists.tex` (lists of every kind nested to four levels, `quote`, `quotation`,
`verse`, `center`, `flushleft`, `flushright`, theorems of the kernel and of amsthm, `proof`,
the abstract, lists in `\small` and `\footnotesize`, the bibliography), LuaLaTeX's `\topsep`,
`\partopsep`, `\itemsep`, `\parsep`, `\parskip`, `\leftmargin`, `\rightmargin`,
`\labelwidth`, `\labelsep`, `\itemindent`, `\listparindent`, `\@totalleftmargin`,
`\linewidth`, `\parindent` and the display skips, for the class at 10, 11 and 12 points
(`fixtures/doc/probe/`). The document layer records the same values for `\leantexprobe` when
`Settings.probes` is on; all 105 probes agree except the bibliography's label width at 12
points in that document (`[99]` measured 0.38 pt narrower by LaTeX there, where a document of
its own measures it as here).

**What the regression documents hold.** The behaviour below was found by comparing vertical
lists node by node; each item names the documents of the corpus that depend on it and, after
the semicolon, the regression document written for it:

* Floats: LaTeX's output routine leaves `\penalty\interlinepenalty` (10000 right after a
  heading) and `\penalty10000` where a float was given; a here float given between paragraphs
  is followed by `\vskip-\parskip`; a float set here directly after a heading ends the state after
  the heading, so the next paragraph is indented (the paragraph after a float that moves elsewhere is
  not; the next pass knows it); a page with bottom floats has a `\maxdepth` of 0, and ends without
  the page-depth correction of `\newpage`; a float in a paragraph after a space ends as `\@Esphack`
  (`\nobreak\hskip\z@skip`, spaces after it ignored); floats waiting for a page that no text
  reached go on a page of floats at `\clearpage`, and the page after it has the whole text
  height, with a `\maxdepth` of 0 if one of them was given to the bottom of the page.
  `float-bottom`; `float-deferred`, `float-here-vertical`, `float-pagedepth`,
  `float-after-heading`, `float-types`, `float-clearpage-here`, `float-clearpage-default`,
  `float-clearpage-bottom`.
* A float after the line that makes the page too full: the page is put out first:
  `float-overfull-here`, `float-overfull-deferred`. The placement `!`: `float-force`. A float higher
  than the page: `float-too-tall`. The placement `H`: `float-exact-text`; at the top of a page with
  floats or with the rest of a footnote, and on a page that has no room for it: `float-exact-start`,
  `float-exact-break`, `float-exact-footnote`. The parameters inside floats, captions and footnotes,
  also for displays and lists in a footnote: `float-footnote-parameters`, `float-list-parskip`,
  `float-list-mixed`.
* `\clearpage` and the end of the document with the rest of a long footnote: LaTeX packs the page
  to its height, so the footnote starts lower by the depth of the last line, and the floats of the
  page stay with it: `footnote-end-rest`, `footnote-end-long`, `footnote-clearpage`,
  `footnote-end-float`, `footnote-end-float-top`, `footnote-end-float-here`. The empty box of
  `\clearpage` sets `\prevdepth` to 0: `float-clearpage-depth`.
* A footnote mark has `\scriptspace` (0.5 pt) after it: `footnote-mark-width`.
* `\newpage` directly after a heading or a list ends the state after it, so the next paragraph is
  indented: `newpage-heading`, `newpage-list`.
* A list directly after an `\item` starts on the line of the item, with both labels, and a blank line
  after an `\item` does nothing: `item-nested`.
* Vertical material made among the glue a line break removes goes with the line before (as
  LuaTeX moves a `\vadjust`), and images are sized as graphicx computes it (`\Gscale@div`, the
  LuaTeX driver's natural size in big points): `article` (its `[ht]` table); `image-scale`.
* A float, a `\label`, a `\vspace` or a `\pagebreak` after a space in a paragraph: `\nobreak` and
  empty glue follow it (`\@esphack`), so no line starts with that space: `float-paragraph-end`,
  `vspace-line-break`.
* `\pagebreak` between paragraphs is the penalty alone, after the space of a list before it:
  `pagebreak-list`. The first line of a paragraph with a run-in heading does not stay alone at the
  end of a page: `heading-run-in-break`.
* The strut of the rows of an alignment is set again by a formula of another size in an
  `\intertext`: `intertext-strut`.
* A `\label` written in vertical mode right after a heading is followed by two `\nobreak`
  penalties (`\protected@write`): `refs`; `label-heading`.
* `verbatim` as `\@verbatim`: the item's label starts the first line, `\vskip\parskip` after
  the item, `\penalty\interlinepenalty` after every line: `verbatim-mixed`; `verbatim-lines`.
* The space after an environment's own `\item\relax` (and after a numbered `\bibitem`) is
  ignored, as TeX ignores it in vertical mode: `quote` (quotation's first line),
  `bib-numbered`, `fresh-05`; `env-item-space`, `bib-space`.
* `description` labels as `\descriptionlabel` sets them (`\labelsep` of space, then bold):
  `description-long`, `fresh-03`; `description-label`.
* Lists follow LaTeX's depth rules (trivial lists outside the count of levels, `\labelwidth`
  kept at level 1, `\parindent` kept by trivial lists), `\small` and `\footnotesize` have their
  own `\@listi` and display skips, amsthm's theorems take `\topsep` alone above and below,
  `\partopsep` of levels 3 and 4 is 1 pt minus 1 pt: `abstract`, `article`; `lists-sizes`.
* A footnote made in the first paragraph after a heading keeps that paragraph's
  `\clubpenalty` of 10000: `article`; `footnote-club`.
* `p{}` cells are `\sloppy`, without indentation or `\parskip` (`\@startpbox`), and have no
  1 sp beside them; a word after a strut is hyphenated: `tabular-para`, `tabular-mixed`,
  `tabular-multi`, `hyphen-hard`; `tabular-sloppy`, `hyphen-strut`.
* amsmath's `align`, `gather` and `multline` as amsmath builds them (below): `align`,
  `align-rows`, `align-pairs`.
* Displays from a little narrower to much wider than the line, with and without a number:
  `display-wide`, `display-wide-amsmath`; `display-wide-rows` for the rows of alignments;
  `display-wide-pages` for the box that amsmath adds after an `align` or `gather` that is wider than
  the line (`\black@`), which counts for the page breaks.
* Displays directly after `\item` and at the start of `center` and `quote`: `display-starts`.
* The comparison itself reads the recorded footnote symbol, LuaTeX's numbering of glue orders
  and its rule nodes as LuaTeX writes them: `title-thanks`, `footnotes`.

**What is still different**, by cause:

| Cause | Documents | State |
|---|---|---|
| The date in the fixture is November 15, 2026. The engine fixes `\today` at January 1, 2000. The baselines coincide. | `held-13` line 3 | Fixed test date |
| The display containing `\notin` starts 30,288 sp to the right at the same baseline. | `held-13` line 15 | Warned KaTeX-compatible fallback |
| `\u{S}` uses a raised spacing breve over S. LuaLaTeX uses S and a combining breve with font anchors. The text differs at the same position. | `held-14` line 5 | Combining-mark positioning unsupported |
| In an `align` wider than the line, a cell in a right-aligned column can start 1 sp further left. | — | Not in the recorded documents |
| `split` | — | not modelled |

Differences that no recorded document shows are under *Known differences*.

Formulas are set by the TeX-rule layout when the Computer Modern metric files are installed
(`docs/math-boxes.md`), inline formulas breaking after relations and binary operations as in
TeX; a formula that layout refuses is one box of the KaTeX-compatible layout, and the document's
warnings count such formulas and give the offsets of the first three (`DocResult.mathFallbacks`;
`parity/DOC.md` lists them for the corpus).

Three other formulas use that fallback: `\cong` in `held-20`, `\%` in `blind-06`, and a formula in
`\text` in a formula in `line-ends-amsmath`. Their lines agree in position. This result does not establish identical glyphs or spacing.

### Regression coverage

* `fresh-02` checks space suppression around `\label`. `fresh-04` has a bibliography label
  wider than its nominal box. `fresh-09` begins a quotation with `\noindent`.
* `held-01`, `held-15`, `blind-03` and `blind-05` exercise empty alignment cells. `held-12`
  checks the integer arithmetic of a centred gather row.
* `held-02` checks remark style. `blind-01` checks the stretch of theorem headings and
  amsmath's `\colon`. `held-06` and `blind-09` exercise text inside math in a theorem.
* `held-04` and `held-17` check title footnotes, symbolic marks and the final box depth.
  `held-18` checks vertical adjustments after a display. `held-20` checks extra depth in
  paragraph cells. `held-14` checks the break after a dash made from explicit hyphens.
  A literal Unicode dash has no such discretionary break.

## amsmath's alignments

`align`, `flalign`, `alignat`, `gather`, `multline` and their starred forms are displays whose rows
are boxes of their own: `\predisplaypenalty` and `\abovedisplayskip` (never the short skip), then
`\vskip-\jot` (for `multline` a penalty of 10000), each row with the interline glue of
`\baselineskip` plus `\jot` (`\lineskip` plus `\jot` when the rows come too close), at least a
strut high and deep, `\penalty10000` and the space of `\\[dim]` after it, then
`\postdisplaypenalty` and `\belowdisplayskip`. `align` sets its columns in pairs, right then
left aligned, the left cell after `{}` so that a relation keeps its space; the space left over
goes equally to the margins and the gaps between pairs. When it is less than amsmath's smallest
gap, the numbers and the columns move as `\measure@` moves them. `flalign` gives the space to the
gaps only, and `alignat` adds none. `\intertext` sets a paragraph between two rows, and the columns
stay aligned. `eqnarray` is LaTeX's: three columns with `\arraycolsep` on both sides of the relation.
`gather` centres each row; `multline`
sets its first row flush left and its last flush right, `\multlinegap` from the margins.
Every row of a numbered environment steps `equation` unless it has `\notag` or `\nonumber`
(`multline` numbers its last row). When a number has no room beside its row, it goes on a line of
its own below the row, as amsmath's `\place@tag` puts it. A row that is wider than the line gives
the warning `overfull display by N sp`. A row's `\label` records its number; the number goes flush
right; a row's `\tag{x}` (`\tag*{x}`) is its number instead, set as `(x)` (`x`), and in an
`equation` amsmath's step of the counter is taken back. The cells are laid out by the math
layout. Not modelled: `split`.

## Bounds and untrusted input

Source is untrusted. The text layer's caps apply (source length, tokens, expansions, nesting);
the page builder takes at most `PageParams.maxSteps` steps (each float on a page counts the items of
that page again, so thousands of floats among thousands of items can reach the limit, which is an
error); at most eight passes run; verbatim text is taken out of the source before it is read; image
paths must be relative without `..`, images are asked from the caller (`Settings.images`), at most `Settings.maxImage` bytes, PNG or
SVG with a size, and an SVG is drawn as an image (its scripts do not run in the document). A
formula is parsed under the math parser's caps (`docs/text.md`, *Bounds*). The tests run 978
mutated documents (six from each of the 163 reference and fresh documents), each ending in pages or
an error, and run the command-line programs on hostile sources under a CPU-time limit, each
held to its exit status and to ceilings on its peak memory and CPU time, measured after the run
(`lake exe leantex-test --bounds`).

These are budgets on particular operations (tokens, expansions, nesting, page-builder steps,
passes, the source's length) and ceilings measured on those hostile sources; no limit is set
on memory, and they do not show that every stage costs time in proportion to the source. Some
work grows faster: an alignment's rows are measured against its widest row, so its cost is the
number of rows times the number of columns. Where the output is large the constants are large
too: a page costs about a millisecond and some tens of kilobytes whatever is on it, so a source
of 60,000 one-word pages (660 kB) takes more than a minute and more than a gigabyte before
`leantex-render` refuses to write more than 512 MiB. A caller that typesets sources from
strangers sets its own hard limits on time and memory around the call.

## Proved and tested

Proved (`LeAnTeX.Doc.Proofs`, axioms `propext`, `Classical.choice`, `Quot.sound` only):

* `buildPages_boxes`: when the page builder returns pages, the sizes (width, height, depth) of
  the boxes on them, in order, are the sizes of the vertical list's boxes in order, so the
  number of boxes and their sizes in order are kept (boxes of equal size are not told apart, so
  the theorem does not say which box is which; the boxes of floats and footnotes have their own
  theorems).
* `buildPages_inserts`: the same for the boxes of the footnotes (of every insertion class), also
  when a footnote is split over pages.
* `buildPages_floats`: each float of the vertical list is on the pages, one time.
* The builder makes these three comparisons (`missing`) before it returns and gives an error
  otherwise, so the theorems hold by construction; they say nothing about where the pages are cut.
  That the error does not occur is tested, not proved.
* `Counters.add_value`, `Counters.set_value`, `Counters.newCounter_value`: adding to and
  setting a defined counter give the value asked for, and a new counter is zero.
* `lookupRef_some`, `lookupRef_none`: a reference that resolves gives the text (or page) the
  table of labels holds for its key, and one that does not has no entry there.
* `safeImagePath_relative`, `safeImagePath_noParent`: a path that passes the check
  (`safeImagePath`, which the front end applies before it asks the caller for an image) does
  not start with `/` and has no `..` segment.
* `romanLower_nonpos`: `\roman` of a number that is not positive prints nothing.
* `fnsymbol_format?_eq_none`: `\fnsymbol` has no symbol for a number below 0 or above 9 (the
  document prints `?` and has a warning).

Tested only: everything else, against LuaLaTeX as above. Errors, warnings, the stability of the
references and colors have checks of their own (`LeAnTeXTest/DocRules.lean`).

That no content is lost has a test of its own (`LeAnTeXTest/LossChecks.lean`): 300 random documents
of paragraphs, footnotes of every length, floats of every placement and size, page commands, lists,
displays, tables and headings, on pages and as one continuous page. Every marked word of the source
is on the pages one time, or a warning has it. `lake exe leantex-test --loss COUNT SEED` runs others.

## What a full LaTeX has that this does not

The single commands of LaTeX that are missing in text are listed in `docs/text.md`, *Not
implemented*.

| Missing | How far away |
|---|---|
| Other classes (`report`, `book`, `letter`), `titlepage`, two-sided layout, `twocolumn` | Medium: the class table and the output routine's two-column and two-sided cases. |
| Packages (`geometry`, `tikz`, `booktabs`, `enumitem`, `natbib`, …), the links of `hyperref`, the color series and color boxes of `xcolor` | Each its own work; `geometry` and `booktabs` are small, links in SVG and HTML medium, `tikz` very large. |
| TeX's programming layer (`\let`, `\edef`, `\expandafter`, conditionals, registers, `\catcode`, delimited parameters, `\csname`) | Large: a TeX macro processor; the front end expands LaTeX's user commands only. |
| BibTeX and biblatex, `natbib` citation styles | Large (BibTeX's style language); `thebibliography` and `\cite` are here. |
| Indexes, glossaries | Medium (sorting and pages, no external program). |
| Graphics beyond PNG and SVG files: EPS, PDF, `\rotatebox`, `\scalebox`, `picture`, `tikz` | PDF and EPS need their own readers (large); rotations and scaling are small. |
| Mathematics: the constructs the TeX-rule layout refuses (`docs/math-boxes.md`); `split` | Small to medium each. |
| Marginal notes, `minipage`, `\parbox`, `\raisebox`, `\fbox`, `tabular*`, `longtable`, `\cline`, `array` package preambles | Small to medium each. |
| Running heads (`headings`, `myheadings`, `fancyhdr`), `\markboth` | Small for the class's own styles. |
| PDF output | Not in this layer; the SVG and HTML back ends draw the pages. |
| Fonts beyond New Computer Modern and Latin Modern, OpenType features other than `liga`, `kern`, `smcp` | See `docs/text.md`. |

### Known differences

In these cases LeAnTeX sets a document that LaTeX sets too, but the lines or the page breaks can
differ. In every such document that was tried, all the text is on the pages.

* **A split footnote and a float.** When a float is given on a page that already has a part of a
  footnote, and the rest of that footnote waits for the next page, LaTeX can print the rest above the
  beginning. LeAnTeX keeps the order of the text.
* **Very long footnotes, then floats.** When floats follow very long footnotes, the footnotes and
  the text can be divided over the pages in another way.
* **`\paragraph` and `\subparagraph`.** The title stands on a line of its own when a blank line or
  vertical space follows it, and when an `[H]` float follows it directly. LaTeX puts the title on the
  first line of the next paragraph, after the float.
* **`\vspace*`** is the same as `\vspace`. At the top of a page the space vanishes; in LaTeX it stays.
* **A long footnote in the title of a numbered section** is indented from its second line on, as the
  title is. In LaTeX it is not indented.
* **A footnote that ends with a list** starts a few points too high.
* **A word directly after a `\label`, a float or a footnote**, without a space between them, can be
  hyphenated where LuaLaTeX does not hyphenate it, or the reverse.
* **`[H]` in a table cell or in a box**: the float comes after the line that holds the table or the
  box. In LaTeX it stands in the cell; in an `\mbox` it is an error.
* **An `[H]` float higher than the page as the first thing in a document** is on page 1. LaTeX leaves
  page 1 empty.
* **`\noindent` directly before a list, a float, `\vspace` or `\pagebreak`**: LaTeX makes an empty
  paragraph there, and LeAnTeX does not. The text after it can be some points higher or lower, and
  `\pagebreak` breaks the page before the next line, not after it.
