/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX
import LeAnTeXFonts.All
import LeAnTeXTest.Cases

/-!
# The built-in fonts, the labels and their pieces

The checks of the code that needs no font file:

* **Base64 and SHA-256**: the vectors of RFC 4648 and FIPS 180-4, the round trip for each
  length class, the texts that `decode?` refuses, and the hashes that `/usr/bin/shasum` gives
  (where the machine has it).
* **The embedded files**: each file of `LeAnTeX.Fonts.allFiles` has the bytes of its file in
  `fonts/newcomputermodern/` and, in the source of its module, the SHA-256 of its manifest
  row. A text that was changed gives no bytes, no fonts and no identity.
* **`leantex-embed`**: the program refuses a font file with one changed byte, a font file that
  the manifest does not list (also `*.OTF`, and in a folder below), a missing font and a
  manifest with a name two times, and writes nothing; it removes the text of a font that is
  not listed.
* **The build**: the Lake target that runs `leantex-embed` runs again, and fails, after each of
  seven changes of the manifest or the font folder on a built tree (`wiringChecks`: the
  changes of `tools/font-tamper-check.sh`, which builds the whole library instead).
* **The loaders**: the fonts of `LeAnTeX.Backend.Fonts.load` and the built-in fonts give the
  same label, box and SVG picture for each label of the corpus (the formulas of the corpora in
  `$…$`, and the labels of `labels`).
* **Labels**: natural width, paragraph width, displayed formulas, errors and warnings.
* **The pieces**: the invariants (`Label.Piece.wellFormed`) for each label of the corpus and
  for generated formulas, the ids and their text forms, the lookups, the matching and the
  outlines.

## Main definitions

* `PureChecks.run`: the checks.
-/

namespace PureChecks

open LeAnTeX LeAnTeX.Backend LeAnTeX.Fonts

/-- The fonts of a built-in set, or no fonts if the set has a problem (a check fails then). -/
def fontsOf (set : Thunk (Except String Fonts)) : Fonts :=
  match set.get with
  | .ok f => f
  | .error _ => (Fonts.ofBytes fun _ => none).1

/-- Labels with text, sizes and font commands, beside the formulas of the corpora. -/
def labels : List String :=
  ["time (s)", "Area under $f(x) = \\frac{1}{1+x^2}$", "$x^2 + y^2 = z^2$",
    "\\textbf{bold} and \\textit{italic} with $\\alpha$", "first line\\\\second $\\sqrt{2}$",
    "fi fl ffi --- ``quoted''", "$\\sum_{k=1}^{n} k = \\frac{n(n+1)}{2}$", "",
    "\\textsf{sans} \\texttt{mono} {\\small small} {\\tiny tiny}",
    "$\\mathbb{R}^n \\to \\mathcal{C}$",
    "$\\left(\\begin{matrix}a&b\\\\c&d\\end{matrix}\\right)\\hat{x}\\overrightarrow{AB}$"]

/-- The formulas of a corpus as labels (`$…$`). A formula with a `$` is left out. -/
def corpusLabels (path : System.FilePath) : IO (Array String) := do
  let mut out := #[]
  for j in ← readJsonLines path do
    let some tex := (j.get? "tex").bind Json.getStr? | continue
    if (tex.splitOn "$").length == 1 then out := out.push s!"${tex}$"
  return out

/-- The comparison of the addresses of two values. -/
unsafe def sameObjectUnsafe {α : Type} (a b : α) : Bool := ptrAddrUnsafe a == ptrAddrUnsafe b

/-- `true` if two values are one object of the running program. In a proof it is `false`. -/
@[implemented_by sameObjectUnsafe] def sameObject {α : Type} (_ _ : α) : Bool := false

/-- Pseudo-random bytes: `n` bytes from a linear congruential generator. -/
def bytes (n : Nat) (seed : Nat := 1) : ByteArray := Id.run do
  let mut out := ByteArray.emptyWithCapacity n
  let mut x := seed
  for _ in [0:n] do
    x := (x * 1103515245 + 12345) % 2147483648
    out := out.push (x / 65536).toUInt8
  return out

/-- The checks of Base64. -/
def base64Checks : Array (String × Bool) := Id.run do
  let enc := fun (s : String) => Base64.encode s.toUTF8
  let mut cs : Array (String × Bool) := #[
    ("base64: the vectors of RFC 4648",
      enc "" == "" && enc "f" == "Zg==" && enc "fo" == "Zm8=" && enc "foo" == "Zm9v" &&
        enc "foob" == "Zm9vYg==" && enc "fooba" == "Zm9vYmE=" && enc "foobar" == "Zm9vYmFy"),
    ("base64: a length that is not a multiple of four is refused",
      (Base64.decode? "Zm9").isNone),
    ("base64: a character outside the alphabet is refused",
      (Base64.decode? "Zm9v!m9v").isNone && (Base64.decode? "Zm9vZm9-").isNone &&
        (Base64.decode? "Zm 9").isNone),
    ("base64: padding inside the text is refused", (Base64.decode? "Zg==Zm9v").isNone),
    ("base64: unused bits that are not zero are refused",
      (Base64.decode? "Zh==").isNone && (Base64.decode? "Zm9=").isNone),
    ("base64: a character outside the alphabet in the last group is refused, at each place",
      (Base64.decode? "!g==").isNone && (Base64.decode? "Z!==").isNone &&
        (Base64.decode? "Zm!=").isNone && (Base64.decode? "Zm9!").isNone &&
        (Base64.decode? "Zm9vZ!==").isNone && (Base64.decode? "Zg=v").isNone &&
        (Base64.decode? "Z!9v").isNone && (Base64.decode? "Zm9vZ!9v").isNone &&
        (Base64.decode? "!m9v").isNone),
    ("sha256: the vectors of FIPS 180-4",
      sha256 "abc".toUTF8 == "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" &&
        sha256 ByteArray.empty ==
          "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" &&
        sha256 "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq".toUTF8 ==
          "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1")]
  let mut ok := true
  for n in [0:70] do
    let b := bytes n (n + 7)
    if (Base64.decode? (Base64.encode b)).map (·.data) != some b.data then ok := false
  cs := cs.push ("base64: decoding the text of bytes gives the bytes, for 0 to 69 bytes", ok)
  return cs

