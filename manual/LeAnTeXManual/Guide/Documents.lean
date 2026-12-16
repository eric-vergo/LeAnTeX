/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Documents" =>
%%%
tag := "documents"
htmlSplit := .never
%%%

The document layer typesets a full LaTeX document of the `article` class into pages. It uses
the constructions of LaTeX:

* the vertical lists and the page builder of TeX
* the output routine of LaTeX, with its floats and footnotes
* sectioning and counters
* cross-references, which it resolves in repeated passes
* the table of contents, lists, theorems, tables, figures and bibliographies.

{ref "agreement"}[Agreement with TeX and KaTeX] tells how closely its pages agree with the pages
of LuaLaTeX. It gives figures for four sets of documents. The developers used all four sets to
correct the library. The test checks only the position of a line that contains a formula.

# Typesetting a Document
%%%
tag := "documents-typeset"
%%%

{name}`LeAnTeX.Doc.typesetDocument` returns a {name}`LeAnTeX.Doc.DocResult`. The result has
the pages, the labels, the table of contents, the counter steps, the number of passes and the
warnings. The back ends draw the result in one of these forms:

* one SVG picture for each page ({name}`LeAnTeX.Backend.svgPages`)
* all pages in one picture ({name}`LeAnTeX.Backend.svgCombined`)
* an HTML page of sheets ({name}`LeAnTeX.Backend.htmlPages`).

The command `leantex-render --document FILE OUTDIR` writes all these forms. It also copies the fonts
that the HTML pages use into `OUTDIR/fonts/`, with their license files. You can move the folder.
For files that agree with the manifest, the command supplies the license texts.
For other sets, supply the three notice files for a local copy. Check the license before you
share these files. Use `--font-url URL` to supply the fonts separately.

When you export a document again into the same folder, the
command removes the page files of the earlier export that the new export does not have. The export
writes a record of its pages, `.leantex-pages`, into the folder. The command removes only a
`page-N.svg` that the record of the earlier export lists. It does not remove another `page-N.svg`,
for example a file that you put there: it writes a warning that names the file. If the record is
missing or is not correct, the command removes no page. If the export fails before it moves files,
the earlier files stay. If it fails while it moves files, it moves the earlier files back. Do not
run two exports into one folder at the same time: the second export stops with an error. The section
*Documents* of `docs/back-ends.md` gives all the steps.

The caller supplies the images. `LeAnTeX.Text.Settings.images` gives the bytes for a path that
the document names. The path must first pass the check of {ref "untrusted"}[Untrusted Input]. A
document never reads a file itself. Its output never depends on the clock: `\today` prints
`Settings.today`.

```lean
def listsSource : String := r#"\documentclass{article}
\begin{document}
\section*{Lists and a table}
\begin{enumerate}
\item First, a numbered item.
\item Second, with a nested list:
  \begin{itemize}
  \item a bullet,
  \item another one.
  \end{itemize}
\end{enumerate}
\begin{center}
\begin{tabular}{|l|c|r|}
\hline
Left & Centre & Right \\
\hline
a & b & c \\
\multicolumn{2}{|l|}{two columns} & 3 \\
\hline
\end{tabular}
\end{center}
\begin{description}
\item[Term] its description.
\end{description}
\end{document}
"#

open LeAnTeX.Backend in
def listsPages (fonts : Fonts) : Except String (Array String) :=
  match LeAnTeX.Doc.typesetDocument listsSource fonts.resolver with
  | .ok doc => .ok (svgPages fonts.set doc "Lists and a table")
  | .error e => .error s!"at {e.pos}: {e.message}"
```

:::pagesOf listsPages
Nested lists with the labels and indents of the class, a `tabular` with rules and
`\multicolumn`, and a description list.
:::

# What a Document Can Use
%%%
tag := "documents-supported"
%%%

This section is quoted from the document of the document layer, as it is committed:

{quoteSection "docs/documents.md" "What a document can use"}

The document layer sets the alignments of amsmath row by row, as amsmath builds them:

{quoteSection "docs/documents.md" "amsmath's alignments"}

# What a Full LaTeX Has That This Does Not
%%%
tag := "documents-unsupported"
%%%

{quoteSection "docs/documents.md" "What a full LaTeX has that this does not"}

LeAnTeX does not write PDF. The pages are SVG pictures and HTML sheets
({ref "back-ends"}[Back Ends]).
