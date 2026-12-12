/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX
import LeAnTeXFonts.All
import LeAnTeXTest.Cases

/-!
# The built-in fonts, the labels and their parts

The checks of the code that needs no font file:

* **Base64**: the vectors of RFC 4648, the round trip for each length class, and the texts that
  `decode?` refuses.
* **The embedded files**: each file of `LeAnTeX.Fonts.allFiles` has the bytes of its file in
  `fonts/newcomputermodern/` and the SHA-256 of its manifest row. The embedded files, the font
  rows of the manifest and the font files of the directory are the same list.
* **`leantex-embed`**: the program refuses a font file with one changed byte, and a font file
  that the manifest does not list, and writes nothing.
* **The loaders**: the fonts of `LeAnTeX.Backend.Fonts.load` and the built-in fonts give the
  same label, box and SVG picture for each label of the corpus (the formulas of the corpora in
  `$…$`, and the labels of `labels`).
* **The parts**: the invariants (`Label.Part.wellFormed`) for each label of the corpus, the
  ids, the lookups, the matching and the outlines.

## Main definitions

* `PureChecks.run`: the checks.
-/

namespace PureChecks

open LeAnTeX LeAnTeX.Backend LeAnTeX.Fonts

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
      (Base64.decode? "Zh==").isNone && (Base64.decode? "Zm9=").isNone)]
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
  for f in allFiles do
    let data ← IO.FS.readBinFile (dir / f.name)
    let row := rows.find? (·.1 == f.name)
    cs := cs.push (s!"embedded: {f.name} has the bytes of its file", f.bytes.get.data == data.data)
    cs := cs.push (s!"embedded: {f.name} has the SHA-256 of the manifest and of its bytes",
      row.map (·.2.2) == some f.sha256 && verified f)
  cs := cs.push ("embedded: a file with other bytes is not verified",
    !verified { name := "x", sha256 := newCM10Book.sha256, bytes := Thunk.mk fun _ => bytes 100 })
  cs := cs.push ("embedded: the default set is the six files",
    defaultFiles.map (·.name) == ["NewCM10-Book.otf", "NewCM10-BookItalic.otf",
      "NewCM10-Bold.otf", "NewCM10-BoldItalic.otf", "NewCMMath-Book.otf", "NewCMMath-Bold.otf"])
  cs := cs.push ("embedded: the full set is the files that the loader reads, and the sans math",
    (Text.newComputerModernFiles.map (· ++ ".otf") ++ mathFiles ++ [sansMathFile]).all
      (fun n => fullFiles.any (·.name == n)) && fullFiles.length == 19)
  let has := fun (t : String) => (notice.splitOn t).length > 1
  cs := cs.push ("notice: the package and its version, the unmodified selection, the licenses, \
    the place of the complete package and no support",
    has "New Computer Modern, version 8.1.1" && has "Antonis Tsolomitis" && has "unmodified" &&
      has "selection" && has "GUST Font License" && has "LaTeX Project Public License" &&
      has "https://ctan.org/pkg/newcomputermodern" && has "give no support")
  cs := cs.push ("notice: the notice of a set names its files",
    ((noticeFor defaultFiles).splitOn "NewCM10-Book.otf, NewCM10-BookItalic.otf").length > 1)
  cs := cs.push ("notice: the license texts are those of the files",
    gustFontLicense == (← IO.FS.readFile "fonts/GUST-FONT-LICENSE.txt") &&
      lppl == (← IO.FS.readFile "fonts/LPPL-1.3c.txt") && licenseTexts.length == 2)
  cs := cs.push ("embedded: the identity names each file with its hash",
    (identity defaultFiles).startsWith "New Computer Modern 8.1.1: NewCM10-Book.otf 005f9b4e")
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
    IO.FS.writeFile (tmp / "MANIFEST.tsv") ("\n".intercalate kept ++ "\n")
    change fonts
    let r ← IO.Process.output
      { cmd := ".lake/build/bin/leantex-embed"
        args := #[(tmp / "MANIFEST.tsv").toString, fonts.toString, out.toString] }
    let wrote ← out.pathExists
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
  return #[
    ("embed: files as the manifest lists them are written", good == (0, true)),
    ("embed: a font file with one changed byte is refused and nothing is written",
      changed == (1, false)),
    ("embed: a font file that the manifest does not list is refused", extra == (1, false)),
    ("embed: a missing font file is refused", missing == (1, false))]

