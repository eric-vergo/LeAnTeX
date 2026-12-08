/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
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
`--font-url` is where the HTML page finds them. Without `--font-url`, the page finds them at the
path from the page's folder to `DIR`, a relative URL. Exit status 1 when the source does not
typeset (the error is printed with its position) or is a file too large to be typeset (it is
not read), 2 for bad usage or missing fonts.

`--document` typesets a whole LaTeX document (`\documentclass{article}`) and writes into
`OUTDIR`: `page-N.svg` for every page, `document.svg` (all pages), `document.html` (the pages
as sheets) and `web.html` (one continuous page); with `--external-css` the HTML files take
their positions from `document.css` and `web.css` instead of `style` attributes. Images
(`\includegraphics`) are read from the source file's directory only: a path that is not
relative, contains `..`, or leads (through a link) outside that directory is refused, as is a
file over 16 MiB. Formulas are set with TeX's own rules and the Computer Modern metric files
read from the directories `--tfm` names (by default those of `/usr/local/texlive/*`), when they
are there; else with the KaTeX-compatible layout. Without `--document`, `--tfm` is ignored
with a warning: a fragment's formulas are laid out by the KaTeX-compatible layout.

The output folder of `--document` is self-contained. Without `--font-url`, the font files that
the HTML pages use are copied into `OUTDIR/fonts/` with the fonts' licence (`License.txt`), and
the pages find them at the relative URL `fonts/`: the folder can be moved or served from any
path. The files are written first into a temporary folder inside `OUTDIR` and then moved into
place, so an export that fails leaves the earlier output as it was. After an export succeeds,
the files `page-N.svg` that an earlier export wrote and this one did not (N greater than the
new page count) are removed. Only regular files with exactly that name (`page-`, a number
without leading zeros, `.svg`) are removed; no other file of the folder is touched.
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

/-- The path from the folder `fromDir` to `to`, both absolute and without `.` or `..`, as a
relative URL (`..` steps, then the rest of `to`). -/
def relativeUrl (fromDir to : System.FilePath) : String :=
  let parts := fun (p : System.FilePath) => (p.toString.splitOn "/").filter (!·.isEmpty)
  let a := parts fromDir
  let b := parts to
  let common := ((a.zip b).takeWhile fun (x, y) => x == y).length
  let up := List.replicate (a.length - common) ".."
  let rest := up ++ b.drop common
  if rest.isEmpty then "." else "/".intercalate rest

/-- The font files that an HTML page loads from the folder `dir` (its `url("dir/…")` values): plain
file names only. -/
def fontFilesOf (html dir : String) : Array String :=
  (((html.splitOn s!"url(\"{dir}/").drop 1).toArray.map fun part =>
    (part.splitOn "\"").headD "").filter fun n =>
      !n.isEmpty && !(n.contains '/') && !(n.contains '\\') && n != "." && n != ".."

/-- `true` if `name` is the name of a page file of an export with fewer than `n` pages:
`page-`, a number greater than `n` without leading zeros, `.svg`. -/
def isStalePage (name : String) (n : Nat) : Bool :=
  if name.startsWith "page-" && name.endsWith ".svg" then
    let num := ((name.drop 5).dropEnd 4).toString
    !num.isEmpty && num.all Char.isDigit && !num.startsWith "0" && num.toNat! > n
  else false

/-- Writes the files of an export into `out`: first into a temporary folder inside `out`, then
moved into place, then the page files of an earlier, longer export removed (see the module
docstring). `files` are paths relative to `out` (at most one folder deep) and their contents;
`pages` is the page count. If writing fails, the earlier output stays and the temporary folder
is removed. -/
def writeExport (out : System.FilePath) (files : Array (String × ByteArray)) (pages : Nat) :
    IO Unit := do
  IO.FS.createDirAll out
  let stage := out / s!".leantex-export-{← IO.Process.getPID}"
  if ← stage.pathExists then IO.FS.removeDirAll stage
  IO.FS.createDirAll stage
  try
    for (name, bytes) in files do
      if let some d := (stage / name).parent then IO.FS.createDirAll d
      IO.FS.writeBinFile (stage / name) bytes
    for (name, _) in files do
      if let some d := (out / name).parent then IO.FS.createDirAll d
      IO.FS.rename (stage / name) (out / name)
  finally
    IO.FS.removeDirAll stage
  for e in ← out.readDir do
    if isStalePage e.fileName pages then
      if (← e.path.symlinkMetadata).type == .file then IO.FS.removeFile e.path

/-- Typesets a document into a directory (see the module docstring). -/
def renderDocument (fonts : Fonts) (a : Args) (src out : String) : IO UInt32 := do
  let .ok source ← readSource src
    | IO.eprintln s!"{terminalText src}: error: source too long"; return 1
  let dir := (System.FilePath.mk src).parent.getD "."
  let images ← loadImages dir source
  let dirs ← if a.tfm.isEmpty then TeXMath.texLiveTfmDirs else pure (a.tfm.map (⟨·⟩))
  let (tfms, refused) ← TeXMath.readTfmDirs dirs
  for r in refused do IO.eprintln s!"warning: metric file refused: {r}"
  let cfg : Text.Settings := { images := fun p => images[p]?, mathTfms := tfms }
  let title := (System.FilePath.mk src).fileStem.getD "document"
  match Doc.typesetDocument source fonts.resolver cfg,
      Doc.typesetDocument source fonts.resolver { cfg with continuous := true } with
  | .ok r, .ok web =>
    let pages := svgPages fonts.set r title
    let combined := svgCombined fonts.set r title
    let fontUrl := a.fontUrl.getD "fonts"
    let (html, css) := htmlPages fonts.set r
      { fontUrl, title, externalStyles := a.externalCss, styleUrl := "document.css" }
    let (wh, wc) := htmlPages fonts.set web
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
    if a.fontUrl.isNone then
      let used := (fontFilesOf html "fonts" ++ fontFilesOf wh "fonts").foldl
        (fun acc n => if acc.contains n then acc else acc.push n) #[]
      for n in used ++ #["License.txt"] do
        let f := System.FilePath.mk a.fonts / n
        if ← f.pathExists then files := files.push ("fonts/" ++ n, ← IO.FS.readBinFile f)
    writeExport out files pages.size
    for w in r.warnings do IO.eprintln s!"{terminalText src}: warning: {terminalText w}"
    IO.println s!"{terminalText src}: {r.pages.size} pages, {r.passes} passes"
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
  let fontUrl ← match a.fontUrl with
    | some u => pure u
    | none => do
      let dir := (System.FilePath.mk out).parent.getD "."
      let dir : System.FilePath := if dir.toString.isEmpty then "." else dir
      try pure (relativeUrl (← IO.FS.realPath dir) (← IO.FS.realPath a.fonts))
      catch _ => pure a.fonts
  let opts : RenderOptions := { html := a.html, math := a.math, fontUrl }
  match render fonts source opts with
  | .ok s => IO.FS.writeFile out s; return 0
  | .error (pos, msg) =>
    IO.eprintln s!"{terminalText src}: error at character {pos}: {terminalText msg}"; return 1
