# Back ends: SVG and HTML

LeAnTeX draws its display lists (`docs/display-list.md`) in two forms: an SVG picture that needs
nothing else, and an HTML page whose text is real text. Both take text and formulas together, as
the text layer sets them (`docs/text.md`), and both use the fonts of New Computer Modern that
the repository carries (`fonts/README.md`).

```
lake exe leantex-render FILE.tex OUT.svg                 # SVG
lake exe leantex-render --html FILE.tex OUT.html         # HTML (fonts copied beside it)
lake exe leantex-render --math FORMULA.tex OUT.svg       # one formula in display mode
lake exe leantex-render --html --font-url URL FILE.tex OUT.html
```

```lean
import LeAnTeX
open LeAnTeX LeAnTeX.Backend

def demo : IO Unit := do
  let (fonts, _) ← Fonts.load "fonts/newcomputermodern"
  match render fonts "Hello, $x^2$." with
  | .ok svg => IO.FS.writeFile "hello.svg" svg
  | .error (pos, msg) => IO.eprintln s!"{pos}: {msg}"
```

`examples/` has three samples, each as source, SVG and HTML: a paragraph in the text fonts
(`paragraph`), text with inline and displayed formulas (`mixed`) and macros (`macros`).

## Fonts

| What | Files |
|---|---|
| Text (`\rmfamily`, the default) | `NewCM10-Book`, `NewCM10-BookItalic`, `NewCM10-Bold`, `NewCM10-BoldItalic`; `NewCM08-Book` and `NewCM08-BookItalic` up to 8 points |
| Sans serif | `NewCMSans10-Book`, `-BookOblique`, `-Bold`, `-BoldOblique`; the 8-point designs up to 8 points |
| Typewriter | `NewCMMono10-Book`, `-BookItalic`, `-Bold`, `-BoldOblique` |
| Slanted, small capitals | the upright font slanted by 0.25; its `smcp` feature |
| Math | `NewCMMath-Book` (and `NewCMMath-Bold` for bold upright) |

The text layer chooses the file for a font as the package's own `fontspec` files do
(`LeAnTeX.Text.newComputerModernFace`). With these fonts, the text layer gives LuaLaTeX's
horizontal lists, lines and paragraph boxes for all 174 paragraphs of the text corpus, as it
does with Latin Modern (`fixtures/text/paragraphs-ncm.jsonl`, recorded by
`bash tools/tex-reference.sh --ncm paragraphs`).

**Math.** Formulas are laid out by the math layout, with KaTeX's metrics, and drawn with New
Computer Modern Math: each of KaTeX's faces maps a character to the Unicode mathematical
character it stands for (`Math-Italic` `x` to U+1D465 *𝑥*, `AMS-Regular` `R` to ℝ, `Fraktur`,
`Caligraphic`, sans serif and typewriter likewise), and the larger delimiters and operators of
KaTeX's `Size1`–`Size4` faces are the math font's size variants (its `MATH` table), the
smallest at least as tall as KaTeX's glyph. A symbol that is no letter or digit is then fitted: its
ink fills the ink box of KaTeX's character (`LeAnTeX/Data/InkBoxes.lean`). The pieces of tall
delimiters and arrows are the pieces of the math font's glyph assemblies, so that they join. Dots
(`…`, `⋯`, `⋮`, `⋱`, `∴`, `∵`) are drawn as three periods. What does not line up:

* The positions are KaTeX's, the shapes New Computer Modern's; where a glyph's width differs
  from KaTeX's font, the space after it is KaTeX's. Most of KaTeX's fonts and New Computer
  Modern descend from Computer Modern and agree closely.
* KaTeX's `Caligraphic` face (`\mathcal`) becomes Unicode's script letters, which New Computer
  Modern draws as calligraphic capitals. Its `Script` face (`\mathscr`) becomes the round-hand form
  of the same letters (the stylistic set `ss01`).
* The Greek capitals of the `SansSerif` and `Typewriter` faces come from the sans-serif and
  monospace text fonts, because Unicode has no such alphabets. If the set does not have these
  fonts, the letters are the upright serif ones.
