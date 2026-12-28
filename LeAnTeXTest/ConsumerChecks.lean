/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import Lean.Util.Path
import LeAnTeX
import LeAnTeXFonts.All

/-!
# What a program that uses LeAnTeX gets

The checks of the parts of LeAnTeX that a program which depends on it relies on:

* **Refused commands.** With `Settings.refuseUntrusted`, a command that writes a link, a class,
  an id, a style or an image into the output (`\href`, `\url`, `\includegraphics`, `\htmlClass`,
  `\htmlStyle`, and `\htmlId` and `\htmlData` without `Settings.htmlIds`) is an error. The
  parser checks it after macro expansion, so each route is refused: the command written out, a
  macro of the settings, `\def`, `\gdef`, `\edef`, `\newcommand`, `\renewcommand`, `\let`, a
  group, an argument of another command, text inside a formula, and, in a label, a macro that
  the text defines. A label (`Label.settings`) refuses them. Without the setting, the parser
  draws the command's name, as KaTeX does.
* **The font library.** The shared library that Lake builds for `LeAnTeXFonts` holds the code of
  every module of the library, `LeAnTeXFonts.Full` and `LeAnTeXFonts.Mono` included.
* **The license texts.** `LeAnTeX.Fonts.licenseTexts` holds the texts of the GUST Font License,
  of the LaTeX Project Public License and of the package's `License.txt`, each as its file in
  `fonts/` has it.
* **Drawing.** A program that draws a display list with its own renderer, through `FontSet.drawn`,
  `FontSet.fonts` and `OpenType.Font.outline` with the units that `README.md` states, gets the ink
  of the pieces of the label (`Label.pieces`).
* **The README.** Every code block of `README.md` in Lean is elaborated against the built
  library, in a scratch folder, as a project that depends on LeAnTeX would elaborate it; its
  `#eval` commands run.

## Main definitions

* `ConsumerChecks.refusalChecks`, `ConsumerChecks.libraryChecks`,
  `ConsumerChecks.licenseChecks`, `ConsumerChecks.drawingChecks`, `ConsumerChecks.readmeChecks`,
  `ConsumerChecks.run`.
-/

namespace ConsumerChecks

open LeAnTeX

/-- The commands that write a link, a class, an id, a style or an image into the output, each in
a formula that uses it. -/
def untrustedFormulas : List (String × String) :=
  [("\\href", "\\href{https://example.com}{x}"), ("\\url", "\\url{https://example.com}"),
    ("\\includegraphics", "\\includegraphics{a.png}"), ("\\htmlClass", "\\htmlClass{c}{x}"),
    ("\\htmlStyle", "\\htmlStyle{color:red}{x}"), ("\\htmlId", "\\htmlId{i}{x}"),
    ("\\htmlData", "\\htmlData{a=b}{x}")]

/-- The routes by which a formula can reach the command `cmd` with the arguments `args`: written
out, through a macro (`\def`, `\gdef`, `\edef`, `\newcommand`, `\renewcommand`, `\let`), in a
group, as an argument of another command, and in text inside a formula. -/
def routes (cmd args : String) : List (String × String) :=
  [("written out", cmd ++ args),
    ("\\def", s!"\\def\\h\{{cmd}}\\h{args}"),
    ("\\gdef", s!"\\gdef\\h\{{cmd}}\\h{args}"),
    ("\\edef", s!"\\edef\\h\{\\noexpand{cmd}}\\h{args}"),
    ("\\newcommand", s!"\\newcommand\{\\h}\{{cmd}}\\h{args}"),
    ("\\renewcommand", s!"\\renewcommand\{\\frac}\{{cmd}}\\frac{args}"),
    ("\\let", s!"\\let\\h={cmd}\\h{args}"),
    ("a macro with an argument", s!"\\def\\h#1\{{cmd}#1}\\h{args}"),
    ("a group", s!"\{\{{cmd}{args}}}"),
    ("an argument", s!"\\mathbf\{{cmd}{args}}"),
    ("text in a formula", s!"\\text\{${cmd}{args}$}")]

