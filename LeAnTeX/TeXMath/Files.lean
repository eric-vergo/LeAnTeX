/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Setup

/-!
# Metric files from a TeX installation

The Computer Modern and AMS metric files are not part of this library. A program that wants
the formula boxes of TeX reads these files from a TeX installation. `readTfmDirs` looks for each
file of `mathTfmNames` in the given directories and reads it from the first directory that has
it. It reads at most `maxTfmBytes` bytes. If a file fails the checks of the reader,
`readTfmDirs` leaves it out and records its error.

## Main definitions

* `texLiveTfmDirs`: the directories of the metric files of the TeX Live trees in a folder.
* `defaultTfmDirs`: these directories for the folders where TeX Live's installer and the packages
  of Debian and Ubuntu put TeX Live.
* `readTfmDirs`: the metric files that it finds, reads and checks.
-/

namespace LeAnTeX.TeXMath

/-- The largest metric file that `readTfmDirs` reads, in bytes. The limit of TeX on the words
of a font is much lower. -/
def maxTfmBytes : Nat := 1048576

/-- The directories of the Computer Modern and AMS metric files of each TeX Live under `root`
(`/usr/local/texlive` by default): of `root` itself, if it has a folder `texmf-dist`, and of each
folder in it. These directories are
`texmf-dist/fonts/tfm/public/{cm, amsfonts/cmextra, amsfonts/symbols, amsfonts/euler}`. -/
def texLiveTfmDirs (root : System.FilePath := "/usr/local/texlive") :
    IO (Array System.FilePath) := do
  if !(← root.isDir) then return #[]
  let mut out := #[]
  for d in #[root] ++ (← root.readDir).map (·.path) do
    let t := d / "texmf-dist" / "fonts" / "tfm" / "public"
    for sub in ["cm", "amsfonts/cmextra", "amsfonts/symbols", "amsfonts/euler"] do
      if ← (t / sub).isDir then out := out.push (t / sub)
  return out

/-- The directories of the metric files that a program uses when the user names none: those of
`/usr/local/texlive`, where the installer of TeX Live puts one folder for each year, then those
of `/usr/share/texlive`, where the packages of Debian and Ubuntu put their one tree. -/
def defaultTfmDirs : IO (Array System.FilePath) := do
  return (← texLiveTfmDirs) ++ (← texLiveTfmDirs "/usr/share/texlive")

/-- The metric files of `mathTfmNames` that are in `dirs`, read and checked, and the refused
files with the reason. For each file, the first directory that has the file is used. -/
def readTfmDirs (dirs : Array System.FilePath) :
    IO (Std.HashMap String Tfm × Array String) := do
  let mut out : Std.HashMap String Tfm := {}
  let mut refused := #[]
  for n in mathTfmNames do
    for d in dirs do
      let p := d / (n ++ ".tfm")
      if !(← p.pathExists) then continue
      if (← p.metadata).byteSize.toNat > maxTfmBytes then
        refused := refused.push s!"{p}: larger than {maxTfmBytes} bytes"; break
      match Tfm.read (← IO.FS.readBinFile p) with
      | .ok t => out := out.insert n t
      | .error e => refused := refused.push s!"{p}: {e}"
      break
  return (out, refused)

end LeAnTeX.TeXMath
