/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import VersoManual
import VersoManual.Html.Style
import LeAnTeXManual
import LeAnTeXManual.Style

/-!
# `leantex-manual`: write the manual's web site

`lake exe leantex-manual` (run in `manual/`) writes the site to `_out/html-multi`; the options
are Verso's (`manualMain`; `--output DIR` writes elsewhere). This file adds the configuration:

* the stylesheet of `LeAnTeXManual.Style`;
* the fonts the HTML samples load (`LeAnTeXManual.siteFonts`), copied from the repository's
  `fonts/newcomputermodern` into the site's `fonts/` folder after the pages are written;
* the footer: a link to the repository and the licence;
* no KaTeX: the manual's formulas are LeAnTeX's own pictures.

The pictures were made when the pages were elaborated (`LeAnTeXManual.Meta`); writing the site
typesets nothing.
-/

open Verso.Genre.Manual

/-- The footer of every page (raw HTML). -/
def footer : String :=
  s!"<footer class=\"ltx-footer\">LeAnTeX · \
    <a href=\"{LeAnTeXManual.repositoryUrl}\">Source</a> · Apache License 2.0 · every picture \
    in this manual was typeset by LeAnTeX when the manual was built</footer>"

/-- The manual's configuration. -/
def config : RenderConfig :=
  let base : RenderConfig := {}
  { base with
    htmlDepth := 2
    extraContents := base.extraContents.push (.raw footer)
    extraCss := (base.extraCss.insert ⟨Verso.Genre.Manual.Html.Css.referenceStyle⟩).insert
      ⟨LeAnTeXManual.css⟩
    sourceLink := some LeAnTeXManual.repositoryUrl
    issueLink := some (LeAnTeXManual.repositoryUrl ++ "/issues")
    sectionTocDepth := some 2
    rootTocDepth := some 1 }

/-- The output folder Verso's options name (`--output DIR`, default `_out`). -/
def outputDir : List String → System.FilePath
  | "--output" :: d :: _ => d
  | _ :: more => outputDir more
  | [] => "_out"

/-- The text of the `README.txt` that goes with the fonts of the site: what the files are, their
license and where the complete package is. -/
def fontReadme : String :=
  s!"These font files are unmodified files of New Computer Modern, version \
    {LeAnTeX.Fonts.packageVersion}, by Antonis Tsolomitis. They are here for the HTML samples of \
    the manual of LeAnTeX. This is a selection of the package: only the files that the samples \
    use. The files themselves are not changed and keep their names.\n\n\
    The fonts are distributed under the GUST Font License (GUST-FONT-LICENSE.txt), which is \
    the LaTeX Project Public License, version 1.3c or later (LPPL-1.3c.txt). License.txt is the \
    statement of the package about its licenses. Under the LPPL, a distribution of a part of \
    the work is a modified version: the change is this selection of files, and nothing else.\n\n\
    The complete, unmodified package is available at {LeAnTeX.Fonts.packageUrl}. Version \
    {LeAnTeX.Fonts.packageVersion}, as CTAN published it, is kept at {LeAnTeX.Fonts.archiveUrl} \
    (SHA-256 {LeAnTeX.Fonts.archiveSha256}).\n\
    The authors of the fonts give no support for this copy.\n"

/-- Copies the HTML samples' fonts into the written site, with the license files and a
`README.txt` beside them, as `leantex-render` does for an exported page. -/
def copyFonts (out : System.FilePath) : IO Unit := do
  let root ← LeAnTeXManual.repoRoot
  let dest := out / "html-multi" / "fonts"
  IO.FS.createDirAll dest
  for f in LeAnTeXManual.siteFonts do
    let bytes ← IO.FS.readBinFile (root / "fonts" / "newcomputermodern" / f)
    IO.FS.writeBinFile (dest / f) bytes
  for (name, text) in LeAnTeX.Fonts.licenseTexts do
    IO.FS.writeFile (dest / name) text
  IO.FS.writeFile (dest / "README.txt") fontReadme

/-- Writes the site, then the fonts its HTML samples load. -/
def main (args : List String) : IO UInt32 := do
  let code ← manualMain (%doc LeAnTeXManual) (options := args) (config := config)
  if code == 0 then copyFonts (outputDir args)
  return code
