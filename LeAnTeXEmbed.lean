/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Fonts.Sha256
import LeAnTeX.Fonts.Base64
import LeAnTeX.Fonts.Manifest

/-!
# The texts of the embedded fonts

The program `leantex-embed` prepares the font files for the library `LeAnTeXFonts`. The build
runs it before it compiles a module of that library (the target `fontText` of
`lakefile.lean`).

```
leantex-embed MANIFEST FONT-DIR OUT-DIR
```

For each font file (`*.otf`) that the manifest lists, the program reads the file from
`FONT-DIR`, compares its size and its SHA-256 with the manifest, and writes two files into
`OUT-DIR`:

* `NAME.b64`: the bytes of the file as Base64 text, on one line without a line end
* `NAME.sha256`: the SHA-256 of the bytes, as 64 hexadecimal digits without a line end.

Then it writes `OUT-DIR/STAMP`, which lists the names and the hashes. The program writes
nothing for a file that is different from its manifest row, and it fails. It also fails if
`FONT-DIR` has a font file that the manifest does not list. Thus a module of `LeAnTeXFonts`
compiles only from bytes that the manifest describes.

## Main definitions

* `LeAnTeXEmbed.run`: the work of the program.
-/

namespace LeAnTeXEmbed

open LeAnTeX.Fonts

/-- `true` if `name` is a plain file name: letters, digits, `-`, `.` and `_` only, and not a
name that starts with a period. The program reads and writes only such names. -/
def plainName (name : String) : Bool :=
  !name.isEmpty && !name.startsWith "." &&
    name.all fun c => (c.isAlphanum && c.toNat < 128) || c == '-' || c == '.' || c == '_'

/-- Checks the font files of `dir` against the manifest and writes their texts into `out` (see
the module docstring). The result is the problems. If there is a problem, nothing is written. -/
def run (manifest dir out : System.FilePath) : IO (Array String) := do
  let rows ← match manifestRows (← IO.FS.readFile manifest) with
    | .ok r => pure r
    | .error e => return #[e]
  let mut problems := #[]
  let mut files : Array (String × String × ByteArray) := #[]
  for (name, size, hash) in rows do
    if !plainName name then problems := problems.push s!"{name}: not a plain file name"; continue
    let path := dir / name
    if !(← path.pathExists) then problems := problems.push s!"{name}: missing"; continue
    let data ← IO.FS.readBinFile path
    if toString data.size != size then
      problems := problems.push s!"{name}: {data.size} bytes, the manifest gives {size}"
    else if sha256 data != hash then
      problems := problems.push s!"{name}: the SHA-256 is not that of the manifest"
    else files := files.push (name, hash, data)
  for e in ← dir.readDir do
    if e.fileName.endsWith ".otf" && !rows.any (·.1 == e.fileName) then
      problems := problems.push s!"{e.fileName}: not in the manifest"
  if !problems.isEmpty then return problems
  IO.FS.createDirAll out
  let mut stamp := ""
  for (name, hash, data) in files do
    IO.FS.writeFile (out / (name ++ ".b64")) (Base64.encode data)
    IO.FS.writeFile (out / (name ++ ".sha256")) hash
    stamp := stamp ++ s!"{name}\t{hash}\n"
  IO.FS.writeFile (out / "STAMP") stamp
  return #[]

end LeAnTeXEmbed

/-- The program (see the module docstring). -/
def main (args : List String) : IO UInt32 := do
  match args with
  | [manifest, dir, out] =>
    let problems ← LeAnTeXEmbed.run manifest dir out
    for p in problems do IO.eprintln s!"leantex-embed: {p}"
    return if problems.isEmpty then 0 else 1
  | _ =>
    IO.eprintln "usage: leantex-embed MANIFEST FONT-DIR OUT-DIR"
    return 2
