# Text mode

LeAnTeX's text layer sets paragraphs of LaTeX source into lines by TeX's algorithms. For every
case of the text corpora (`docs/text-reference.md`) it gives what LuaLaTeX (TeX Live 2025)
recorded: the same horizontal lists, the same hyphenation points, the same line breaks, the
same glue settings, the same total demerits, the same interline spacing. This is an agreement on
those cases, not a proof about other text; *Not implemented* below says what a full LaTeX has
that this layer does not. Every length is an integer number of TeX's
scaled points (sp, 2⁻¹⁶ pt), computed with TeX's rounding.

```lean
import LeAnTeX
open LeAnTeX.Text

-- fonts are the caller's: a resolver from font keys to fonts read with `LeAnTeX.OpenType`
def resolve (fonts : Std.HashMap String FontInfo) : FontResolver :=
  fun k => fonts[latinModernFile k]?

match typeset "Hello, \\emph{world}. $x^2$ is a formula." (resolve fonts) with
| .ok doc => doc.toDisplayList        -- lines of positioned glyphs, rules and paths
| .error e => …                        -- e.message, e.pos (character offset in the source)
```

`lake exe leantex-typeset FILE` typesets a file with Latin Modern (read from TeX Live when it
is installed, else the committed test font) and prints the display list as text
(`DisplayList.textForm`); `fixtures/typeset/` holds its goldens.

## The parts

| Module | What |
|---|---|
| `LeAnTeX.Text.Node` | horizontal lists: glyphs, kerns, glue, penalties, discretionaries, boxes, rules, formulas |
| `LeAnTeX.Text.Hyphen` | Liang's hyphenation; plain TeX's English patterns (LaTeX's default) and hyph-utf8's `usenglishmax` |
| `LeAnTeX.Text.LineBreak` | TeX's line breaker (`breakParagraph`) |
| `LeAnTeX.Text.Pack` | the lines from the breaks (`setLines`): their nodes and glue settings |
| `LeAnTeX.Text.Font` | a font at a size: glyphs, TeX ligatures, the font's ligatures and kerns, discretionaries at hyphenation points, interword glue |
| `LeAnTeX.Text.Source` | tokens with LaTeX's category codes; TeX's units |
| `LeAnTeX.Text.Typeset` | the front end (`typeset`): source to a `Document` |
| `LeAnTeX.Text.LatinModern` | which Latin Modern file LaTeX loads for a font |
| `LeAnTeX.Text.NewComputerModern` | which New Computer Modern file (`fonts/newcomputermodern`) the package's `fontspec` files load for a font, with the slant and small capitals |
| `LeAnTeX.Text.Output` | a `Document` as a display list |
| `LeAnTeX.Text.Proofs` | theorems (below) |

## Agreement with TeX

| What | Cases | Agreement |
|---|---|---|
| Hyphenation points (`Patterns.english`, minima 2 and 3) | 1,691 words, 2,686 points | every point |
| Line breaker on TeX's own item lists (`breakParagraph`, `setLines`) | 174 paragraphs | every break, total demerits, line length and shift, natural width, glue sign, order and ratio |
| Front end on the corpus source (`typeset`) | 174 paragraphs | every node of the horizontal list TeX's line breaker received, every line, and the paragraph box's height and depth |
| Glyphs, ligatures, kerns and widths of boxes (font reader) | 80 boxes | every glyph and kern |
| Front end with New Computer Modern (`fixtures/text/paragraphs-ncm.jsonl`) | 174 paragraphs | every node, line and paragraph box, as with Latin Modern |

The paragraphs cover running prose at seven widths, italic, bold, sans serif, typewriter and
slanted fonts, three sizes, every line-breaking parameter (tolerance, pretolerance, looseness,
emergency stretch, the demerits, the penalties), ragged and centred setting, hanging
indentation, `\parshape`, overfull lines, ties, forced breaks, explicit glue, kerns, boxes and
explicit hyphens.

## How it reproduces LuaLaTeX

* **Line breaking** is TeX's algorithm (`tex.web` parts 38 and 39, followed from the published
  description): legal breakpoints, badness, fitness classes, demerits with the adjacent, double
  hyphen and final hyphen terms, the first pass without pattern hyphenation, the second, the
  third with `\emergencystretch`, looseness, hanging indentation and `\parshape`. Ties between
  equally good breaks are resolved as TeX resolves them (the active list in TeX's order).
* **Glue ratios** are rounded to single precision, as LuaTeX stores them.
* **Interword glue** comes from the font's space character: its width, a half of it as stretch
  and a third as shrink, a third as the extra space after a sentence, as luaotfload derives TeX's
  font dimensions from an OpenType font, scaled by TeX's space-factor rules (LaTeX's
  `\nonfrenchspacing` codes); none of the three for a monospaced font, as LaTeX's typewriter
  families set them.
* **Glyph metrics**: advances, and heights and depths from the glyphs' tight boxes, scaled and
  rounded to the nearest sp.
