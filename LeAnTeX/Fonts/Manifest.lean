/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/

/-!
# The font manifest

`fonts/MANIFEST.tsv` lists each file of `fonts/newcomputermodern/` on one line: its name, its
size in bytes, its SHA-256 and its license, with tabs between them. The first line is a header.

## Main definitions

* `LeAnTeX.Fonts.manifestRows`: the rows of the font files (`*.otf`).
-/

namespace LeAnTeX.Fonts

/-- The rows of the manifest text that name font files: the name, the size in bytes and the
SHA-256. The first line is the header. A row with other than four fields is an error, and a
name that two rows have is an error. -/
def manifestRows (manifest : String) : Except String (Array (String × String × String)) := do
  let mut out := #[]
  let mut names : Array String := #[]
  for row in (manifest.splitOn "\n").drop 1 do
    let row := (row.dropEndWhile (· == '\r')).toString
    if row.isEmpty then continue
    match row.splitOn "\t" with
    | [name, size, hash, _license] =>
      if names.contains name then throw s!"manifest: {name} is listed two times"
      names := names.push name
      if name.endsWith ".otf" then out := out.push (name, size, hash)
    | _ => throw s!"manifest row: {row}"
  return out

end LeAnTeX.Fonts