/-- The arguments of each command of `untrustedFormulas`. -/
def argsOf (cmd : String) : String :=
  match cmd with
  | "\\url" => "{https://example.com}"
  | "\\includegraphics" => "{a.png}"
  | "\\htmlClass" => "{c}{x}"
  | "\\htmlStyle" => "{color:red}{x}"
  | "\\htmlId" => "{i}{x}"
  | "\\htmlData" => "{a=b}{x}"
  | _ => "{https://example.com}{x}"

/-- `true` if the formula `src` parses under `settings`. -/
def parses (src : String) (settings : Settings) : Bool :=
  (parse src settings).result.toOption.isSome

/-- The settings that refuse the commands. -/
def refusing : Settings := { refuseUntrusted := true }

/-- The fonts of the default set, or no fonts if the set has a problem (a check fails then). -/
def fonts : Backend.Fonts :=
  match Fonts.builtin.get with
  | .ok f => f
  | .error _ => (Backend.Fonts.ofBytes fun _ => none).1

/-- `true` if the label `text` is set with the default style. -/
def labelSet (text : String) : Bool := (typesetLabel fonts text).toOption.isSome

/-- The checks of the refusal: every route is refused with the setting and in a label, and parses
without it. -/
def refusalChecks : Array (String × Bool) := Id.run do
  let mut cs := #[]
  for (cmd, _) in untrustedFormulas do
    let args := argsOf cmd
    let rs := routes cmd args
    let notRefused := rs.filter fun (_, src) => parses src refusing
    cs := cs.push (s!"refusal: {cmd} is refused by every route with refuseUntrusted \
      (not refused: {notRefused.map (·.1)})", notRefused.isEmpty)
    -- in a label, `\htmlId` and `\htmlData` name pieces (`Settings.htmlIds`)
    unless cmd == "\\htmlId" || cmd == "\\htmlData" do
      let unrefused := rs.filter fun (_, src) => labelSet ("$" ++ src ++ "$")
      cs := cs.push (s!"refusal: a label refuses {cmd} by every route \
        (not refused: {unrefused.map (·.1)})", unrefused.isEmpty)
  cs := cs.push ("refusal: a label refuses a command through a macro of the text",
    !labelSet "\\def\\h{\\href}$\\h{https://example.com}{x}$" &&
      !labelSet "\\newcommand{\\h}{\\href}$\\h{https://example.com}{x}$" &&
      !labelSet "\\href{https://example.com}{x}" && !labelSet "\\url{https://example.com}" &&
      !labelSet "\\includegraphics{a.png}")
  cs := cs.push ("refusal: without refuseUntrusted, each command is drawn as its name, as KaTeX \
      draws it", untrustedFormulas.all fun (_, src) => parses src {})
  cs := cs.push ("refusal: with trust, the commands parse also with refuseUntrusted",
    untrustedFormulas.all fun (_, src) => parses src { refuseUntrusted := true, trust := true })
  cs := cs.push ("refusal: with htmlIds, \\htmlId and \\htmlData name the material and parse",
    parses "\\htmlId{i}{x}" { refusing with htmlIds := true } &&
      parses "\\def\\h{\\htmlData}\\h{a=b}{x}" { refusing with htmlIds := true } &&
      !parses "\\htmlClass{c}{x}" { refusing with htmlIds := true } &&
      labelSet "$\\htmlId{lhs}{a} = \\htmlData{role=rhs}{b}$")
  cs := cs.push ("refusal: a key of \\htmlData is an attribute name, as KaTeX checks it: a space, \
      a quote, >, /, = or a control character in it is an error that names it",
    ["\\htmlData{x onclick=y}{a}", "\\htmlData{x\"=y}{a}", "\\htmlData{x>y=1}{a}",
        "\\htmlData{a/b=1}{a}", "\\htmlData{a'b=1}{a}", "\\htmlData{a\tb=1}{a}"].all
      (fun src => match (parse src { trust := true }).result with
        | .error e => (e.message.splitOn "Invalid attribute name").length > 1
        | .ok _ => false) &&
      parses "\\htmlData{role=rhs, n-1 = 2}{a}" { trust := true } &&
      labelSet "$\\htmlData{role=rhs}{b}$" && !labelSet "$\\htmlData{x onclick=y}{b}$")
  cs := cs.push ("refusal: the error names the command and why it is refused",
    match (parse "\\def\\h{\\href}\\h{https://example.com}{x}" refusing).result with
    | .error e => (e.message.splitOn "\\href").length > 1 &&
        (e.message.splitOn "link").length > 1
    | .ok _ => false)
  cs := cs.push ("refusal: the label settings refuse the commands",
    Label.settings.math.refuseUntrusted && !Label.settings.math.trust)
  cs := cs.push ("refusal: a formula without such a command is set as before",
    parses "\\frac{a}{b} + \\mathbf{x}" refusing && labelSet "time $t^2$ (s)")
  return cs

