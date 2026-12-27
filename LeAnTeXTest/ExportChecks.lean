/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX

/-!
# The output folder of `leantex-render`

`leantex-render` is run as a user runs it, in child processes, on documents and fragments in a
private temporary folder that the checks remove at the end. Each check that needs one uses a
stand-in victim inside that folder: a file or folder that the program must not change.

* **Pages.** A document exported again into the same folder leaves the page files of the new
  export only: with fewer pages, the extra `page-N.svg` files of the earlier export are gone;
  with more pages, every new page is there. Files of the folder that are not the exporter's own
  (`page-02.svg`, `page-2.svg.bak`, `page-x.svg`, `page-9.svgz`, `notes.txt`, a folder
  `page-7.svg`) stay.
* **Only the exporter's pages go.** The exporter removes only the pages that its record of the
  earlier export (`.leantex-pages`) lists: a user's `page-3.svg` in a folder without a
  record survives an export of one page, and the program says that it left it; a page that the
  record lists goes; with the record removed, or corrupt (a line of another form, a name that is
  not a page, a link), no page is removed, and a file that the record names but that is not a
  page (`notes.txt`) is never removed; a listed page that is a link or a folder stays, with a
  warning.
* **Failures.** A source that does not typeset, a failure caused at each step of the
  replacement (`LEANTEX_EXPORT_FAIL`), a folder that cannot be written and a lock file left by
  another run each give exit status 1 and a plain error, and leave the earlier output as it
  was, with no lock file or temporary folder left behind. Of two exports into one folder at
  the same time, the second stops with an error and the first finishes.
* **Links.** The exporter never writes or removes through a link: a link at the lock file's
  name, a `fonts` that is a link to another folder, a page file that is a link to another
  file, and a link to another folder with the name of a temporary folder leave their targets
  as they were.
* **Fonts.** Every font URL of the HTML pages and, with `--external-css`, of the style sheets
  is relative and names a file inside the output folder, also after the folder is moved;
  resolved as a server resolves it under a subpath (`/LeAnTeX/out/`), it stays under that
  subpath. The license files and `README.txt` are copied with the fonts. A fragment's page gets
  its fonts in a `fonts/` folder beside it the same way.
* **No local path.** No output file of any kind holds the temporary folder's path, the
  repository's path, the home folder or the user name as a path part, and no URL leaves the
  output's own folder tree.
-/

namespace ExportChecks

/-- The path of `leantex-render`, beside the test driver. -/
def renderExe : IO System.FilePath :=
  return ((← IO.appPath).parent.getD ".") / "leantex-render"

