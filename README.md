# LeAnTeX

LeAnTeX sets formulas, paragraphs and whole `article` documents in pure Lean 4.
It can lay out math as [KaTeX](https://katex.org) does or use TeX's own rules. The library
uses only `Init` and `Std`. You can get accessible math without loading any font files.

```lean
import LeAnTeX

#eval LeAnTeX.Backend.mathML "12^3"
```

With the package in your Lean 4.36.0 project, this gives a power with one number (`12`)
as its base, exponent `3` and the original TeX as an annotation. This example uses the math
parser. A full document needs more inputs, including font metrics. See the
[quick start](#quick-start) and [back ends](docs/back-ends.md) for setup and limits.

This is version 0.1.1.

**Manual:** <https://eric-vergo.github.io/LeAnTeX/> (getting started, a guide to each part,
the agreement figures, what is proved, and the API reference).

What is in the library:

- **Math parser** (`LeAnTeX.parse`): KaTeX 0.19.1's lexer, macro expander and parser, with its
  whole function list, its error messages and its strict-mode warnings.
- **KaTeX-compatible layout** (`LeAnTeX.layout`): KaTeX's box tree, then a neutral display list
  of positioned glyphs, rules and paths that back ends draw.
- **TeX-rule math layout** (`LeAnTeX.TeXMath`): *The TeXbook*'s Appendix G with the Computer
  Modern metric files of a TeX installation, for formulas inside text and documents.
- **Text layer** (`LeAnTeX.Text`): Liang hyphenation, Knuth–Plass line breaking and a LaTeX
  front end for paragraphs.
- **Document layer** (`LeAnTeX.Doc`): the `article` class to pages, with TeX's page builder and
  LaTeX's output routine, floats, footnotes, sectioning, references, lists, theorems, tables and
  bibliographies.
- **OpenType reader** (`LeAnTeX.OpenType`): metrics, character maps, CFF and TrueType outlines,
  ligatures, kerning and the `MATH` table, written to take untrusted files.
- **Back ends** (`LeAnTeX.Backend`): self-contained SVG, HTML with real text, and MathML, drawn
  with the New Computer Modern fonts in `fonts/`.

LeAnTeX bounds the work a source can cause and returns an error past a bound. The bounds budget
particular operations; they do not bound the cost of every stage, so a program that takes
sources from strangers should still run it under its own time and memory limits (the manual's
*Untrusted Input* chapter).

## Quick start

Add the package to a Lake project. In `lakefile.lean`:

```lean
require leantex from git "https://github.com/eric-vergo/LeAnTeX.git" @ "main"
```

or in `lakefile.toml`:

```toml
[[require]]
name = "leantex"
git = "https://github.com/eric-vergo/LeAnTeX.git"
rev = "main"
```

The project must use the toolchain in LeAnTeX's `lean-toolchain` (Lean 4.36.0). `lake new` writes
the version of your default Lean into a new project, which can be another one. Name the version when
you make the project, here `myproject`
([how to install Lean](https://lean-lang.org/install/)):

```
lake +leanprover/lean4:v4.36.0 new myproject
```

In a project that you have, the file `lean-toolchain` must hold this line:

```
leanprover/lean4:v4.36.0
```

Then:

```lean
import LeAnTeX

#eval match (LeAnTeX.parse "\\frac{a}{b}^2").result with
  | .ok tree => toString (LeAnTeX.nodesToJson tree).compress
  | .error e => e.message

#eval match (LeAnTeX.layout "\\frac{a}{b}^2").result with
  | .ok box => s!"{(LeAnTeX.DisplayList.ofBox box).items.size} items"
  | .error _ => "not laid out"
```

`LeAnTeX.parse` takes `LeAnTeX.Settings` (display mode, user macros, `strict`, `trust`,
`throwOnError`, `maxSize`, …) with KaTeX's defaults, and LeAnTeX's own settings
(`refuseUntrusted` makes a link, class, id, style or image command an error, after macro
expansion; `genfracDelimiters`, on by default, keeps the delimiters of `\genfrac{|}{|}…`, which
KaTeX drops), and returns the parse tree or the error, plus the strict-mode warnings KaTeX would
print. `LeAnTeX.layout` parses and lays the formula
out into KaTeX's box tree (`docs/layout.md`); `DisplayList.ofBox` turns that into positioned
glyphs, rules and paths for a drawing back end (`docs/display-list.md`).

To write a picture, load the fonts and call `LeAnTeX.Backend.render`:

```lean
open LeAnTeX.Backend in
def main : IO Unit := do
  let (fonts, missing) ← Fonts.load ".lake/packages/leantex/fonts/newcomputermodern"
  unless missing.isEmpty do throw (IO.userError s!"fonts missing: {missing}")
  match render fonts "e^{i\\pi} + 1 = 0" { math := true } with
  | .ok svg => IO.FS.writeFile "euler.svg" svg
  | .error (pos, msg) => IO.eprintln s!"at {pos}: {msg}"
```

Lake does not copy the fonts into a dependent project; a program reads them from the
dependency's folder, as above, or from its own copy. Or it has them built in:

```lean
import LeAnTeX
import LeAnTeXFonts

open LeAnTeX in
#eval do
  let .ok fonts := Fonts.builtin.get | return
  let .ok label := typesetLabel fonts "$a^2+b^2=c^2$" | return
  IO.println s!"{repr label.box} {label.pieces.map Label.Piece.name}"
```

To run a file with this import by `lake env lean`, first run `lake build LeAnTeXFonts`: `lake env
lean` builds nothing. A module of a Lake project needs no such step.

`import LeAnTeXFonts` puts the six default font files of New Computer Modern into the program
(7 MB), so `typesetLabel` reads no file: it is a function of the text, the style and the fonts.
The bytes are checked against the SHA-256 of `fonts/MANIFEST.tsv` when the fonts are built and
again when the program first reads them. `typesetLabel` gives the box of the label in scaled
points and its display list; `Label.pieces` gives each glyph and group with a stable name
(`a^2`, `2#2`, `#lhs` for a name from `\htmlId`), its box and its outline. A program that is
given to other people with the fonts in it must show `LeAnTeX.Fonts.notice`
([the license on one page](docs/font-licence-summary.md)). The design, the measurements and
the limits are in [docs/design/pure-fonts-and-parts.md](docs/design/pure-fonts-and-parts.md).

## Drawing with your own renderer

A program that draws by itself has two ways. `Label.pieces` gives every glyph, rule and path of a
label as an outline in scaled points (65536 to a TeX point), with `y` down. It needs no knowledge of
the fonts. Or the program goes through a display list and asks `FontSet.drawn` for each glyph:

```lean
import LeAnTeX

open LeAnTeX LeAnTeX.Backend

/-- The outlines of a display list whose em is `em` sp: the font size, the units per em, the placement
of the outline, its origin in sp (`y` down) and the outline. -/
def outlines (fs : FontSet) (dl : DisplayList) (em : Int) :
    Array (Int × Nat × FontSet.Placement × (Int × Int) × Path Int) := Id.run do
  let mut out := #[]
  for (line, lx, ly) in linePlacement dl em do
    for i in [line.start:line.stop] do
      let some (.glyph face c x y size ..) := dl.items[i]? | continue
      for (r, place) in fs.drawn face c do
        let some f := fs.fonts[r.font]? | continue
        let .ok p := f.outline r.glyph | continue
        out := out.push
          (spOf em size, f.unitsPerEm, place, (lx + spOf em x, ly + spOf em y), p)
  return out
```

These are the public names, all in `LeAnTeX.Backend`, and their units:

- `linePlacement dl em`: the lines of the list, each with its origin in sp.
- `spOf em x`: a length of the list in sp. The display list has its lengths in em.
- `FontSet.drawn face c`: the glyphs that draw the character, each a `GlyphRef` (the name of the font
  in `FontSet.fonts` and the glyph index) with its `FontSet.Placement`. There can be more than one:
  dots are three periods. The array is empty if no font has the character. Then draw
  `notdefPath`, the missing-glyph box (SVG path data for 1000 units to the em, `y` down);
  `missingGlyphs` gives the warnings.
- `FontSet.Placement`: `xScale` and `yScale` in millionths, `dx` (right) and `dy` (up) in 1/65536 of
  a font unit. First scale the outline about its origin, then shift it. The placement is not the
  identity for most symbols, so a renderer that takes the glyph alone (`FontSet.resolve`) draws them
  in the wrong place and size.
- `OpenType.Font.outline`: the outline in 1/65536 of a font unit, `y` up. A point `(x, y)` goes to
  `x * xScale / 10⁶ + dx` and `y * yScale / 10⁶ + dy`, and that times
  `size / (65536 * unitsPerEm)` is its distance from the origin in sp.

Besides this, an item can be slanted (`Face.slant`, thousandths of the height) or a shadow, and
`DisplayList.mirrored` has the ranges of items that are drawn reflected. Rules and paths have their
rectangles in em (`docs/display-list.md`).

## Command-line programs

The repository builds five executables (four live in `LeAnTeXTest/`, `leantex-embed` is
`LeAnTeXEmbed.lean`; none is part of the library):

| Program | What it does |
|---|---|
| `lake exe leantex-render [--html] [--math] [--fonts DIR] [--font-url URL] FILE OUT` | Typesets a LaTeX fragment (or, with `--math`, one display formula) and writes it as SVG, or HTML with `--html`; without `--font-url` the fonts the HTML page uses are copied with their license files into `fonts/` beside it. |
| `lake exe leantex-render --document [--external-css] [--fonts DIR] [--font-url URL] [--tfm DIR]… FILE OUTDIR` | Typesets a whole `article` document and writes `page-N.svg` for each page, `document.svg`, `document.html` and `web.html`; without `--font-url` the fonts the pages use are copied with their license files into `OUTDIR/fonts/`, so the folder can be moved or served from any path. Page files that the record of an earlier, longer export (`.leantex-pages`) lists are removed; another `page-N.svg` stays, with a warning; what a failed or stopped export leaves is in `docs/back-ends.md` (*Documents*). Formulas use the TeX-rule layout when the Computer Modern metric files are found under the `--tfm` directories (default: those of `/usr/local/texlive/*` and of `/usr/share/texlive`, where Debian and Ubuntu put TeX Live). |
| `lake exe leantex-typeset [--test-fonts] FILE` | Typesets a LaTeX file with the text layer and prints its display list as text. |
| `lake exe leantex-display [--line-width W] CORPUS…` | Lays out every formula of the corpora and prints the display lists as JSON lines, for the browser comparison in `tools/check-display.mjs`. |
| `lake exe leantex-embed MANIFEST FONT-DIR OUT-DIR` | Compares each font file with the manifest and writes it as Base64 text for the library `LeAnTeXFonts`; the build runs it. It writes nothing and fails if a file is different from its manifest row or is not listed. |
| `lake exe leantex-test` (`lake test`) | The test driver; see below. |

The fonts default to `fonts/newcomputermodern`, so run the programs from the repository root or
pass `--fonts` with another folder that uses the same file names. For HTML copies, the renderer
checks the font bytes against the built-in manifest. It supplies the license texts for matching
sets. A changed set needs all three notice files for a local copy (see *Documents* in
`docs/back-ends.md`). Check the rights before sharing it. Use `--font-url` to manage those files
yourself. Exit status 1 indicates a typesetting or export error. Status 2 means bad usage or
missing fonts.

## Status

All figures are for the committed corpora and fixtures, against recorded answers of KaTeX
0.19.1, LuaLaTeX (TeX Live 2025) and fontTools; *The figures, and how to reproduce them* below
says what each one shows, what it does not, and which command prints it. `STATUS.md` has the
detail and what comes next.

| Part | State |
|---|---|
| Parser | 11,885 of 11,885 representable cases give KaTeX's tree or KaTeX's error, with its warnings (11,886 recorded; one holds a lone surrogate, which a Lean string cannot) ([report](parity/REPORT.md)) |
| KaTeX-compatible layout | 10,855 formulas get KaTeX's box tree within the tolerances of `docs/layout.md`; the other 1,030 are rejected by both ([report](parity/LAYOUT.md)) |
| Display list | done; compared with KaTeX in a browser by a tool outside `lake test` ([definition](docs/display-list.md)) |
| OpenType reader | every glyph of fifteen Latin Modern fonts as fontTools reads it; TeX's 80 recorded boxes reproduced; fuzzed ([reader](docs/opentype.md)) |
| Text layer | 174 of 174 paragraphs and 1,691 of 1,691 words (2,686 hyphenation points) as LuaLaTeX sets them ([text mode](docs/text.md), [reference](docs/text-reference.md)) |
| TeX-rule math layout | all 13,338 formula boxes it builds are TeX's to the sp with TeX's characters and rules at TeX's places, and so are the 2,200 it builds from formulas of other projects; the outlines drawn are New Computer Modern's, and a few symbols have another shape (*Known limits*); the 444 boxes of formulas it refuses fall back to the KaTeX-compatible layout ([formula boxes](docs/math-boxes.md), [report](parity/MATHBOX.md)) |
| Documents | 153 of 153 reference documents and 10 of 10 fresh ones agree line by line. The two sets written blind now serve as regression tests. The first matches on 18 of 20 documents, the second on 10 of 10. All 13 page breaks match at the probed source positions. Formula lines are checked by position alone ([documents](docs/documents.md), [report](parity/DOC.md)) |
| Back ends | SVG, HTML and MathML ([back ends](docs/back-ends.md)); the escaping function is proved to leave no `<`, `>`, `"` or `'`, to write `&` only at the start of one of its five entities, and to decode back to its input, less the characters XML cannot carry; that every writer passes all text through it is tested, not proved |
| Fonts | the GUST-licensed files of New Computer Modern 8.1.1, unmodified, with a manifest `lake test` checks ([fonts](fonts/README.md)); also as values of a program (`LeAnTeXFonts`), checked against the manifest when they are built |
| Labels and pieces | `typesetLabel`: a label's box in sp and its display list, without effects; `Label.pieces`: glyphs and groups with stable ids, boxes and outlines ([design](docs/design/pure-fonts-and-parts.md)); tested, not proved |

## Known limits

- **Agreement is tested, not proved**, and only on the committed corpora. The table below says what
  each comparison covers.
- **Drawn glyphs.** `lake test` checks that each character which a math command can ask for has a
  glyph that shows its symbol, or a warning; and that the pieces of radicals, delimiters and arrows
  join and stay in their box. It does not compare outlines with KaTeX's or TeX's. The shapes are
  New Computer Modern's: the bar of `\hbar`, the slash of `\oslash`, the weight of `\diagup` and
  `\diagdown`, the forms of `\Re` and `\Im`, and the digits in `\mathfrak` (TeX's are old-style
  figures) are visibly different. A left quote in a formula is a grave accent in the TeX-rule
  layout, as LuaLaTeX with `fontspec` draws it, and a quote in the KaTeX-compatible layout.
- **`\mathscr`** is set by the KaTeX-compatible layout, with a warning when the TeX-rule layout is on.
  Its letters are the round-hand script of New Computer Modern, not the font of the package
  `mathrsfs`. `\mathcal` has the calligraphic letters.
- **Lines with a formula** are compared with LuaLaTeX by position only.
- **Refused formulas.** The TeX-rule layout does not build `\notin`, `\cong`, `\models`, `\ddots`,
  `\vdots`, `\overbrace`, extensible arrows, `\boldsymbol`, `aligned`, arrays with rules, a formula
  in `\text` in a formula, and others that `docs/math-boxes.md` lists. The KaTeX-compatible layout
  sets them, with KaTeX's dimensions and a warning. `split` is not modelled.
- **Colors in formulas** change no box. In LaTeX, `\textcolor{red}{…}` is a group, so
  `a\textcolor{red}{+}b` has no space around the `+`. LeAnTeX keeps the space, as KaTeX does. The
  spaces in a colored part can also shrink in a display that is about as wide as the line; in LaTeX
  they cannot, so there the number can go below the formula. `\color` at the start of an equation does
  not color its number.
- **Greek capitals** in `\mathbf` and similar alphabets are drawn; LuaLaTeX with `fontspec` prints
  nothing there.
- **Documents**: the class `article` in one column. `\url` and `\href` make no link, text has no
  `\colorbox`, `\definecolor` is global, and a color in a formula is a name or `#rrggbb`.
  `docs/text.md` and `docs/documents.md` list the missing commands. The text of a footnote in a
  float or in another footnote is not on the pages, as in LaTeX, but a warning has it.
- **Floats and page breaks** agree with LuaLaTeX in every reference document, also with many waiting
  floats and with alignments wider than the line. This is tested, not proved. In other documents the
  lines or the page breaks can differ, for example with a long footnote and a float on the same page,
  with a blank line after `\paragraph{…}`, and with `\vspace*` at the top of a page, which has no
  effect. `docs/documents.md` has the list (*Known differences*).
- **Warnings**: an overfull line is reported for any excess; LaTeX is silent up to 0.1 pt.
- **Cost**: the limits on the input do not bound the time or the memory of every stage. With
  `maxNesting := none`, a very deep formula can be drawn incompletely without a message.

## Tests

```
lake build --wfail
lake test
```

`lake test` parses every formula of the corpora in `corpus/` and compares the result with
KaTeX's answer recorded in `fixtures/`: the parse tree (as JSON, with source positions), or the
error (class, message, position, length), and the warnings. It then lays every formula out and
compares the box tree with KaTeX's, recorded in `fixtures/layout/` (`docs/layout.md` gives the
tolerances), checks the display list's invariants on every formula and its features on chosen
ones. It fails if a case that matched in `parity/baseline.tsv` or `parity/layout-baseline.tsv`
no longer does, or a display-list check fails. `lake exe leantex-test --update` rewrites the
baselines and the reports from the corpora it finds (to be run in a checkout that has the
committed corpora only); `--show PREFIX` and `--show-layout PREFIX` print the mismatched cases
whose id starts with `PREFIX`; `--bench` and `--bench-matrix` time the stages.

It also checks the text-mode fixtures (`fixtures/text/`, LuaLaTeX's line breaks, hyphenation
points and boxes) against their corpora and the font reader against fontTools and TeX
(`docs/opentype.md`); `lake exe leantex-test --text` runs those checks alone, with the text
layer's: hyphenation, line breaking and the front end against TeX, the typesetting goldens
(`fixtures/typeset/`, `--update-typeset` rewrites them), the front-end checks and fuzzing.
Then the documents against LuaLaTeX's recorded pages (`docs/documents.md`), the formula boxes
against LuaLaTeX's (`docs/math-boxes.md`; `--update-doc` rewrites `parity/DOC.md`,
`parity/MATHBOX.md` and their baselines), and the bounded-work checks, which run the
command-line programs on hostile sources under a CPU-time limit and hold their exit status, peak
memory and CPU time to the case's (`--bounds`). Every corpus and fixture file the comparisons
read is listed in `parity/required.txt`, which no `--update` option writes: a listed file that
is missing, or a file of those folders that is not listed, fails `lake test`.
`lake exe leantex-typeset FILE` typesets a LaTeX file and prints its display list;
`lake exe leantex-render FILE OUT` writes it as SVG or HTML (`docs/back-ends.md`), and the back
ends' checks compare `examples/` byte for byte (`--update-examples` rewrites them).

It checks the built-in fonts (`LeAnTeXFonts`) against the font files and the manifest, runs
`leantex-embed` on wrong font folders, and typesets 2,674 labels (the formulas of four corpora
and some texts) with the fonts from files and with the built-in fonts: the boxes, the display
lists, the SVG pictures and the pieces agree. 2,329 of the 2,674 are set; the others are errors
with both. The invariants of the pieces hold for
each label that is set and for 400 generated formulas (`LeAnTeXTest/PureChecks.lean`).
It checks what a program that depends on LeAnTeX gets (`LeAnTeXTest/ConsumerChecks.lean`;
`lake exe leantex-test --consumer` runs these alone): with `refuseUntrusted`, and in every label,
a command that writes a link, a class, an id, a style or an image into the output is an error by
every route (written out, a macro of the settings, `\def`, `\newcommand`, `\let`, a group, an
argument, text in a formula); the shared library of `LeAnTeXFonts` holds every module of the
library; `licenseTexts` holds the license files as they are; and every Lean block of this README
elaborates against the built library, its `#eval` commands run.
It also checks the build itself: on a copy of a built tree it makes seven changes to the font
files and the manifest (a changed byte or hash, an added or removed font, a row two times) and
checks that each build of the font target fails. `tools/font-tamper-check.sh SCRATCH` makes the
same changes and builds the whole library `LeAnTeXFonts` each time.

The corpora: KaTeX's own parser and error tests (`katex-spec`), its screenshot cases, the examples
of its support table, a few formulas per KaTeX name (`katex-names`), the formulas of Mathlib's doc
comments and of a Verso blueprint site.

## The figures, and how to reproduce them

Each figure of this table is printed by the command beside it from the committed corpora and
fixtures, and the manual's build compares all rows but the last with that output. The speed
figures and the comparisons with a browser and with LuaLaTeX's rendering, here and in `STATUS.md`
and `docs/`, are those of their last run. The fixtures are the reference programs' answers as
recorded (KaTeX 0.19.1, LuaLaTeX of TeX Live 2025, fontTools); the tests compare with the
recordings and run none of those programs. A comparison "to the sp" compares integers
for equality.

| Figure | Printed by | What it shows | What it does not show |
|---|---|---|---|
| Parser: 11,885 of the 11,885 representable cases (11,886 recorded). Layout: 10,855 laid out as KaTeX does, the other 1,030 rejected by both | `lake test` (its first lines); `parity/REPORT.md`, `parity/LAYOUT.md` | the parse tree or the error (class, raw and full message, position, length), with the warnings, of an accepted and of a rejected formula; the box tree with its kinds, texts and classes exact and its numbers within three tolerances: 1e-4 em for unrounded numbers, one unit of KaTeX's four-decimal rounding (1e-4 em) for CSS lengths, one SVG unit (1/1000 em) for SVG data (`docs/layout.md`); for a formula both reject, KaTeX's error (class and message) and warnings. All equal KaTeX's recorded ones for every representable case of the committed corpora | anything about formulas outside the corpora, or about the recorded case with a lone surrogate, which is left out. A local corpus that `.gitignore` names (`corpus/NAME.jsonl`) is counted too, so a checkout with one prints larger totals (`LEANTEX_COMMITTED_CORPORA=1 lake test` leaves it out; the manual runs the driver that way); any other corpus file that `parity/required.txt` does not list fails `lake test` |
| Text: 174 of 174 paragraphs, 1,691 of 1,691 words (2,686 hyphenation points), 80 boxes | `lake exe leantex-test --text` | LuaLaTeX's recorded horizontal lists, breaks, demerits, glue settings, hyphenation points and boxes, with every length equal to the sp and glue ratios as LuaTeX rounds them | with Latin Modern only where TeX Live's fonts are installed (else those rows are skipped with a note; the New Computer Modern rows always run). |
| Formula boxes: 13,342 of 13,782 the same to the sp: 13,338 of the 13,338 the TeX-rule layout builds and 4 of the 444 it refuses | `lake test`, `lake exe leantex-test --math-boxes`; `parity/MATHBOX.md` | width, height and depth equal LuaLaTeX's for 2,297 formulas in two styles at three sizes. The characters and rules of the 13,338 boxes are at TeX's places, and the whole node list, in every field the recorder writes, is TeX's for 9,942 (`docs/math-boxes.md`) | needs the Computer Modern metric files of a TeX installation (skipped with a note without them). The boxes of formulas the layout refuses are set by the KaTeX-compatible layout and are not TeX's but for 4. The formulas were chosen and generated here and the layout was developed against them; of 1,113 formulas from other projects it builds 2,200 of 2,226 boxes, all TeX's |
| Documents developed with: 153 of 153 reference and regression documents (5,749 of 5,749 lines, 439 of them with a formula and compared by position only), 10 of 10 fresh documents (398 of 398 lines, 74 by position only) | `lake test`, `lake exe leantex-test --doc-table`; `parity/DOC.md` | every line of every page at LuaLaTeX's position to the sp, with its text but for a line with a formula (our text of it is its source, LuaLaTeX's the math fonts' glyphs), a private-use character of either text read through the fonts' own ligature and small-capital tables; the labels (keys, texts, pages; the bibliography's keys are not recorded); the contents (numbers, titles, pages) of a document that prints them; the counter steps of the sectioning, equation, float, footnote and list counters | how the layer does on documents it was not tuned on: these were written for it or it was corrected against them. The text of the lines with a formula. Formula layout needs the Computer Modern metric files for these results |
| First held-out set: 18 of 20 documents, 466 of 469 lines (195 by position only) | `lake test`, `lake exe leantex-test --doc-table heldout` | the same comparison on twenty documents written without reading the library | an independent test of new articles. The library was corrected against this set. Two lines use the KaTeX-compatible fallback. A fixed date, the display with `\notin` and a text accent differ from LuaLaTeX |
| Second held-out set: 10 of 10 documents, 400 of 400 lines (170 by position only), page breaks matched by line text in input order: 5 of 10 confirmed by text, 3 matched by count, 2 undetermined | `lake test`, `lake exe leantex-test --doc-table heldout-2` | the same comparison on ten articles written blind and used to correct the library. Separate source probes verify each page break, including those marked undetermined in the text comparison | general accuracy for new articles or identical math glyphs. One line uses the KaTeX-compatible fallback |
| Display list against a browser; rendering against LuaLaTeX's (`STATUS.md`, `docs/display-list.md`, `docs/back-ends.md`) | `tools/check-display.mjs`, `tools/tex-render-compare.sh`, `tools/doc-render-compare.sh` | what those documents say | reproducible from the commit alone: they need KaTeX's built distribution and Chromium, or LuaLaTeX and macOS, and are not part of `lake test`; their figures are those of the last run |

The theorems (`docs/text.md`, `docs/documents.md`, `docs/back-ends.md`, `docs/math-boxes.md`,
each under *Proved and tested*) are stated about the functions the library calls;
`lake build LeAnTeXTest.TextAxioms LeAnTeXTest.DocAxioms LeAnTeXTest.BackendAxioms
LeAnTeXTest.TeXMathAxioms` prints the axioms of each (`propext`, `Classical.choice`,
`Quot.sound` and no other).

Without a TeX installation `lake test` still passes: the comparisons that need its metric files
or Latin Modern are skipped, each with a note (`LEANTEX_TFM_DIRS=/nonexistent
LEANTEX_FONT_DIRS=/nonexistent lake test` shows it on a machine that has one).

## Regenerating

The tables and fixtures come from KaTeX itself; Node 22 or later is needed
for them. The scripts in Python that read or build fonts need fontTools, as said below.

```
# tables (LeAnTeX/Data/*.lean, parity/names.tsv), from a checkout of KaTeX's source at v0.19.1
node --experimental-strip-types --no-warnings --import ./tools/ts-register.mjs \
     tools/gen-tables.mjs KATEX_SOURCE
# corpora from KaTeX's tests and docs
node --experimental-strip-types --no-warnings --import ./tools/ts-register.mjs \
     tools/harvest-katex.mjs KATEX_SOURCE
python3 -I tools/names-corpus.py
# KaTeX's answers, from the built katex.min.js of the same version
node tools/record.mjs path/to/katex.min.js
node tools/record.mjs --layout path/to/katex.min.js
# layout tables, and the fonts' advances (headless Chromium through Playwright)
node --experimental-strip-types --no-warnings --import ./tools/ts-register.mjs \
     tools/gen-layout-tables.mjs KATEX_SOURCE
PLAYWRIGHT_MODULE=path/to/playwright node tools/gen-advances.mjs KATEX_DIST
```

`KATEX_SOURCE` defaults to `$KATEX_SOURCE`, else `.cache/katex-0.19.1` (ignored by git);
`KATEX_DIST` is a directory with KaTeX's built `katex.min.js`, `katex.min.css` and `fonts/`.
`tools/check-display.mjs` compares display lists with a browser's rendering of KaTeX
(`docs/display-list.md`).

The text-mode corpora and TeX's answers (LuaLaTeX from TeX Live, with the Latin Modern
OpenType fonts), and fontTools' reading of the fonts:

```
python3 -I tools/text-corpus.py
bash tools/tex-reference.sh
python3 -I tools/test-fonts.py && python3 -I tools/font-reference.py --test-fonts
python3 -I tools/font-reference.py
```

`text-corpus.py` samples the word list `/usr/share/dict/web2` of macOS. If that file is missing or
has other lines, as the files of that name on the BSD systems and in Debian have, the script writes
nothing and names the address of the right file, whose path it takes as an argument. `test-fonts.py`,
`font-reference.py` and `gen-ink.py` need the Python package fontTools (`pip install fonttools`, in
a virtual environment where the system's Python refuses it). The readings in `fixtures/font/`
are those of fontTools 4.46.0; each file there names the version that wrote it, so another version
changes that field.

`tools/extract-mathlib.py` and `tools/extract-blueprint.py` build the Mathlib and blueprint
corpora from a Mathlib checkout and a built blueprint site.

## Manual

`manual/` is a Lake package that builds LeAnTeX's manual, a Verso web site: getting started, a
guide to each layer, the agreement figures, the theorems, the API reference of every module of the
library `LeAnTeX`, and the licences. The published copy is at
<https://eric-vergo.github.io/LeAnTeX/>.

```
cd manual
lake exe leantex-manual        # writes the site to manual/_out/html-multi
```

Its Lean examples are compiled and its pictures are typeset by LeAnTeX while the pages are
built; the lists of what is supported are quoted from `docs/`; the agreement chapter runs
`leantex-test` and checks the figures of this file against the fields it prints; a public
declaration of the API pages (instances, deprecated declarations and those Lean generates are
left out) without a docstring fails the build unless `manual/api-allow.txt` names it. After adding,
removing or renaming a module, `lake exe leantex-manual-api` (in `manual/`) writes the API
reference's pages. The manual's prose and the docstrings on its API pages are written in
ASD-STE100 Simplified Technical English.

`scripts/docs-publish.sh` builds the manual on this machine and pushes the site to the
`gh-pages` branch, which GitHub Pages serves. There is no CI: the tests and the site build run
locally. Release pages show the full revision and link to that revision. The publication
check reads each tracked file and compares it with the file at that revision. It rejects
files that Git is set to ignore in the index. The manual executable and
`manual/SourceInventory.lean` each get the module hashes, declaration names and source
ranges from Lean. The check compares both lists and checks the signatures and links on
each page. It runs the release executable in a fresh output folder and compares all site
files with that output. This runs the agreement tests again. Keep the
chapters and file references in `tools/check-site-revision.py` in reading order when you
edit the guide. Local previews identify the source links as links to the default branch.

After building the manual, use `node tools/check-manual.mjs manual/_out/html-multi` from
the repository root to check narrow pages, sample fonts and print colors in offline Chromium.
Set `PLAYWRIGHT_MODULE` and `CHROMIUM` to the Playwright package and browser paths if needed.

## Licence

Apache License 2.0 (`LICENSE`). Parts are derived from KaTeX (MIT licence, `LICENSE-KaTeX`).
Three tables hold data of KaTeX's fonts: the glyph metrics and the fixed SVG paths, which are
files of KaTeX's MIT-licensed source (KaTeX generated the metrics from its fonts; its comments
trace the paths to glyphs of its fonts and to the MnSymbol package), and the advance widths,
measured from the fonts here; the fonts' copyright lines and the SIL Open Font License 1.1 are
reproduced in `LICENSE-KaTeX-fonts` as a precaution. `fonts/` holds fonts of New Computer
Modern under the GUST Font License. `THIRD-PARTY.md` says which files are which.