* KaTeX's fonts do not have `\origof` and `\imageof`, and KaTeX lays them out with no width. The
  display list leaves the room of New Computer Modern's symbol (1.078 em) before the next one.
* KaTeX's SVG paths (roots, wide accents, long arrows, the middle of the tallest delimiters) are
  drawn as KaTeX gives them, not from the math font.
* Some symbols have another shape in New Computer Modern: the bar of `\hbar`, the slash of
  `\oslash`, the weight of `\diagup` and `\diagdown`, the Fraktur forms of `\Re` and `\Im`, and the
  digits in `\mathfrak` (old-style figures in KaTeX's fonts).
* Text inside formulas (`\text`) uses the math layout's text faces, drawn with the math font's
  upright letters, not with the text layer's fonts.

## SVG

* One user unit is one of TeX's points; the picture's `width` and `height` are in CSS points
  (1/72 inch), so it has TeX's size.
* Each glyph used is one `<path>` in `<defs>` (its outline in font units) and each occurrence a
  `<use>` with a transformation: size, position, slant, mirroring. The picture refers to no font
  file, so it does not depend on the fonts of a system.
* Rules are rectangles. A rule whose width or height is not positive is not drawn, as in TeX. The display list's paths are nested `<svg>` elements with their view
  boxes; colours (`\color`) are fills when they are CSS colours.
* `role="img"`, a `<title>` and a `<desc>`. Fragment titles omit comments. For inputs with
  definitions or invisible arguments the renderer uses a generic title.
* A character that no font has is drawn as a box (the missing-glyph box).
* Deterministic: numbers are written from integers (three decimals of a point, two of a font
  unit).

## HTML

* The text is text: runs of glyphs (a word, or the part of a word in one font) in `span`s at
  TeX's positions, set by the browser in the same fonts (`@font-face` rules that load the files
  of `fonts/newcomputermodern` from `--font-url`. Without `--font-url`, `leantex-render` copies
  the font files that the page uses, and their license files, into a folder `fonts/` beside the
  page).
  Interword spaces are kept in the text, so
  copying and searching work; justified and hyphenated lines keep TeX's breaks and spacing.
* A character that no font has stays in the text, at the place that the layout gives it, in a
  serif font of the browser.
* A run is placed by its baseline without knowing the font's ascent: a baseline-aligned flex box
  whose first item is an empty strut two ems tall.
* Each formula has a single accessible SVG with `role="img"`. Its `aria-label`, `<title>`
  and visually hidden copy text use the normalized spelling of direct TeX or the visible
  mathematics reconstructed from its expanded parse tree. Continuation graphics and
  duplicate copy text are hidden from assistive technology.
* One style sheet, no script and no event handler; positions are `style` attributes. The page
  works under a content security policy such as `default-src 'none'; style-src 'unsafe-inline';
  font-src <the fonts' origin>`.
* For a stricter policy, a document's pages can take every position from a generated style
  sheet instead (`HtmlDocOptions.externalStyles`, `leantex-render --document --external-css`):
  each element gets a class of its own and the page links `document.css`; it then works under
  `style-src <the sheet's origin>` without `'unsafe-inline'`. Inline styles stay the default:
  one self-contained file, nothing to keep beside it.

The HTML written by `render` and `leantex-render` marks the first graphic of each formula
with `data-tex-origin`. The value `literal` means that `data-tex` holds the exact formula
body, with its original spaces and line breaks. Read the decoded HTML attribute. The body
excludes the delimiters. For example, `$\text{Hello}$` has the literal body `\text{Hello}`
and the normalized label `\text {Hello}`. With `--math`, the input itself is the body.

For fragments and documents the dispatcher records the original character positions of
direct `$…$`, `$$…$$`, `\(…\)`, `\[…\]` and simple `equation`, `equation*` and `displaymath`
bodies. The writer matches the normalized spelling, display mode and number of occurrences
across all pages. Repeated identical spellings are safe even if a float changes their order.
Conflicting spellings, comments, custom macros, derived alignment cells and bodies without
verified offsets get `reconstructed` and no `data-tex`. Verbatim preprocessing that changes
the input disables literal attribution for that document.

