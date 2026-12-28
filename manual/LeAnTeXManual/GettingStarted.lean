/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Getting Started" =>
%%%
tag := "getting-started"
htmlSplit := .never
%%%

LeAnTeX is a library. A Lean program imports LeAnTeX and calls its functions. This chapter
adds LeAnTeX to a Lake project. Then it typesets a formula, a paragraph and a short document,
and writes each one as an SVG picture.

When the manual is built, Lean compiles each Lean code block on this page. The Lake
configuration is shown as text and is not compiled. Each picture is the result of the code
above it, with the fonts in the repository, when the manual was built.

# Adding LeAnTeX to a Project
%%%
tag := "add-dependency"
%%%

LeAnTeX is a Lake package with the name `leantex`. It has two libraries:

* `LeAnTeX` contains all the code.
* `LeAnTeXFonts` contains the font files as values of a program. {ref "labels"}[Labels, Built-in
  Fonts and Pieces] tells how to use it.

The two libraries use only the Lean libraries `Init` and `Std`. Thus, a program that cannot import
the `Lean` package can use LeAnTeX. A program that must stay small can also use LeAnTeX.

LeAnTeX is written for the Lean version in its {file}`lean-toolchain` file. A project that
uses LeAnTeX as a dependency uses the same toolchain. The command `lake new` writes the version
of your default Lean into a new project. That version can be different. Thus, give the version when
you make a project, for example with the name `myproject`:

```
lake +leanprover/lean4:v4.36.0 new myproject
```

For a project that you have, write this line in its file {file}`lean-toolchain`:

```
leanprover/lean4:v4.36.0
```

To add LeAnTeX to a `lakefile.lean`, write this line:

```
require leantex from git "https://github.com/eric-vergo/LeAnTeX.git" @ "main"
```

To add LeAnTeX to a `lakefile.toml`, write these lines:

```
[[require]]
name = "leantex"
git = "https://github.com/eric-vergo/LeAnTeX.git"
rev = "main"
```

To use one revision, replace `main` with the commit hash of that revision.

The command `import LeAnTeX` imports the library `LeAnTeX`. This library has these parts:

* the parser and the KaTeX-compatible layout (`LeAnTeX.parse`, `LeAnTeX.layout`)
* the TeX-rule layout (`LeAnTeX.TeXMath`)
* the text layer and the document layer (`LeAnTeX.Text`, `LeAnTeX.Doc`)
* the font reader (`LeAnTeX.OpenType`)
* the back ends (`LeAnTeX.Backend`).

The back ends draw with the New Computer Modern fonts. The repository contains these fonts in
{file}`fonts/newcomputermodern`. {ref "fonts"}[Fonts and Metrics] tells which files are there
and under which license.

A program can get the fonts in two ways. With `import LeAnTeXFonts`, the fonts are in the program,
and the program reads no font file. If you run a file with `lake env lean`, first run
`lake build LeAnTeXFonts`, because `lake env lean` does not build a library.

Without this import, the program reads the font files at run time from a folder that it names.
The examples in this chapter use this way. Lake does not copy the font files into a dependent
project. Thus, the program must use one of these folders:

* the copy in the dependency, `.lake/packages/leantex/fonts/newcomputermodern`
* a copy of the files that the program supplies.

# Parsing and Laying Out a Formula
%%%
tag := "first-formula"
%%%

The math layer does not use fonts. The function `LeAnTeX.parse` is a port of the KaTeX parser. It
returns a parse tree or an error. {ref "agreement"}[Agreement with TeX and KaTeX] gives the
formulas for which the tree or the error was compared with KaTeX:

```lean (name := parseOk)
#eval match (LeAnTeX.parse "\\frac{a}{b}^2").result with
  | .ok tree => s!"{tree.size} node(s) at the top"
  | .error e => e.message
```

```leanOutput parseOk
"1 node(s) at the top"
```

```lean (name := parseErr)
#eval match (LeAnTeX.parse "\\frac{a}").result with
  | .ok _ => "parsed"
  | .error e => e.message
```

```leanOutput parseErr
"KaTeX parse error: Unexpected end of input in a macro argument, expected '}' at end of input: \\frac{a}"
```

The function `LeAnTeX.layout` parses the formula and lays it out into a box tree, as KaTeX does.
Then `LeAnTeX.DisplayList.ofBox` changes the box tree into glyphs, rules and paths at their
positions. All back ends draw this neutral form:

```lean (name := layoutEx)
#eval match (LeAnTeX.layout "\\frac{a}{b}^2").result with
  | .ok box =>
    let items := (LeAnTeX.DisplayList.ofBox box).items
    let glyphs := items.filterMap fun
      | LeAnTeX.Item.glyph _ c .. => some c
      | _ => none
    let rules := items.filter fun
      | LeAnTeX.Item.rule .. => true
      | _ => false
    s!"glyphs {glyphs.toList}, {rules.size} rule(s)"
  | .error _ => "not laid out"
```