/-- The extension of a shared library on this platform. -/
def dynlibExt : String :=
  if System.Platform.isWindows then "dll" else if System.Platform.isOSX then "dylib" else "so"

/-- The names `M` of the symbols `initialize_leantex_LeAnTeXFonts_M` in the bytes `b`: the module
initializers that a shared library of `LeAnTeXFonts` holds. -/
def initializers (b : ByteArray) : Std.HashSet String := Id.run do
  let pre := "initialize_leantex_LeAnTeXFonts_".toUTF8
  let mut out : Std.HashSet String := {}
  let mut i := 0
  while i + pre.size ≤ b.size do
    if b[i]! == pre[0]! && (List.range pre.size).all (fun k => b[i + k]! == pre[k]!) then
      let mut j := i + pre.size
      let mut name := ""
      while j < b.size && (Char.ofNat b[j]!.toNat).isAlphanum do
        name := name.push (Char.ofNat b[j]!.toNat)
        j := j + 1
      out := out.insert name
      i := j
    else i := i + 1
  return out

/-- The checks of the shared library of `LeAnTeXFonts`: it holds the code of every module of the
library, so a program that loads it (a package that precompiles its modules and imports
`LeAnTeXFonts.Full`) runs the fonts as compiled code. -/
def libraryChecks : IO (Array (String × Bool)) := do
  let lib : System.FilePath := ".lake" / "build" / "lib" / s!"libleantex_LeAnTeXFonts.{dynlibExt}"
  let mods := ((← System.FilePath.readDir "LeAnTeXFonts").filterMap fun e =>
    if e.fileName.endsWith ".lean" then some (e.fileName.dropEnd 5).toString else none)
  let have_ ← if ← lib.pathExists then pure (initializers (← IO.FS.readBinFile lib))
    else pure {}
  let missing := mods.filter (!have_.contains ·)
  return #[(s!"library: the shared library of LeAnTeXFonts holds every module of the library \
      ({mods.size} modules; missing: {missing.toList})",
    mods.size ≥ 35 && missing.isEmpty && mods.contains "Full" && mods.contains "Mono")]

/-- The checks of the license texts that a program holds. -/
def licenseChecks : IO (Array (String × Bool)) := do
  let fileOf := fun (n : String) =>
    if n == "License.txt" then ("fonts" : System.FilePath) / "newcomputermodern" / n
    else ("fonts" : System.FilePath) / n
  let mut same := true
  for (n, t) in Fonts.licenseTexts do
    if t != (← IO.FS.readFile (fileOf n)) then same := false
  return #[("license: the program holds the GUST Font License, the LPPL and the package's \
      License.txt, each as its file has it",
    same && Fonts.licenseTexts.map (·.1) == ["GUST-FONT-LICENSE.txt", "LPPL-1.3c.txt",
      "License.txt"]),
    ("license: the package's License.txt states which fonts are under the GUST license",
      (Fonts.packageLicense.splitOn "All fonts are distributed under the GUST license").length
        == 2)]