The math lexer distinguishes comments, escaped percent signs and verbatim tokens such
as `\verb|50%|`. Only visible parser handlers, symbols and selected built-in aliases are
eligible for literal TeX. In a scope with redefined parser controls, even built-in aliases
can discard their arguments. The writer withholds literal bodies for controls in that
scope. A simple formula such as `$V$` can still carry a literal body.

The alternative travels with the first part of each formula. When its spelling is unsafe
or depends on custom expansion, the typesetter uses the same expanded tree that produced
the drawing. For example, after `\newcommand{\half}[1]{\frac{#1}{2}}`, the alternative
and copy text for `$\half{a+b}$` contain `\frac{a+b}{2}`. Scripts retain their groups.
Only the visible branch of `\mathchoice` contributes text. Phantom contents and discarded
arguments contribute none. A formula with no visible content or without a supported
structural reading gets a generic label. Layout-specific substitutions can give different
readings. In particular the TeX-rule layout supplies its own `\pmod` body, whereas the
KaTeX-compatible layout expands `\pmod` through `\pod`.

Reconstruction preserves relation overlays such as `\notin`, the alignment of overlapping
boxes, cancellation and strike marks, phase and angle marks, and ordinary and mathematical
frames. Text retains word spaces, escaped punctuation, its font command and nested math.
The accessible spelling can differ from the input. For instance, an expanded `\neq` can
read `\not =`. Only the drawing branch can supply the negation. A separate MathML branch
cannot insert or remove it.

An unfamiliar slash displacement in the membership overlay, a box with a color outside
the sixteen basic CSS names, and unsupported parse nodes receive a generic alternative
when reconstruction is needed. The drawing can still carry its explicit fill color.
Text and formula alternatives do not describe every typographical adjustment.

For local inspection, `Text.typesetWithSources` and `Doc.typesetDocumentWithSources` return
a `Text.Sourced` value. Its `result` is the usual fragment or document. Its `spans` describe
direct bodies seen during the final pass, in execution order. `run.excerpts? source` returns
those bodies only for the original input. Keep this map private as excerpts may include
comments. `Backend.htmlPagesWithSources fonts run source` writes document HTML. A source
mismatch disables literal attributes. The low-level `htmlPages` and `htmlFragment` writers
have no source map or macro definitions. They mark alternatives as reconstructed and rely
on the caller to supply public formula text.

## Warnings

`renderWithWarnings` gives the picture or the page with its warnings, and `documentWarnings` those of
a document. Each names every character, in text and in formulas, that no font has (`missingGlyphs`).
`leantex-render` prints the warnings. `render` gives the same output without them.

## MathML

The standalone MathML API retains its caller-supplied TeX in an annotation, including
comments. Pass only input intended for publication. The HTML exports above use SVG.

`mathML` (`LeAnTeX/Backend/MathML.lean`) writes a formula's parse tree as MathML Core, for a
page that shows the formula as a picture and wants screen readers and other software to read
it: identifiers, numbers and operators with their characters, fractions, roots, scripts and
limits, fences, accents, braces, matrices, text, font changes as Unicode's mathematical
alphanumeric characters, the source as an `application/x-tex` annotation. Spacing, colours,
sizes and boxes keep only their content, but `\colorbox` and `\fcolorbox` keep their colors. Text is escaped and nesting past 200 levels is left
out. It is not drawn: the picture stays the formula's appearance.

The writer puts adjacent digits and one decimal point in one number. In `12^3` and `12³`
the base is 12. In `1{2}^3` the braces keep the 2 separate. The identifier in `\mathbf{v}`
is a Unicode bold letter. The identifier in `v` is a different letter. The same distinction
applies to digits. The writer keeps Unicode mathematical letters and digits in the source
alphabet. A script on a closing parenthesis applies to the expression in parentheses.
The same rule applies to paired brackets, braces, angle brackets, floors, ceilings and
explicit vertical fences such as `\lvert` and `\rvert`. Sized fences such as `\bigl(` and
`\bigr)` can nest with other pairs. If the closer has no matching opener, only the closer
gets the script. In delimiter commands, `<` and `\lt` give the same angle bracket as
`\langle`. The same rule applies to `>`, `\gt` and `\rangle`. Outside these commands,
the comparison signs keep their usual meaning.