/-- Runs `leantex-render` with `args` and the environment `env`; its exit status and its
standard error. -/
def renderOut (args : Array String) (env : Array (String × Option String) := #[]) :
    IO (UInt32 × String) := do
  let out ← IO.Process.output { cmd := (← renderExe).toString, args, env }
  return (out.exitCode, out.stderr)

/-- Runs `leantex-render` with `args`; its exit status. -/
def render (args : Array String) : IO UInt32 := return (← renderOut args).1

/-- Removes `p` and everything in it, never through a link (a link is removed itself). -/
partial def removeTree (p : System.FilePath) : IO Unit := do
  if (← p.symlinkMetadata).type == .dir then
    for e in ← p.readDir do removeTree e.path
    IO.FS.removeDir p
  else IO.FS.removeFile p

/-- Every file under `dir` (links not followed; a link is listed with its target's path as its
content), with its path relative to `dir` and its bytes, sorted by path. -/
partial def snapshot (dir : System.FilePath) (pre : String := "") :
    IO (Array (String × ByteArray)) := do
  let mut out := #[]
  for e in ← dir.readDir do
    let md ← e.path.symlinkMetadata
    let name := pre ++ e.fileName
    if md.type == .dir then out := out ++ (← snapshot e.path (name ++ "/"))
    else if md.type == .symlink then
      out := out.push (name, ("link " ++ (← IO.Process.output
        { cmd := "/usr/bin/readlink", args := #[e.path.toString] }).stdout).toUTF8)
    else out := out.push (name, ← IO.FS.readBinFile e.path)
  return out.qsort (·.1 < ·.1)

/-- Whether two snapshots are the same. -/
def sameSnapshot (a b : Array (String × ByteArray)) : Bool :=
  a.size == b.size && (a.zip b).all fun ((n, x), (m, y)) => n == m && x.data == y.data

/-- A document of `n` pages, one word on each. -/
def pagesDoc (n : Nat) : String :=
  "\\documentclass{article}\n\\begin{document}\n" ++
    "\n\\newpage\n".intercalate ((List.range n).map fun k => s!"Page {k + 1}.") ++
    "\n\\end{document}\n"

/-- The names of the files and folders in `dir`, sorted. -/
def names (dir : System.FilePath) : IO (Array String) := do
  let es ← dir.readDir
  return (es.map (·.fileName)).qsort (· < ·)

/-- The page files of a folder: the names `page-N.svg`, sorted. -/
def pageFiles (dir : System.FilePath) : IO (Array String) := do
  return (← names dir).filter fun n => n.startsWith "page-" && n.endsWith ".svg"

/-- The text of every `url(…)` in `s`, without quotes. -/
def urls (s : String) : Array String :=
  ((s.splitOn "url(").drop 1).toArray.map fun part =>
    let u := (part.splitOn ")").headD ""
    ((u.trimAscii.toString.replace "\"" "").replace "'" "")

/-- `rel` resolved against the folder `base` (a list of path components), as a URL is: `.`
and `..` steps are taken; `none` if a `..` leaves the root. -/
def resolve (base : List String) (rel : String) : Option (List String) :=
  (rel.splitOn "/").foldlM (init := base) fun acc c =>
    if c == "." || c.isEmpty then some acc
    else if c == ".." then (if acc.isEmpty then none else some acc.dropLast)
    else some (acc ++ [c])

/-- The font checks of an exported folder `dir`: every URL of `files` is relative and names a
file inside `dir`, also as served under `/LeAnTeX/out/`; there is at least one. -/
def fontUrlsResolve (dir : System.FilePath)
    (files : List String := ["document.html", "web.html"]) : IO Bool := do
  let mut ok := true
  let mut count := 0
  for f in files do
    let s ← IO.FS.readFile (dir / f)
    for u in urls s do
      count := count + 1
      if u.startsWith "/" || (u.splitOn "://").length > 1 then ok := false
      match resolve [] u with
      | some parts =>
        let file := parts.foldl (· / ·) dir
        if !(← file.pathExists) then ok := false
      | none => ok := false
      match resolve ["LeAnTeX", "out"] u with
      | some ("LeAnTeX" :: "out" :: _) => pure ()
      | _ => ok := false
  return ok && count > 0

/-- No file in `dir` (recursively) holds `path` (an absolute local path). -/
partial def holdsNoPath (dir : System.FilePath) (path : String) : IO Bool := do
  for e in ← dir.readDir do
    let t := (← e.path.symlinkMetadata).type
    if t == .dir then
      if !(← holdsNoPath e.path path) then return false
    else if t == .file then
      let bytes ← IO.FS.readBinFile e.path
      if let some s := String.fromUTF8? bytes then
        if (s.splitOn path).length > 1 then return false
  return true

/-- The checks of failed exports: each step, a read-only folder, a lock file left behind, two
runs at the same time. -/
def failureChecks (scratch : System.FilePath) (fontArgs : Array String) :
    IO (Array (String × Bool)) := do
  let mut r := #[]
  let src := scratch / "fail.tex"
  let out := scratch / "fail"
  IO.FS.writeFile src (pagesDoc 2)
  let _ ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  IO.FS.writeFile src (pagesDoc 3)
  let noMetrics := scratch / "no-metrics"
  IO.FS.createDirAll noMetrics
  let (st, err) ← renderOut (#["--document"] ++ fontArgs ++
    #["--tfm", noMetrics.toString, src.toString, out.toString])
  r := r.push ("export: a warning says that the --tfm folders have no metric files",
    st == 0 && err.contains "the --tfm folders have no metric files")
  let left := fun (o : System.FilePath) => do
    let ns ← names o
    return ns.any (fun n => n.startsWith ".leantex-export")
  for step in ["prepare", "stage", "write", "enumerate", "backup", "place"] do
    let out := scratch / ("failure-" ++ step)
    IO.FS.writeFile src (pagesDoc 2)
    let initial ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
    IO.FS.writeFile src (pagesDoc 1)
    let before ← snapshot out
    let (st, err) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
      #[("LEANTEX_EXPORT_FAIL", some step)]
    let after ← snapshot out
    r := r.push (s!"export: a failure at the step {step} leaves the earlier output, no lock \
      and no temporary folder", initial == 0 && st == 1 &&
        sameSnapshot before after && !(← left out) && err.contains ("step " ++ step))
    let retry ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
    r := r.push (s!"export: a retry after {step} needs no cleanup",
      retry == 0 && !(← left out) && (← pageFiles out) == #["page-1.svg"])
  IO.FS.writeFile src (pagesDoc 3)
  -- a folder that cannot be written: a plain error
  let ro := scratch / "readonly"
  IO.FS.createDirAll ro
  IO.setAccessRights ro { user := { read := true, «execution» := true } }
  let (st, err) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, (ro / "x").toString])
  IO.setAccessRights ro { user := { read := true, write := true, «execution» := true } }
  r := r.push (s!"export: a folder that cannot be written is a plain error: {err.take 120}",
    st == 1 && (err.splitOn "error").length > 1 && (err.splitOn "uncaught").length == 1)
  -- a lock file left behind: the export stops and changes nothing
  let before ← snapshot out
  IO.FS.writeFile (out / ".leantex-export.lock") ".leantex-export-old\n"
  let (st2, err2) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  IO.FS.removeFile (out / ".leantex-export.lock")
  r := r.push ("export: with a lock file left behind, the export stops and changes nothing",
    st2 == 1 && (err2.splitOn ".leantex-export.lock").length > 1 &&
      sameSnapshot before (← snapshot out))
  -- two exports at the same time: the second stops, the first finishes
  let exe ← renderExe
  let spawnArgs : IO.Process.SpawnArgs :=
    { cmd := exe.toString, args := #["--document"] ++ fontArgs ++ #[src.toString, out.toString]
      env := #[("LEANTEX_EXPORT_HOLD_MS", some "3000")], stdout := .null, stderr := .null }
  let child ← IO.Process.spawn spawnArgs
  let mut waited := 0
  while !(← (out / ".leantex-export.lock").pathExists) && waited < 200 do
    IO.sleep 50
    waited := waited + 1
  let (st3, _) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  let st4 ← child.wait
  r := r.push ("export: of two exports into one folder at once, the second stops and the \
    first finishes", st3 == 1 && st4 == 0 && (← pageFiles out).size == 3 && !(← left out))
  return r

/-- The checks of links in the output folder: the exporter never writes or removes through
one. Each link points to a stand-in victim in `scratch`. -/
def linkChecks (scratch : System.FilePath) (fontArgs : Array String) :
    IO (Array (String × Bool)) := do
  let mut r := #[]
  let src := scratch / "link.tex"
  IO.FS.writeFile src (pagesDoc 1)
  let victim := scratch / "victim"
  IO.FS.createDirAll victim
  IO.FS.writeFile (victim / "keep.txt") "victim"
  IO.FS.writeFile (victim / "NewCM10-Book.otf") "victim"
  let ln := fun (target link : System.FilePath) => do
    let _ ← IO.Process.output { cmd := "/bin/ln", args := #["-s", target.toString, link.toString] }
  let base ← snapshot victim
  -- a link at the lock file's name
  let o1 := scratch / "link1"
  IO.FS.createDirAll o1
  ln (victim / "keep.txt") (o1 / ".leantex-export.lock")
  let (s1, _) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, o1.toString])
  r := r.push ("export: a link at the lock file's name stops the export; its target stays",
    s1 == 1 && sameSnapshot base (← snapshot victim))
  -- `fonts` a link to another folder
  let o2 := scratch / "link2"
  IO.FS.createDirAll o2
  ln victim (o2 / "fonts")
  let (s2, _) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, o2.toString])
  r := r.push ("export: a fonts folder that is a link stops the export; its target stays",
    s2 == 1 && sameSnapshot base (← snapshot victim))
  -- a page file that is a link to another file, and a link with a temporary folder's name
  let o3 := scratch / "link3"
  IO.FS.createDirAll o3
  ln (victim / "keep.txt") (o3 / "page-1.svg")
  ln victim (o3 / ".leantex-export-0")
  let (s3, _) ← renderOut (#["--document"] ++ fontArgs ++ #[src.toString, o3.toString])
  let pageIsFile := (← (o3 / "page-1.svg").symlinkMetadata).type == .file
  r := r.push ("export: a page file that is a link is replaced as a link, and a link with a \
    temporary folder's name is left alone; their targets stay", s3 == 0 && pageIsFile &&
      sameSnapshot base (← snapshot victim) && (← (o3 / ".leantex-export-0").pathExists))
  return r

/-- The checks of the record of the pages that an export wrote (`.leantex-pages`): only the
pages that it lists are removed (see the module docstring). -/
def recordChecks (scratch : System.FilePath) (fontArgs : Array String) :
    IO (Array (String × Bool)) := do
  let mut r := #[]
  let src := scratch / "record.tex"
  let readOr : System.FilePath → IO String := fun f => do
    if ← f.pathExists then IO.FS.readFile f else pure ""
  let export_ : Nat → System.FilePath → IO (UInt32 × String) := fun n out => do
    IO.FS.writeFile src (pagesDoc n)
    renderOut (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  -- a user's page in a folder that no export wrote
  let user := scratch / "user"
  IO.FS.createDirAll user
  IO.FS.writeFile (user / "page-3.svg") "a user's file"
  let (u1, uErr) ← export_ 1 user
  r := r.push ("export record: a user's page-3.svg survives an export of one page, and the \
      program says that it left it",
    u1 == 0 && (← readOr (user / "page-3.svg")) == "a user's file" &&
      (uErr.splitOn "left in place").length > 1 && (uErr.splitOn "page-3.svg").length > 1)
  -- a stale page of the earlier export goes; the record lists the pages of the new export
  let ex := scratch / "record-out"
  let (e1, _) ← export_ 3 ex
  let (e2, _) ← export_ 1 ex
  let record ← readOr (ex / ".leantex-pages")
  r := r.push (s!"export record: the stale pages of the earlier export go, and the record lists \
      the new pages: {← pageFiles ex}",
    e1 == 0 && e2 == 0 && (← pageFiles ex) == #["page-1.svg"] &&
      (record.splitOn "\n").filter (·.startsWith "page-") == ["page-1.svg"])
  -- without the record, no page goes
  let (_, _) ← export_ 3 ex
  if ← (ex / ".leantex-pages").pathExists then IO.FS.removeFile (ex / ".leantex-pages")
  let (m1, _) ← export_ 1 ex
  r := r.push (s!"export record: without the record, no page goes: {← pageFiles ex}",
    m1 == 0 && (← pageFiles ex) == #["page-1.svg", "page-2.svg", "page-3.svg"])
  -- corrupt records remove nothing, and a name that is not a page is never removed
  let mut corruptOk := true
  for (i, body) in [(0, "leantex pages 1\npage-2.svg\npage-3.svg\n../x\n"),
      (1, "leantex pages 1\npage-2.svg\npage-3.svg\nnotes.txt\n"),
      (2, "something else\npage-2.svg\npage-3.svg\n"),
      (3, "leantex pages 1\npage-02.svg\n"),
      (4, "leantex pages 1\npage-2.svg\npage-3.svg")] do
    let d := scratch / s!"corrupt-{i}"
    let (_, _) ← export_ 3 d
    IO.FS.writeFile (d / "notes.txt") "keep"
    IO.FS.writeFile (d / "page-02.svg") "keep"
    IO.FS.writeFile (d / ".leantex-pages") body
    let (c, _) ← export_ 1 d
    corruptOk := corruptOk && c == 0 &&
      (← pageFiles d) == #["page-02.svg", "page-1.svg", "page-2.svg", "page-3.svg"] &&
      (← (d / "notes.txt").pathExists)
  -- a record that is a link is not read
  let l := scratch / "record-link"
  let (_, _) ← export_ 3 l
  IO.FS.writeFile (scratch / "elsewhere-record") "leantex pages 1\npage-2.svg\npage-3.svg\n"
  if ← (l / ".leantex-pages").pathExists then IO.FS.removeFile (l / ".leantex-pages")
  let ln ← IO.Process.output { cmd := "/bin/ln", args := #["-s",
    (scratch / "elsewhere-record").toString, (l / ".leantex-pages").toString] }
  let (k, _) ← export_ 1 l
  r := r.push ("export record: a corrupt record, or a record that is a link, removes no page, \
      and a name in it that is not a page is never removed",
    corruptOk && ln.exitCode == 0 && k == 0 &&
      (← pageFiles l) == #["page-1.svg", "page-2.svg", "page-3.svg"])
  -- a record that is well formed works after a corrupt one was replaced
  r := r.push ("export record: an export writes a well-formed record after a corrupt one",
    (← readOr (l / ".leantex-pages")) == "leantex pages 1\npage-1.svg\n")
  -- a page that the record lists but that is a link or a folder stays, with a warning
  let odd := scratch / "record-odd"
  let (_, _) ← export_ 3 odd
  IO.FS.writeFile (scratch / "elsewhere-page") "kept"
  IO.FS.removeFile (odd / "page-2.svg")
  let ln2 ← IO.Process.output { cmd := "/bin/ln", args := #["-s",
    (scratch / "elsewhere-page").toString, (odd / "page-2.svg").toString] }
  IO.FS.removeFile (odd / "page-3.svg")
  IO.FS.createDirAll (odd / "page-3.svg")
  let (o1, oErr) ← export_ 1 odd
  r := r.push ("export record: a listed page that is a link or a folder stays, the link's target \
      is not touched, and the program says that it left each",
    ln2.exitCode == 0 && o1 == 0 && (← (odd / "page-3.svg").isDir) &&
      (← (odd / "page-2.svg").symlinkMetadata).type == .symlink &&
      (← readOr (scratch / "elsewhere-page")) == "kept" &&
      (oErr.splitOn "page-2.svg: warning: left in place").length > 1 &&
      (oErr.splitOn "page-3.svg: warning: left in place").length > 1)
  return r

/-- A relocated font set with no license files, then a changed face with and without notices.
Both HTML entry points must use the same rule. -/
def copyChecks (scratch : System.FilePath) : IO (Array (String × Bool)) := do
  let mut r := #[]
  let root := (← IO.currentDir) / "fonts" / "newcomputermodern"
  let fonts := scratch / "copies" / "source"
  IO.FS.createDirAll fonts
  for e in ← root.readDir do
    if e.fileName.endsWith ".otf" then
      IO.FS.writeBinFile (fonts / e.fileName) (← IO.FS.readBinFile e.path)
  let book := "NewCM10-Book.otf"
  let src := scratch / "copy.tex"
  IO.FS.writeFile src "Hello."
  let dir := scratch / "local"
  let args := #["--fonts", fonts.toString]
  let frag := #["--html", src.toString, (dir / "index.html").toString]
  let stock ← render (args ++ frag)
  let supplied ← LeAnTeX.Fonts.licenseTexts.allM fun (n, text) => do
    let f := dir / "fonts" / n
    unless ← f.pathExists do return false
    return (← IO.FS.readBinFile f).data == text.toUTF8.data
  let readme := dir / "fonts" / "README.txt"
  let original ← IO.FS.readFile readme
  r := r.push ("export: a relocated stock face gets the complete license texts",
    stock == 0 && supplied && original.contains LeAnTeX.Fonts.archiveSha256)
  let before ← snapshot dir
  let changed := (← IO.FS.readBinFile (fonts / book)).push 0
  IO.FS.writeBinFile (fonts / book) changed
  let (bad, msg) ← renderOut (args ++ frag)
  r := r.push ("export: no notices for a changed face leaves the earlier page intact",
    bad == 1 && msg.contains "--font-url" && sameSnapshot before (← snapshot dir))
  let external := scratch / "hosted"
  let hosted ← render (args ++ #["--font-url", "assets", "--html", src.toString,
    (external / "index.html").toString])
  r := r.push ("export: an explicit URL leaves custom fonts to the caller",
    hosted == 0 && !(← (external / "fonts").pathExists) &&
      (← IO.FS.readFile (external / "index.html")).contains ("assets/" ++ book))
  IO.FS.writeFile src (pagesDoc 1)
  let doc := args ++ #["--document", src.toString, dir.toString]
  for (n, _) in LeAnTeX.Fonts.licenseTexts do
    IO.FS.writeFile (fonts / n) ("Supplied " ++ n)
  let (localCode, warning) ← renderOut doc
  let note ← IO.FS.readFile readme
  let copies ← LeAnTeX.Fonts.licenseTexts.allM fun (n, _) => do
    let f := dir / "fonts" / n
    unless ← f.pathExists do return false
    return (← IO.FS.readFile f) == "Supplied " ++ n
  r := r.push ("export: local copies identify a changed face without stock attribution",
    localCode == 0 && warning.contains "warning" && copies && note.contains book &&
      note.contains (LeAnTeX.Fonts.sha256 changed) && !note.contains "unmodified" &&
      !note.contains LeAnTeX.Fonts.packageVersion &&
      (← IO.FS.readBinFile (dir / "fonts" / book)).data == changed.data)
  IO.FS.writeFile (fonts / "License.txt") ""
  let saved ← snapshot dir
  let (status, err) ← renderOut doc
  r := r.push ("export: an empty custom license stops a document export",
    status == 1 && err.contains "--font-url" && sameSnapshot saved (← snapshot dir))
  return r

/-- An export cannot take the name of its own lock or a document's page record. Each failed
attempt leaves the directory intact and a subsequent export can use it immediately. -/
def reservedChecks (scratch : System.FilePath) (fontArgs : Array String) :
    IO (Array (String × Bool)) := do
  let mut r := #[]
  let src := scratch / "targets.tex"
  let dir := scratch / "targets"
  IO.FS.createDirAll dir
  IO.FS.writeFile (dir / ".leantex-pages") "keep this record"
  for (flags, name) in [(#[], ".leantex-export.lock"), (#["--html"], ".leantex-pages"),
      (#["--math"], ".LEANTEX-EXPORT.LOCK"), (#["--html", "--font-url", "assets"],
        ".leantex-export-1234567890abcdef12345678"),
      (#["--html"], "fonts"), (#["--document"], ".leantex-export.lock")] do
    IO.FS.writeFile src (if flags.contains "--document" then pagesDoc 1 else "Hello")
    let before ← snapshot dir
    let ns ← names dir
    let (code, msg) ← renderOut (fontArgs ++ flags ++ #[src.toString, (dir / name).toString])
    let untouched := sameSnapshot before (← snapshot dir) && ns == (← names dir)
    IO.FS.writeFile src "Hello"
    let retry ← render (fontArgs ++ #[src.toString, (dir / "ok.svg").toString])
    r := r.push (s!"export: reserved {name} with {flags} leaves the folder ready for retry",
      code == 1 && msg.contains "reserved" && untouched && retry == 0 &&
        (← (dir / "ok.svg").pathExists))
  return r

/-- The checks, run in `scratch`. -/
def checksIn (scratch : System.FilePath) : IO (Array (String × Bool)) := do
  let mut r := #[]
  let cwd ← IO.currentDir
  let fonts := (cwd / "fonts" / "newcomputermodern").toString
  let src := scratch / "doc.tex"
  let out := scratch / "out"
  let fontArgs := #["--fonts", fonts]
  let math := scratch / "math"
  IO.FS.writeFile src ("\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++
    "One $x$.\\par Two $y$.\\par Three $z$. $a+b=c$.\\footnote{Note $j$.}" ++
    "$\\@firstoftwo {v}{DISCARDED}$ and $\\@secondoftwo{DISCARDED}{t}$ " ++
    "$\\text{Hello}$ and $q%PRIVATE\n+r$. " ++
    "\\newcommand{\\mask}[1]{\\phantom{#1}}$w+\\mask{PRIVATE}$ " ++
    "\\begin{align}a&=b\\\\&=\\text{c\\&d}\\end{align}\\end{document}")
  let code ← render (#["--document", "--font-url", "fonts"] ++ fontArgs ++
    #[src.toString, math.toString])
  for name in ["document.html", "web.html"] do
    let html ← if code == 0 then IO.FS.readFile (math / name) else pure ""
    let labels := ["x", "y", "z", "j", "a+b=c"].all fun w =>
      (html.splitOn ("aria-label=\"" ++ w ++ "\"")).length == 2
    r := r.push (s!"export: nested and split formulas in {name}", code == 0 && labels &&
      html.contains ">Three " && !html.contains "aria-label=\"\"" && !html.contains "-a\">$$ ")
    r := r.push (s!"export: literal and reconstructed formulas in {name}",
      html.contains ("aria-label=\"\\text {Hello}\" data-tex-origin=\"literal\" " ++
        "data-tex=\"\\text{Hello}\"") &&
      html.contains "aria-label=\"q+r\" data-tex-origin=\"reconstructed\"" &&
      html.contains "aria-label=\"a\" data-tex-origin=\"reconstructed\"" &&
      html.contains "aria-label=\"w+\"" && !html.contains "PRIVATE" &&
      !html.contains "DISCARDED")
  let body := "\\newcommand{\\half}[1]{\\frac{#1}{2}}" ++
    "\\newcommand{\\underline}[1]{\\phantom{#1}}" ++
    "\\newcommand{\\alias}[1]{\\underbar{#1}}" ++
    "$x+\\underbar{PRIVATE}$ $y+\\alias{PRIVATE}$ $\\half{a+b}$"
  IO.FS.writeFile src body
  for page in [false, true] do
    let file := scratch / (if page then "visible.html" else "visible.svg")
    let args := if page then #["--html"] else #[]
    let code ← render (fontArgs ++ args ++ #["--font-url", "fonts", src.toString, file.toString])
    let output ← if code == 0 then IO.FS.readFile file else pure ""
    r := r.push (s!"export: shadowed alias in fragment, HTML {page}",
      code == 0 && !output.contains "PRIVATE" && output.contains "<use " &&
      (!page || output.contains "aria-label=\"\\frac{a+b}{2}\""))
  IO.FS.writeFile src ("\\documentclass{article}\\begin{document}" ++ body ++ "\\end{document}")
  let dest := scratch / "expanded"
  let code ← render (fontArgs ++ #["--document", "--font-url", "fonts",
    src.toString, dest.toString])
  for name in ["document.html", "web.html", "document.svg", "page-1.svg"] do
    let output ← if code == 0 then IO.FS.readFile (dest / name) else pure ""
    let labels := ["x+", "y+", "\\frac{a+b}{2}"].all fun text =>
      output.contains ("aria-label=\"" ++ text ++ "\"") &&
        output.contains ("-a\">$" ++ text ++ "$")
    r := r.push (s!"export: shadowed alias in {name}",
      code == 0 && !output.contains "PRIVATE" && output.contains "<use " &&
      (!name.endsWith "html" || (labels && !output.contains "data-tex=\"")))
  -- fewer pages: three, then one
  IO.FS.writeFile src (pagesDoc 3)
  let s1 ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  let three ← pageFiles out
  for (n, body) in [("page-02.svg", "x"), ("page-2.svg.bak", "x"), ("page-x.svg", "x"),
      ("notes.txt", "x"), ("page-0.svg", "x"), ("page-9.svgz", "x")] do
    IO.FS.writeFile (out / n) body
  IO.FS.createDirAll (out / "page-7.svg")
  IO.FS.writeFile src (pagesDoc 1)
  let s2 ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  let one ← pageFiles out
  r := r.push (s!"export: three pages, then one: {three} then {one}",
    s1 == 0 && s2 == 0 && three == #["page-1.svg", "page-2.svg", "page-3.svg"] &&
      one == #["page-0.svg", "page-02.svg", "page-1.svg", "page-7.svg", "page-x.svg"])
  let kept ← names out
  r := r.push (s!"export: the files that are not the exporter's stay: {kept}",
    ["page-2.svg.bak", "notes.txt", "page-9.svgz", "page-02.svg", "page-x.svg", "page-0.svg",
      "page-7.svg"].all kept.contains)
  -- more pages: one, then four
  IO.FS.writeFile src (pagesDoc 4)
  let s3 ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  let four ← pageFiles out
  r := r.push (s!"export: one page, then four: {four}", s3 == 0 &&
    #["page-1.svg", "page-2.svg", "page-3.svg", "page-4.svg"].all four.contains &&
    !four.contains "page-5.svg")
  -- a failed export leaves the earlier output
  let before ← (← names out).mapM fun (n : String) => do
    if ← (out / n).isDir then pure (n, ByteArray.empty) else pure (n, ← IO.FS.readBinFile (out / n))
  IO.FS.writeFile src "\\documentclass{article}\n\\begin{document}\n$\\frac{1}{$\n\\end{document}\n"
  let s4 ← render (#["--document"] ++ fontArgs ++ #[src.toString, out.toString])
  let after ← (← names out).mapM fun (n : String) => do
    if ← (out / n).isDir then pure (n, ByteArray.empty) else pure (n, ← IO.FS.readBinFile (out / n))
  r := r.push ("export: a failed export leaves the earlier output as it was",
    s4 == 1 && before.size == after.size &&
      (before.zip after).all fun ((a, x), (b, y)) => a == b && x.data == y.data)
  -- fonts: the folder moved elsewhere still finds them, and no output holds a local path
  IO.FS.writeFile src (pagesDoc 2)
  let site := scratch / "site"
  let s5 ← render (#["--document"] ++ fontArgs ++ #[src.toString, (site / "out").toString])
  let moved := scratch / "elsewhere"
  IO.FS.rename site moved
  let resolves ← fontUrlsResolve (moved / "out")
  r := r.push ("export: every font URL names a file inside the moved output folder, also \
    under a subpath", s5 == 0 && resolves)
  -- with `--external-css`, the fonts are referenced from the style sheets
  let css := scratch / "css"
  let s7 ← render (#["--document", "--external-css"] ++ fontArgs ++
    #[src.toString, (css / "out").toString])
  IO.FS.rename css (scratch / "css-moved")
  r := r.push ("export: with --external-css, every font URL of the pages and style sheets \
    names a file inside the moved folder, also under a subpath", s7 == 0 &&
    (← fontUrlsResolve (scratch / "css-moved" / "out")
      ["document.html", "web.html", "document.css", "web.css"]) &&
    (urls (← IO.FS.readFile (scratch / "css-moved" / "out" / "document.css"))).size > 0)
  -- the license files go with the fonts
  let licenses ← ["GUST-FONT-LICENSE.txt", "LPPL-1.3c.txt"].allM fun (n : String) => do
    let f := moved / "out" / "fonts" / n
    if !(← f.pathExists) then return false
    return (← IO.FS.readBinFile f).data == (← IO.FS.readBinFile (cwd / "fonts" / n)).data
  let statement ← do
    let f := moved / "out" / "fonts" / "License.txt"
    if !(← f.pathExists) then pure false
    else pure ((← IO.FS.readBinFile f).data ==
      (← IO.FS.readBinFile (cwd / "fonts" / "newcomputermodern" / "License.txt")).data)
  r := r.push ("export: the GUST Font License, the LPPL, the package's statement and a README \
    go with the fonts", licenses && statement &&
    (← (moved / "out" / "fonts" / "README.txt").pathExists))
  -- a fragment's HTML page: its fonts are copied beside it
  let frag := scratch / "frag.tex"
  IO.FS.writeFile frag "Hello."
  IO.FS.createDirAll (scratch / "a" / "b")
  let page := scratch / "a" / "b" / "frag.html"
  let s6 ← render (fontArgs ++ #["--html", frag.toString, page.toString])
  IO.FS.rename (scratch / "a") (scratch / "a-moved")
  r := r.push ("export: a fragment page's font URLs name files beside it, also after a move",
    s6 == 0 && (← fontUrlsResolve (scratch / "a-moved" / "b") ["frag.html"]))
  -- no output of any kind holds a local path or a URL that leaves its folder
  let home := (← IO.getEnv "HOME").getD "/nonexistent-home"
  let user := (← IO.getEnv "USER").getD "nonexistent-user"
  let mut clean := true
  for d in [moved / "out", scratch / "css-moved" / "out", scratch / "a-moved", out] do
    for needle in [scratch.toString, cwd.toString, home, "/" ++ user ++ "/"] do
      clean := clean && (← holdsNoPath d needle)
    for (n, bytes) in ← snapshot d do
      if n.endsWith ".html" || n.endsWith ".css" then
        let txt := String.fromUTF8? bytes |>.getD ""
        clean := clean && (urls txt).all fun u =>
          !u.startsWith "/" && (resolve [] u).isSome && !(u.splitOn "://").length > 1
  r := r.push ("export: no output holds a local path, the home folder or the user name, and \
    no URL leaves the output's folder", clean)
  r := r ++ (← reservedChecks scratch fontArgs)
  r := r ++ (← copyChecks scratch)
  r := r ++ (← recordChecks scratch fontArgs)
  r := r ++ (← failureChecks scratch fontArgs)
  r := r ++ (← linkChecks scratch fontArgs)
  return r

/-- Runs the checks in a private temporary folder, which is removed afterwards; prints the
summary, returns the failures. -/
def run : IO (Array String) := do
  let scratch ← IO.FS.realPath (← IO.FS.createTempDir)
  let r ← try checksIn scratch finally removeTree scratch
  let bad := r.filter (!·.2)
  IO.println s!"  export checks: {r.size - bad.size} of {r.size} hold"
  return bad.map (s!"check: " ++ ·.1)

end ExportChecks