```leanOutput layoutEx
"glyphs [b, a, 2], 1 rule(s)"
```

# A Formula as SVG
%%%
tag := "formula-svg"
%%%

The function `LeAnTeX.Backend.render` typesets a source and writes it as an SVG picture. With
`html := true`, it writes an HTML page. With `math := true`, the source is one formula in
display mode:

```lean
open LeAnTeX.Backend in
def eulerSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts "e^{i\\pi} + 1 = 0" { math := true }
```

:::svgOf eulerSvg
The picture that `eulerSvg` returned when this manual was built. Its glyphs are outlines of
New Computer Modern Math, at the positions that the KaTeX layout gives.
:::

A program reads the fonts one time and writes the picture to a file. In this example, the
program reads the copy of the fonts in the dependency:

```lean
open LeAnTeX.Backend in
def writeEuler : IO Unit := do
  let (fonts, missing) ← Fonts.load ".lake/packages/leantex/fonts/newcomputermodern"
  unless missing.isEmpty do
    throw (IO.userError s!"fonts missing or unreadable: {missing}")
  match eulerSvg fonts with
  | .ok svg => IO.FS.writeFile "euler.svg" svg
  | .error (pos, msg) => IO.eprintln s!"at {pos}: {msg}"
```

`Fonts.load` returns the fonts that it read and the names of the files that it cannot read.
The picture does not refer to a font file. Each glyph that the picture uses is defined one
time in the picture. Thus, the picture does not depend on the fonts of a system.

An error has a position in the source and a message. For a formula (`math := true`), the
position is the position that KaTeX gives, a UTF-16 offset. A character outside the Basic
Multilingual Plane, such as `𝑥`, counts as two. For text, the position is a character offset.

# A Paragraph
%%%
tag := "first-paragraph"
%%%

Without `math := true`, `render` reads the source as LaTeX text. It breaks the paragraphs into
lines with the line-breaking algorithm of TeX and hyphenates words as TeX does. It uses the
text fonts of New Computer Modern and the ten-point defaults of the `article` class. With these
defaults, a line is 345 pt wide:

```lean
open LeAnTeX.Backend in
def paragraphSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts r#"A \emph{typesetter} decides where every character goes.
It reads the whole paragraph before it breaks a single line, and it chooses
the breaks that space all the lines most evenly; a formula such as
$\sum_{k=1}^n k = n(n+1)/2$ is set in the line like a word, and a long word
such as incomprehensibility may be hyphenated where the patterns allow."#
```

:::svgOf paragraphSvg
The paragraph that `paragraphSvg` returned.
:::

# A Small Document
%%%
tag := "first-document"
%%%

The document layer reads a full LaTeX file of the `article` class and returns its pages.
`LeAnTeX.Doc.typesetDocument` must have the font resolver of the text layer.
`LeAnTeX.Backend.svgPages` draws each page as an SVG picture with the size of the paper:

```lean
def noteSource : String := r#"\documentclass{article}
\usepackage{amsthm}
\newtheorem{theorem}{Theorem}
\begin{document}
\title{A Short Note}
\author{A. Writer}
\date{1 May 2025}
\maketitle
\section{Sums}\label{sec:sums}
The sum of the first $n$ odd numbers is a square.\footnote{Draw the squares.}
\begin{theorem}\label{thm:odd}
For every $n \ge 1$,
\[ \sum_{k=1}^{n} (2k - 1) = n^2. \]
\end{theorem}
\begin{proof}
Each odd number adds an L-shaped border to the square before it.
\end{proof}
Theorem~\ref{thm:odd} in Section~\ref{sec:sums} needs no algebra:
\begin{itemize}
\item one dot,
\item three more around it,
\item five more around those.
\end{itemize}
\end{document}
"#

open LeAnTeX.Backend in
def notePages (fonts : Fonts) : Except String (Array String) :=
  match LeAnTeX.Doc.typesetDocument noteSource fonts.resolver with
  | .ok doc => .ok (svgPages fonts.set doc "A Short Note")
  | .error e => .error s!"at {e.pos}: {e.message}"
```

:::pagesOf notePages
The pages that `notePages` returned. The US letter page has the title block, the numbered
section, the footnote at the bottom, the theorem, and the proof with its end mark. It also has
the list, the resolved cross-references and the page number.
:::

