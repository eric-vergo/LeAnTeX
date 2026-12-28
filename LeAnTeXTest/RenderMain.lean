/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX

/-!
# `leantex-render`

Typesets a LaTeX fragment with the text layer and New Computer Modern, and writes it as SVG or
HTML.

```
lake exe leantex-render [--html] [--math] [--fonts DIR] [--font-url URL] FILE OUT
lake exe leantex-render --document [--external-css] [--fonts DIR] [--font-url URL]
  [--tfm DIR]… FILE OUTDIR
```

`--html` writes an HTML page (else an SVG picture); `--math` takes the file as one formula in
display mode instead of text. The fonts are read from `DIR` (default `fonts/newcomputermodern`);
`--font-url` is where the HTML page finds them. Without `--font-url`, the font files that the
page uses are copied into a folder `fonts/` beside the page, with their license files (see
below), and the page finds them at the relative URL `fonts/`. Exit status 1 when the source does
not typeset (the error is printed with its position), is a file too large to be typeset (it is
not read) or cannot be written, 2 for bad usage or missing fonts.

`--document` typesets a whole LaTeX document (`\documentclass{article}`) and writes into
`OUTDIR`: `page-N.svg` for every page, `document.svg` (all pages), `document.html` (the pages
as sheets) and `web.html` (one continuous page); with `--external-css` the HTML files take
their positions from `document.css` and `web.css` instead of `style` attributes. Images
(`\includegraphics`) are read from the source file's directory only: a path that is not
relative, contains `..`, or leads (through a link) outside that directory is refused, as is a
file over 16 MiB. Formulas are set with TeX's own rules and the Computer Modern metric files
read from the directories `--tfm` names (by default those of `/usr/local/texlive/*` and
`/usr/share/texlive`), when they are there; else with the KaTeX-compatible layout. Without
`--document`, `--tfm` is ignored with a warning: a fragment's formulas are laid out by the
KaTeX-compatible layout.

The output folder of `--document` is self-contained. Without `--font-url`, the font files that
the HTML pages and style sheets use are copied into `OUTDIR/fonts/`, and the pages find them at
the relative URL `fonts/`: the folder can be moved or served from any path. For files that match
the manifest the exporter supplies the GUST Font License (`GUST-FONT-LICENSE.txt`),
the LaTeX Project Public License it refers to
(`LPPL-1.3c.txt`), the package's statement (`License.txt`) and a `README.txt` that says what the
files are and where the complete package is. Other fonts need the three notices from the
font directory or its parent for a local copy. Use `--font-url` to supply fonts separately.

How an export replaces the files of an earlier one, in this order:

1. It takes the lock file `.leantex-export.lock` in the folder. If the lock file is there, the
   export stops with an error: two exports into one folder at the same time are not supported.
2. It writes all new files into a new folder with an unpredictable name inside the folder.
   A failure here leaves the earlier files as they were.
3. It moves the earlier files that the new export replaces, and the stale pages (below), into
   that folder; then it moves the new files into place. A failure in this step moves the
   earlier files back.
4. It removes its folder (with the earlier files) and the lock file.