Text has the characters of text mode: a hyphen is a hyphen, `--` and `---` are dashes, quotation marks
are curly, and a letter with an accent is one character if Unicode has it. The same rules apply to
the name in `\operatorname`. A `\not` and the relation after it are one operator (`∉`, `≢`), with the
combining stroke U+0338 where Unicode has no negated character. No element starts with a combining
mark: such a mark is a character reference, because a program that normalizes the page would join the
mark to the `>` of the tag. `\cancel`, `\boxed`, `\angl` and `\phase` are `menclose` elements with
the notations that KaTeX uses.

Each line break starts a table row. Each explicit equation tag keeps its text, punctuation
and formulas. An alignment has a cell for the tag on each row if it has any tags. Automatic
numbers start at 1 for each formula, as in the default display list. Only rows with an
automatic number advance the count. The formula API has no document counter or reference
lookup. The annotation keeps the input except for characters that XML cannot contain.

After `lake build`, run `node tools/check-mathml.mjs` with Playwright and Chromium.
The test reads the browser accessibility tree for inline and display formulas. It checks
the text under each role, including the rows of an alignment. Speech depends on the reader.

The writer gives each part of the formula the math style that the layout gives it in the
picture. The styles are display, text, script and scriptscript, each cramped or not. MathML
Core sets most of these styles from the structure: scripts, fractions and roots change the style
as TeX does. In some positions, the style of TeX is different: after a style command such as
`\displaystyle`, in `\dfrac` and `\tfrac`, in a lower limit, the index of a root, the base of a
brace and a table cell. In these positions, the writer adds an `mstyle` with `displaystyle`,
`scriptlevel` or `math-shift`. The layout stops at scriptscript, but MathML Core makes each
script level after level 2 smaller. Thus the writer sets `scriptlevel="2"` where the markup goes
deeper. `\mathchoice` uses the branch of the style. The scripts of a large operator are limits
(`munderover`) only where the layout puts them above and below the operator. The note of
`\overbrace` goes above the brace, and the note of `\underbrace` goes below it. The writer
writes a formula in `\text` as MathML between the runs of text. Stretchy arrows and braces are
their characters (from `stretchy.ts` of KaTeX).

A test reads the MathML as a MathML Core renderer reads it. For formulas with all changes of
style, inline and in display mode, it compares the style of each letter, digit, Greek letter,
letter of a math alphabet and mathematical operator with the style in the layout. It also makes
sure that no `mstyle` contains only one other `mstyle`.

Known limits: `\html@mathml` writes its MathML branch, but the picture shows its HTML branch, as
in KaTeX. `\underbrace{…}_{…}^{…}` keeps the two notes, but the layout shows only one. A
`\middle` delimiter is an `mo`. The test does not compare its style, because the layout draws it
as a delimiter.

## Documents

`leantex-render --document FILE OUTDIR` typesets a whole document (`docs/documents.md`) and
writes `page-N.svg` per page (the paper's size), `document.svg` (every page on a sheet, one
below the other), `document.html` (the pages as sheets) and `web.html` (one continuous page, no
page breaks, floats where they are given: the document typeset with `Settings.continuous`).
Images are `<image>` elements with the file as a `data:` URL; the table of contents' dotted
leaders are drawn as LaTeX aligns them.

