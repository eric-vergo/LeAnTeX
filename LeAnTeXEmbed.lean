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
runs it before it compiles a module of that library, and again when a font file, the manifest
or the program changes (the target `fontText` of `lakefile.lean`).

```
leantex-embed MANIFEST FONT-DIR OUT-DIR
```

For each font file (`*.otf`) that the manifest lists, the program reads the file from
`FONT-DIR`, compares its size and its SHA-256 with the manifest, and writes `NAME.b64` into
`OUT-DIR`: the bytes of the file as Base64 text, on one line without a line end. Then it writes
`OUT-DIR/STAMP`, which lists the names and the hashes.

The program fails, and writes no text, in each of these cases:

* a file is different from its manifest row, or is missing
* the manifest lists a name two times
* `FONT-DIR` has a font file that the manifest does not list. A font file is a file with one
  of the extensions of `fontExtensions`, in upper or lower case, in the folder or in a folder
  below it.

When it succeeds, it removes from `OUT-DIR` each `*.b64` and `*.sha256` file that is not the
text of a listed font, so the folder never has the text of a font that left the manifest.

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

/-- The extensions of font files, in lower case. -/
def fontExtensions : List String := ["otf", "ttf", "ttc", "otc", "woff", "woff2", "pfb", "dfont"]

/-- The files below `dir`, with their paths below it (at most 64 levels and 100000 entries). -/
def filesBelow (dir : System.FilePath) : IO (Array (System.FilePath × String)) := do
  let mut out := #[]
  let mut todo : Array (System.FilePath × String × Nat) := #[(dir, "", 0)]
  for _ in [0:100000] do
    let some (d, pre, depth) := todo.back? | break
    todo := todo.pop
    for e in ← d.readDir do
      let rel := pre ++ e.fileName
      if (← e.path.symlinkMetadata).type == .dir then
        if depth < 64 then todo := todo.push (e.path, rel ++ "/", depth + 1)
      else out := out.push (e.path, rel)
    if out.size > 100000 then break
  return out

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
  for (_, rel) in ← filesBelow dir do
    let ext := ((rel.splitOn ".").getLast?.getD "").toLower
    if fontExtensions.contains ext && !rows.any (·.1 == rel) then
      problems := problems.push s!"{rel}: a font file that the manifest does not list"
  if !problems.isEmpty then return problems
  IO.FS.createDirAll out
  let mut stamp := ""
  for (name, hash, data) in files do
    IO.FS.writeFile (out / (name ++ ".b64")) (Base64.encode data)
    stamp := stamp ++ s!"{name}\t{hash}\n"
  -- no text stays for a font that the manifest does not list
  for e in ← out.readDir do
    let stale := e.fileName.endsWith ".sha256" ||
      (e.fileName.endsWith ".b64" && !files.any fun (n, _, _) => n ++ ".b64" == e.fileName)
    if stale then IO.FS.removeFile e.path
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