/-- What a label gives with a set of fonts, as text: the box, the display list, the SVG picture
and the parts, or the error. -/
def render (fonts : Fonts) (text : String) (style : LabelStyle := {}) : String :=
  match typesetLabel fonts text style with
  | .error e => s!"error {e.pos}: {e.message}"
  | .ok l =>
    let parts := (l.parts fonts).map fun p =>
      s!"{p.id}|{p.path}|{p.items}|{p.box.xMin},{p.box.yMin},{p.box.xMax},{p.box.yMax}|\
        {p.pathData}"
    s!"{l.box.width} {l.box.height} {l.box.depth}\n{l.list.textForm}\n\
      {svgDocument fonts.set l.list}\n{"\n".intercalate parts.toList}"

/-- The ids of the parts of a label with the built-in fonts. -/
def idsOf (text : String) : List String :=
  match typesetLabel builtin.get text with
  | .ok l => ((l.parts builtin.get).map (·.id)).toList
  | .error _ => []

/-- The parts of a label with the built-in fonts. -/
def partsOf (text : String) : Array Label.Part :=
  match typesetLabel builtin.get text with
  | .ok l => l.parts builtin.get
  | .error _ => #[]

/-- The checks of labels and parts on single labels. -/
def partChecks : Array (String × Bool) := Id.run do
  let fonts := builtin.get
  let has := fun (text : String) (ids : List String) => ids.all (idsOf text).contains
  let wf := fun (text : String) => match typesetLabel fonts text with
    | .ok l => Label.Part.wellFormed (l.parts fonts) l.list.items.size && l.list.items.size > 0
    | .error _ => false
  let pyth := partsOf "$a^2+b^2=c^2$"
  let swapped := partsOf "$c^2=a^2+b^2$"
  let tagged := partsOf "$\\htmlId{lhs}{a^2+b^2} = \\htmlData{role=rhs,n=1}{c^2}$"
  let x := partsOf "$x$"
  let box := fun (text : String) => (typesetLabel fonts text).toOption.map (·.box)
  let size := fun (text : String) (pt : Int) =>
    (typesetLabel fonts text { size := pt * 65536 }).toOption.map (·.box)
  let mut cs : Array (String × Bool) := #[
    ("label: the box of a formula is its TeX box in sp",
      box "$x^2 + y^2 = z^2$" == some ⟨3514603, 533534, 127428⟩),
    ("label: the box of text has the height and depth of its glyphs",
      box "time (s)" == some ⟨2260337, 491520, 163840⟩),
    ("label: an empty label has an empty box", box "" == some ⟨0, 0, 0⟩),
    ("label: a label at twice the size is twice as wide, to the rounding of each glyph",
      match size "time $t$" 10, size "time $t$" 20 with
      | some a, some b => (b.width - 2 * a.width).natAbs ≤ 16 && b.height > a.height
      | _, _ => false),
    ("label: a second line adds 1.2 times the size to the depth",
      match box "a", box "a\\\\a" with
      | some a, some b => b.depth == a.depth + 12 * 65536 && b.height == a.height
      | _, _ => false),
    ("label: a family without its files is an error, not another font",
      (typesetLabel fonts "\\textsf{a}").toOption.isNone &&
        (typesetLabel builtinSans.get "\\textsf{a}").toOption.isSome &&
        (typesetLabel builtinMono.get "\\texttt{a}").toOption.isSome &&
        (typesetLabel fonts "{\\tiny a}").toOption.isNone &&
        (typesetLabel builtinSmall.get "{\\tiny a}").toOption.isSome),
    ("label: a source above the limit is an error",
      (typesetLabel fonts (String.ofList (List.replicate 5000 'a'))).toOption.isNone),
    ("parts: a fraction",
      idsOf "$\\frac{a+b}{c}$" == ["\\frac{a+b}{c}", "@0/0", "{a+b}", "a", "+", "b", "{c}", "c"]),
    ("parts: the same label gives the same ids",
      idsOf "$\\frac{x}{x+1}+\\sqrt{x}$" == idsOf "$\\frac{x}{x+1}+\\sqrt{x}$"),
    ("parts: repeated symbols are counted from left to right",
      idsOf "$x+x+x$" == ["x", "+", "x#2", "+#2", "x#3"]),
    ("parts: a group and its repeat", has "$x^2 + x^2$" ["x^2", "x^2#2", "x", "x#2", "2", "2#2"]),
    ("parts: a change of another part keeps the ids from the source text",
      has "$x + y + x^2$" ["x", "x#2", "x^2", "2"] && has "$x + \\frac{z}{w} + x^2$"
        ["x", "x#2", "x^2", "2"]),
    ("parts: a change before a part changes its position, not its id from the text",
      ((partsOf "$a+b$").find? (·.id == "b")).map (·.path) == some "2" &&
        ((partsOf "$a+c+b$").find? (·.id == "b")).map (·.path) == some "4"),
    ("parts: an explicit tag is the id, and its group has the leaves of its material",
      (Label.Part.find? tagged "lhs").map (·.leafCount) == some 5 &&
        (Label.Part.leaves tagged "lhs").map (·.id) == #["a", "2", "+", "b", "2#2"]),
    ("parts: a tag does not change when the material around it changes",
      ((partsOf "$1 + \\htmlId{lhs}{a^2+b^2} + \\frac{1}{2}$").any (·.id == "lhs"))),
    ("parts: the second part with one tag takes its id from its text",
      idsOf "$\\htmlId{t}{a}\\htmlId{t}{b}$" == ["t", "a", "\\htmlId{t}{b}", "b"]),
    ("parts: the pairs of `\\htmlData` are kept",
      (tagged.find? (·.data.size == 2)).map (·.data) == some #[("role", "rhs"), ("n", "1")]),
    ("parts: nested fractions", wf "$\\frac{1}{1+\\frac{1}{1+\\frac{1}{x}}}$" &&
      has "$\\frac{1}{1+\\frac{1}{1+\\frac{1}{x}}}$" ["\\frac{1}{x}", "1#5", "@0.frac.den.2/0"]),
    ("parts: scripts", wf "$x_{i}^{2} + a_{n+1}$" && has "$x_{i}^{2} + a_{n+1}$"
      ["x_{i}^{2}", "{i}", "i", "a_{n+1}", "{n+1}"]),
    ("parts: radicals", wf "$\\sqrt[3]{x+1}$" && has "$\\sqrt[3]{x+1}$"
      ["\\sqrt[3]{x+1}", "[3]", "3", "{x+1}", "@0/0"]),
    ("parts: delimiters", wf "$\\left(\\frac{1}{2}\\right)$" && has "$\\left(\\frac{1}{2}\\right)$"
      ["\\left(\\frac{1}{2}\\right)", "@0/0", "@0/1", "\\frac{1}{2}"]),
    ("parts: matrices", wf "$\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}$" &&
      has "$\\begin{pmatrix}a&b\\\\c&d\\end{pmatrix}$" ["a", "b", "c", "d", "@0.leftright.0"]),
    ("parts: text in a formula", wf "$x \\text{ if } y$" &&
      has "$x \\text{ if } y$" ["x", "y", "\\text{ if }"]),
    ("parts: accents", wf "$\\hat{x} + \\vec{v}$" && has "$\\hat{x} + \\vec{v}$"
      ["\\hat{x}", "x", "\\vec{v}", "v"]),
    ("parts: operators with limits", wf "$\\sum_{k=1}^{n} k \\lim_{x\\to 0}$" &&
      has "$\\sum_{k=1}^{n} k \\lim_{x\\to 0}$" ["\\sum_{k=1}^{n}", "\\sum", "{k=1}", "k", "k#2",
        "\\lim_{x\\to 0}", "\\lim"]),
    ("parts: text and two formulas", wf "time $t$ and $t^2$" &&
      idsOf "time $t$ and $t^2$" == ["t", "i", "m", "e", "t#2", "a", "n", "d", "t^2", "t#3", "2"]),
    ("parts: the source range is the range of the text in the label",
      (Label.Part.find? (partsOf "ab $\\alpha^2$") "\\alpha^2").bind (·.source) == some (4, 12)),
    ("parts: lookup by source text, in order",
      (Label.Part.withText pyth "2").map (·.id) == #["2", "2#2", "2#3"]),
    ("parts: the top-level parts", (Label.Part.topLevel pyth).map (·.id) ==
      #["a^2", "+", "b^2", "=", "c^2"]),
    ("parts: the parts of a group", ((Label.Part.index? pyth "a^2").map fun i =>
      (Label.Part.children pyth i).map (·.id)) == some #["a", "2"]),
    ("parts: two formulas match in their largest common parts",
      (Label.Part.matching pyth swapped).map (fun (p, q) => (p.id, q.id)) ==
        #[("a^2", "a^2"), ("+", "+"), ("b^2", "b^2"), ("=", "="), ("c^2", "c^2")]),
    ("parts: parts with ids from positions do not match",
      (Label.Part.matching (partsOf "$\\frac{a}{b}$") (partsOf "$\\frac{c}{d}$")).isEmpty),
    ("parts: a glyph has a closed outline for each contour, in sp",
      (x[0]?.map fun p => p.kind == .glyph && p.outline.cmds.size > 10 &&
        (p.outline.cmds.filter (· == .close)).size ==
          (p.outline.cmds.filter (· matches .move _)).size &&
        p.box == ⟨19005, -289669, 345375, 7209⟩ &&
        p.pathData.startsWith "M345375 -244449 C345375 -274596 315884 -289669") == some true),
    ("parts: the outline of a letter with a hole keeps the hole as a subpath",
      ((partsOf "$o$")[0]?.map fun p => (p.outline.cmds.filter (· matches .move _)).size) ==
        some 2),
    ("parts: a color is kept", ((partsOf "$\\color{red}x$").find? (·.kind == .glyph)).bind
      (·.color) == some "red"),
    ("parts: `\\htmlId` needs no trust in a label, and other HTML commands stay refused",
      (partsOf "$\\htmlClass{c}{x}$").all (·.tag.isNone) &&
        (parse "\\htmlId{a}{x}" {}).result.toOption.map (·.any (· matches .html ..)) ==
          some false &&
        (parse "\\htmlId{a}{x}" { htmlIds := true }).result.toOption.map
          (·.any (· matches .html ..)) == some true &&
        (parse "\\htmlStyle{a}{x}" { htmlIds := true }).result.toOption.map
          (·.any (· matches .html ..)) == some false &&
        (parse "\\href{https://example.org}{x}" { htmlIds := true }).result.toOption.map
          (·.any (· matches .href ..)) == some false)]
  -- the outline of a glyph is the outline of the font at the place of the item
  let placed : Bool := match typesetLabel fonts "$x$" with
    | .ok l =>
      match (l.list.items[0]? : Option Item), ((l.parts fonts)[0]? : Option Label.Part) with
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
  cs := cs.push ("parts: the outline of a glyph is at the place of its item", placed)
  return cs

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

/-- Runs the checks; prints the summaries, returns the failures. -/
def run : IO (Array String) := do
  let dir : System.FilePath := "fonts/newcomputermodern"
  let mut cs := base64Checks ++ (← embeddedChecks dir) ++ (← embedChecks dir) ++ partChecks ++
    svgPathChecks
  -- the loaders and the built-in fonts, on the corpus
  let (loaded, missing) ← Fonts.load dir
  if !missing.isEmpty then return missing.map (s!"fonts: " ++ ·)
  let full := builtinFull.get
  let six := builtin.get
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
  let mut split := 0
  let mut splitOther := 0
  let mut groups := 0
  let mut unnamed := 0
  let mut partCount := 0
  for text in corpus do
    let a := render loaded text
    if a != render full text then differs := differs + 1
    if render sixLoaded text != render six text then differsSix := differsSix + 1
    -- the entry point that a program used before `typesetLabel`
    let old := (Text.typeset text loaded.resolver Label.settings
      { parIndent := 0, p := { hsize := Label.maxdimen } }).toOption.map
        (·.toDisplayList.textForm)
    match typesetLabel loaded text with
    | .error _ => if old.isSome then differs := differs + 1
    | .ok l =>
      set := set + 1
      if old != some l.list.textForm then differs := differs + 1
      let ps := l.parts loaded
      if !Label.Part.wellFormed ps l.list.items.size then malformed := malformed + 1
      formulas := formulas + l.list.formulas.size
      for h : k in [0:l.list.formulas.size] do
        let f := l.list.formulas[k]
        if f.stop > f.start && ps.any fun p =>
            p.formula == some k && p.path.startsWith (if k == 0 then "f0/" else s!"f{k}/") then
          flat := flat + 1
      for p in ps do
        partCount := partCount + 1
        if p.isGroup then
          groups := groups + 1
          if p.items.2 - p.items.1 != p.leafCount then
            split := split + 1
            -- the copies that `\pmb` draws first, and the limits of `\operatorname*`
            if (text.splitOn "\\pmb").length == 1 && (text.splitOn "\\operatorname").length == 1
              then splitOther := splitOther + 1
        if p.text.isSome && !p.named then unnamed := unnamed + 1
  cs := cs.push (s!"loaders: the fonts from files and the built-in fonts give the same labels \
    ({differs} of {corpus.size} differ)", differs == 0)
  cs := cs.push (s!"loaders: the six files and the built-in default give the same labels \
    ({differsSix} differ)", differsSix == 0)
  cs := cs.push (s!"parts: the invariants hold for each label ({malformed} of {set} do not)",
    malformed == 0 && set > 2000)
  cs := cs.push (s!"parts: the items of each group are consecutive, but not under `\\pmb` and \
    `\\operatorname*` ({split} of {groups} groups are not, {splitOther} of them in other formulas)",
    splitOther == 0)
  cs := cs.push (s!"parts: each formula of the corpus has its tree ({flat} of {formulas} do not)",
    flat == 0)
  let bad := cs.filter (!·.2)
  IO.println s!"  built-in fonts, labels and parts: {cs.size - bad.size} of {cs.size} hold \
    ({corpus.size} labels, {set} set, {formulas} formulas, {partCount} parts, {groups} groups)"
  return bad.map (s!"check: " ++ ·.1)

end PureChecks
