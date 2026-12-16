/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import VersoManual
import VersoManual.Html.Style
import LeAnTeXManual
import LeAnTeXManual.Style
import LeAnTeXManual.ApiMeta

/-!
# `leantex-manual`: write the manual's web site

`lake exe leantex-manual` (run in `manual/`) writes the site to `_out/html-multi`; the options
are Verso's (`manualMain`; `--output DIR` writes elsewhere). This file adds the configuration:

* the stylesheet of `LeAnTeXManual.Style`;
* the fonts the HTML samples load (`LeAnTeXManual.siteFonts`), copied from the repository's
  `fonts/newcomputermodern` into the site's `fonts/` folder after the pages are written;
* the footer: a link to the repository and the licence;
* no KaTeX: the manual's formulas are LeAnTeX's own pictures.

For a release, set `LEANTEX_MANUAL_REVISION` to the complete Git commit hash for both the
build and the executable. The checkout must be clean at that revision. A local preview omits
this variable and links to the default branch.

The pictures were made when the pages were elaborated (`LeAnTeXManual.Meta`); writing the site
typesets nothing.
-/

open Verso.Genre.Manual

/-- The footer of every page (raw HTML). -/
def footer : String :=
  let repo := LeAnTeXManual.repositoryUrl
  let rev := LeAnTeXManualInputs.revision
  let source := if rev == "main" then
      s!"Local preview · <a href=\"{repo}\">Source on main</a> · checkout revision unverified"
    else s!"Source <a class=\"ltx-revision\" href=\"{repo}/commit/{rev}\">{rev}</a>"
  s!"<footer class=\"ltx-footer\">LeAnTeX · {source} · Apache License 2.0 · every picture \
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

/-- A release generator carries the source inventory independently of the output folder. -/
private def builtInventory : String :=
  leantex_source_inventory%

/-- The same byte check as the build, independent of scripts in the runtime directory. -/
private def inputCheck : String := include_str "../tools/check-manual-inputs.py"

/-- Require the executable, release request and verified checkout to agree. -/
private def checkRevision : IO Unit := do
  let rev := LeAnTeXManualInputs.revision
  unless (← IO.getEnv "LEANTEX_MANUAL_REVISION").getD "main" == rev do
    throw (IO.userError "the manual executable has a different source revision")
  if rev != "main" then
    discard <| IO.Process.run {
      cmd := "python3", cwd := ← LeAnTeXManual.repoRoot,
      args := #["-I", "-c", inputCheck, rev] }

/-- Print the compiled release inventory on request, or write the site and its fonts. -/
def main (args : List String) : IO UInt32 := do
  checkRevision
  if args == ["--source-inventory"] then
    if builtInventory.isEmpty then
      throw (IO.userError "a local preview has no verified source inventory")
    IO.print builtInventory
    return 0
  let code ← manualMain (%doc LeAnTeXManual) (options := args) (config := config)
  if code == 0 then copyFonts (outputDir args)
  checkRevision
  return code