/-- The ink of the glyphs of a display list whose em is `em` sp, in sp with `y` down (left, top,
right, bottom), as a program calculates it in floating point from the public interface. -/
def drawnInk (fs : Backend.FontSet) (dl : DisplayList) (em : Int) :
    Array (Float × Float × Float × Float) := Id.run do
  let mut out := #[]
  for (line, lx, ly) in Backend.linePlacement dl em do
    for i in [line.start:line.stop] do
      let some (.glyph face c x y size ..) := dl.items[i]? | continue
      let ox := Float.ofInt (lx + Backend.spOf em x)
      let oy := Float.ofInt (ly + Backend.spOf em y)
      let mut ink : Option (Float × Float × Float × Float) := none
      for (r, place) in fs.drawn face c do
        let some f := fs.fonts[r.font]? | continue
        let .ok (some b) := f.bounds r.glyph | continue
        let k := Float.ofInt (Backend.spOf em size) / (65536 * f.unitsPerEm.toFloat)
        let px := fun (v : Int) =>
          ox + (Float.ofInt v * place.xScale.toFloat / 1000000 + Float.ofInt place.dx) * k
        let py := fun (v : Int) =>
          oy - (Float.ofInt v * place.yScale.toFloat / 1000000 + Float.ofInt place.dy) * k
        let (l, t, r, b) := (px b.xMin, py b.yMax, px b.xMax, py b.yMin)
        ink := some (match ink with
          | some (l', t', r', b') => (min l l', min t t', max r r', max b b')
          | none => (l, t, r, b))
      if let some u := ink then out := out.push u
  return out

/-- Labels with letters, fitted symbols, dots, pieces of tall delimiters and text. -/
def drawnLabels : List String :=
  ["$x^2+y_1$", "$a\\cdots b\\ldots$", "$\\because\\therefore\\digamma\\hat{x}'$",
    "$\\left(\\begin{matrix}1\\\\2\\\\3\\\\4\\end{matrix}\\right]$",
    "$\\sum_{i}^n\\not=\\Bigl\\{$", "time \\textbf{in} s"]

/-- The checks of a program that draws by itself: the ink of each glyph is that of the leaf of
`Label.pieces` for the same item, to 8 sp. -/
def drawingChecks : Array (String × Bool) :=
  drawnLabels.toArray.map fun src =>
    (s!"drawing: the glyphs of {src} through FontSet.drawn have the ink of the label's pieces",
      match typesetLabel fonts src with
      | .error _ => false
      | .ok l =>
        let mine := drawnInk l.fonts l.list Label.em
        let theirs := l.pieces.filterMap fun p =>
          if p.kind matches .glyph then p.outline.bounds else none
        let near := fun (a : Float) (b : Int) => (a - Float.ofInt b).abs ≤ 8
        mine.size == theirs.size && mine.size > 2 && theirs.all fun b =>
          mine.any fun (x0, y0, x1, y1) =>
            near x0 b.xMin && near y0 b.yMin && near x1 b.xMax && near y1 b.yMax)

