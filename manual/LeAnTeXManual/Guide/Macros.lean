/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "Macros" =>
%%%
tag := "macros"
htmlSplit := .never
%%%

You can give macros in three places:

* to the math parser, as settings
* in a formula
* in the text of a paragraph or a document.

The formulas of a text can use the macros that the text defines.

# In Formulas
%%%
tag := "macros-math"
%%%

The math parser is the parser of KaTeX, with the macro expander of KaTeX. The commands
`\def`, `\gdef`, `\newcommand`, `\renewcommand`, `\providecommand`, `\let` and the other macro
commands of KaTeX work as in KaTeX. The built-in macros of KaTeX are defined. A program can also
give macros in `LeAnTeX.Settings.macros`, as names and bodies, as the `macros` option of KaTeX
does:

```lean (name := macroSetting)
#eval [#[], #[("\\RR", "\\mathbb{R}")]].map fun ms =>
  match (LeAnTeX.parse "\\RR^n" { macros := ms }).result with
  | .ok tree => s!"parsed: {tree.size} node(s)"
  | .error e => e.message
```

```leanOutput macroSetting
["KaTeX parse error: Undefined control sequence: \\RR at position 1: \\̲R̲R̲^n", "parsed: 1 node(s)"]
```

```lean (name := macroInFormula)
#eval match (LeAnTeX.parse "\\newcommand{\\sq}[1]{#1^2} \\sq{x} + \\sq{y}").result with
  | .ok tree => s!"{tree.size} nodes"
  | .error e => e.message
```

```leanOutput macroInFormula
"3 nodes"
```

The expansion has limits. `Settings.maxExpand` counts expansions, as in KaTeX.
`Settings.maxTokens`, which only LeAnTeX has, counts the tokens that the expansions make
({ref "untrusted"}[Untrusted Input]).

# In Text and Documents
%%%
tag := "macros-text"
%%%

The text layer expands these user commands of LaTeX:

* `\newcommand`, `\renewcommand` and `\providecommand`, with up to nine parameters and an
  optional first parameter
* `\def` with undelimited parameters.

Definitions are local to groups, as in TeX. A document can also use `\newenvironment` and
`\renewenvironment`. The text layer does not have the programming layer of TeX: `\let`,
`\edef`, `\expandafter`, conditionals, registers, `\catcode`, delimited parameters and
`\csname` ({ref "text-unsupported"}[What It Does Not Do]).

```lean
open LeAnTeX.Backend in
def macrosSvg (fonts : Fonts) : Except (Nat × String) String :=
  render fonts r#"\newcommand{\R}{\mathbb{R}}
\newcommand{\norm}[1]{\left\lVert #1 \right\rVert}
\newcommand{\term}[1]{\emph{#1}}
\newcommand{\greet}[2][friend]{Hello, #1 and #2!}
A \term{norm} on a vector space $V$ over $\R$ is a function
$\norm{\cdot} : V \to \R$ with $\norm{x + y} \le \norm{x} + \norm{y}$;
the macros of the text work in its formulas.
\greet{reader} \greet[dear]{patient reader}"#
```

:::svgOf macrosSvg
Macros that the text defines and uses in the text and in its formulas. `\greet` has an
optional first argument with the default `friend`.
:::

The expansion in the text layer also has limits. `LeAnTeX.Text.Settings.maxTokens` and
`maxExpansions` set the maximum number of tokens and of expansions for the full source.
