/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import VersoManual
import LeAnTeXManual.Meta
import LeAnTeXManual.AgreementMeta

open Verso.Genre Manual
open LeAnTeXManual

#doc (Manual) "Agreement with TeX and KaTeX" =>
%%%
tag := "agreement"
htmlSplit := .never
%%%

LeAnTeX is compared with three reference programs:

* KaTeX 0.19.1, for the parser and the KaTeX-compatible layout
* LuaLaTeX of TeX Live 2025, for the text layer, the TeX-rule layout and the document layer
* fontTools, for the font reader.

The comparisons use the answers of the reference programs as they were recorded and committed
in the repository. The tests do not run these programs. Each figure below is true only for the
committed corpora.

The sets of inputs have different relations to the development of the library:

* The parser, layout and text figures are given for the committed corpora only.
* The formula-box corpus and the reference documents were used while the code was written. The
  library was developed against them.
* The authors of the ten fresh documents and the two held-out sets did not read the code.
  The developers used all three sets to correct the library. These sets are regression tests.
  For the two held-out sets, a separate test checks each page break at a position in the source.

For the lines of a document that contain a formula, the comparison uses only the position of
the line. This includes three lines that use the KaTeX-compatible layout.
The table of the README gives these limits for each figure. This chapter quotes the
table, and then adds the table of the output of this build.

# The Figures as the README States Them
%%%
tag := "agreement-readme"
%%%

The section below is quoted from the `README.md` of the repository when the manual was built:

{quoteSection "README.md" "The figures, and how to reproduce them"}

# The Figures in This Build
%%%
tag := "agreement-this-build"
%%%

When this site was written, its build ran the LeAnTeX test driver. The test driver is
`leantex-test` in the root folder of the repository, the program that `lake test` runs. The
build read the output of the driver: its sentences, and its totals as typed fields
(`figure KEY VALUE`).

The table shows each figure of the README next to the sentence that the driver printed for it.
The build compares the numbers of the figure with the fields. Some numbers must have files of a
TeX installation: the Computer Modern metric files and the Latin Modern fonts. The build
compares these numbers only if the computer that built the site had these files.

The status column tells how much the build checked:

* *Regenerated*: each number in the README text is a field that this build checked.
* *Partly regenerated*: this build did not check some numbers. The status names these numbers.
* *Not regenerated*: this build checked no number. The README figure is then the committed
  record, not a result of this build.

The build fails in these conditions:

* A field that the build can check is missing or has a different value.
* The driver reports a regression against its committed baselines.
* The README section does not contain the text of a figure on this page.

The driver marks some lines as reported, not required. If one of these lines changes, the driver
does not fail, but this build fails.

{figureRuns}

The last row of the README table has two more comparisons. One compares the display list with
KaTeX in a browser. The other compares the rendered output with the output of LuaLaTeX. These
comparisons must have the built distribution of KaTeX and Chromium, or LuaLaTeX and macOS. They
are not part of `lake test`, and this build does not run them. Their figures are from their
last run. {file}`STATUS.md`, {file}`docs/display-list.md` and {file}`docs/back-ends.md` record
these figures. This page does not quote them.

# Text
%%%
tag := "agreement-text"
%%%

{quoteSection "docs/text.md" "Agreement with TeX"}

# Formula Boxes
%%%
tag := "agreement-math-boxes"
%%%

{quoteSection "docs/math-boxes.md" "How far apart they are"}

# Documents
%%%
tag := "agreement-documents"
%%%

{quoteSection "docs/documents.md" "Agreement with LuaLaTeX"}