Without `--font-url`, the output folder is self-contained. The font files that the HTML pages
and style sheets use are copied into `OUTDIR/fonts/`, and the pages load them from the relative
URL `fonts/`: the folder works when it is moved, opened from another folder or served below a
path such as `/LeAnTeX/`. The renderer compares the name, size and SHA-256 of each font it
copies with the built-in `fonts/MANIFEST.tsv`. If every file matches, the renderer supplies
the license files from its own build. These include the GUST Font License
(`GUST-FONT-LICENSE.txt`), the LaTeX Project Public License 1.3c that it refers to
(`LPPL-1.3c.txt`), the package's statement of its licenses (`License.txt`) and a `README.txt`
that says that the folder holds unmodified files selected from New Computer Modern 8.1.1 and
where the complete package is (`fonts/README.md` says why). A fragment's `--html` page gets its
fonts the same way, in a folder `fonts/` beside the page.

For a different set with the same font filenames, the renderer makes a local copy only if
all three notice files named above are present as nonempty UTF-8 text. It looks for each in
the selected font folder, then in the parent. It copies the supplied notices unchanged and
warns that you must check the rights before sharing. It cannot confirm which license applies.
The README identifies the copied files by name and SHA-256. Use a fresh folder for each set
because the exporter leaves unrelated fonts in place. To supply fonts and notices yourself,
pass `--font-url URL`. The renderer still reads the local fonts for layout.

An output path cannot use the lock name `.leantex-export.lock`, the page record name
`.leantex-pages`, or a temporary folder name (`.leantex-export-` and 24 hexadecimal digits).
A fragment that copies fonts cannot use `fonts` as its output file. These checks ignore case.

An export replaces the files of an earlier one in these steps:

1. It creates the lock file `.leantex-export.lock` in the folder. If the lock file is already
   there, the export stops with an error: two exports into one folder at the same time are not
   supported.
2. It writes all the new files into a new folder with an unpredictable name inside the output
   folder. If setup, writing or the stale page scan fails, it removes its temporary folder
   and releases the lock. The earlier files stay in place.
3. It moves the earlier files that the new export replaces, and the stale pages (below), into
   that folder, then moves the new files into place. A failure in this step moves the earlier
   files back. If recovery fails, the lock and backup folder stay for manual recovery.
4. It removes its folder (with the earlier files) and the lock file.

