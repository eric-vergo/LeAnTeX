/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXManual.GettingStarted

/-!
# The program of Getting Started, run

The build of the manual runs the program that the page *Getting Started* shows, with the fonts of
the repository and a temporary folder. The build fails if the program fails, if it does not write
the files that the page names, if it copies a font that the page does not load, or if the notice
and the license texts are not beside the fonts.
-/

open LeAnTeXManual

/-- Runs the program in a temporary folder and checks what it wrote. -/
def LeAnTeXManual.checkFirstProgram : IO Unit := do
  let root ← repoRoot
  let fonts := root / "fonts"
  let names ← IO.FS.withTempDir fun out => do
    let status ← FirstProgram.writeAll (fonts / "newcomputermodern") out
    unless status == 0 do throw <| IO.userError s!"the program ended with status {status}"
    for f in ["euler.svg", "note-1.svg", "sum.html"] do
      unless ← (out / f).pathExists do throw <| IO.userError s!"the program did not write {f}"
    let html ← IO.FS.readFile (out / "sum.html")
    let names := (← (out / "fonts").readDir).map (·.fileName)
    let notice ← IO.FS.readFile (out / "fonts" / "README.txt")
    for f in names.filter (·.endsWith ".otf") do
      unless html.contains s!"fonts/{f}" && notice.contains f do
        throw <| IO.userError s!"the page or the notice does not name the font {f}"
    for (f, folder) in [("GUST-FONT-LICENSE.txt", fonts), ("LPPL-1.3c.txt", fonts),
        ("License.txt", fonts / "newcomputermodern")] do
      unless (← IO.FS.readFile (out / "fonts" / f)) == (← IO.FS.readFile (folder / f)) do
        throw <| IO.userError s!"the license text {f} is not that of the repository"
    return names
  unless names.any (·.endsWith ".otf") do throw <| IO.userError "the program copied no font"

run_cmd checkFirstProgram
