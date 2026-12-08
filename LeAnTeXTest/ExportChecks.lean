/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX

/-!
# The output folder of `leantex-render`

`leantex-render` is run as a user runs it, in a child process, on documents and fragments in a
private temporary folder that the checks remove at the end.

* **Pages.** A document exported again into the same folder leaves the page files of the new
  export only: with fewer pages, the extra `page-N.svg` files of the earlier export are gone;
  with more pages, every new page is there. A failed export leaves the earlier output as it
  was. Files of the folder that are not the exporter's own (`page-02.svg`, `page-2.svg.bak`,
  `page-x.svg`, `page-9.svgz`, `notes.txt`, a folder `page-7.svg`) stay.
* **Fonts.** Every font URL of `document.html` and `web.html` is relative and names a file
  inside the output folder, also after the folder is moved; resolved as a server resolves it
  under a subpath (`/LeAnTeX/out/`), it stays under that subpath. No output file holds an
  absolute local path. The font URL of a fragment's HTML page is relative to the page's folder
  and names the font files.
-/

namespace ExportChecks

/-- The path of `leantex-render`, beside the test driver. -/
def renderExe : IO System.FilePath :=
  return ((← IO.appPath).parent.getD ".") / "leantex-render"

/-- Runs `leantex-render` with `args`; its exit status. -/
def render (args : Array String) : IO UInt32 := do
  let out ← IO.Process.output { cmd := (← renderExe).toString, args }
  return out.exitCode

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

/-- The font checks of an exported folder `dir`: every URL of the HTML files is relative and
names a file inside `dir`, also as served under `/LeAnTeX/out/`. -/
def fontUrlsResolve (dir : System.FilePath) : IO Bool := do
  let mut ok := true
  let mut count := 0
  for f in ["document.html", "web.html"] do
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
    if ← e.path.isDir then
      if !(← holdsNoPath e.path path) then return false
    else
      let bytes ← IO.FS.readBinFile e.path
      if let some s := String.fromUTF8? bytes then
        if (s.splitOn path).length > 1 then return false
  return true

/-- The checks, run in `scratch`. -/
def checksIn (scratch : System.FilePath) : IO (Array (String × Bool)) := do
  let mut r := #[]
  let cwd ← IO.currentDir
  let fonts := (cwd / "fonts" / "newcomputermodern").toString
  let src := scratch / "doc.tex"
  let out := scratch / "out"
  let fontArgs := #["--fonts", fonts]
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
  let noPath := (← holdsNoPath (moved / "out") scratch.toString) &&
    (← holdsNoPath (moved / "out") cwd.toString)
  r := r.push ("export: every font URL names a file inside the moved output folder, also \
    under a subpath", s5 == 0 && resolves)
  r := r.push ("export: no output file holds an absolute local path", s5 == 0 && noPath)
  -- a fragment's HTML page: the font URL is relative to the page's folder
  let frag := scratch / "frag.tex"
  IO.FS.writeFile frag "Hello."
  IO.FS.createDirAll (scratch / "a" / "b")
  let page := scratch / "a" / "b" / "frag.html"
  let s6 ← render (fontArgs ++ #["--html", frag.toString, page.toString])
  let us := urls (← IO.FS.readFile page)
  let fragOk ← us.allM fun (u : String) => do
    if u.startsWith "/" || (u.splitOn "://").length > 1 then return false
    (scratch / "a" / "b" / u).pathExists
  r := r.push (s!"export: a fragment page's font URLs resolve from its folder: {us}",
    s6 == 0 && !us.isEmpty && fragOk && (← holdsNoPath (scratch / "a") scratch.toString))
  return r

/-- Runs the checks in a private temporary folder, which is removed afterwards; prints the
summary, returns the failures. -/
def run : IO (Array String) := do
  let scratch ← IO.FS.realPath (← IO.FS.createTempDir)
  let r ← try checksIn scratch finally IO.FS.removeDirAll scratch
  let bad := r.filter (!·.2)
  IO.println s!"  export checks: {r.size - bad.size} of {r.size} hold"
  return bad.map (s!"check: " ++ ·.1)

end ExportChecks