A document export writes the record `.leantex-pages` with its other files: the line
`leantex pages 1`, then a line `page-N.svg` for each page that it wrote. The stale pages of an
export of `n` pages are the regular files (not links or folders) that the record of the earlier
export lists, with a number greater than `n`. A `page-N.svg` beyond the new page count that the
record does not list (a user's file, or a page of an export that wrote no record), or that is a
link or a folder, stays, and the program prints a warning that names it and says why. A record that is not a regular file, is larger than
1 MiB, does not begin with `leantex pages 1`, does not end with a line break, or has a line that
is not `page-`, a number without leading zeros, `.svg`, is not read, and no page is removed.

If the program is stopped during step 3 (killed, or the computer stops), the folder can hold a
mix of earlier and new files. The lock file then stays and names the folder of step 2, which
holds the earlier files (`old`) and the new ones not yet moved (`new`); the next export stops
with an error until the lock file is removed. Only stale pages are removed; other files in the
folder are not touched. The exporter never writes or removes through
a link: a link where an output file goes is replaced as a link, and an `OUTDIR/fonts` that is a
link, or a folder where an output file goes, stops the export with an error. A folder that
cannot be written is an error message and exit status 1.

## Untrusted input

Everything from TeX source (text, formula sources in titles and alternative text, colour names)
is escaped or checked: `<`, `>`, `&`, `"` and `'` become entities and characters XML cannot carry
are dropped (`LeAnTeX.Backend.escape`); a colour is used only if it is `#` and 3, 4, 6 or 8
hexadecimal digits or a name of ASCII letters. The MathML writer escapes every text with the
same function. Fonts are read with the reader's checks (`docs/opentype.md`). The back ends'
sources are in the test that refuses panicking operations.

## Proved and tested

Proved (`LeAnTeX.Backend.Proofs`; axioms `propext`, `Classical.choice`, `Quot.sound` only):

* `escape_no_lt`, `escape_no_gt`, `escape_no_quot`, `escape_no_apos`: the result of `escape`
  contains no `<`, `>`, `"` or `'`. (That the writers pass every text from the source through
  `escape` is not a theorem: the tests check it on hostile sources.)
* `unescape_escape`: decoding the five entities gives the input back, less the characters XML
  cannot carry.
* `escape_amp`: every `&` in the result starts one of the five entities.
* `terminalText_safe`: the text that the programs print on a terminal (`terminalText`) has no
  control character and no character that changes the direction of the text.
* `exists_def_of_mem_picture_body`: every glyph an SVG picture draws has its definition in the picture.

Tested (`lake test`, `LeAnTeXTest/BackendChecks.lean`): the examples' SVG and HTML byte for byte
(`lake exe leantex-test --update-examples` rewrites them) and rendered twice; in each, every
`<use>` has its definition and there is no script, event handler or foreign object; named checks
(faces, size variants, colours, hostile source, runs, slant and small capitals, units, MathML and
its content, documents); for 67 formulas inline and in display mode, the math style of each traced
character in the MathML against the layout's, and no `mstyle` that holds only another
(`LeAnTeXTest/MathMLStyleChecks.lean`); and `leantex-render`'s output folder, run as a user runs it
(`LeAnTeXTest/ExportChecks.lean`) including literal and reconstructed formulas on both HTML pages,
stale pages after a shorter export, only the pages that the record of the earlier export lists (a
user's `page-3.svg` stays, a missing, corrupt or linked record removes nothing, a listed page that
is a link or a folder stays with a warning), more pages, files that are not the exporter's; a
source that does not typeset, a failure at each step of the replacement, a folder that cannot be
written, a lock file left behind, two exports at once; links at the lock file's name, at `fonts`,
at a page file and at a temporary folder's name, with stand-in targets that must not change; font
URLs of pages and style sheets after the folder is moved and under a subpath, the license files, a
fragment's fonts; no local path, home folder or user name in any output.

**Against LuaLaTeX's own rendering.** `bash tools/tex-render-compare.sh FRAGMENT.tex` sets a
fragment with `leantex-render` and with LuaLaTeX (text in New Computer Modern, math in LaTeX's
default fonts) on pages of the same size, renders both with macOS's Quick Look at 4 pixels to
the point and compares them pixel by pixel (`tools/compare-pixels.py`, which aligns the two by
their ink boxes). On the fragments of `tools/tex-render/`:

| Fragment | Mean difference (levels of 255) | Pixels within 32 levels |
|---|---|---|
| `paragraph.tex` (text only) | 9.4 | 89.7 % |
| `display-integral.tex` (text and a display) | 6.0 | 93.8 % |
| `display-cases.tex` | 4.8 | 94.3 % |

The text lines of these fragments fall on the same pixels; the differences are the two renderers'
anti-aliasing (PDFKit draws the same outlines lighter) and glyph positions within a pixel. In
formulas, glyphs move by one to three pixels (a quarter to three quarters of a point): the math
layout is KaTeX's and LaTeX's math fonts are Computer Modern's Type 1 fonts. A fragment is set
without the metric files of TeX, so inline formulas have KaTeX's width, and a paragraph with inline
formulas can break into different lines than LuaLaTeX's. The tolerance a fragment of text must
meet: a mean below 12 levels and 85 % of pixels within 32 levels. The comparison needs LuaLaTeX and
macOS and is not part of `lake test`.

## Not implemented

* No links: `\url` and `\href` set their text only.
* In MathML, a `\not` that has no relation after it (alone, or before a fraction) is a stroke of its
  own.
* No PDF: pages are SVG pictures and HTML sheets (*Documents*, above).
* In HTML, text inside formulas is not selectable as text (the formula's source is); `\rule`s and
  glyphs drawn as outlines outside formulas are one SVG picture per line.
* Fonts other than New Computer Modern for drawing formulas need a `FontSet` of their own; the
  text layer takes any fonts through its resolver.
* `leantex-render` takes about 1.6 s of processor time for a small sample (one core of an
  Apple M2 Ultra), most of it reading the fonts.