The KaTeX-compatible layout set the formula on this page, because the program gives no TeX
metric files. You can give the Computer Modern metric files of a TeX installation
(`LeAnTeX.Text.Settings.mathTfms`). Then the document layer lays out formulas with the rules of
TeX. If these rules do not build a formula, the document layer uses the KaTeX-compatible layout
for that formula. It also gives a warning. {ref "math"}[Math] tells which formulas these are.

# A Complete Program
%%%
tag := "first-program"
%%%

The functions above make a program. Its `main` function does these steps:

1. It reads the fonts of the dependency.
2. It writes the formula and the note as SVG files.
3. It writes an HTML page, with the fonts that the page uses next to it.
4. It writes the notice and the license texts of the fonts next to the fonts.

On this page, `main` is in a namespace, because the manual is also a program with a `main`. In
the `Main.lean` file of a project, `main` is at the root.

```lean
namespace FirstProgram

/-- The dependency's fonts, where Lake puts them in a project that
requires LeAnTeX, relative to the project's root. -/
def fontDir : System.FilePath := ".lake/packages/leantex/fonts/newcomputermodern"

open LeAnTeX.Backend in
/-- Writes the files into the folder `out`, with the fonts of `fontDir`. -/
def writeAll (fontDir out : System.FilePath) : IO UInt32 := do
  let (fonts, missing) ← Fonts.load fontDir
  unless missing.isEmpty do
    IO.eprintln s!"fonts missing or unreadable in {fontDir}: {missing}"
    return 1
  IO.FS.createDirAll (out / "fonts")
  -- a picture holds the outlines of its glyphs: it needs no font file afterwards
  match eulerSvg fonts with
  | .ok svg => IO.FS.writeFile (out / "euler.svg") svg
  | .error (pos, msg) => IO.eprintln s!"euler: at {pos}: {msg}"; return 1
  match notePages fonts with
  | .ok pages =>
    for h : i in [0:pages.size] do
      IO.FS.writeFile (out / s!"note-{i + 1}.svg") pages[i]
  | .error e => IO.eprintln s!"note: {e}"; return 1
  -- an HTML page sets its text in the fonts: the browser loads them from `fontUrl`, a URL
  -- relative to the page, so the files that the page names are copied there
  let page := render fonts "The sum $\\sum_{k=1}^n (2k-1) = n^2$ is a square."
    { html := true, fontUrl := "fonts" }
  let html ← match page with
    | .ok html => pure html
    | .error (pos, msg) => IO.eprintln s!"sum: at {pos}: {msg}"; return 1
  IO.FS.writeFile (out / "sum.html") html
  let mut names := #[]
  for e in ← fontDir.readDir do
    if e.fileName.endsWith ".otf" && html.contains s!"fonts/{e.fileName}" then
      IO.FS.writeBinFile (out / "fonts" / e.fileName) (← IO.FS.readBinFile e.path)
      names := names.push e.fileName
  -- the license of the fonts: who gets the files gets the notice and the texts with them
  let which := s!"The files are a selection of the files of the package: \
    {", ".intercalate names.toList}."
  IO.FS.writeFile (out / "fonts" / "README.txt") (LeAnTeX.Fonts.noticeWith which)
  for (name, text) in LeAnTeX.Fonts.licenseTexts do
    IO.FS.writeFile (out / "fonts" / name) text
  return 0

def main : IO UInt32 := writeAll fontDir "out"

end FirstProgram
```

The `lakefile.lean` of the project names the program. On this page, the Lake configuration is
shown as text and is not compiled:

```
lean_exe «first-program» where
  root := `Main
```

Run `lake exe first-program` in the root folder of the project. The font folder above is
relative to this root folder. The program writes `out/euler.svg`, `out/note-1.svg`,
`out/sum.html` and `out/fonts/`.

The fonts have the GUST Font License. If you give the font files to other persons, for example on a
web server, you must give the notice and the license texts with them. Keep the files of
`out/fonts/` together. The file {file}`docs/font-licence-summary.md` gives the reasons.

The HTML page refers to each font that it uses as `fonts/NAME.otf`, relative to the page. If
the server keeps the page and its fonts in different folders, give the URL of the font folder
as `fontUrl`. This URL can be absolute or relative to the page. The pictures do not refer to a
file.

# Where to Go Next
%%%
tag := "next"
%%%

* {ref "math"}[Math] — the two math layouts, the input that each layout accepts, and how one
  layout replaces the other.
* {ref "text"}[Text and Line Breaking] and {ref "documents"}[Documents] — the parts of LaTeX
  that LeAnTeX reads, and the parts that it does not read.
* {ref "untrusted"}[Untrusted Input] — the limits on the work for a source from an unknown
  person.
* {ref "agreement"}[Agreement with TeX and KaTeX] — what was compared, on which inputs, and with
  what result.