/-- The checks of the embedded files against the directory and the manifest. -/
def embeddedChecks (dir : System.FilePath) : IO (Array (String × Bool)) := do
  let rows ← match manifestRows (← IO.FS.readFile "fonts/MANIFEST.tsv") with
    | .ok r => pure r
    | .error _ => pure #[]
  let mut cs : Array (String × Bool) := #[]
  cs := cs.push ("embedded: the files are the font rows of the manifest, in order",
    !rows.isEmpty && (allFiles.map (·.name)) == (rows.map (·.1)).toList)
  let onDisk := ((← dir.readDir).map (·.fileName)).filter (·.endsWith ".otf")
  cs := cs.push ("embedded: each font file of the directory has its module",
    onDisk.all fun n => allFiles.any (·.name == n))
  let mut identity := "New Computer Modern 8.1.1: "
  for f in allFiles do
    let data ← IO.FS.readBinFile (dir / f.name)
    let row := rows.find? (·.1 == f.name)
    cs := cs.push (s!"embedded: {f.name} has the bytes of its file, checked against its hash",
      f.bytes.get.toOption.map (·.data) == some data.data)
    cs := cs.push (s!"embedded: the module of {f.name} has the SHA-256 of the manifest",
      row.map (·.2.2) == some f.sha256)
    identity := identity ++ (if f.name == "NewCM08-Book.otf" then "" else ", ") ++
      s!"{f.name} {(row.map (·.2.2)).getD ""}"
  cs := cs.push ("embedded: the identity is the names and the whole hashes of the manifest",
    (verifiedIdentity allFiles).toOption == some identity)
  -- a text that is not the text of the bytes that the hash describes
  let other := Embedded.ofBase64 "NewCM10-Book.otf" newCM10Book.sha256 (Base64.encode (bytes 100))
  let broken := Embedded.ofBase64 "NewCM10-Book.otf" newCM10Book.sha256 "not Base64"
  let oneBit := Embedded.ofBase64 "NewCM10-Book.otf" newCM10Book.sha256
    ("B" ++ (newCM10BookText.drop 1).toString)
  cs := cs.push ("embedded: a text with other bytes gives no bytes",
    other.bytes.get.toOption.isNone && oneBit.bytes.get.toOption.isNone)
  cs := cs.push ("embedded: a text that is not Base64 gives no bytes, not empty bytes",
    broken.bytes.get.toOption.isNone)
  cs := cs.push ("embedded: a set with such a file gives no fonts and no identity",
    [other, broken, oneBit].all fun f =>
      (ofEmbedded (f :: defaultFiles.drop 1)).toOption.isNone &&
        (verifiedIdentity (defaultFiles ++ [f])).toOption.isNone)
  cs := cs.push ("embedded: each built-in set has its fonts",
    [builtin, builtinSmall, builtinSans, builtinMono, builtinFigure, builtinFull].all
      fun t => t.get.toOption.isSome)
  -- the bytes of a file are decoded and checked one time for the program, not for each set:
  -- each set has the same object for the file, so there are 29 such objects, not more
  let thunks := (defaultFiles ++ smallFiles ++ sansFiles ++ monoFiles ++ figureFiles ++
    fullFiles ++ allFiles).map (·.bytes)
  let distinct := thunks.foldl (init := ([] : List (Thunk (Except String ByteArray))))
    fun seen t => if seen.any (sameObject t) then seen else t :: seen
  cs := cs.push (s!"embedded: the checked bytes of a file are one object in all sets \
    ({distinct.length} objects for 29 files)", distinct.length == 29)
  cs := cs.push ("embedded: the default set is the six files",
    defaultFiles.map (·.name) == ["NewCM10-Book.otf", "NewCM10-BookItalic.otf",
      "NewCM10-Bold.otf", "NewCM10-BoldItalic.otf", "NewCMMath-Book.otf", "NewCMMath-Bold.otf"])
  cs := cs.push ("embedded: the full set is the files that the loader reads, and the sans math",
    (Text.newComputerModernFiles.map (· ++ ".otf") ++ mathFiles ++ [sansMathFile]).all
      (fun n => fullFiles.any (·.name == n)) && fullFiles.length == 19 &&
      figureFiles.length == 15)
  let has := fun (t : String) => (notice.splitOn t).length > 1
  cs := cs.push ("notice: the package and its version, the unmodified selection, the licenses, \
    the place of the complete package and no support",
    has "New Computer Modern, version 8.1.1" && has "Antonis Tsolomitis" && has "unmodified" &&
      has "selection" && has "GUST Font License" && has "LaTeX Project Public License" &&
      has "https://ctan.org/pkg/newcomputermodern" && has "give no support" &&
      has archiveUrl && has archiveSha256 && archiveSha256.length == 64)
  cs := cs.push ("notice: the notice of a set names its files",
    ((noticeFor defaultFiles).splitOn "NewCM10-Book.otf, NewCM10-BookItalic.otf").length > 1)
  cs := cs.push ("notice: the license texts are those of the files",
    gustFontLicense == (← IO.FS.readFile "fonts/GUST-FONT-LICENSE.txt") &&
      lppl == (← IO.FS.readFile "fonts/LPPL-1.3c.txt") &&
      packageLicense == (← IO.FS.readFile "fonts/newcomputermodern/License.txt") &&
      licenseTexts.length == 3)
  -- SHA-256 against a program that is not this library
  if ← System.FilePath.pathExists "/usr/bin/shasum" then
    let mut same := true
    for n in ["NewCM10-Book.otf", "NewCMMath-Bold.otf", "NewCMMono10-Regular.otf"] do
      let r ← IO.Process.output
        { cmd := "/usr/bin/shasum", args := #["-a", "256", (dir / n).toString] }
      let theirs := (r.stdout.splitOn " ").headD ""
      if theirs != sha256 (← IO.FS.readBinFile (dir / n)) then same := false
    cs := cs.push ("sha256: the hashes of three font files are those of /usr/bin/shasum", same)
  else IO.println "  sha256: /usr/bin/shasum is not on this machine; the comparison is skipped"
  return cs

/-- Runs `leantex-embed` on a copy of two font files in a private folder, with `change` applied
to the copy. The result is the exit code and `true` if the program wrote a file. -/
def embedOn (dir : System.FilePath) (tag : String)
    (change : System.FilePath → IO Unit) : IO (UInt32 × Bool) := do
  let tmp := (← IO.FS.createTempDir)
  try
    let fonts := tmp / "fonts"
    let out := tmp / "out"
    IO.FS.createDirAll fonts
    let names := ["NewCMMono10-Regular.otf", "NewCMMono10-Book.otf"]
    for n in names do IO.FS.writeBinFile (fonts / n) (← IO.FS.readBinFile (dir / n))
    let rows := (← IO.FS.lines "fonts/MANIFEST.tsv").toList
    let kept := rows.take 1 ++ rows.filter fun r => names.any fun n => r.startsWith (n ++ "\t")
    let kept := if tag == "twice" then kept ++ kept.drop 1 else kept
    -- a size that is one more than the size of the file, with the right hash
    let kept := if tag == "size" then kept.map fun r => match r.splitOn "\t" with
        | [n, size, h, l] => "\t".intercalate [n, toString (size.toNat?.getD 0 + 1), h, l]
        | _ => r
      else kept
    IO.FS.writeFile (tmp / "MANIFEST.tsv") ("\n".intercalate kept ++ "\n")
    change fonts
    -- a text that an earlier run left, of a font that is not listed
    if tag == "stale" then
      IO.FS.createDirAll out
      IO.FS.writeFile (out / "Old.otf.b64") "AAAA"
      IO.FS.writeFile (out / "Old.otf.sha256") "0"
    let r ← IO.Process.output
      { cmd := ".lake/build/bin/leantex-embed"
        args := #[(tmp / "MANIFEST.tsv").toString, fonts.toString, out.toString] }
    let wrote := (← out.pathExists) && (← (out / "STAMP").pathExists)
    if tag == "stale" then
      return (r.exitCode, wrote && !(← (out / "Old.otf.b64").pathExists) &&
        !(← (out / "Old.otf.sha256").pathExists) &&
        (← (out / "NewCMMono10-Book.otf.b64").pathExists))
    if tag == "show" then IO.println r.stderr
    return (r.exitCode, wrote)
  finally IO.FS.removeDirAll tmp

/-- The checks of `leantex-embed`. -/
def embedChecks (dir : System.FilePath) : IO (Array (String × Bool)) := do
  let good ← embedOn dir "" fun _ => pure ()
  let changed ← embedOn dir "" fun fonts => do
    let p := fonts / "NewCMMono10-Book.otf"
    let b ← IO.FS.readBinFile p
    IO.FS.writeBinFile p (b.set! 1000 (b.get! 1000 + 1))
  let extra ← embedOn dir "" fun fonts => do
    IO.FS.writeBinFile (fonts / "Other.otf")
      (← IO.FS.readBinFile (fonts / "NewCMMono10-Book.otf"))
  let missing ← embedOn dir "" fun fonts => IO.FS.removeFile (fonts / "NewCMMono10-Book.otf")
  let copy := fun (fonts : System.FilePath) (to : System.FilePath) => do
    IO.FS.writeBinFile (fonts / to) (← IO.FS.readBinFile (fonts / "NewCMMono10-Book.otf"))
  let upper ← embedOn dir "" fun fonts => copy fonts "Other.OTF"
  let ttf ← embedOn dir "" fun fonts => copy fonts "Other.ttf"
  let below ← embedOn dir "" fun fonts => do
    IO.FS.createDirAll (fonts / "sub")
    copy fonts ("sub" / "Other.otf")
  let twice ← embedOn dir "twice" fun _ => pure ()
  let stale ← embedOn dir "stale" fun _ => pure ()
  let size ← embedOn dir "size" fun _ => pure ()
  return #[
    ("embed: files as the manifest lists them are written", good == (0, true)),
    ("embed: a font file with one changed byte is refused and nothing is written",
      changed == (1, false)),
    ("embed: a font file that the manifest does not list is refused", extra == (1, false)),
    ("embed: a missing font file is refused", missing == (1, false)),
    ("embed: a font file named *.OTF or *.ttf that is not listed is refused",
      upper == (1, false) && ttf == (1, false)),
    ("embed: a font file in a folder below that is not listed is refused", below == (1, false)),
    ("embed: a manifest with a name two times is refused", twice == (1, false)),
    ("embed: a file whose size is not that of the manifest is refused", size == (1, false)),
    ("embed: the text of a font that is not listed is removed", stale == (0, true))]

/-- Copies the files of `src` into `dst`, with the folders below it (at most 16 levels). -/
partial def copyTree (src dst : System.FilePath) (depth : Nat := 0) : IO Unit := do
  IO.FS.createDirAll dst
  for e in ← src.readDir do
    if (← e.path.symlinkMetadata).type == .dir then
      if depth < 16 then copyTree e.path (dst / e.fileName) (depth + 1)
    else IO.FS.writeBinFile (dst / e.fileName) (← IO.FS.readBinFile e.path)

/-- The check of the build itself: the Lake target `fontText` runs the manifest check again
when an input changes on a tree that is already built. The check copies what the target needs
(the lakefile, the font folder, the program `leantex-embed` and its modules) into the folder
`.lake/build/wiring-check` of the repository and builds the target there. The check removes
the folder at its start and at its end, so a copy that an interrupted run leaves is removed by
the next run, and the copy is never outside the build directory. Then it makes the seven changes of
`tools/font-tamper-check.sh`, one at a time, and builds again: each build must fail, and the
build with the change undone must succeed. Without the manifest and the font folder as inputs
of the target, Lake does not run the program again, and the builds succeed. -/
def wiringChecks : IO (Array (String × Bool)) := do
  let tmp := (← IO.currentDir) / ".lake" / "build" / "wiring-check"
  if ← tmp.pathExists then IO.FS.removeDirAll tmp
  IO.FS.createDirAll tmp
  try
    for f in ["lakefile.lean", "lean-toolchain", "lake-manifest.json", "LeAnTeXEmbed.lean"] do
      IO.FS.writeBinFile (tmp / f) (← IO.FS.readBinFile f)
    copyTree "fonts" (tmp / "fonts")
    copyTree ("LeAnTeX" / "Fonts") (tmp / "LeAnTeX" / "Fonts")
    let lake := (← IO.getEnv "LAKE").getD "lake"
    let build : IO Bool := do
      let r ← IO.Process.output { cmd := lake, args := #["build", "fontText"], cwd := tmp }
      return r.exitCode == 0
    let dir := tmp / "fonts" / "newcomputermodern"
    let manifestPath := tmp / "fonts" / "MANIFEST.tsv"
    let font := dir / "NewCM10-Bold.otf"
    let bytes ← IO.FS.readBinFile font
    let manifest ← IO.FS.readFile manifestPath
    let rows := manifest.splitOn "\n"
    -- the manifest with the last digit of the hash of `NewCM10-Bold.otf` changed
    let changedHash := "\n".intercalate <| rows.map fun r =>
      if r.startsWith "NewCM10-Bold.otf\t" then
        "\t".intercalate <| (r.splitOn "\t").mapIdx fun i c =>
          if i == 2 then (c.dropEnd 1).toString ++ (if c.endsWith "0" then "1" else "0") else c
      else r
    let first ← build
    -- each change: what it does, how it is undone, and whether the build failed
    let changes : List (String × IO Unit × IO Unit) := [
      ("a font byte changes",
        IO.FS.writeBinFile font (bytes.set! 5000 (bytes.get! 5000 + 1)),
        IO.FS.writeBinFile font bytes),
      ("a hash of the manifest changes",
        IO.FS.writeFile manifestPath changedHash, IO.FS.writeFile manifestPath manifest),
      ("a font that the manifest does not list is added",
        IO.FS.writeBinFile (dir / "Extra.otf") bytes, IO.FS.removeFile (dir / "Extra.otf")),
      ("a font named *.OTF is added",
        IO.FS.writeBinFile (dir / "Extra.OTF") bytes, IO.FS.removeFile (dir / "Extra.OTF")),
      ("a font in a folder below is added",
        do IO.FS.createDirAll (dir / "sub"); IO.FS.writeBinFile (dir / "sub" / "Extra.ttf") bytes,
        IO.FS.removeDirAll (dir / "sub")),
      ("a listed font is removed",
        IO.FS.rename (dir / "NewCM08-Regular.otf") (tmp / "NewCM08-Regular.otf"),
        IO.FS.rename (tmp / "NewCM08-Regular.otf") (dir / "NewCM08-Regular.otf")),
      ("a row of the manifest is there two times",
        IO.FS.writeFile manifestPath (manifest ++ (rows[2]?.getD "") ++ "\n"),
        IO.FS.writeFile manifestPath manifest)]
    let mut results :=
      #[("build: the target of the font texts builds in a copy of the tree", first)]
    for (what, change, undo) in changes do
      change
      let failed := !(← build)
      undo
      let restored ← build
      results := results.push
        (s!"build: after {what} on the built tree, the target fails, and builds when it is undone",
          failed && restored)
    return results
  finally IO.FS.removeDirAll tmp

/-- What a label gives with a set of fonts, as text: the box, the display list, the SVG picture
and the pieces, or the error. -/
def render (fonts : Fonts) (text : String) (style : LabelStyle := {}) : String :=
  match typesetLabel fonts text style with
  | .error e => s!"error {e.pos}: {e.message}"
  | .ok l =>
    let pieces := l.pieces.map fun p =>
      s!"{p.name}|{p.path}|{p.items}|{p.box.xMin},{p.box.yMin},{p.box.xMax},{p.box.yMax}|\
        {p.pathData}"
    s!"{l.box.width} {l.box.height} {l.box.depth}\n{l.list.textForm}\n\
      {svgDocument fonts.set l.list}\n{"\n".intercalate pieces.toList}"

/-- A label with the built-in default fonts. -/
def labelOf (text : String) (style : LabelStyle := {}) : Option Label :=
  (typesetLabel (fontsOf builtin) text style).toOption

/-- The pieces of a label with the built-in default fonts. -/
def piecesOf (text : String) : Array Label.Piece :=
  match labelOf text with
  | some l => l.pieces
  | none => #[]

/-- The text forms of the ids of the pieces of a label. -/
def namesOf (text : String) : List String := ((piecesOf text).map (·.name)).toList

/-- The piece of a label whose id has the text form `name`. -/
def pieceOf (text name : String) : Option Label.Piece := Label.Piece.named? (piecesOf text) name

/-- `true` if the label is set and its pieces are well formed. -/
def wf (text : String) : Bool :=
  match labelOf text with
  | some l => Label.Piece.wellFormed l.pieces l.list.items.size && l.list.items.size > 0
  | none => false

/-- The checks of labels: boxes, widths, errors and warnings. -/
def labelChecks : Array (String × Bool) :=
  let fonts := fontsOf builtin
  let box := fun (text : String) => (labelOf text).map (·.box)
  let ok := fun (f : Fonts) (text : String) => (typesetLabel f text).toOption.isSome
  let within := fun (l : Label) => l.pieces.all fun p =>
    p.box.xMin ≥ -65536 && p.box.xMax ≤ l.box.width + 65536
  #[("label: the box of a formula is its TeX box in sp",
      box "$x^2 + y^2 = z^2$" == some ⟨3514603, 533534, 127428⟩),
    ("label: the box of text has the height and depth of its glyphs",
      box "time (s)" == some ⟨2260337, 491520, 163840⟩),
    ("label: an empty label has an empty box", box "" == some ⟨0, 0, 0⟩),
    ("label: a label at twice the size is twice as wide, to the rounding of each glyph",
      match labelOf "time $t$", labelOf "time $t$" { size := 20 * 65536 } with
      | some a, some b => (b.box.width - 2 * a.box.width).natAbs ≤ 16 && b.box.height > a.box.height
      | _, _ => false),
    ("label: a second line adds 1.2 times the size to the depth",
      match box "a", box "a\\\\a" with
      | some a, some b => b.depth == a.depth + 12 * 65536 && b.height == a.height
      | _, _ => false),
    ("label: the width of the display list is the width of the box",
      ["ab", "$$x$$", "a\\\\bbb", "a\\hfill b"].all fun t =>
        (labelOf t).map (fun l => l.list.width.raw == l.box.width) == some true),
    ("label: a displayed formula is set in its own natural width",
      (["$$x$$", "\\[x\\]"].all fun t => (labelOf t).map (fun l =>
        l.box.width == 374866 && within l && l.pieces.size == 1) == some true)),
    ("label: material that TeX centers or pushes apart stays in the natural width",
      (["a\\hfill b", "\\centering ab", "ab\\\\\\centering c", "x $$y$$ zzz"].all fun t =>
        (labelOf t).map (fun l => l.box.width < 3 * 655360 && within l) == some true) &&
        box "a\\hfill b" == box "ab"),
    ("label: a formula that breaks lines outside an environment is an error",
      (labelOf "$x\\\\y$").isNone && (labelOf "$x\\newline y$").isNone &&
        (labelOf "$\\begin{aligned}x\\\\y\\end{aligned}$").isSome),
    ("label: a natural width of 0 is the width of the box and of the list",
      (["$\\rlap{x}$", "$\\llap{x}$", "$\\phantom{}$", "\\hspace{0pt}", ""].all fun t =>
        (labelOf t).map (fun l => (l.box.width, l.list.width.raw)) == some (0, 0)) &&
        (labelOf "$\\rlap{x}$").map (fun l => l.pieces.any (·.name == "x")) == some true),
    ("label: a natural width below 0 is the width of the box and of the list, on one line",
      box "a\\hspace{-2em}b" == some ⟨-618660, 454820, 7209⟩ &&
        box "a\\hspace{-20em}b" == some ⟨-12415140, 454820, 7209⟩ &&
        (["a\\hspace{-2em}b", "\\centering a\\hspace{-2em}b", "\\mbox{abc}\\hspace{-3em}d"].all
          fun t => (labelOf t).map (fun l => l.box.width < 0 && l.list.width.raw == l.box.width &&
            l.list.lines.size == 1) == some true)),
    ("label: at its natural width, the lines end only where the text ends them",
      ([("a\\hspace{-2em}b", 1), ("abcdef\\hspace{-2em}g", 1), ("abcdef\\-\\hspace{-2em}g", 1),
          ("\\rightskip=1em abcdef\\hspace{-2em}g", 1),
          ("\\parfillskip=0pt abcdef\\hspace{-2em}g", 1), ("abcdef\\penalty-50\\hspace{-2em}g", 1),
          ("a b c d e f g h i j k l m n o p q r s t\\penalty-100 x", 1),
          ("a b c d e f g h i j k l m n o p q r s t\\penalty-9999 x", 1),
          ("\\hsize=2em abc def ghi", 1), ("a b\\break cdef\\hspace{-3em}g", 2),
          ("abcdef\\hspace{-2em}g\\\\x", 2), ("a\\par b\\hspace{-3em}c", 2), ("a\\\\\\\\b", 3),
          ("ab\\hspace{-3em}c\\\\de\\hspace{-3em}f", 2), ("abc\\hspace{-2em}d$$x$$", 3)].all
        fun (t, n) => (labelOf t).map (·.list.lines.size) == some n) &&
        -- the lines of the second setting are those of the first, for each label of `labels`
        (labels ++ ["a\\hspace{-2em}b", "\\centering abcdef\\kern-2em g"]).all fun t =>
          match labelOf t, Text.typeset t (fontsOf builtin).resolver Label.settings
              ({ : LabelStyle }.vars Label.maxdimen true) with
          | some l, .ok d => l.list.lines.size == d.lines.size
          | none, .error _ => true
          | _, _ => false),
    ("label: material that TeX centers or sets flush right is placed in the natural width",
      let ink := fun (t : String) => (labelOf t).map fun l =>
        let ls := l.pieces.filter (!·.isGroup)
        (ls.foldl (init := l.box.width + 1000000000) fun m p => min m p.box.xMin,
          ls.foldl (init := -1000000000) fun m p => max m p.box.xMax)
      ink "\\centering abcdef\\kern-2em g" == some (20972, 1890714) &&
        ink "\\raggedleft abcdef\\kern-2em g" == some (20972, 1890714) &&
        ink "\\hfill abc\\kern-2em d" == ink "abc\\kern-2em d" &&
        ink "\\raggedleft total\\kern-0.5em\\\\x" == some (12452, 1332347) &&
        ink "\\parfillskip=-1em abcdef ghi" == some (20972, 2929459) &&
        ink "a b\\break cdef\\hspace{-3em}g" == some (-800850, 1180304) &&
        box "\\centering abcdef\\kern-2em g" == box "abcdef\\kern-2em g" &&
        box "abcdef\\kern-2em g" == some ⟨874250, 462029, 135004⟩),
    ("label: a line without glue that stretches starts at x = 0, whatever the sign of the width",
      ["a\\hspace{-2em}b", "a\\hspace{-20em}b", "abcdef\\kern-2em g", "ab"].all fun t =>
        (labelOf t).map (fun l => (l.list.lines[0]?.map (fun ln => (ln.x.raw, ln.y.raw)),
          l.list.items[0]?.map fun (it : Item) => (match it with
            | .glyph _ _ x .. => x.raw
            | _ => (-1 : Int)))) == some (some ((0 : Int), (0 : Int)), some (0 : Int))),
    ("label: a line of \\maxdimen or more, or of -\\maxdimen or less, is an error",
      ["\\kern1073741823sp\\mbox{}", "a\\hspace{99999pt}b", "a\\hspace{16383pt}b",
          "a\\hspace{-16383pt}\\hspace{-16383pt}\\hspace{-16383pt}b"].all (fun t =>
        (labelOf t).isNone && (labelOf t { width := some 3000000 }).isNone) &&
        -- 700 words on one line: an error at the natural width, lines at a given width
        (labelOf (String.intercalate " " (List.replicate 700 "word"))).isNone &&
        (labelOf (String.intercalate " " (List.replicate 700 "word"))
          { width := some 3000000 }).map (fun l => decide (l.list.lines.size > 100)) == some true &&
        (labelOf "\\kern1073741822sp\\mbox{}").map (·.box.width) == some 1073741822),
    ("label: the SVG and HTML pictures never have a negative size",
      ["a\\hspace{-2em}b", "a\\hspace{-20em}b", "$\\llap{x}$", ""].all fun t =>
        match labelOf t with
        | some l =>
          let svg := svgDocument fonts.set l.list
          let html := (htmlFragment fonts.set l.list).1
          let p := picture fonts.set l.list
          p.width ≥ 0 && p.height ≥ 0 && (svg.splitOn "width=\"-").length == 1 &&
            (svg.splitOn "height=\"-").length == 1 && (html.splitOn "width:-").length == 1 &&
            (html.splitOn "height:-").length == 1
        | none => false),
    ("label: a word that is wider than the paragraph gives a warning",
      (labelOf "abcdefghijklmnop" { width := some 655360 }).map (·.warnings.size) == some 1 &&
        (labelOf "ab" { width := some 6553600 }).map (·.warnings.size) == some 0),
    ("math: an empty formula is an empty label",
      (["", "  "].all fun t => [false, true].all fun d =>
        (typesetMath fonts t d).toOption.map (fun l => (l.box, l.pieces.size, l.source)) ==
          some (⟨0, 0, 0⟩, 0, t))),
    ("label: a size that is not positive is an error",
      (labelOf "a" { size := 0 }).isNone && (labelOf "a" { size := -655360 }).isNone &&
        (labelOf "a" { width := some 0 }).isNone),
    ("label: with a width, the lines are broken to it and the box has that width",
      (labelOf "a b c d e f g h i j k l m n o p q r s t" { width := some 3000000 }).map (fun l =>
        l.box.width == 3000000 && l.warnings.isEmpty && l.list.lines.size == 4 && within l &&
          l.box.depth > 2 * 12 * 65536 && l.pieces.size == 20 &&
          Label.Piece.wellFormed l.pieces l.list.items.size)
        == some true),
    ("label: a character that no font has gives a warning, and other labels give none",
      (labelOf "漢").map (·.warnings.size) == some 1 && (labelOf "$x$ a").map (·.warnings.size)
        == some 0),
    ("label: only text of 8 pt or less, sans serif and typewriter need more than the default set",
      ok fonts "$x^{y^{z}} \\mathsf{A} \\mathtt{B} \\mathbb{R} \\mathcal{C}$ \\textbf{b} \
        \\textit{i} \
        {\\small s} {\\large L} \\textsl{l} \\textsc{c}" &&
        !ok fonts "\\textsf{a}" && !ok fonts "\\texttt{a}" && !ok fonts "{\\tiny a}" &&
        !ok fonts "{\\scriptsize a}" && !ok fonts "{\\footnotesize a}" &&
        ok (fontsOf builtinSmall) "{\\tiny a} {\\scriptsize a} {\\footnotesize a}" &&
        ok (fontsOf builtinSans) "\\textsf{a}" && ok (fontsOf builtinMono) "\\texttt{a}" &&
        ok (fontsOf builtinFigure) "\\textsf{a {\\tiny b}} {\\tiny c}" &&
        !ok (fontsOf builtinFigure) "\\texttt{a}"),
    ("label: a source above the limit is an error",
      (labelOf (String.ofList (List.replicate 5000 'a'))).isNone),
    ("math: a formula without `$`, in text style and in display style",
      (typesetMath fonts "\\frac{a}{b}").toOption.map (·.box) == box "$\\frac{a}{b}$" &&
        (typesetMath fonts "\\frac{a}{b}" true).toOption.map (·.box) ==
          box "$\\displaystyle \\frac{a}{b}$" &&
        (typesetMath fonts "a$b").toOption.isNone && (typesetMath fonts "a\\$b").toOption.isSome),
    ("math: the source ranges are ranges of the formula",
      ((typesetMath fonts "x^2" true).toOption.map fun l => (l.pieces.map fun p =>
        (p.name, p.source)).toList) ==
          some [("x^2", some (0, 3)), ("x", some (0, 1)), ("2", some (2, 3))])]

