/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import Lake

/-!
# LeAnTeX's package

The library `LeAnTeX` (imports `Init` and `Std` only), the library `LeAnTeXFonts` (the font files
as values of the program) and the test executable that `lake test` runs: it checks the parser
and the layout against the recorded KaTeX fixtures and the committed baselines.
`leantex-display` prints display lists for the browser comparison; `leantex-typeset` typesets a
LaTeX file with the text layer; `leantex-render` writes a LaTeX fragment as SVG or HTML;
`leantex-embed` prepares the font files for `LeAnTeXFonts`.
-/

open Lake DSL

package leantex where
  version := v!"0.1.1"
  leanOptions := #[⟨`linter.missingDocs, true⟩, ⟨`autoImplicit, false⟩]

/-- The text of the GUST Font License, which `LeAnTeX.Fonts.Notice` holds. -/
input_file gustLicenseFile where
  path := "fonts/GUST-FONT-LICENSE.txt"
  text := true

/-- The text of the LaTeX Project Public License, which `LeAnTeX.Fonts.Notice` holds. -/
input_file lpplFile where
  path := "fonts/LPPL-1.3c.txt"
  text := true

/-- The package's statement of its licenses, which `LeAnTeX.Fonts.Notice` holds. -/
input_file packageLicenseFile where
  path := "fonts/newcomputermodern/License.txt"
  text := true

/-- The library. `LeAnTeX.Fonts.Notice` holds the texts of the three license files
(`include_str`), so the files are inputs of the library: Lake compiles it again when one of
them changes. -/
@[default_target]
lean_lib LeAnTeX where
  needs := #[gustLicenseFile, lpplFile, packageLicenseFile]

/-- The program that prepares the font files for `LeAnTeXFonts` (`LeAnTeXEmbed`). -/
lean_exe «leantex-embed» where
  root := `LeAnTeXEmbed

/-- The font files as Base64 texts in the build directory (`fonts/NAME.b64`), written by
`leantex-embed` after it compares each file with `fonts/MANIFEST.tsv`. The modules of
`LeAnTeXFonts` include these texts. The manifest and every file below
`fonts/newcomputermodern/` are inputs of the target, with the program: when one of them
changes, or a file is added or removed, the target runs again. It fails, and the modules do
not compile, when a file is different from its manifest row or is not listed. -/
target fontText pkg : System.FilePath := do
  let exe ← «leantex-embed».fetch
  let dir := pkg.dir / "fonts" / "newcomputermodern"
  let manifest := pkg.dir / "fonts" / "MANIFEST.tsv"
  let fonts ← inputDir dir false (fun _ => true)
  let inputs := (← inputTextFile manifest).mix fonts
  let out := pkg.buildDir / "fonts"
  -- `zipWith` keeps the traces of both jobs (`Job.add` keeps only the first)
  buildFileAfterDep (out / "STAMP") (exe.zipWith (fun e _ => e) inputs) (text := true) fun exe =>
    proc { cmd := exe.toString, args := #[manifest.toString, dir.toString, out.toString] }

/-- The font files of `fonts/newcomputermodern/` as values of the program, one module for each
file (`LeAnTeX.Fonts.builtin`), and the sets of them (`LeAnTeXFonts.Small`, `Sans`, `Mono`,
`Figure`, `Full`, `All`). The modules include the texts of the target `fontText`. The library has
every module below `LeAnTeXFonts`, so building it builds each of them, and its shared library
holds the code of each. The library is precompiled: where Lean evaluates code that uses the
built-in fonts while it elaborates a file (`#eval`, a Verso page), the fonts are decoded and read
by compiled code, whichever set the file imports. -/
@[default_target]
lean_lib LeAnTeXFonts where
  globs := #[.andSubmodules `LeAnTeXFonts]
  needs := #[fontText]
  precompileModules := true

lean_lib LeAnTeXTest

/-- Display lists as JSON, for the browser comparison of `tools/check-display.mjs`. -/
lean_exe «leantex-display» where
  root := `LeAnTeXTest.DisplayDump

/-- Typesets a LaTeX file with the text layer and prints its display list as text. -/
lean_exe «leantex-typeset» where
  root := `LeAnTeXTest.TypesetMain

/-- Typesets a LaTeX fragment and writes it as SVG or HTML. -/
lean_exe «leantex-render» where
  root := `LeAnTeXTest.RenderMain

/-- The test driver: `lake test` runs it from the repository root. It runs the command-line
programs on hostile sources and the font program on changed files, so they are built first. -/
@[test_driver]
lean_exe «leantex-test» where
  root := `LeAnTeXTest.Main
  needs := #[«leantex-typeset», «leantex-render», «leantex-embed»]