/-- The code blocks of a Markdown text whose fence line is exactly "```" followed by `lang`, in
order, each without its fences. -/
def fenced (text lang : String) : Array String := Id.run do
  let mut out := #[]
  let mut cur : Option (String × Array String) := none
  for l in text.splitOn "\n" do
    match cur with
    | none => if l.startsWith "```" then cur := some ((l.drop 3).toString, #[])
    | some (tag, ls) =>
      if l.startsWith "```" then
        if tag == lang then out := out.push ("\n".intercalate ls.toList ++ "\n")
        cur := none
      else cur := some (tag, ls.push l)
  return out

/-- A code block of the README as a file that Lean elaborates: a block for `lakefile.lean` (one
that starts with `require`) after the header of a lakefile, a block without an `import` after
`import LeAnTeX`, and any other block as it is. -/
def asFile (block : String) : String :=
  if block.startsWith "require" then "import Lake\nopen Lake DSL\npackage readme\n" ++ block
  else if (block.splitOn "import ").length == 1 then "import LeAnTeX\n" ++ block
  else block

/-- The arguments that load LeAnTeX's shared libraries into Lean, so that an `#eval` runs the
library as compiled code. -/
def dynlibArgs : IO (Array String) := do
  let lib : System.FilePath := ".lake" / "build" / "lib"
  #["libleantex_LeAnTeX", "libleantex_LeAnTeXFonts"].filterMapM fun f => do
    let file ← IO.FS.realPath (lib / s!"{f}.{dynlibExt}")
    return if ← file.pathExists then some s!"--load-dynlib={file}" else none

/-- The argument that loads Lake's shared library, below the Lean installation `sysroot`, as a
plugin; none if the file does not exist. The elaborators of the commands of a lakefile (`package`,
`require`) are builtin ones of Lake: they are there only when Lake's compiled code is in the
process, and `import Lake` does not load it. The `lean` program is not linked to that library on
any system. Lean's linker flags for a user's shared library name it on every system; on Linux they
tell the linker to leave it out of a library that does not use it, and on macOS they do not, so
there LeAnTeX's own library (`dynlibArgs`) should bring it in. The check does not rely on that. -/
def lakePlugin (sysroot : System.FilePath) : IO (Array String) := do
  let dir := if System.Platform.isWindows then sysroot / "bin" else sysroot / "lib" / "lean"
  let file := dir / s!"libLake_shared.{dynlibExt}"
  return if ← file.pathExists then #[s!"--plugin={file}"] else #[]

/-- Elaborates every code block of `README.md` in Lean (`asFile`) in a scratch folder, with the
built library on the search path and, for a block of a lakefile, Lake's shared library as a plugin
(`lakePlugin`); the `#eval` commands run. The result names each block that
Lean refuses, with its messages. -/
def readmeChecks : IO (Array (String × Bool)) := do
  let readme ← IO.FS.readFile "README.md"
  let blocks := fenced readme "lean"
  let scratch ← IO.FS.realPath ".lake" <&> (· / s!"leantex-test-readme-{← IO.monoNanosNow}")
  IO.FS.createDirAll scratch
  let sysroot ← Lean.findSysroot
  let lean := sysroot / "bin" / "lean"
  let lib ← IO.FS.realPath (".lake" / "build" / "lib" / "lean")
  let lake := sysroot / "lib" / "lean"
  let dynlibs ← dynlibArgs
  let plugin ← lakePlugin sysroot
  let mut refused := #[]
  for h : i in [0:blocks.size] do
    let name := s!"Readme{i}"
    IO.FS.writeFile (scratch / s!"{name}.lean") (asFile blocks[i])
    let lakefile := blocks[i].startsWith "require"
    let r ← IO.Process.output
      { cmd := lean.toString, cwd := scratch,
        args := dynlibs ++ (if lakefile then plugin else #[]) ++ #["--root=.", s!"{name}.lean"],
        env := #[("LEAN_PATH", some s!"{lib}:{lake}")] }
    if r.exitCode != 0 || (r.stdout.splitOn "error").length > 1 then
      let note := if lakefile && plugin.isEmpty then
        s!"(no shared library of Lake below {sysroot})\n" else ""
      refused := refused.push s!"block {i}: {note}{r.stdout}{r.stderr}"
  IO.FS.removeDirAll scratch
  for m in refused do IO.eprintln s!"readme: {m}"
  return #[(s!"readme: every Lean block of the README elaborates against the library \
      ({blocks.size} blocks, {refused.size} refused)", blocks.size ≥ 6 && refused.isEmpty)]

/-- Runs the checks; prints the summary, returns the failures. -/
def run : IO (Array String) := do
  let cs := refusalChecks ++ (← libraryChecks) ++ (← licenseChecks) ++ drawingChecks ++
    (← readmeChecks)
  let bad := cs.filter (!·.2)
  IO.println s!"  consumer checks: {cs.size - bad.size} of {cs.size} hold"
  return bad.map (s!"check: " ++ ·.1)

end ConsumerChecks