/-- The checks of the pieces on single labels. -/
def pieceChecks : Array (String × Bool) := Id.run do
  let fonts := fontsOf builtin
  let has := fun (text : String) (names : List String) => names.all (namesOf text).contains
  let pyth := piecesOf "$a^2+b^2=c^2$"
  let tagged := piecesOf "$\\htmlId{lhs}{a^2+b^2} = \\htmlData{role=rhs,n=1}{c^2}$"
  let x := piecesOf "$x$"
  let src := fun (text name : String) => (pieceOf text name).bind (·.source)
  let pairs := fun (a b : String) (ignoreTags : Bool) =>
    (Label.Piece.matching (piecesOf a) (piecesOf b) ignoreTags).map fun (p, q) => (p.name, q.name)
  let id := Label.PieceId.ofString
  let mut cs : Array (String × Bool) := #[
    ("pieces: a fraction",
      namesOf "$\\frac{a+b}{c}$" == ["\\frac{a+b}{c}", "@0/0", "{a+b}", "a", "+", "b", "{c}", "c"]),
    ("pieces: the same label gives the same ids",
      namesOf "$\\frac{x}{x+1}+\\sqrt{x}$" == namesOf "$\\frac{x}{x+1}+\\sqrt{x}$"),
    ("pieces: repeated symbols are counted from left to right",
      namesOf "$x+x+x$" == ["x", "+", "x#2", "+#2", "x#3"]),
    ("pieces: adjacent letters are leaves of their own",
      namesOf "$ab$" == ["a", "b"] && src "$ab$" "b" == some (2, 3) &&
        namesOf "$xx$" == ["x", "x#2"] && src "$ab+b$" "b" == some (2, 3) &&
        src "$ab+b$" "b#2" == some (4, 5) &&
        namesOf "$((x))$" == ["(", "(#2", "x", ")", ")#2"]),
    ("pieces: the leaves of joined letters have their own boxes, from left to right",
      match pieceOf "$ab$" "a", pieceOf "$ab$" "b" with
      | some a, some b => a.box.xMax ≤ b.box.xMin + 20000 && a.box.xMin < b.box.xMin &&
        a.outline != b.outline && a.items == (0, 1) && b.items == (1, 2)
      | _, _ => false),
    ("pieces: a number is a group of its digits",
      namesOf "$100$" == ["100", "1", "0", "0#2"] &&
        namesOf "$3.14$" == ["3.14", "3", ".", "1", "4"] &&
        (pieceOf "$100$" "100").map (fun p => (p.isGroup, p.leafCount, p.source, p.node)) ==
          some (true, 3, some (1, 4), "number") &&
        namesOf "$1.5.2$" == ["1.5", "1", ".", "5", ".#2", "2"] &&
        namesOf "$x2y$" == ["x", "2", "y"] && namesOf "$1.$" == ["1", "."] &&
        namesOf "$12+3$" == ["12", "1", "2", "+", "3"] && wf "$100$" && wf "$3.14$"),
    ("pieces: the letters of `\\sin` are leaves of its group, and `x` is its own leaf",
      namesOf "$\\sin x$" == ["\\sin", "@0/0", "@0/1", "@0/2", "x"]),
    ("pieces: the letters of `\\text` are leaves of its group",
      namesOf "$\\text{ab}$" == ["\\text{ab}", "a", "b"] && src "$\\text{ab}$" "b" == some (8, 9)),
    ("pieces: a formula in the text of a formula does not end it",
      namesOf "$x\\text{ if $y$}z$ w" == ["x", "\\text{ if $y$}", "i", "f", "$y$", "y", "z", "w"] &&
        src "$x\\text{ if $y$}z$ w" "z" == some (16, 17) && wf "$x\\text{ if $y$}z$ w"),
    ("pieces: a space is not a piece, and a group with a space has the box of its leaves",
      namesOf "$x\\text{ if }y$" == ["x", "\\text{ if }", "i", "f", "y"] &&
        (match pieceOf "$xxxx\\text{ if }y$" "\\text{ if }", pieceOf "$xxxx\\text{ if }y$" "i",
            pieceOf "$xxxx\\text{ if }y$" "f" with
          | some g, some i, some f => g.box == i.box.union f.box && g.box.xMin > 1000000 &&
            g.leafCount == 2
          | _, _, _ => false) &&
        (namesOf "$a\\ b\\quad c$" == ["a", "b", "c"])),
    ("pieces: a group and its repeat",
      has "$x^2 + x^2$" ["x^2", "x^2#2", "x", "x#2", "2", "2#2"]),
    ("pieces: a change of another piece keeps the ids from the source text",
      has "$x + y + x^2$" ["x", "x#2", "x^2", "2"] && has "$x + \\frac{z}{w} + x^2$"
        ["x", "x#2", "x^2", "2"]),
    ("pieces: a change before a piece changes its position, not its id from the text",
      (pieceOf "$a+b$" "b").map (·.path) == some "2" &&
        (pieceOf "$a+c+b$" "b").map (·.path) == some "4"),
    ("pieces: a tag is an id of its own kind, and its group has the leaves of its material",
      (Label.Piece.withTag? tagged "lhs").map (fun p => (p.name, p.leafCount)) == some ("#lhs", 5)
        && (Label.Piece.leaves tagged (.tag "lhs")).map (·.name) == #["a", "2", "+", "b", "2#2"]),
    ("pieces: a tag does not change when the material around it changes",
      (namesOf "$1 + \\htmlId{lhs}{a^2+b^2} + \\frac{1}{2}$").contains "#lhs"),
    ("pieces: a tag never takes the id of another piece",
      namesOf "$x+\\htmlId{x}{y}$" == ["x", "+", "#x", "y"] &&
        namesOf "$x+x+\\htmlId{x#2}{z}$" == ["x", "+", "x#2", "+#2", "#x#2", "z"] &&
        (pieceOf "$x+x+\\htmlId{x#2}{z}$" "x#2").bind (·.text) == some "x" &&
        namesOf "$\\htmlId{x}{y}+x$" == ["#x", "y", "+", "x"] &&
        namesOf "$\\htmlId{@0}{x}+\\frac{a}{b}$" ==
          ["#@0", "x", "+", "\\frac{a}{b}", "@2/0", "{a}", "a", "{b}", "b"] &&
        (pieceOf "$\\htmlId{@0}{x}+\\frac{a}{b}$" "@0").isNone &&
        wf "$\\htmlId{@0}{x}+\\frac{a}{b}$" && wf "$x+x+\\htmlId{x#2}{z}$"),
    ("pieces: the second piece with one tag takes its id from its text",
      namesOf "$\\htmlId{t}{a}\\htmlId{t}{b}$" == ["#t", "a", "\\htmlId{t}{b}", "b"]),
    ("pieces: the number of a text counts pieces with a tag too",
      namesOf "$x+\\htmlId{k}{x}+x$" == ["x", "+", "#k", "x#2", "+#2", "x#3"] &&
        ((piecesOf "$x+\\htmlId{k}{x}+x$").map (·.occurrence)).toList == [1, 1, 1, 2, 2, 3]),
    ("pieces: the text form of an id is read back, for each kind and for the reserved signs",
      [Label.PieceId.tag "a", .tag "x#2", .tag "@0", .tag "", .text "x" 1, .text "x" 2,
        .text "x#2" 1, .text "x#2" 3, .text "#a" 1, .text "@0" 2, .text "=" 1, .text "~" 1,
        .text "~x#1" 1, .text "" 1, .text "" 2, .tag "2", .tag "#2", .text "#" 1, .text "#2" 1,
        .text "\\#" 1, .text "a#" 1, .position "0.frac.num.1", .position "t3"].all
          (fun i => id i.toString == i) &&
        (Label.PieceId.text "x" 1).toString == "x" && (Label.PieceId.text "x" 2).toString == "x#2"
        && (Label.PieceId.tag "lhs").toString == "#lhs" &&
        (Label.PieceId.text "x#2" 1).toString == "x#2#1" &&
        (Label.PieceId.text "#a" 1).toString == "~#a" &&
        (Label.PieceId.text "=" 1).toString == "=" &&
        (Label.PieceId.position "0/1").toString == "@0/1" &&
        (Label.PieceId.text "@0" 1).named && !(Label.PieceId.position "0").named),
    ("pieces: the pairs of `\\htmlData` are kept",
      (tagged.find? (·.data.size == 2)).map (·.data) == some #[("role", "rhs"), ("n", "1")]),
    ("pieces: nested fractions", wf "$\\frac{1}{1+\\frac{1}{1+\\frac{1}{x}}}$" &&
      has "$\\frac{1}{1+\\frac{1}{1+\\frac{1}{x}}}$" ["\\frac{1}{x}", "1#5", "@0.frac.den.2/0"]),
    ("pieces: scripts", wf "$x_{i}^{2} + a_{n+1}$" && has "$x_{i}^{2} + a_{n+1}$"
      ["x_{i}^{2}", "{i}", "i", "a_{n+1}", "{n+1}"]),
    ("pieces: radicals", wf "$\\sqrt[3]{x+1}$" && has "$\\sqrt[3]{x+1}$"
      ["\\sqrt[3]{x+1}", "[3]", "3", "{x+1}", "@0/0"]),
    ("pieces: delimiters", wf "$\\left(\\frac{1}{2}\\right)$" && has "$\\left(\\frac{1}{2}\\right)$"
      ["\\left(\\frac{1}{2}\\right)", "@0/0", "@0/1", "\\frac{1}{2}"]),
    ("pieces: matrices", wf "$\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}$" &&
      has "$\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}$" ["a", "b", "c", "d", "@0.leftright.0"]),
    ("pieces: accents", wf "$\\hat{x} + \\vec{v}$" && has "$\\hat{x} + \\vec{v}$"
      ["\\hat{x}", "x", "\\vec{v}", "v"]),
    ("pieces: operators with limits", wf "$\\sum_{k=1}^{n} k \\lim_{x\\to 0}$" &&
      has "$\\sum_{k=1}^{n} k \\lim_{x\\to 0}$" ["\\sum_{k=1}^{n}", "\\sum", "{k=1}", "k", "k#2",
        "\\lim_{x\\to 0}", "\\lim"]),
    ("pieces: text and two formulas", wf "time $t$ and $t^2$" &&
      namesOf "time $t$ and $t^2$" ==
        ["t", "i", "m", "e", "t#2", "a", "n", "d", "t^2", "t#3", "2"]),
    ("pieces: a glyph of the text has its character as its text, a ligature the ligature",
      (piecesOf "fi a").map (fun p => (p.text, p.source)) ==
        #[(some "ﬁ", none), (some "a", none)]),
    ("pieces: a piece that a macro made has no source text, and its id is its position",
      namesOf "\\newcommand{\\A}{y}$x$" == ["x"] &&
        (labelOf "$\\def\\A{y+y}x\\A$").map (fun l => (l.pieces.map (·.name)).toList) ==
          some ["x", "@1", "@2", "@3"] &&
        (pieceOf "$\\def\\A{y}\\A+y$" "y").bind (·.source) == some (13, 14)),
    ("pieces: the one node that a macro call makes has the source text of the call",
      namesOf "$\\def\\A{y}\\A+y$" == ["\\A", "+", "y"] &&
        (pieceOf "$\\def\\A{y}\\A+y$" "\\A").bind (·.source) == some (10, 12) &&
        namesOf "$\\def\\f#1{\\frac{#1}{2}}\\f{x}$" ==
          ["\\f", "@0/0", "@0.frac.num", "x", "@0.frac.den.0"] &&
        (match pieceOf "$a\\neq b$" "\\neq" with
          | some p => p.isGroup && p.leafCount == 2 && p.parent.isNone
          | none => false) &&
        (namesOf "$a\\neq b$").filter (fun n => !n.startsWith "@") == ["a", "\\neq", "b"] &&
        (namesOf "$a\\not= b$").contains "\\not" &&
        (namesOf "$\\operatorname{lcm}(a)$").take 1 == ["\\operatorname{lcm}"] &&
        wf "$a\\neq b\\not= c \\operatorname{lcm}(a)$"),
    ("pieces: a prime is a piece, and primes are counted",
      namesOf "$f'$" == ["f'", "f", "'"] && namesOf "$f''$" == ["f''", "f", "''", "'", "'#2"] &&
        (pieceOf "$f'$" "'").bind (·.source) == some (2, 3)),
    ("pieces: a big operator has its name in text style and in display style",
      (["\\sum", "\\sum_{k=1}^n k", "\\int_0^1 f", "\\prod x"].all fun t =>
        match typesetMath fonts t, typesetMath fonts t true with
        | .ok a, .ok b => a.pieces.map (·.name) == b.pieces.map (·.name) &&
          (a.pieces.map (·.name)).any fun n => n == "\\sum" || n == "\\int" || n == "\\prod"
        | _, _ => false)),
    ("pieces: an argument without braces is its leaf, not a group around it",
      namesOf "$\\frac12 + 1$" == ["\\frac12", "@0/0", "1", "2", "+", "1#2"] &&
        namesOf "$x^2$" == ["x^2", "x", "2"] &&
        namesOf "$\\frac1{\\htmlId{t}{2}}$" == ["\\frac1{\\htmlId{t}{2}}", "@0/0", "1",
          "{\\htmlId{t}{2}}", "#t", "2"]),
    ("pieces: the source range is the range of the text in the label",
      src "ab $\\alpha^2$" "\\alpha^2" == some (4, 12) && src "ab $\\alpha^2$" "\\alpha" ==
        some (4, 10)),
    ("pieces: a range that ends in a token keeps its end",
      ((Label.Pieces.spans "$\\alpha x$")[0]?.map fun s =>
        (s.source, s.range 0 3, s.range 0 7, s.range 7 8, s.range 3 3)) ==
          some ("\\alpha x", some (1, 4), some (1, 7), some (8, 9), none)),
    ("pieces: lookup by source text, in order",
      (Label.Piece.withText pyth "2").map (·.name) == #["2", "2#2", "2#3"]),
    ("pieces: the top-level pieces", (Label.Piece.topLevel pyth).map (·.name) ==
      #["a^2", "+", "b^2", "=", "c^2"]),
    ("pieces: the pieces of a group", ((Label.Piece.index? pyth (id "a^2")).map fun i =>
      (Label.Piece.children pyth i).map (·.name)) == some #["a", "2"]),
    ("pieces: two formulas match in their largest common pieces",
      pairs "$a^2+b^2=c^2$" "$c^2=a^2+b^2$" false ==
        #[("a^2", "a^2"), ("+", "+"), ("b^2", "b^2"), ("=", "="), ("c^2", "c^2")]),
    ("pieces: reserve both sides of the power before the remaining x",
      pairs "$x+x^2$" "$x^2+x$" false ==
        #[("x", "x#2"), ("+", "+"), ("x^2", "x^2")] &&
      pairs "$x^2+x$" "$x+x^2$" false ==
        #[("x^2", "x^2"), ("+", "+"), ("x#2", "x")]),
    ("pieces: repeated leaves have no unique partner",
      pairs "$x+x$" "$x+x$" false == #[("+", "+")]),
    ("pieces: a named base takes precedence over the surrounding power",
      (pairs "$\\htmlId{base}{x}^2$" "$\\htmlId{base}{x}^2$" false).contains
        ("#base", "#base")),
    ("pieces: ambiguous leaves fade in both labels and give a warning",
      let plan := Label.Piece.matchPlan (piecesOf "$x+x$") (piecesOf "$x+x$")
      plan.fadeOut.map (·.name) == #["x", "x#2"] &&
        plan.fadeIn.map (·.name) == #["x", "x#2"] && plan.warnings.size == 1),
    ("pieces: every leaf moves or fades exactly once in each label",
      let a := piecesOf "$x+x^2+y$"
      let b := piecesOf "$x^2+x+z$"
      let plan := Label.Piece.matchPlan a b
      let covered := fun (ps fades : Array Label.Piece) (matched : Array Label.Piece) =>
        let actual := fades ++ matched.flatMap fun p => Label.Piece.leaves ps p.id
        (actual.map (·.name)).qsort (· < ·) ==
          ((ps.filter (!·.isGroup)).map (·.name)).qsort (· < ·)
      covered a plan.fadeOut (plan.pairs.map (·.1)) &&
        covered b plan.fadeIn (plan.pairs.map (·.2))),
    ("pieces: pieces with ids from positions do not match",
      (pairs "$\\frac{a}{b}$" "$\\frac{c}{d}$" false).isEmpty),
    ("pieces: a tag matches a tag, a text matches a text, and not the one the other",
      (pairs "$\\htmlId{x}{y}$" "$x$" false).isEmpty && (pairs "$x$" "$\\htmlId{x}{y}$" false) ==
        #[] && pairs "$\\htmlId{k}{y}+1$" "$\\htmlId{k}{z}$" false == #[("#k", "#k")] &&
        pairs "$\\htmlId{k}{y}$" "$y$" false == #[("y", "y")] &&
        pairs "$\\htmlId{k}{y^2}$" "$y^2$" false == #[("y^2", "y^2")] &&
        pairs "$\\htmlId{k}{y^2}$" "$\\htmlId{k}{z^2}$" false == #[("#k", "#k")] &&
        pairs "$\\htmlId{k}{y^2}$" "$\\htmlId{k}{z^2}$" true == #[("2", "2")]),
    ("pieces: a glyph has a closed outline for each contour, in sp",
      (x[0]?.map fun p => p.kind == .glyph && p.outline.cmds.size > 10 &&
        (p.outline.cmds.filter (· == .close)).size ==
          (p.outline.cmds.filter (· matches .move _)).size &&
        p.box == ⟨19005, -289669, 345375, 7209⟩ &&
        p.pathData.startsWith "M345375 -244449 C345375 -274596 315884 -289669") == some true),
    ("pieces: the outline of a letter with a hole keeps the hole as a subpath",
      ((piecesOf "$o$")[0]?.map fun p => (p.outline.cmds.filter (· matches .move _)).size) ==
        some 2),
    ("pieces: a color is kept", ((piecesOf "$\\color{red}x$").find? (·.kind == .glyph)).bind
      (·.color) == some "red"),
    ("pieces: `\\htmlId` and `\\htmlData` need no trust in a label, and no other command",
      (piecesOf "$\\htmlClass{c}{x}$").all (·.tag.isNone) &&
        (["\\htmlId{a}{x}", "\\htmlData{a=b}{x}"].all fun t =>
          (parse t {}).result.toOption.map (·.any (· matches .html ..)) == some false &&
          (parse t { htmlIds := true }).result.toOption.map (·.any (· matches .html ..)) ==
            some true) &&
        (["\\htmlStyle{a}{x}", "\\htmlClass{a}{x}", "\\href{https://example.org}{x}",
            "\\url{https://example.org}", "\\includegraphics{a.png}"].all fun t =>
          (parse t { htmlIds := true }).result.toOption.map
            (·.any fun n => n matches .html .. || n matches .href .. ||
              n matches .includegraphics ..) == some false))]
  -- the outline of a glyph is the outline of the font at the place of the item
  let placed : Bool := match typesetLabel fonts "$x$" with
    | .ok l =>
      match (l.list.items[0]? : Option Item), (l.pieces[0]? : Option Label.Piece) with
      | some (Item.glyph face c gx gy gs ..), some p =>
        (do
          let r ← fonts.set.resolve face c
          let f ← fonts.set.fonts[r.font]?
          let o ← (f.outline r.glyph).toOption
          let b ← o.controlBounds
          let k := Float.ofInt gs.raw / (65536 * Float.ofNat f.unitsPerEm)
          let x0 := Float.ofInt gx.raw + Float.ofInt b.xMin * k
          let y0 := Float.ofInt gy.raw - Float.ofInt b.yMax * k
          return (Float.ofInt p.box.xMin - x0).abs ≤ 1 && (Float.ofInt p.box.yMin - y0).abs ≤ 1)
          == some true
      | _, _ => false
    | .error _ => false
  cs := cs.push ("pieces: the outline of a glyph is at the place of its item", placed)
  -- a reflected glyph: each point is the point of the plain glyph reflected in one line
  let points := fun (text : String) => ((piecesOf text).find? (·.kind == .glyph)).map fun p =>
    (p.outline.cmds.toList.flatMap (·.points)).map fun q => (q.x, q.y)
  let mirrored : Bool := match points "$\\text{F}$", points "$\\reflectbox{F}$" with
    | some a, some b =>
      let sums := (a.zip b).map fun ((ax, _), (bx, _)) => ax + bx
      let diffs := (a.zip b).map fun ((ax, _), (bx, _)) => ax - bx
      a.length == b.length && a.length > 5 && (a.map (·.2)) == (b.map (·.2)) &&
        sums.all (fun v => (v - sums.headD 0).natAbs ≤ 2) &&
        !diffs.all (fun v => (v - diffs.headD 0).natAbs ≤ 2)
    | _, _ => false
  cs := cs.push ("pieces: the outline of a reflected glyph is reflected", mirrored)
  -- a slanted glyph: each point moves right by a quarter of its height
  let slanted : Bool := match points "l", points "\\textsl{l}" with
    | some a, some b =>
      a.length == b.length && a.length > 3 && (a.map (·.2)) == (b.map (·.2)) &&
        (a.zip b).all (fun ((ax, ay), (bx, _)) => (bx - ax - Em.roundDiv (-ay) 4).natAbs ≤ 2) &&
        (a.zip b).any fun ((ax, _), (bx, _)) => bx - ax > 50000
    | _, _ => false
  cs := cs.push ("pieces: the outline of a slanted glyph is slanted by a quarter", slanted)
  return cs

/-- A formula made from `seed`, with the number of its symbols that draw one glyph each. The
symbols are letters, digits and signs, in groups, scripts, fractions, roots and texts. -/
def generated (seed : Nat) : String × Nat := Id.run do
  let symbols := "abxyz0123456789+-=()".toList.toArray
  let mut x := seed * 7919 + 13
  let mut out := ""
  let mut count := 0
  let mut depth := 0
  for _ in [0:4 + seed % 9] do
    x := (x * 1103515245 + 12345) % 2147483648
    let r := (x / 65536) % 24
    if r < 14 then
      out := out.push (symbols[(x / 4096) % symbols.size]?.getD 'a'); count := count + 1
    else if r < 16 && depth < 3 then out := out ++ "{"; depth := depth + 1
    else if r < 18 && depth > 0 then out := out ++ "a}"; depth := depth - 1; count := count + 1
    else if r < 20 then out := out ++ "x^{b}"; count := count + 2
    else if r < 21 then out := out ++ "\\frac{a}{1}"; count := count + 2
    else if r < 22 then out := out ++ "\\text{ab}"; count := count + 2
    else if r < 23 then out := out ++ "y_2"; count := count + 2
    else out := out ++ "\\sqrt{z}"; count := count + 1
  for _ in [0:depth] do
    out := out ++ "c}"; count := count + 1
  return (out, count)

/-- The checks on generated formulas: the invariants, one leaf for each symbol of the source,
and ids that stay when material is added after the formula. -/
def generatedChecks : Array (String × Bool) := Id.run do
  let fonts := fontsOf builtin
  let mut set := 0
  let mut malformed := 0
  let mut miscounted := 0
  let mut unstable := 0
  for seed in [0:400] do
    let (tex, count) := generated seed
    let .ok l := typesetMath fonts tex | continue
    set := set + 1
    let ps := l.pieces
    if !Label.Piece.wellFormed ps l.list.items.size then malformed := malformed + 1
    -- each symbol of the source is one leaf, whose source is that one character
    let leaves := ps.filter fun p =>
      !p.isGroup && (p.source.map fun (a, b) => b == a + 1) == some true
    let asWritten := leaves.all fun p => p.text == p.source.map fun (a, _) =>
      String.ofList ((tex.toList.drop a).take 1)
    if leaves.size != count || !asWritten then miscounted := miscounted + 1
    -- more material after the formula changes no id from a tag or a text
    let .ok longer := typesetMath fonts (tex ++ "+q\\frac{a}{a}x") | continue
    let after := longer.pieces
    let same := ps.all fun p => !p.id.named ||
      (Label.Piece.find? after p.id).map (fun q => (q.source, q.text, q.path)) ==
        some (p.source, p.text, p.path)
    if !same then unstable := unstable + 1
  return #[
    (s!"generated: most of 400 formulas are set ({set})", set ≥ 300),
    (s!"generated: the invariants hold, with distinct ids and leaves whose sources do not \
      overlap ({malformed} of {set} do not)", malformed == 0),
    (s!"generated: each symbol of the source is exactly one leaf ({miscounted} of {set} differ)",
      miscounted == 0),
    (s!"generated: material added after a formula changes no id from a tag or a text \
      ({unstable} of {set} change)", unstable == 0)]

/-- The checks of the SVG path reader. -/
def svgPathChecks : Array (String × Bool) :=
  let p := fun (x y : Int) => (⟨x, y⟩ : Point Int)
  #[("svg path: lines, with relative and repeated arguments",
      SvgPath.parse "M0 0h10v10H0zm1 1 2 2" == some ⟨#[.move (p 0 0), .line (p 10000 0),
        .line (p 10000 10000), .line (p 0 10000), .close, .move (p 1000 1000),
        .line (p 3000 3000)]⟩),
    ("svg path: curves, with the smooth forms",
      SvgPath.parse "M0 0C1 2 3 4 5 6s1 1 2 2Q1 1 2 0T4 0" == some ⟨#[.move (p 0 0),
        .cubic (p 1000 2000) (p 3000 4000) (p 5000 6000),
        .cubic (p 7000 8000) (p 6000 7000) (p 7000 8000),
        .quad (p 1000 1000) (p 2000 0), .quad (p 3000 (-1000)) (p 4000 0)]⟩),
    ("svg path: numbers without separators, and three decimals",
      SvgPath.parse "M1.5-2.25.125 3" == some ⟨#[.move (p 1500 (-2250)), .line (p 125 3000)]⟩),
    ("svg path: an arc and an exponent are not read",
      (SvgPath.parse "M0 0A1 1 0 0 0 2 2").isNone && (SvgPath.parse "M1e3 0").isNone &&
        (SvgPath.parse "L").isNone && (SvgPath.parse "M0 0z1 1").isNone),
    ("svg path: each path of KaTeX is read",
      LeAnTeX.Data.svgPathList.all fun (_, d) => (SvgPath.parse d).isSome),
    ("svg path: the view box scales each axis with `none`",
      (SvgPath.fit ⟨#[.move (p 1000 1000)]⟩ (0, 0, 2000, 2000) "none" 10 20 400 100).cmds ==
        #[.move (p 210 70)]),
    ("svg path: `meet` scales by the smaller factor and centers",
      (SvgPath.fit ⟨#[.move (p 0 0), .line (p 2000 2000)]⟩ (0, 0, 2000, 2000) "" 0 0 400 100).cmds
        == #[.move (p 150 0), .line (p 250 100)]),
    ("svg path: `xMinYMin slice` scales by the larger factor from the corner",
      (SvgPath.fit ⟨#[.line (p 2000 2000)]⟩ (0, 0, 2000, 2000) "xMinYMin slice" 0 0 400 100).cmds
        == #[.line (p 400 400)]),
    ("svg path: a reflected path is reflected in the middle of its rectangle",
      (SvgPath.fit ⟨#[.move (p 0 0)]⟩ (0, 0, 2000, 2000) "none" 10 0 400 100 true).cmds ==
        #[.move (p 410 0)])]

/-- The ids of each kind for every source text of up to four characters from `#`, `@`, `~`,
`a` and `0` (the empty text included), with the numbers 0, 1, 2 and 10. -/
def smallIds : Array Label.PieceId := Id.run do
  let mut texts : Array String := #[""]
  let mut last : Array String := #[""]
  for _ in [0:4] do
    last := last.flatMap fun t => "#@~a0".toList.toArray.map t.push
    texts := texts ++ last
  return texts.flatMap fun t =>
    #[.tag t, .position t, .text t 0, .text t 1, .text t 2, .text t 10]

/-- The checks of the text forms of the ids on `smallIds`: each text form is read back as its
id, and two different ids never have the same text form. -/
def idChecks : Array (String × Bool) :=
  let forms := smallIds.map (·.toString)
  let distinct := (forms.foldl (init := (∅ : Std.HashSet String)) (·.insert ·)).size
  #[("pieces: each text form of an id is read back as that id (4686 ids)",
      smallIds.size == 4686 && smallIds.all fun i => Label.PieceId.ofString i.toString == i),
    ("pieces: different ids have different text forms (4686 ids, the empty text included)",
      distinct == smallIds.size &&
        (Label.PieceId.text "" 2).toString != (Label.PieceId.tag "2").toString)]

/-- Runs the checks; prints the summaries, returns the failures. -/
def run : IO (Array String) := do
  let dir : System.FilePath := "fonts/newcomputermodern"
  let mut cs := base64Checks ++ (← embeddedChecks dir) ++ (← embedChecks dir) ++
    (← wiringChecks) ++ labelChecks ++
    pieceChecks ++ idChecks ++ generatedChecks ++ svgPathChecks
  -- the loaders and the built-in fonts, on the corpus
  let (loaded, missing) ← Fonts.load dir
  if !missing.isEmpty then return missing.map (s!"fonts: " ++ ·)
  let full := fontsOf builtinFull
  let six := fontsOf builtin
  let sixLoaded := (Fonts.ofBytes
    ((← Text.readFontFiles dir (defaultFiles.map (·.name)))[·]?)
    (Text.newComputerModernFiles.filter fun n => defaultFiles.any (·.name == n ++ ".otf"))).1
  let mut corpus : Array String := labels.toArray
  for c in ["katex-spec", "katex-screenshots", "mathlib", "blueprint-rokicki"] do
    corpus := corpus ++ (← corpusLabels s!"corpus/{c}.jsonl")
  let mut differs := 0
  let mut differsSix := 0
  let mut set := 0
  let mut malformed := 0
  let mut flat := 0
  let mut formulas := 0
  let mut groups := 0
  let mut partCount := 0
  for text in corpus do
    let a := render loaded text
    if a != render full text then differs := differs + 1
    if render sixLoaded text != render six text then differsSix := differsSix + 1
    -- the entry point that a program used before `typesetLabel`
    let l0 := ((typesetLabel loaded text).toOption.map (·.box.width)).getD Label.maxdimen
    let old := (Text.typeset text loaded.resolver Label.settings
      (({} : LabelStyle).vars l0)).toOption.map
        (·.toDisplayList.textForm)
    match typesetLabel loaded text with
    | .error _ => pure ()
    | .ok l =>
      set := set + 1
      if old != some l.list.textForm then differs := differs + 1
      let ps := l.pieces
      if !Label.Piece.wellFormed ps l.list.items.size then malformed := malformed + 1
      formulas := formulas + l.list.formulas.size
      for h : k in [0:l.list.formulas.size] do
        let f := l.list.formulas[k]
        if f.stop > f.start && ps.any fun p =>
            p.formula == some k && p.path.startsWith (if k == 0 then "f0/" else s!"f{k}/") then
          flat := flat + 1
      for p in ps do
        partCount := partCount + 1
        if p.isGroup then groups := groups + 1
  cs := cs.push (s!"loaders: the fonts from files and the built-in fonts give the same labels \
    ({differs} of {corpus.size} differ)", differs == 0)
  cs := cs.push (s!"loaders: the six files and the built-in default give the same labels \
    ({differsSix} differ)", differsSix == 0)
  cs := cs.push (s!"pieces: the invariants hold for each label ({malformed} of {set} do not)",
    malformed == 0 && set > 2000)
  cs := cs.push (s!"pieces: each formula of the corpus has its tree ({flat} of {formulas} do not)",
    flat == 0)
  let bad := cs.filter (!·.2)
  IO.println s!"  built-in fonts, labels and pieces: {cs.size - bad.size} of {cs.size} hold \
    ({corpus.size} labels, {set} set, {formulas} formulas, {partCount} pieces, {groups} groups)"
  return bad.map (s!"check: " ++ ·.1)

end PureChecks