A document export writes, with its other files, the record `.leantex-pages` of the page files
that it wrote: the line `leantex pages 1`, then one line `page-N.svg` for each page. The stale
pages of an export of `n` pages are the files that the record of the earlier export lists, of a
number greater than `n`, that are regular files (not links, not folders). A `page-N.svg` that
the record does not list (a user's file, or a page of an export without a record), or that is a
link or a folder, is left in place, and the program prints a warning that names it and says
why. A record that is not a regular file,
that is larger than 1 MiB, that does not begin with the line `leantex pages 1`, that does not
end with a line break, or that has a line that is not `page-`, a number without leading zeros,
`.svg`, is not read: no page is removed.

If the program stops during step 3 (it is killed, or the computer stops), the output can be a
mix of earlier and new files; the lock file stays, names the folder of step 2, and the next
export stops with an error until the lock file is removed. Only stale pages are removed; no
other file of the folder is touched. The exporter never writes or removes through a link: a
link where a file goes is replaced as a link, and a `fonts` that is a link, or a folder where a
file goes, stops the export with an error.

A fragment's page is written the same way into its folder (without stale pages).

For the tests, `LEANTEX_EXPORT_FAIL` stops the export at lock setup (`prepare`), during folder
creation (`stage`), before the directory scan (`enumerate`), or after the first file of a step
(`write`, `backup`, `place`). `LEANTEX_EXPORT_HOLD_MS` sets a delay after lock acquisition.
-/

open LeAnTeX LeAnTeX.Backend

/-- The options read from the command line. -/
structure Args where
  /-- Write HTML. -/
  html : Bool := false
  /-- Take the source as one display formula. -/
  math : Bool := false
  /-- The font directory. -/
  fonts : String := "fonts/newcomputermodern"
  /-- Where the HTML page finds the fonts, if not at the default (see the module docstring). -/
  fontUrl : Option String := none
  /-- Typeset a whole document into a directory. -/
  document : Bool := false
  /-- Generated style sheets instead of `style` attributes. -/
  externalCss : Bool := false
  /-- The directories of the metric files (`--tfm`). -/
  tfm : Array String := #[]
  /-- The source file and the output file. -/
  files : List String := []

/-- Reads the command line. -/
def parseArgs : List String → Args → Option Args
  | [], a => some a
  | "--html" :: r, a => parseArgs r { a with html := true }
  | "--math" :: r, a => parseArgs r { a with math := true }
  | "--document" :: r, a => parseArgs r { a with document := true }
  | "--external-css" :: r, a => parseArgs r { a with externalCss := true }
  | "--fonts" :: d :: r, a => parseArgs r { a with fonts := d }
  | "--font-url" :: u :: r, a => parseArgs r { a with fontUrl := some u }
  | "--tfm" :: d :: r, a => parseArgs r { a with tfm := a.tfm.push d }
  | f :: r, a => if f.startsWith "--" then none else parseArgs r { a with files := a.files ++ [f] }

/-- The images of a document in `dir`: every file the source names that is a regular file
inside `dir` (its real path under `dir`'s), read whole up to `Settings.maxImage` bytes each and
`Settings.maxImagesTotal` together (a file named twice is read once; the files past the total
are left out, so the typesetter reports them). -/
def loadImages (dir : System.FilePath) (src : String) : IO (Std.HashMap String ByteArray) := do
  let root ← IO.FS.realPath dir
  let mut out : Std.HashMap String ByteArray := {}
  let mut total := 0
  let cfg : Text.Settings := {}
  for piece in (src.splitOn "\\includegraphics").drop 1 do
    let after := (piece.splitOn "{").drop 1
    let some p := after.head? | continue
    let p := ((p.splitOn "}").headD "").trimAscii.toString
    if !Text.Typeset.safeImagePath p || out.contains p then continue
    let f := dir / p
    if !(← f.pathExists) then continue
    let real ← IO.FS.realPath f
    if !(real.toString.startsWith (root.toString ++ "/")) then continue
    let md ← real.metadata
    if md.type != .file || md.byteSize.toNat > cfg.maxImage then continue
    if total + md.byteSize.toNat > cfg.maxImagesTotal then continue
    let bytes ← IO.FS.readBinFile real
    total := total + bytes.size
    out := out.insert p bytes
  return out

/-- The most bytes the files of one document may have together (512 MiB): the text of a document
is bounded by the typesetter's caps and each image is written once per file, so this is a last
guard, refused before anything is written. -/
def maxOutputBytes : Nat := 512 * 1024 * 1024

/-- The font files that the written files load from the folder `dir` (their
`url("dir/…")` values): plain file names only. -/
def fontFilesOf (text dir : String) : Array String :=
  (text.split s!"url(\"{dir}/").drop 1 |>.map (fun part =>
    (part.takeWhile (· != '"')).toString) |>.filter (fun n =>
      !n.isEmpty && !(n.contains '/') && !(n.contains '\\') && n != "." && n != "..") |>.toArray

/-- The number of the page file `name`: `page-`, a number without leading zeros, `.svg`. -/
def pageNumber? (name : String) : Option Nat :=
  if name.startsWith "page-" && name.endsWith ".svg" then
    let num := ((name.drop 5).dropEnd 4).toString
    if !num.isEmpty && num.all Char.isDigit && !num.startsWith "0" then num.toNat? else none
  else none

/-- `true` if `name` is the name of a page file of an export with fewer than `n` pages:
`page-`, a number greater than `n` without leading zeros, `.svg`. -/
def isStalePage (name : String) (n : Nat) : Bool :=
  match pageNumber? name with
  | some k => k > n
  | none => false

/-- The name of the record of the page files that a document export wrote. -/
def pageRecordName : String := ".leantex-pages"

/-- The first line of the record of the page files. -/
def pageRecordHeader : String := "leantex pages 1"

/-- The largest record of the page files that an export reads, in bytes. -/
def maxPageRecord : Nat := 1024 * 1024

/-- The text of the record of the page files of an export of `n` pages. -/
def pageRecord (n : Nat) : String :=
  pageRecordHeader ++ "\n" ++ String.join ((List.range n).map (s!"page-{· + 1}.svg\n"))

/-- The page files that the record `text` lists, or `none` when it is not well formed: it begins
with the line `pageRecordHeader`, ends with a line break, and every other line is a page file
name (`pageNumber?`). -/
def parsePageRecord (text : String) : Option (Array String) := do
  guard (text.endsWith "\n")
  match (text.dropEnd 1).toString.splitOn "\n" with
  | header :: names =>
    guard (header == pageRecordHeader && names.all (pageNumber? · |>.isSome))
    return names.toArray
  | [] => none

/-- The page files that the record in `out` lists. A record that is missing, is not a regular
file, is larger than `maxPageRecord` or is not well formed (`parsePageRecord`) lists none. -/
def readPageRecord (out : System.FilePath) : IO (Array String) := do
  let f := out / pageRecordName
  let md ← try some <$> f.symlinkMetadata catch _ => pure none
  let some md := md | return #[]
  if md.type != .file || md.byteSize.toNat > maxPageRecord then return #[]
  let bytes ← try IO.FS.readBinFile f catch _ => return #[]
  let some text := String.fromUTF8? bytes | return #[]
  return (parsePageRecord text).getD #[]

/-- The text of the `README.txt` copied with the fonts: what the files are, their license and
where the complete package is. -/
def fontReadme : String :=
  s!"These font files are unmodified files of New Computer Modern, version \
    {LeAnTeX.Fonts.packageVersion}, by Antonis
Tsolomitis. leantex-render (LeAnTeX) copied them here for the pages in the folder above.
This is a selection of the package: only the files that the pages use. The files themselves
are not changed and keep their names.

The fonts are distributed under the GUST Font License (GUST-FONT-LICENSE.txt), which is the
LaTeX Project Public License, version 1.3c or later (LPPL-1.3c.txt). License.txt is the
package's own statement of its licenses. Under the LPPL, a distribution of part of the work
is a modified version: the change is this selection of files, and nothing else.

The complete, unmodified package is available at {LeAnTeX.Fonts.packageUrl}.
Version {LeAnTeX.Fonts.packageVersion}, as CTAN published it, is kept at
{LeAnTeX.Fonts.archiveUrl}
(SHA-256 {LeAnTeX.Fonts.archiveSha256}).
The authors of the fonts give no support for this copy.
"

/-- Names of the notices for a local copy of a custom font set. -/
def fontLicenseFiles : List String := LeAnTeX.Fonts.licenseTexts.map Prod.fst

/-- Read the supplied notice from the font folder or its parent. Refuse an incomplete set. -/
private def localNotice (fontDir : System.FilePath) (name : String) : IO ByteArray := do
  let here := fontDir / name
  let path := if ← here.pathExists then here else (fontDir.parent.getD ".") / name
  let bytes ← IO.FS.readBinFile path
  if ((String.fromUTF8? bytes).getD "").trimAscii.isEmpty then
    throw (IO.userError s!"empty or invalid notice {name}")
  return bytes

/-- The files for the relative font URLs of an export. Supply the package notices only when
every file matches the built-in manifest. For other sets require the caller's notices and
identify the files by name and digest without certifying their origin or license. -/
def fontCopies (fontDir : System.FilePath) (written : Array String) :
    IO (Array (String × ByteArray)) := do
  let used := (written.flatMap (fontFilesOf · "fonts")).foldl
    (fun acc n => if acc.contains n then acc else acc.push n) #[]
  if used.isEmpty then return #[]
  let .ok rows := LeAnTeX.Fonts.manifestRows (include_str "../fonts/MANIFEST.tsv")
    | throw (IO.userError "invalid font manifest")
  let mut out := #[]
  let mut stock := true
  let mut inventory := "\nFiles copied for this export (SHA-256)\n"
  for n in used do
    let bytes ← IO.FS.readBinFile (fontDir / n)
    let hash := LeAnTeX.Fonts.sha256 bytes
    stock := stock && rows.contains (n, toString bytes.size, hash)
    inventory := inventory ++ s!"{n} {hash}\n"
    out := out.push ("fonts/" ++ n, bytes)
  if stock then
    for (n, text) in LeAnTeX.Fonts.licenseTexts do
      out := out.push ("fonts/" ++ n, text.toUTF8)
    return out.push ("fonts/README.txt", (fontReadme ++ inventory).toUTF8)
  for n in fontLicenseFiles do
    let bytes ← try localNotice fontDir n catch e =>
      throw (IO.userError s!"custom font set requires {n} or --font-url: {e}")
    out := out.push ("fonts/" ++ n, bytes)
  let note := "Local copy from the selected font directory. The origin and license of this " ++
    "set are unverified. Check redistribution rights before sharing.\n" ++
    "Supplied notices: " ++ ", ".intercalate fontLicenseFiles ++ "\n"
  IO.eprintln "leantex-render: warning: custom fonts for local use. Check rights before sharing."
  return out.push ("fonts/README.txt", (note ++ inventory).toUTF8)

/-- The name of the lock file that an export holds in its folder while it runs. -/
def lockName : String := ".leantex-export.lock"

/-- The names used for the lock, page record and temporary directories of an export.
Compare without case so that the check also works on case-insensitive file systems. -/
private def reservedName (name : String) : Bool :=
  let n := name.toLower
  let stem := ".leantex-export-"
  n == lockName || n == pageRecordName ||
    (n.startsWith stem && n.length == stem.length + 24 &&
      (n.drop stem.length).toString.all fun (c : Char) => "0123456789abcdef".contains c)

/-- `true` if something (a file, a folder or a link, even a broken one) is at `p`. Links are
not followed. -/
def occupied (p : System.FilePath) : IO Bool := do
  try let _ ← p.symlinkMetadata; return true catch _ => return false

/-- Removes `p` and, for a folder, everything in it. A link is removed itself: the removal never
goes through a link. -/
partial def removeTree (p : System.FilePath) : IO Unit := do
  if (← p.symlinkMetadata).type == .dir then
    for e in ← p.readDir do removeTree e.path
    IO.FS.removeDir p
  else IO.FS.removeFile p

/-- A failure that the tests cause on purpose, at the step that `LEANTEX_EXPORT_FAIL` names. -/
def testFailure (step : String) : IO Unit := do
  if (← IO.getEnv "LEANTEX_EXPORT_FAIL") == some step then
    throw (IO.userError s!"failure caused by the test at the step {step}")

/-- The folders (inside `out`) that the files are written in, for example `fonts`. -/
def subfolders (files : Array (String × ByteArray)) : Array String :=
  (files.filterMap fun (n, _) => match n.splitOn "/" with
    | [d, _] => some d
    | _ => none).foldl (fun acc d => if acc.contains d then acc else acc.push d) #[]

/-- Writes the files of an export into `out` (see the module docstring). `files` are paths
relative to `out`, at most one folder deep. With `pages`, the page files of an earlier, longer
export that its record lists are removed; the other page files beyond the new page count are
left in place and returned. -/
def writeExport (out : System.FilePath) (files : Array (String × ByteArray))
    (pages : Option Nat) : IO (Array String) := do
  IO.FS.createDirAll out
  for d in subfolders files do
    if ← occupied (out / d) then
      if (← (out / d).symlinkMetadata).type != .dir then
        throw (IO.userError s!"{out / d} is a link or a file, not a folder; the exporter \
          does not write through it")
  for (name, _) in files do
    if ← occupied (out / name) then
      if (← (out / name).symlinkMetadata).type == .dir then
        throw (IO.userError s!"{out / name} is a folder; the exporter does not replace it")
  let lock := out / lockName
  let stageName := ".leantex-export-" ++ String.join ((← IO.getRandomBytes 12).toList.map
    fun b => (Nat.toDigits 16 (b.toNat + 256)).drop 1 |> String.ofList)
  let stage := out / stageName
  -- references, so that the step that puts the earlier files back sees how far this one got
  let backed ← IO.mkRef (#[] : Array String)
  let placed ← IO.mkRef (#[] : Array String)
  let h ← try IO.FS.Handle.mk lock .writeNew catch e => do
    unless ← occupied lock do throw e
    throw (IO.userError s!"{lock} exists: another export into this folder is running, or one \
      stopped before it ended. If no export is running, look in the folder that the lock file \
      names (the earlier files are in its `old`, the new ones in its `new`), then remove the \
      lock file")
  try
    testFailure "prepare"
    h.putStrLn stageName
    h.flush
    if let some ms := (← IO.getEnv "LEANTEX_EXPORT_HOLD_MS").bind String.toNat? then
      IO.sleep ms.toUInt32
    -- `createDir` fails if anything is at the name: the folder is this run's own
    IO.FS.createDir stage
  catch e =>
    -- No staging directory belongs to this export if creation failed.
    IO.FS.removeFile lock
    throw e
  let release : IO Unit := do
    try removeTree stage finally IO.FS.removeFile lock
  let (stale, left) ← try
    IO.FS.createDir (stage / "new")
    testFailure "stage"
    IO.FS.createDir (stage / "old")
    for d in subfolders files do
      IO.FS.createDir (stage / "new" / d)
      IO.FS.createDir (stage / "old" / d)
    for (name, bytes) in files do
      IO.FS.writeBinFile (stage / "new" / name) bytes
      testFailure "write"
    match pages with
      | some n => do
        let listed ← readPageRecord out
        let mut xs := #[]
        let mut ys := #[]
        testFailure "enumerate"
        for e in ← out.readDir do
          if isStalePage e.fileName n then
            if (← e.path.symlinkMetadata).type == .file && listed.contains e.fileName then
              xs := xs.push e.fileName
            else ys := ys.push e.fileName
        pure (xs, ys.qsort (· < ·))
      | none => pure (#[], #[])
  catch e =>
    release
    throw e
  try
    for name in files.map (·.1) ++ stale do
      if ← occupied (out / name) then
        IO.FS.rename (out / name) (stage / "old" / name)
        backed.modify (·.push name)
        testFailure "backup"
    for d in subfolders files do
      unless ← occupied (out / d) do IO.FS.createDir (out / d)
    for (name, _) in files do
      IO.FS.rename (stage / "new" / name) (out / name)
      placed.modify (·.push name)
      testFailure "place"
  catch e =>
    -- put the earlier files back
    let mut ok := true
    for name in ← placed.get do
      try IO.FS.rename (out / name) (stage / "new" / name) catch _ => ok := false
    for name in ← backed.get do
      try IO.FS.rename (stage / "old" / name) (out / name) catch _ => ok := false
    if ok then
      release
      throw e
    throw (IO.userError s!"{e}; the earlier files could not all be put back: they are in \
      {stage / "old"}, and {lock} stays")
  release
  return left

/-- A number of things in words: `1 page`, `2 pages`. -/
def count (n : Nat) (one : String) (many : String := one ++ "s") : String :=
  s!"{n} {if n == 1 then one else many}"

/-- Typesets a document into a directory (see the module docstring). -/
def renderDocument (fonts : Fonts) (a : Args) (src out : String) : IO UInt32 := do
  let .ok source ← readSource src
    | IO.eprintln s!"{terminalText src}: error: source too long"; return 1
  let dir := (System.FilePath.mk src).parent.getD "."
  let images ← loadImages dir source
  let dirs ← if a.tfm.isEmpty then TeXMath.defaultTfmDirs else pure (a.tfm.map (⟨·⟩))
  let (tfms, refused) ← TeXMath.readTfmDirs dirs
  for r in refused do IO.eprintln s!"warning: metric file refused: {r}"
  if tfms.isEmpty && !a.tfm.isEmpty then
    IO.eprintln s!"{terminalText src}: warning: the --tfm folders have no metric files \
      ({terminalText (", ".intercalate a.tfm.toList)}); the KaTeX-compatible layout sets the \
      formulas"
  let cfg : Text.Settings := { images := fun p => images[p]?, mathTfms := tfms }
  let title := (System.FilePath.mk src).fileStem.getD "document"
  match Doc.typesetDocumentWithSources source fonts.resolver cfg,
      Doc.typesetDocumentWithSources source fonts.resolver { cfg with continuous := true } with
  | .ok doc, .ok web =>
    let r := doc.result
    let pages := svgPages fonts.set r title
    let combined := svgCombined fonts.set r title
    let fontUrl := a.fontUrl.getD "fonts"
    let (html, css) := htmlPagesWithSources fonts.set doc source
      { fontUrl, title, externalStyles := a.externalCss, styleUrl := "document.css" }
    let (wh, wc) := htmlPagesWithSources fonts.set web source
      { fontUrl, title, externalStyles := a.externalCss, styleUrl := "web.css" }
    let total := pages.foldl (· + ·.utf8ByteSize) 0 + combined.utf8ByteSize + html.utf8ByteSize +
      css.utf8ByteSize + wh.utf8ByteSize + wc.utf8ByteSize
    if total > maxOutputBytes then
      IO.eprintln s!"{terminalText src}: error: the output would have {total} bytes, more than \
        {maxOutputBytes}"
      return 1
    let mut files : Array (String × ByteArray) := #[]
    for h : k in [0:pages.size] do
      files := files.push (s!"page-{k + 1}.svg", pages[k].toUTF8)
    files := files ++ #[("document.svg", combined.toUTF8), ("document.html", html.toUTF8),
      ("web.html", wh.toUTF8)]
    if a.externalCss then
      files := files ++ #[("document.css", css.toUTF8), ("web.css", wc.toUTF8)]
    files := files.push (pageRecordName, (pageRecord pages.size).toUTF8)
    let left ← try
      let copies ← if a.fontUrl.isNone then fontCopies a.fonts #[html, wh, css, wc] else pure #[]
      writeExport out (files ++ copies) (some pages.size)
    catch e =>
      IO.eprintln s!"{terminalText out}: error: {terminalText (toString e)}"
      return 1
    for name in left do
      let path := System.FilePath.mk out / name
      let regular := ((← path.symlinkMetadata.toBaseIO).toOption.map (·.type == .file)).getD false
      let why := if regular then
          s!"the record of the earlier export ({pageRecordName}) does not list it"
        else "it is a link or a folder, not a page file"
      IO.eprintln s!"{terminalText path.toString}: warning: left in place: {why}, so it is not \
        removed as a stale page"
    for w in documentWarnings fonts.set r do
      IO.eprintln s!"{terminalText src}: warning: {terminalText w}"
    IO.println s!"{terminalText src}: {count r.pages.size "page"}, \
      {count r.passes "pass" "passes"}"
    return 0
  | .error e, _ | _, .error e =>
    IO.eprintln s!"{terminalText src}: error at character {e.pos}: {terminalText e.message}"
    return 1

/-- Renders the file named on the command line. -/
def main (argv : List String) : IO UInt32 := do
  let some a := parseArgs argv {} | IO.eprintln "leantex-render: bad option"; return 2
  let [src, out] := a.files
    | IO.eprintln "usage: leantex-render [--html] [--math] [--fonts DIR] [--font-url URL] \
        FILE OUT"
      return 2
  if (out.splitOn "/").any reservedName then
    IO.eprintln s!"leantex-render: reserved export path: {terminalText out}"
    return 1
  let (fonts, missing) ← Fonts.load a.fonts
  if !missing.isEmpty then
    for m in missing do IO.eprintln s!"leantex-render: font {terminalText m}"
    return 2
  if a.document then return ← renderDocument fonts a src out
  if !a.tfm.isEmpty then
    IO.eprintln "leantex-render: warning: --tfm applies to --document only; formulas here are \
      laid out by the KaTeX-compatible layout"
  let .ok source ← readSource src
    | IO.eprintln s!"{terminalText src}: error: source too long"; return 1
  let opts : RenderOptions := { html := a.html, math := a.math, fontUrl := a.fontUrl.getD "fonts" }
  match renderWithWarnings fonts source opts with
  | .ok (s, warnings) =>
    let path := System.FilePath.mk out
    let dir := path.parent.getD "."
    let dir : System.FilePath := if dir.toString.isEmpty then "." else dir
    let name := path.fileName.getD out
    try
      let fontFiles ← if a.html && a.fontUrl.isNone then fontCopies a.fonts #[s] else pure #[]
      if !fontFiles.isEmpty && name.toLower == "fonts" then
        throw (IO.userError "reserved folder name for copied fonts")
      discard <| writeExport dir (#[(name, s.toUTF8)] ++ fontFiles) none
    catch e =>
      IO.eprintln s!"{terminalText out}: error: {terminalText (toString e)}"
      return 1
    for w in warnings do IO.eprintln s!"{terminalText src}: warning: {terminalText w}"
    return 0
  | .error (pos, msg) =>
    IO.eprintln s!"{terminalText src}: error at character {pos}: {terminalText msg}"; return 1