* **Hyphenation** as LuaTeX applies it: a run of letters that starts the list or follows a
  glue, a box, a rule (a strut) or a non-letter character, not one right after a penalty, a kern, a discretionary
  or an explicit hyphen; plain TeX's patterns (TeX Live's language 0, LaTeX's default for
  English); no hyphenation in a monospaced font.
* **Discretionaries** as luaotfload builds them: a hyphenation point between two glyphs is a
  hyphen before the break and the kern between them when not broken; a point inside a ligature
  takes the ligature's characters into the discretionary (`f-` / `f` / `ff`).
* **Explicit hyphens** are followed by a discretionary that holds the hyphen, with
  `\exhyphenpenalty`.

## The front end: what it understands

Paragraphs (an empty line, `\par`, `\noindent`, `\indent`), `\\` (with its star and its length,
`\\*[…]`) and `\newline`, `~`, `\ ` (also a backslash at the end of a line or before a tab), files
with LF, CR LF or CR at the ends of their lines, `\,`, `\quad`, `\qquad`, `\enspace`, `\hspace`
(and `\hspace*`), `\vspace`, `\hfill`, `\hfil`, `\hss`, `\hskip`, `\kern`, `\penalty`, `\nobreak`,
`\break`, `\allowbreak`, `\-`; the font commands `\textrm` `\textsf` `\texttt` `\textbf` `\textmd`
`\textit` `\textsl` `\textsc` `\textup` `\textnormal` `\emph` and their declarations, `\em`, the
declarations `\rm` `\sf` `\tt` `\bf` `\it` `\sl` `\sc` of the article class, the sizes `\tiny` to
`\Huge` (LaTeX's ten-point classes, with their `\baselineskip`), `\fontsize{…}{…}\selectfont`;
`\hbox`, `\mbox`; formulas `$…$`, `\(…\)`, `\[…\]`, `$$…$$` at the text size, through the TeX-rule
layout (`docs/math-boxes.md`) when `Settings.mathTfms` holds the Computer Modern metric files, else
through the KaTeX-compatible math layout; `\newcommand`, `\renewcommand`, `\providecommand` (up to
nine parameters, an optional first), `\def` with undelimited parameters, all local to groups and
available in formulas; TeX's parameter assignments for the line breaker's parameters, `\hsize`,
`\parindent`, `\parskip`, `\baselineskip`, `\leftskip`, `\rightskip`, `\parfillskip`,
`\hangindent`, `\hangafter`, `\parshape`, and `\setlength`; `\sloppy` and `\fussy`; the units
`pt pc in bp cm mm dd cc sp em ex` and `fil`, `fill`, `filll`, converted as TeX converts them;
`\%`, `\&`, `\#`, `\$`, `\_`, `\{`, `\}`, `\@`; the symbols `\ldots` `\dots` `\textellipsis`, `\S`
`\P` `\dag` `\ddag` `\copyright` `\pounds` (and `\textsection`, `\textparagraph`, `\textdagger`,
`\textdaggerdbl`, `\textcopyright`, `\textsterling`), `\textendash` `\textemdash` `\textbullet`,
`\textquoteleft` `\textquoteright` `\textquotedblleft` `\textquotedblright`, `\textasciitilde`
`\textasciicircum` `\textless` `\textgreater` `\textbar` `\textbackslash`; the logos `\TeX` and
`\LaTeX`; TeX's ligatures for dashes and quotes. In proportional text, a straight double quote
becomes a right double quote before the font applies its kerning. Monospaced text, including
verbatim text, keeps the literal character. A typewriter request (`\texttt` or `\ttfamily`) keeps
literal characters even when the font resolver supplies a proportional font. This rule also applies
to `\texttt` inside a TeX formula.

The defaults are LaTeX's article class at ten points: `\hsize` 345 pt, `\parindent` 15 pt,
`\baselineskip` 12 pt, `\parskip` 0 pt plus 1 pt, `\tolerance` 200, `\pretolerance` 100,
`\hyphenpenalty` and `\exhyphenpenalty` 50.

## Not implemented, against a full LaTeX

* **Only in a document**: a source without `\documentclass` is a fragment. It can use much of the
  document layer (`docs/documents.md`), such as accents, `\begin` and `\end` of lists, `center`
  and `tabular`, and rules. What needs the class, its counters, a page or a package is an error in
  a fragment: `\section` and the other headings, `\footnote`, `\caption`, `\newtheorem`,
  `\thepage`, numbered equations, `verbatim` and `\verb`, `\bibitem`, and, from packages,
  `\textcolor`, `\color`, `\includegraphics`, `\url`, `\href`.
* **Commands that are missing**, in a fragment and in a document: of TeX, `\let`, `\edef`, `\gdef`,
  `\xdef`, `\global`, `\expandafter`, `\csname`, `\catcode`, `\char`, `\uppercase`, `\newif`,
  `\ifx`, `\vbox`, `\vtop`, `\vadjust`, `\insert`, `\mark`, `\leaders`, `\discretionary`,
  `\centerline`, `\llap`, `\rlap`; of LaTeX, `\ensuremath`, `\textsuperscript`, `\textsubscript`,
  `\underline`, `\phantom`, `\hphantom`, `\vphantom`, `\smash`, `\raisebox`, `\makebox`, `\fbox`,
  `\framebox`, `\colorbox`, `\parbox`, `\marginpar`, `\footnotemark`, `\footnotetext`, `\cline`,
  `\input`, `\include`, `\hyphenation`. Some of them are available inside a formula (`\let`,
  `\phantom`, `\raisebox`, …), where the math parser reads them. The list is not complete: a
  command that is neither here nor among the supported ones is probably missing, and the error
  names it.
* **Vertical material**: the lines are stacked with `\baselineskip`, `\lineskip` and
  `\lineskiplimit` and `\parskip` at its natural size; vertical glue is never stretched or
  shrunk. `\vspace` in a paragraph, and the length of `\\[…]`, go after their line, as in
  LaTeX.
  Displayed formulas have LaTeX's 10 pt above and below at their natural size; the short skips and
  `\predisplaysize` are left out (KaTeX's tags are drawn by the math layout). A display wider than
  the line shrinks to it, or starts at the left margin with a warning. Spaces after a display are ignored, as TeX ignores them.
* **TeX's programming layer**: assignments of macros, conditionals, registers, category codes,
  delimited macro parameters.
* **Warnings**: an overfull line gives a warning for any excess above 0. LaTeX is silent up to
  `\hfuzz` (0.1 pt).
* **In the line breaker**: `\lastlinefit`, margin kerning and font expansion (off in LaTeX).
  A formula of the KaTeX-compatible layout is an unbreakable box; one of the TeX-rule layout is
  TeX's list (math nodes as zero kerns, glue that does not break, penalties after relations
  and binary operations), so a line breaks inside it where TeX's would.
* **In the fonts**: only `liga` and `kern` (and TeX's `tlig`); no other OpenType features, no
  contextual or script-specific shaping, no font fallback. A word split by a font change is
  hyphenated as two words.

## Bounds

Source is untrusted. The front end caps the source length, the tokens all macro expansions produce
together (`Settings.maxTokens`), the number of expansions, the nesting of groups and boxes and the
macros that the formulas are given (`Settings.maxFormulaMacros`). In a document it also caps the
characters and tokens of the page numbers (`\thepage`) of all pages together
(`Settings.maxPageText`; a plain number such as the class's own does not count). Past a cap the result is an error that names it. A length larger than
TeX's largest dimension (16383.99998pt) is an error too ("Dimension too large"). An expansion is counted before it is made. The line breaker caps the nodes, the active
breakpoints and its steps (`Params.maxNodes`, `Params.maxActive`, `Params.maxWork` per paragraph,
`Settings.maxBreakWork` over the document). A step is one active breakpoint at one possible break.
A paragraph that is broken took at most `maxWork` steps (`breakParagraph_work`); the rest of the
work is linear in its nodes. Hyphenating and shaping a word is linear in its length (LuaTeX
hyphenates words of any length, and so does this layer). A formula in the text is parsed with the
math parser's caps: `maxExpand` expansions, `maxTokens` (20000 by default) tokens from expansions
and fifty times as many read as arguments (an argument inside others is read once per level; the
body of a macro counts also when its arguments are empty), and `maxNesting` (1000) levels of
groups, arguments, environments and accents on one letter, which bounds the parser's recursion and
the depth of its tree. These caps count the quantities they name. They are not a proved bound on
the time of every stage, so a program that takes sources from others also needs a time limit of its
own. The modules of the text layer (`LeAnTeX/Text/`) have no `partial` definition: every loop has a
bound from its input. (The math parser it calls for formulas recurses as KaTeX's does; see
`docs/layout.md`, *Termination*.) The tests run 900 mutated sources and 400 random horizontal
lists, each ending in a result or an error, and the command-line programs on hostile sources under
a CPU-time limit, each held to its exit status and to ceilings on its peak memory and CPU time
measured after the run (`lake exe leantex-test --bounds`); memory is measured, not limited.

## Proved and tested

Proved (`LeAnTeX.Text.Proofs`, axioms `propext`, `Classical.choice`, `Quot.sound` only):

* `breakParagraph_legal`, `breakParagraph_increasing`, `breakParagraph_ends`: every break the
  line breaker returns is a legal breakpoint of its input or its end, the breaks increase, and
  the last is the end. The line breaker checks its result before returning it (`checkBreaks`)
  and gives an error otherwise, so these hold by construction; that the breaks are TeX's (the
  algorithm itself) is tested, not proved.
* `breakParagraph_work`: the steps the line breaker counted for a result are at most
  `Params.maxWork`, checked in the same way.
* `keptTable_getElem?`: the table from which the line breaker takes the start of the line after
  each break holds, at each position, the first node from there on that TeX does not drop.
* `lineRanges_first`, `lineRanges_stop`, `lineRanges_next`: the lines take the input's nodes in
  order, each ending at its break, the next starting after it with only discardable nodes
  between: the lines together are the input without the nodes dropped at breaks.
* `points_minima`: no hyphenation point is closer than the minima to a word's ends.
* `badness_le`: a badness is at most 10000.

Tested only: everything else, against TeX as above.
