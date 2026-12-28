/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Untrusted Input" =>
%%%
tag := "untrusted"
htmlSplit := .never
%%%

LeAnTeX treats each source as untrusted, for example a formula from a web page, a document
from an unknown person, or a font file.

WARNING: Do not run LeAnTeX on sources from unknown persons without hard limits of your own.
Use a time-out and a memory limit on the process. The limits of LeAnTeX do not bound the cost
of all stages. A source of 660 kB can use more than one minute and more than one gigabyte.

Each layer sets limits on some quantities: the length of a source, the tokens that macros make,
the nesting, and the steps of the line breaker, of the page builder and of the TeX-rule layout.
This page names them. If a source goes past one of these limits, the result is an error. The
limits are not a proof of a maximum time or of a maximum memory. The defaults on this page are
the values of the library, evaluated when the manual is built.

# Formulas
%%%
tag := "untrusted-math"
%%%

KaTeX limits the number of macro expansions (`maxExpand`). LeAnTeX adds two more limits on the
work that a formula can cause:

* `Settings.maxTokens` limits the total number of tokens that all macro expansions make. With a
  fixed factor, it also limits the tokens that the parser reads as arguments. The parser reads
  an argument that is inside other arguments one time for each level. An expansion is counted
  before it is made.
* `Settings.maxNesting` limits the nesting of groups, arguments and environments, and the number
  of accents on one letter. Thus, it also limits the depth of the recursion of the parser.

The `maxSize` setting of KaTeX limits each size that a formula writes (`\rule`, `\kern`, a row
gap) to that number of em. The KaTeX default is no limit, and the LeAnTeX default is also no
limit.

```lean (name := mathDefaults)
#eval (LeAnTeX.defaultMaxTokens, LeAnTeX.argumentReadFactor, LeAnTeX.defaultMaxNesting,
  ({} : LeAnTeX.Settings).maxExpand, ({} : LeAnTeX.Settings).maxSize)
```

```leanOutput mathDefaults
(20000, 50, 1000, 1000, none)
```

If the work goes past a limit, the parser returns an error with a specific message:

```lean (name := nestRefusal)
#eval match (LeAnTeX.parse "{{{{{{x}}}}}}" { maxNesting := some 4 }).result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput nestRefusal
"KaTeX parse error: Too deeply nested: more than 4 levels (maxNesting setting) at position 5: {{{{{̲{x}}}}}}"
```

```lean (name := tokenRefusal)
#eval match (LeAnTeX.parse "\\def\\a{xxxxxxxxxx}\\a\\a\\a\\a\\a\\a"
    { maxTokens := some 40 }).result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput tokenRefusal
"KaTeX parse error: Too many tokens: the macros expand to more than 40 tokens (maxTokens setting)"
```

# Text and Documents
%%%
tag := "untrusted-text"
%%%

The text layer sets maximum values for these quantities (`LeAnTeX.Text.Settings`):

* the length of the source
* the tokens that all macro expansions make
* the number of expansions
* the nesting of groups and boxes
* the macros that all formulas together are given
* the text of the page numbers of all pages (a plain number does not count).

The line breaker sets maximum values for the nodes of a paragraph, its active breakpoints and
its steps (`LeAnTeX.Text.Params`, for each paragraph). It also sets a maximum for the steps in
the full document (`Settings.maxBreakWork`). A step is one active breakpoint at one possible
break. When the line breaker returns breaks, it took at most the budget of steps
(`LeAnTeX.Text.breakParagraph_work`). Its other work is linear in the nodes.

The page builder does at most `PageParams.maxSteps` steps. At most eight passes resolve the
references. If the references still change in the last pass, `DocResult.stable` is `false` and a
warning tells this. The TeX-rule layout has a budget of steps for each formula. It also sets a
maximum for the nesting of lists in lists.

```lean (name := textDefaults)
#eval let s : LeAnTeX.Text.Settings := {}
  (s.maxSource, s.maxTokens, s.maxExpansions, s.maxDepth, s.maxFormulaMacros,
    s.maxBreakWork, s.maxPageText)
```

```leanOutput textDefaults
(4000000, 1000000, 100000, 200, 50000000, 100000000, 100000)
```

```lean (name := breakDefaults)
#eval let p : LeAnTeX.Text.Params := {}
  let pages : LeAnTeX.Doc.PageParams := { vsize := 0, maxDepth := 0, topSkip := {} }
  (p.maxNodes, p.maxActive, p.maxWork, pages.maxSteps, LeAnTeX.TeXMath.Budget.default)
```

```leanOutput breakDefaults
(1000000, 20000, 20000000, 10000000, 1000000)
```

A document asks for its images. `Settings.images` is the function of the caller from a path to
the bytes of the file. Before the document layer calls this function, it checks the path. The
path must obey these rules:

* It is relative.
* It has no `..` segment.
* It contains only letters, digits, `.`, `_`, `-` and `/`.

Each image can have at most `Settings.maxImage` bytes. All the different images of a document
together can have at most `Settings.maxImagesTotal` bytes. An image is PNG or SVG with a size.
The back ends draw an SVG image as an image. Thus, its scripts do not run in the document.

```lean (name := imageDefaults)
#eval let s : LeAnTeX.Text.Settings := {}
  (s.maxImage, s.maxImagesTotal, LeAnTeX.Text.Typeset.safeImagePath "images/a.png",
    LeAnTeX.Text.Typeset.safeImagePath "../secret.png")
```

```leanOutput imageDefaults
(16777216, 33554432, true, false)
```

With these maximum values, time and memory still increase with the source. Where the output is
large, the constants are large. The document of the document layer gives an example and the
advice that comes from it:

{quoteSection "docs/documents.md" "Bounds and untrusted input"}

# Fonts
%%%
tag := "untrusted-fonts"
%%%

A font file is also untrusted input. The OpenType reader has these properties:

* It checks each offset against the end of the table that contains the offset.
* It has no `partial` definition and no operation that can panic.
* The input sets the limits of its work: charstring operators, subroutine nesting, composite
  glyphs, and the entries that it reads from layout tables.

The TFM reader checks a metric file as TeX does, before the layout uses any part of the file.

{quoteSection "docs/opentype.md" "Untrusted input"}

# Output
%%%
tag := "untrusted-output"
%%%

The SVG and HTML back ends write some data from the source. These data are text, color names,
and the source of the formula in titles and alternative text. The back ends escape all these
data, or check them against a strict form ({name}`LeAnTeX.Backend.escape`,
{name}`LeAnTeX.Backend.cssColor?`). The output contains no script and no event handler.
{ref "proofs"}[What Is Proved] tells which of these properties are proved and which are tested:

{quoteSection "docs/back-ends.md" "Untrusted input"}

The tests of the library run the command-line programs on hostile sources, with a limit on
processor time. The hostile sources include these inputs:

* deep nesting
* macros that expand without end
* paragraphs with thousands of active breakpoints
* files that are too large
* images that are included many times.

Each run must have the expected exit status. Its peak memory and processor time, measured after
the run, must stay below the maximum values for that source. To run these tests, use
`lake exe leantex-test --bounds`.

These values are budgets on specific operations and maximum values measured on these sources.
They do not prove that each stage uses time or memory in proportion to its input. The tests do
not set a limit on memory. The warning at the start of this page tells what you must add.

With `trust` set, LeAnTeX accepts `\href`, `\url`, `\includegraphics` and the other commands
that KaTeX controls with `trust`, for each URL whose protocol it can parse. KaTeX does the same.
Thus, `trust` is not a list of safe schemes.
