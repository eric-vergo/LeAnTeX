/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX
import LeAnTeXTest.GlyphChecks
import LeAnTeXTest.MathBoxChecks
import LeAnTeXTest.MathMLStyleChecks
import LeAnTeXTest.ExportChecks

/-!
# The back ends' checks

* **Goldens.** Every `examples/*.tex` is rendered as SVG and as HTML with New Computer Modern
  (from `fonts/newcomputermodern`, the HTML pointing at `../fonts/newcomputermodern`) and must
  equal `examples/*.svg` and `examples/*.html` byte for byte; each is rendered twice to check
  that the output is deterministic. `lake exe leantex-test --update-examples` rewrites them.
* **Structure.** In every golden, each glyph drawn (`xlink:href="#…"`) has its definition
  (`id="…"`); the HTML has no script and no event handler; the text of the HTML is the source's
  words.
* **Checks.** Named checks: the mapping of KaTeX's faces to Unicode's mathematical characters,
  the choice of size variants, colours, escaping of hostile source in titles, text and colours,
  slanted and small-capital runs.
* **Output folder.** `leantex-render`'s exports: stale pages (only those that the record of the
  earlier export lists), failed exports and font URLs (`LeAnTeXTest.ExportChecks`).
* **MathML style.** The style of each letter and digit in the MathML is the style the layout
  gives it (`LeAnTeXTest.MathMLStyleChecks`).
-/

namespace BackendChecks

open LeAnTeX LeAnTeX.Backend

/-- The examples' sources, sorted. -/
def sources : IO (Array System.FilePath) := do
  let entries := (← System.FilePath.readDir "examples").map (·.path)
  return (entries.filter (·.extension == some "tex")).qsort (·.toString < ·.toString)

/-- The ids a written picture or page references with `xlink:href="#…"` and those it
defines with `id="…"`. -/
def refsAndIds (s : String) : Array String × Array String :=
  let after := fun (marker : String) =>
    ((s.splitOn marker).drop 1).toArray.map fun part => (part.splitOn "\"").headD ""
  (after "xlink:href=\"#", after " id=\"")

/-- Whether `s` contains `t`. -/
def has (s t : String) : Bool := (s.splitOn t).length > 1

/-- The structural checks of a written picture or page. -/
def structure_ (name s : String) : Array String := Id.run do
  let mut fails := #[]
  let (refs, ids) := refsAndIds s
  for r in refs do
    if !ids.contains r then fails := fails.push s!"{name}: #{r} drawn but not defined"
  for bad in ["<script", "javascript:", " onload=", " onclick=", " onerror=", "<foreignObject"] do
    if has s.toLower bad then fails := fails.push s!"{name}: contains {bad}"
  return fails

/-- The goldens: compares (or with `update` writes) every example's SVG and HTML. -/
def goldens (fonts : Fonts) (update : Bool) : IO (Array String) := do
  let mut fails := #[]
  let mut n := 0
  for path in ← sources do
    let src ← IO.FS.readFile path
    for (html, ext) in [(false, "svg"), (true, "html")] do
      let opts : RenderOptions := { html, fontUrl := "../fonts/newcomputermodern" }
      let out := match render fonts src opts with
        | .ok s => s
        | .error (p, m) => s!"error at {p}: {m}\n"
      let gold := path.withExtension ext
      n := n + 1
      if (render fonts src opts).toOption != some out then
        fails := fails.push s!"{gold}: not deterministic"
      fails := fails ++ structure_ gold.toString out
      if update then IO.FS.writeFile gold out
      else
        let have_ ← if ← gold.pathExists then IO.FS.readFile gold else pure ""
        if have_ != out then
          fails := fails.push s!"{gold}: differs (`lake exe leantex-test --update-examples` \
            after checking the change)"
  IO.println s!"  back-end goldens: {n - fails.size} of {n} pictures and pages as recorded"
  return fails

/-- The named checks. -/
def checks (fonts : Fonts) : Array (String × Bool) :=
  let fs := fonts.set
  let svg := fun (src : String) => (render fonts src).toOption.getD ""
  let html := fun (src : String) => (render fonts src { html := true }).toOption.getD ""
  let mathSvg := fun (src : String) => (render fonts src { math := true }).toOption.getD ""
  let face := fun (n : String) => ({ family := n } : Face)
  let hostile := "a <script>alert(1)</script> & \"q\" 'a' b"
  #[("faces: Math-Italic x is U+1D465, h is ℎ, α is U+1D6FC",
      mathAlphanumeric "Math-Italic" 'x' == some (Char.ofNat 0x1D465) &&
      mathAlphanumeric "Math-Italic" 'h' == some (Char.ofNat 0x210E) &&
      mathAlphanumeric "Math-Italic" 'α' == some (Char.ofNat 0x1D6FC)),
    ("faces: AMS R is ℝ, A is U+1D538; Fraktur g; script F is ℱ",
      mathAlphanumeric "AMS-Regular" 'R' == some 'ℝ' &&
      mathAlphanumeric "AMS-Regular" 'A' == some (Char.ofNat 0x1D538) &&
      mathAlphanumeric "Fraktur-Regular" 'g' == some (Char.ofNat 0x1D524) &&
      mathAlphanumeric "Caligraphic-Regular" 'F' == some (Char.ofNat 0x2131)),
    ("faces: Main-Regular draws characters as themselves",
      mathAlphanumeric "Main-Regular" '+' == none),
    ("faces: every face's glyph of x is found",
      ["Main-Regular", "Math-Italic", "Main-Bold", "Main-Italic", "SansSerif-Regular",
        "Typewriter-Regular", "Fraktur-Regular"].all fun n =>
        let f : Face :=
          { family := (n.splitOn "-").headD n, bold := has n "Bold", italic := has n "Italic" }
        (fs.resolve f 'x').isSome),
    ("size variants: Size2's ∑ is a larger glyph than Main's",
      match fs.resolve (face "Size2") '∑', fs.resolve (face "Main") '∑' with
      | some a, some b => a.glyph != b.glyph
      | _, _ => false),
    ("size variants: Size4's ( is larger than Size1's",
      match fs.resolve (face "Size4") '(', fs.resolve (face "Size1") '(' with
      | some a, some b => a.glyph != b.glyph
      | _, _ => false),
    ("colours: hexadecimal and names pass, anything else is dropped",
      cssColor? "#933" == some "#933" && cssColor? "red" == some "red" &&
      cssColor? "#12345" == none && cssColor? "red;x" == none &&
      cssColor? "url(#a)" == none && cssColor? "" == none),
    ("escape: markup characters become entities", escape hostile ==
      "a &lt;script&gt;alert(1)&lt;/script&gt; &amp; &quot;q&quot; &#39;a&#39; b"),
    ("missing glyphs: the HTML keeps a character that no font has, in a font of the browser",
      let page := html "A 日本 Б ☃ B"
      has page "ltx-x\"" && has page ">日本 </span>" && has page ">☃ </span>" &&
        has page "font-family: serif"),
    ("missing glyphs: SVG and HTML, of text and of formulas, tell each such character one time",
      [false, true].all fun html =>
        (match renderWithWarnings fonts "A 日本 \\textbf{日}" { html } with
          | .ok (_, ws) => ws.size == 2 && has ws[0]! "U+65E5" && has ws[1]! "U+672C"
          | .error _ => false) &&
        (match renderWithWarnings fonts "x+\\text{☃}" { html, math := true } with
          | .ok (_, ws) => ws.size == 1 && has ws[0]! "U+2603"
          | .error _ => false)),
    ("rules: a rule without a positive size is not drawn",
      let rules := fun (s : String) =>
        (s.splitOn "<rect").length - 1
      [svg, html].all fun (out : String → String) =>
        let s := out "a\\rule{-10pt}{5pt}b \\rule{5pt}{-9pt}c \\rule{5pt}{4pt}"
        !has s "width=\"-" && !has s "height=\"-" && rules s == rules (out "\\rule{5pt}{4pt}")),
    ("DICT operands: a real number is truncated toward zero",
      OpenType.DictNum.toInt (.real (-98304)) == -1 &&
        OpenType.DictNum.toInt (.real 98304) == 1),
    ("escape: characters XML cannot carry are dropped",
      escape (String.ofList ['a', Char.ofNat 1, 'b', Char.ofNat 0xFFFE]) == "ab"),
    ("fragment comments stay out of titles and alternatives",
      [false, true].all fun math => [false, true].all fun page =>
        ["x%PRIVATE\n+y", "x%PRIVATE", "x\\\\%PRIVATE\n y", "a%PRIVATE\nb%PRIVATE\nc"].all
          fun input => match render fonts input { math, html := page } with
            | .ok out => !out.contains "PRIVATE"
            | .error _ => input.contains "\\\\"),
    ("escaped percent is visible but a comment after it is private",
      [false, true].all fun math =>
        match render fonts "5\\% %PRIVATE\n + 1" { math, html := true } with
        | .ok out => out.contains "5\\%" && !out.contains "PRIVATE"
        | .error _ => false),
    ("hidden definitions and invisible arguments stay out of alternatives",
      !has (html "\\newcommand{\\unused}{PRIVATE}Visible.") "PRIVATE" &&
      !has (html "Text $x+\\phantom{PRIVATE}$") "PRIVATE"),
    ("invalid formulas produce no fragment",
      (render fonts "x^{%PRIVATE" { math := true, html := true }).toOption.isNone &&
      (render fonts "a $x%PRIVATE" { html := true }).toOption.isNone),
    ("discarded arguments stay out of all standalone exports without changing the drawing",
      [false, true].all fun page =>
        let write := fun src => render fonts src { math := true, html := page }
        let uses := fun (s : String) => (s.splitOn "\n").filter (·.contains "<use ")
        match write "x" with
        | .error _ => false
        | .ok x => !(uses x).isEmpty && [
            "\\@firstoftwo{x}{PRIVATE}", "\\@secondoftwo  {PRIVATE} {x}",
            "\\@ifstar{x}{PRIVATE}*", "\\TextOrMath{PRIVATE}{x}",
            "\\def\\choose{\\@firstoftwo}\\choose{x}{PRIVATE}",
            "\\html@mathml{x}{PRIVATE}"].all fun input =>
          match write input with
          | .ok out => !has out "PRIVATE" && uses out == uses x &&
            (!page || (has out "aria-label=\"x\"" && !has out "data-tex=\""))
          | .error _ => false),
    ("hidden branches, lookahead and invisible arguments preclude alternatives",
      [("\\@ifnextchar {a}{PRIVATE}{x}b", "xb"), ("\\hphantom{PRIVATE}+x", "+x"),
       ("\\mathchoice{x}{PRIVATE}{y}{z}", "x")].all fun (src, expected) =>
        match render fonts src { math := true, html := true } with
        | .ok s => has s ("aria-label=\"" ++ expected ++ "\"") && !has s "PRIVATE"
        | .error _ => false),
    ("expanded alternatives follow the occurrence through local definitions",
      let input := "{\\newcommand{\\op}[1]{\\frac{#1}{2}}$\\op{a+b}$}" ++
        "{\\newcommand{\\op}[1]{#1^2}$\\op{a+b}$}"
      let s := html input
      ["\\frac{a+b}{2}", "a+b^{2}"].all (fun body =>
        has s ("aria-label=\"" ++ body ++ "\"") && has s ("-a\">$" ++ body ++ "$")) &&
        !has s "data-tex=\"" && !has s "\\op"),
    ("shadowed helpers do not publish hidden bodies through aliases",
      [("underbar", "underline"), ("underbar", "text"), ("pmod", "pod"),
       ("bra", "mathinner")].all fun (alias, helper) =>
        let input := "\\newcommand{\\" ++ helper ++ "}[1]{\\phantom{#1}}$x+\\" ++
          alias ++ "{PRIVATE}$"
        let s := html input
        has s "aria-label=\"x+\"" && !has s "PRIVATE" && !has s "data-tex=\"" &&
          !has (svg input) "PRIVATE"),
    ("mathchoice follows inline, script and scriptscript style through groups",
      let s := html "$\\mathchoice{PRIVATE}{a}{b}{c}^{x_{\\mathchoice{D}{T}{S}{z}}}$"
      has s "aria-label=\"a^{x_{z}}\"" && !has s "PRIVATE" && !has s "data-tex=\""),
    ("macro-dependent local excerpts and stock HTML use separate channels",
      let src := "\\newcommand{\\underline}[1]{\\phantom{#1}}$x+\\underbar{PRIVATE}$"
      match Text.typesetWithSources src fonts.resolver with
      | .ok run =>
        let s := htmlDocument fonts.set run.result.toDisplayList
        run.excerpts? src == some #["x+\\underbar{PRIVATE}"] &&
          has s "aria-label=\"x+\"" && !has s "PRIVATE"
      | .error _ => false),
    ("a visible macro can depend on a shadowed control",
      let s := html ("\\newcommand{\\wrap}[1]{\\mathbb{#1}}" ++
        "\\newcommand{\\mathbb}[1]{\\phantom{#1}}$x+\\wrap{PRIVATE}$")
      has s "aria-label=\"x+\"" && !has s "PRIVATE" && !has s "data-tex=\""),
    ("label source offsets stay local when a definition hides an argument",
      let input := "$\\def\\mask#1{\\phantom{#1}}x+\\mask{PRIVATE}$"
      match typesetLabel fonts input with
      | .ok label =>
        let page := htmlDocument fonts.set label.list
        label.pieces.any (fun p => p.name == "x" && p.source.isSome) &&
          !has page "PRIVATE" && !has page "data-tex=\""
      | .error _ => false),
    ("plain variables keep literal permission beside shadowed controls",
      let page := html "\\newcommand{\\underline}[1]{\\phantom{#1}}$V$ $x+\\underbar{PRIVATE}$"
      has page "data-tex=\"V\"" && has page "aria-label=\"x+\"" && !has page "PRIVATE"),
    ("fragment titles and nested formulas both protect skipped arguments",
      [false, true].all fun page =>
        match render fonts "A $\\@firstoftwo  {x}{PRIVATE}$" { html := page } with
        | .ok s => has s "<use " && !has s "PRIVATE"
        | .error _ => false),
    ("a hidden semantic branch cannot add or remove a negation",
      [("x\\in A", "x\\notin PRIVATE"), ("x\\notin A", "x\\in PRIVATE"),
       ("\\cancel{p}", "PRIVATE")].all fun (visible, hidden) =>
        let src := "\\html@mathml{" ++ visible ++ "}{" ++ hidden ++ "}"
        match render fonts src { math := true, html := true } with
        | .ok s => has s ("aria-label=\"" ++ visible ++ "\"") && !has s "PRIVATE"
        | .error _ => false),
    ("unrecognized slash displacement does not assert membership or its negation",
      let src := "\\html@mathml{\\mathrel{{\\in}\\mathllap{/\\mskip2mu}}}{PRIVATE}"
      match render fonts src { math := true, html := true } with
      | .ok s => has s "aria-label=\"Formula\"" && !has s "PRIVATE" && !has s "data-tex=\""
      | .error _ => false),
    ("an unknown box color can appear only as drawing paint in an expanded formula",
      let page := html "\\newcommand{\\sample}{\\colorbox{customshade}{a b}}$\\sample$"
      has page "aria-label=\"Formula\"" && !has page "data-tex=\"" &&
        !has (page.replace "fill=\"customshade\"" "") "customshade"),
    ("verbatim punctuation and control sequences are visible literal content",
      ["\\verb|50%|+x", "\\verb*|50%|+x", "\\verb|\\@firstoftwo{a}{b} 50%|+x"].all
        fun src => match render fonts src { math := true, html := true } with
        | .ok s => has s ("<title>" ++ src ++ "</title>") &&
          has s ("aria-label=\"" ++ src ++ "\"") && has s ("data-tex=\"" ++ src ++ "\"") &&
          has s ("-a\">\\[" ++ src ++ "\\]")
        | .error _ => false),
    ("a comment after a verbatim token stays private",
      match render fonts "\\verb|50%|%PRIVATE\n+x" { math := true, html := true } with
      | .ok s => has s "aria-label=\"\\verb|50%|+x\"" && !has s "PRIVATE" &&
        !has s "data-tex=\""
      | .error _ => false),
    ("ordinary math aliases and spacing remain literal",
      let src := "\\limsup   \\frac{\\alpha}{\\sqrt{x}} \\neq \\operatorname{sin}(x)"
      match render fonts src { math := true, html := true } with
      | .ok s => has s ("data-tex=\"" ++ src ++ "\"")
      | .error _ => false),
    ("literal bodies and normalized copy text coexist",
      let s := html "$\\text{Hello}$ and $ a   <  b $"
      has s "data-tex-origin=\"literal\" data-tex=\"\\text{Hello}\"" &&
      has s "aria-label=\"\\text {Hello}\"" && has s "-a\">$\\text {Hello}$" &&
      has s "data-tex=\" a   &lt;  b \""),
    ("standalone literal retains Unicode, line breaks and escaped percent",
      let input := " α  <\r\n 5\\% "
      match render fonts input { math := true, html := true } with
      | .ok s => has s "data-tex=\" α  &lt;&#13;\n 5\\% \""
      | .error _ => false),
    ("standalone comment precludes a literal",
      match render fonts "x%PRIVATE\n+y" { math := true, html := true } with
      | .ok s => has s "data-tex-origin=\"reconstructed\"" && !has s "data-tex=\"" &&
        !has s "PRIVATE"
      | .error _ => false),
    ("ambiguous spellings and macro expansions are reconstructed",
      let s := html "\\newcommand{\\itemmath}{$z$}$x + y$ and $x  + y$. \\itemmath"
      (s.splitOn "data-tex-origin=\"reconstructed\"").length == 4 && !has s "data-tex=\""),
    ("a macro can hide its argument even when the invocation looks visible",
      let s := html "\\newcommand{\\mask}[1]{\\phantom{#1}}$x+\\mask{PRIVATE}$"
      has s "aria-label=\"x+\"" && !has s "PRIVATE" && !has s "data-tex=\""),
    ("local excerpts retain comments and refuse a different revision",
      let src := "É $x%PRIVATE\n +y$."
      match Text.typesetWithSources src fonts.resolver with
      | .ok run => run.excerpts? src == some #["x%PRIVATE\n +y"] &&
        (run.excerpts? ("X" ++ (src.drop 1).toString)).isNone &&
        !has (html src) "PRIVATE" && has (html src) "data-tex-origin=\"reconstructed\""
      | .error _ => false),
    ("unsupported delimiters produce no output",
      (render fonts "a \\(x\\]" { html := true }).toOption.isNone),
    ("svg: hostile source stays text in the title",
      let s := svg ("\\texttt{" ++ "x</title><script>y</script>" ++ "}")
      !has s "<script" && has s "&lt;script&gt;"),
    ("html: hostile source stays text", let s := html "a \\& b <b>c</b>"
      !has s "<b>" && has s "&lt;b&gt;"),
    ("svg: a colour that is not a CSS colour is dropped",
      !has (mathSvg "\\color{red\" onload=\"x}{a}") " onload=\""),
    ("svg: a colour is written as the item's fill",
      has (mathSvg "\\color{#933}{a}") "fill=\"#933\""),
    ("svg: every glyph drawn is defined",
      (structure_ "mixed" (svg "$\\int_0^1 x\\,dx = \\frac{1}{2}$")).isEmpty),
    ("svg: the picture has its title, description and role",
      let s := svg "Hello"
      has s "role=\"img\"" && has s "<title>Hello</title>" && has s "<desc>"),
    ("html: words are text, ligatures written as letters",
      let s := html "office fluffy"
      has s ">office </span>" && has s ">fluffy</span>" && !has s "ﬃ"),
    ("html: slanted text is skewed, small capitals use smcp",
      has (html "\\textsl{a}") "matrix(1,0,-0.25,1,0,0)" &&
      has (html "\\textsc{a}") "&quot;smcp&quot;"),
    ("render: a formula's error position is KaTeX's UTF-16 offset (2 after one astral \
      character), a text's a character offset (2 after one and a space; for a formula in the
      text, the offset of its start)",
      let pos := fun (src : String) (math : Bool) => match render fonts src { math } with
        | .error (p, _) => some p
        | .ok _ => none
      let x := String.singleton (.ofNat 0x1D465)
      pos (x ++ "\\unknown") true == some 2 && pos "x\\unknown" true == some 1 &&
        pos (x ++ " \\undefinedcs") false == some 2 &&
        pos (x ++ x ++ " ab $\\unknown$") false == some 6),
    ("html: a formula is an inline picture with its source as alternative text",
      let s := html "see $x^2$"
      has s "aria-label=\"x^2\"" && has s "class=\"ltx-a\">$x^2$"),
    ("html: lengths in CSS points (345 TeX points are 343.711)",
      has (html "Some text.") "width:343.711pt"),
    ("svg: no attribute is written with an empty value (a path without an aspect rule has none)",
      ["$\\Big| x \\Big|$", "$\\left( \\frac{a}{b} \\right)$", "$\\sqrt{x} + \\overbrace{a+b}$",
        "$\\widehat{abc} \\xrightarrow{f} \\Bigg\\| y$"].all fun src =>
        let s := svg src
        has s "<svg" && !has s "=\"\"" && !has s "preserveAspectRatio=\" "),
    ("svg: an empty source gives an empty picture", has (svg "") "<svg"),
    ("svg: deterministic", svg "$a+b$ and text" == svg "$a+b$ and text")]

/-- The ink box of what a back end draws for a glyph item, in scaled points of the em: left,
bottom, right and top, with `y` up. It is the box of the placed outlines (`FontSet.drawn`). The
result is `none` for another item, for a glyph without ink and for a glyph that no font has. -/
def inkBox (fs : FontSet) (it : Item) : Option (Int × Int × Int × Int) := do
  let .glyph face c x y size .. := it | none
  let boxes ← (fs.drawn face c).mapM fun (r, pl) => do
    let f ← fs.fonts[r.font]?
    let b ← (f.bounds r.glyph).toOption.join
    let em := fun (v k d : Int) => (v * k / 1000000 + d) * size.raw / (65536 * f.unitsPerEm)
    return (em b.xMin pl.xScale pl.dx + x.raw, em b.yMin pl.yScale pl.dy - y.raw,
      em b.xMax pl.xScale pl.dx + x.raw, em b.yMax pl.yScale pl.dy - y.raw)
  let first ← boxes[0]?
  return boxes.foldl (init := first) fun (a, b, c, d) (a', b', c', d') =>
    (min a a', min b b', max c c', max d d')

/-- The horizontal centre of the ink of a glyph item (`inkBox`). -/
def inkCentre (fs : FontSet) (it : Item) : Option Int :=
  (inkBox fs it).map fun (l, _, r, _) => (l + r) / 2

/-- The vertical extent of the ink of a glyph item (lowest, highest; `inkBox`). -/
def inkHeight (fs : FontSet) (it : Item) : Option (Int × Int) :=
  (inkBox fs it).map fun (_, b, _, t) => (b, t)

/-- The display list of the KaTeX-compatible layout of `src` with the back end's advances for
characters KaTeX's fonts lack, as `render` makes it. -/
def mathList (fs : FontSet) (src : String) : Array Item :=
  match (LeAnTeX.layout src).result with
  | .error _ => #[]
  | .ok b => (DisplayList.ofBox b { fallbackAdvance := fs.fallbackAdvance }).items

/-- The glyph items for `c` in the display list of `src`. -/
def glyphsFor (fs : FontSet) (src : String) (c : Char) : Array Item :=
  (mathList fs src).filter fun | .glyph _ c' .. => c' == c | _ => false

/-- Checks of the glyphs the sweep against KaTeX's drawing found misplaced: `\surd` stands on
the baseline as KaTeX's does (its ink from at most 0.25 em below to at least 0.7 em above),
the short bars are at most half an em tall, and a symbol KaTeX's fonts lack (`\origof`) gets
its glyph's room (the next glyph starts at least 0.9 em further on). -/
def placementChecks (fs : FontSet) : Array (String × Bool) :=
  let em := fun (n d : Int) => n * (Em.unit : Int) / d
  let surd := (glyphsFor fs "\\surd" (Char.ofNat 0x221A))[0]?.bind (inkHeight fs)
  let short := ["\\shortmid", "\\shortparallel", "\\nshortmid", "\\nshortparallel"].all
    fun src => match ((mathList fs src).filter (· matches .glyph ..))[0]?.bind (inkHeight fs) with
      | some (lo, hi) => hi - lo ≤ em 1 2
      | none => false
  let items := mathList fs "a\\origof b"
  let xs := items.filterMap fun | .glyph _ c x .. => some (c, x.raw) | _ => none
  let origof := match xs.toList with
    | [_, (_, x1), (_, x2)] => x2 - x1 ≥ em 9 10
    | _ => false
  #[("placement: \\surd stands on the baseline", match surd with
      | some (lo, hi) => lo ≥ -em 1 4 && hi ≥ em 7 10
      | none => false),
    ("placement: the short bars are short", short),
    ("placement: \\origof gets the room of its glyph", origof)]

/-- Whether, in the items, the ink of every glyph for `c` is centred within 0.08 em of the ink
of the glyph after it (`\not`'s slash over its relation), and there is one. -/
def overlaysIn (fs : FontSet) (items : Array Item) (c : Char) : Bool :=
    let pairs : List (Item × Option Item) := (List.range items.size).filterMap fun i =>
      match items[i]? with
      | some it => match it with
        | .glyph _ c' .. => if c' == c then some (it, items[i + 1]?) else none
        | _ => none
      | none => none
    !pairs.isEmpty && pairs.all fun (it, next) =>
      match inkCentre fs it, next.bind (inkCentre fs) with
      | some a, some b => (a - b).natAbs * 100 ≤ 8 * Em.unit
      | _, _ => false

/-- `overlaysIn` for the display list of the KaTeX-compatible layout of `src`. -/
def overlays (fs : FontSet) (src : String) (c : Char) : Bool :=
  match (LeAnTeX.layout src).result with
  | .error _ => false
  | .ok b => overlaysIn fs (DisplayList.ofBox b).items c

/-- `overlaysIn` for the display list of the TeX-rule layout of `src` at ten points (`none`
without the metric files). -/
def texOverlays (fs : FontSet) (src : String) (c : Char) : IO (Option Bool) := do
  let .ok m ← MathBoxChecks.fontSet | return none
  let .ok fams := m.families 655360 | return none
  match MathBoxChecks.texLayout m fams 10 src false with
  | .error _ => return some false
  | .ok l =>
    -- the display list is in em of the size: items' positions and sizes are scaled alike
    return some (overlaysIn fs (TeXMath.displayListOf fams l 655360).items c)

/-- Compare the glyphs of proportional and typewriter text in both formula layouts. -/
private def formulaQuotes : IO (Option Bool) := do
  let .ok m ← MathBoxChecks.fontSet | return none
  let src := "\\text{a\"b}\\texttt{c\"d}"
  let .ok b := (layout src).result | return some false
  let chars := fun (dl : DisplayList) => String.ofList (dl.items.toList.filterMap fun
    | .glyph _ c .. => some c | _ => none)
  let fallback := { m with text := fun k => m.text { k with family := .roman } }
  for fonts in [m, fallback] do
    let .ok fams := fonts.families 655360 | return some false
    let .ok l := MathBoxChecks.texLayout fonts fams 10 src false | return some false
    if chars (TeXMath.displayListOf fams l 655360) != "a”bc\"d" then return some false
  return some (chars (DisplayList.ofBox b) == "a\"bc\"d")

/-- The negation and private-use glyphs: `\not`'s slash is drawn over the relation after it,
and every math symbol whose character is one of KaTeX's private-use characters is drawn with a
glyph `katexForm` names (never with the math font's own glyph of that code point, which is a
different symbol). -/
def privateUseChecks (fs : FontSet) : Array (String × Bool) :=
  let pua := LeAnTeX.Data.mathSymbolList.filterMap fun (name, info) =>
    match info.replace with
    | some r => match r.toList with
      | [c] => if 0xE000 ≤ c.toNat && c.toNat ≤ 0xF8FF then some (name, info.font, c) else none
      | _ => none
    | none => none
  let faceOf : LeAnTeX.Font → String := fun
    | .ams => "AMS-Regular"
    | .main => "Main-Regular"
  let unmapped := pua.filter fun (name, font, c) =>
    let face := if name == "\\@imath" || name == "\\@jmath" then "Math-Italic" else faceOf font
    (katexForm face c).isNone
  #[("not: the slash of \\ne is centred on the =", overlays fs "a\\ne b" (Char.ofNat 0xE020)),
    ("not: the slash of \\not< is centred on the <", overlays fs "a\\not< b" (Char.ofNat 0xE020)),
    ("not: the bold slash of \\boldsymbol{\\ne} is centred on the =",
      overlays fs "\\boldsymbol{a\\ne b}" (Char.ofNat 0xE020)),
    (s!"private use: every symbol drawn with one of KaTeX's private-use characters has its \
      glyph ({pua.size} symbols; unmapped: {unmapped.map (·.1)})", unmapped.isEmpty)]

/-- Every spelling of an angle delimiter must draw the same glyphs and put the same
expression under the exponent. The annotation keeps the spelling from the source. -/
private def anglePairs : Bool := Id.run do
  for (l, r) in [("\\bigl", "\\bigr"), ("\\Bigl", "\\Bigr"), ("\\biggl", "\\biggr"),
      ("\\Biggl", "\\Biggr"), ("\\left", "\\right")] do
    let source := fun a b => l ++ a ++ " x+y" ++ r ++ b ++ "^2"
    let body := fun (s : String) => (s.splitOn "<annotation").headD ""
    let .ok canonical := mathML (source "\\langle" "\\rangle") | return false
    for a in ["<", "\\lt", "⟨", "\\langle"] do
      for b in [">", "\\gt", "⟩", "\\rangle"] do
        let src := source a b
        let .ok tree := mathML src | return false
        let .ok box := (layout src).result | return false
        let glyphs := (DisplayList.ofBox box).items.toList.filterMap fun
          | .glyph _ c .. => some c
          | _ => none
        if String.ofList glyphs != "⟨x+y⟩2" || body tree != body canonical ||
            !has tree (escape src ++ "</annotation>") then return false
  return true

/-- The MathML writer's checks: structure of scripts, fractions, roots, fences, matrices,
fonts and text; the source as the annotation, escaped; hostile nesting bounded. -/
def mathMLChecks : Array (String × Bool) :=
  let m := fun (src : String) => (mathML src).toOption.getD ""
  let d := fun (src : String) => (mathML src { displayMode := true }).toOption.getD ""
  let deep := String.join (List.replicate 600 "{") ++ "x" ++ String.join (List.replicate 600 "}")
  #[("mathml: a superscript", has (m "x^2") "<msup><mrow><mi>x</mi></mrow><mrow><mn>2</mn>\
      </mrow></msup>"),
    ("mathml: the base of a power is the whole number",
      ["12^3", "12³", "{12}^3"].all fun src =>
        has (m src) "<msup><mrow><mn>12</mn></mrow><mrow><mn>3</mn>"),
    ("mathml: Unicode bold letters and digits retain their alphabet",
      has (m "𝐯=𝟏𝟐³") "<mi>𝐯</mi><mo>=</mo><msup><mrow><mn>𝟏𝟐</mn>"),
    ("mathml: scripts on a closing fence apply to the delimited expression",
      has (m "x(1+2)^3") "<mi>x</mi><msup><mrow><mo>(</mo><mn>1</mn><mo>+</mo><mn>2</mn>" &&
        has (m "x)^3") "<mi>x</mi><msup><mrow><mo>)</mo>"),
    ("mathml: all angle delimiter spellings agree with the layout", anglePairs),
    ("mathml: normalize the middle delimiter and an unmatched closer",
      has (m "\\left(1\\middle>2\\right)") "<mo fence=\"true\">⟩</mo>" &&
        has (m "x\\bigr>^2") "<mi>x</mi><msup><mrow><mo stretchy=\"false\">⟩</mo>"),
    ("mathml: comparisons do not form a pair",
      ["x<y>z^2", "x\\lt y\\gt z^2"].all fun src =>
        has (m src) "<mi>x</mi><mo>&lt;</mo><mi>y</mi><mo>&gt;</mo><msup><mrow><mi>z</mi>"),
    ("mathml: nested sized and plain fences",
      let s := m "\\Bigl[1+(2+3)^4\\Bigr]^5"
      has s "<msup><mrow><mo stretchy=\"false\">[</mo>" && has s "<msup><mrow><mo>(</mo>"),
    ("mathml: vertical fences pair only with the corresponding closer",
      has (m "\\lvert a+b\\rvert^2") "<msup><mrow><mo>∣</mo><mi>a</mi>" &&
        has (m "\\lVert x\\rVert_2") "<msub><mrow><mo>∥</mo><mi>x</mi>" &&
        has (m "\\lvert x\\rVert^2") "<mi>x</mi><msup><mrow><mo>∥</mo>"),
    ("mathml: a mismatched sized closer keeps its own script",
      has (m "\\bigl(x\\bigr]^2") "<mi>x</mi><msup><mrow><mo stretchy=\"false\">]</mo>"),
    ("mathml: two scripts on a decimal",
      has (m "12.34_1^2") "<msubsup><mrow><mn>12.34</mn></mrow>"),
    ("mathml: a brace, space or sign ends the number",
      ["1{2}^3", "1\\,2^3", "1+2^3", "1.2.3"].all fun src =>
        !has (m src) "<mn>12" && !has (m src) "<mn>1.2.3"),
    ("mathml: a vector, a scalar and a bold number",
      let s := m "\\mathbf{v}=v+\\mathbf{12}"
      has s "<mi>𝐯</mi>" && has s "<mi>v</mi>" && has s "<mn>𝟏𝟐</mn>"),
    ("mathml: bold italic and upright Greek",
      has (m "\\boldsymbol{\\alpha}") "<mi>𝜶</mi>" && has (m "\\mathbf{\\Gamma}") "<mi>𝚪</mi>"),
    ("mathml: a line break separates equations", has (m "a\\\\b") "</mtr><mtr>"),
    ("mathml: tag punctuation comes from the parser",
      has (d "x=0\\tag{A}") "<mtext>(A)</mtext>" && has (d "x=0\\tag*{A}") "<mtext>A</mtext>"),
    ("mathml: math in a tag", has (d "x=1\\tag{$\\frac{1}{2}$}") "<mfrac>"),
    ("mathml: explicit and automatic row tags",
      let s := d "\\begin{align}a&=b\\tag{A}\\\\c&=d\\\\e&=f\\notag\\\\g&=h\\end{align}"
      has s "<mtext>(A)</mtext>" && has s "<mtext>(1)</mtext>" &&
        has s "<mtext>(2)</mtext>" && !has s "<mtext>(3)</mtext>"),
    ("mathml: a fraction and a relation", has (m "\\frac{a}{b} < c")
      "<mfrac><mrow><mi>a</mi></mrow><mrow><mi>b</mi></mrow></mfrac><mo>&lt;</mo>"),
    ("mathml: a root with its index", has (m "\\sqrt[3]{y}") "<mroot>"),
    ("mathml: fences", has (m "\\left( x \\right]") "<mo fence=\"true\">(</mo>"),
    ("mathml: a sum with limits in display style",
      has ((mathML "\\sum_{k=1}^n k" { displayMode := true }).toOption.getD "") "<munderover>"),
    ("mathml: a matrix", has (m "\\begin{pmatrix} a & b \\\\ c & d \\end{pmatrix}")
      "<mtable><mtr><mtd>"),
    ("mathml: a blackboard letter", has (m "\\mathbb{R}") "<mi>ℝ</mi>"),
    ("mathml: a literal double quote in KaTeX text",
      has (m "\\text{a\"b}") "<mtext>a&quot;b</mtext>"),
    ("mathml: text", has (m "\\text{if } x") "<mtext>if </mtext>"),
    ("mathml: the source is the annotation, escaped", has (m "a<b")
      "<annotation encoding=\"application/x-tex\">a&lt;b</annotation>"),
    ("mathml: no markup from the source", !has (m "\\text{<script>}") "<script"),
    ("mathml: nesting past the cap is left out, well-formed",
      let s := m deep
      (s.splitOn "<mrow>").length == (s.splitOn "</mrow>").length && s.length < 20000),
    ("mathml: a parse error is an error", (mathML "\\frac{1}{").toOption.isNone),
    ("mathml: a stretchy arrow as its character", has (m "\\xrightleftharpoons[a]{b}") "⇌" &&
      !has (m "\\xrightleftharpoons[a]{b}") "<mo stretchy=\"true\">\\"),
    ("mathml: a group brace and a segment", has (m "\\overgroup{a}") "⏠" &&
      has (m "\\overlinesegment{a}") "‾"),
    ("mathml: the arrows of a commutative diagram",
      let source := "\\begin{CD} A @>a>> B @= C \\end{CD}"
      let s := (mathML source { displayMode := true }).toOption.getD ""
      has s "<mo stretchy=\"true\">→</mo>" && has s "<mo stretchy=\"true\">=</mo>" &&
        !has s "<mo stretchy=\"true\">\\"),
    ("mathml: a brace's note above or below it",
      has (m "\\overbrace{a}^{b}") "<mover><mrow><mover>" &&
      has (m "\\underbrace{a}_{b}") "<munder><mrow><munder>"),
    ("mathml: a formula inside text", has (m "\\text{a $\\frac{b}{c}$}") "<mfrac>"),
    ("mathml: an operator name with an accent under it",
      has (m "\\varinjlim_{a}") "<mi>l</mi><mi>i</mi><mi>m</mi>"),
    ("mathml: hyphens, dashes and quotation marks in text",
      has (m "\\text{well-known}") "<mtext>well-known</mtext>" &&
        has (m "\\operatorname{ess-sup}") "<mi>ess-sup</mi>" &&
        has (m "\\text{a--b --- ``r''}") "<mtext>a–b — “r”</mtext>" &&
        has (m "\\texttt{a--b}") "<mtext>a--b</mtext>"),
    ("mathml: letters with accents and special letters in text",
      has (m "\\text{Poincaré, \\v{C}ech, Erd\\H{o}s, gar\\c con, na\\\"\\i ve, \\ss\\ae\\o}")
          "<mtext>Poincaré, Čech, Erdős, garçon, naïve, ßæø</mtext>" &&
        has (m "\\text{x \\textbf{b\\'e} $y$}") "<mtext>x bé </mtext>"),
    ("mathml: \\not is in the relation that it negates",
      [("a\\not\\in B", "<mo>∉</mo>"), ("a\\not= b", "<mo>≠</mo>"),
        ("a\\not\\subset B", "<mo>⊄</mo>"), ("a\\not\\equiv b", "<mo>≢</mo>"),
        ("a\\not\\leq^2 b", "<msup><mrow><mo>≰</mo></mrow>"),
        ("a\\not\\prec b", "<mo>⊀</mo>"), ("a\\not\\lessapprox b", "<mo>⪅\u0338</mo>")].all
          fun (src, want) => has (m src) want),
    ("mathml: a pair of a relation and U+0338 is the canonical composition of Unicode",
      negatedChars.length == 44 && negated "∈" == "∉" && negated "⊵" == "⋭" &&
        negated "R" == "R\u0338"),
    ("mathml: no element starts with a combining mark, which would join its tag",
      ["\\not", "\\not\\frac{a}{b}", "a\\not", "\\text{\u0338}"].all fun src =>
        !(has (m src) ">\u0338") && ((mathML src).toOption.isNone || has (m src) "&#x338;")),
    ("mathml: \\widecheck and \\check are the same accent",
      has (m "\\widecheck{x}") "<mo>ˇ</mo>" && has (m "\\check{x}") "<mo>ˇ</mo>"),
    ("mathml: each enclosure has its own notation",
      has (m "\\angl{n}") "<menclose notation=\"actuarial\">" &&
        has (m "\\phase{n}") "<menclose notation=\"phasorangle\">" &&
        has (m "\\boxed{n}") "<menclose notation=\"box\">" &&
        !has (m "\\colorbox{red}{x}") "menclose" &&
        has (m "\\colorbox{red}{x}") "mathbackground=\"red\"" &&
        has (m "\\fcolorbox{red}{#aabbcc}{x}")
          "border: 0.04em solid red\" mathbackground=\"#aabbcc\"")]

/-- The expanded alternative must draw the original formula, including overlays and nested
SVG paths. Check the actual HTML label and copy text against the alternative being replayed. -/
private def replayAlternatives (fonts : Fonts) (cfg : Text.Settings) :
    Array (String × Bool) := Id.run do
  let run := fun body =>
    let src := "\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++
      body ++ "\\end{document}"
    (Doc.typesetDocument src fonts.resolver cfg).toOption
  let draw := fun term => (run ("$" ++ term ++ "$")).map (fun d => svgPages fonts.set d)
  let mut tests := #[]
  let mode := if cfg.mathTfms.isEmpty then "KaTeX" else "TeX"
  for term in ["x\\notin A", "x∉A", "x\\notni A", "x\\not\\in A", "a\\neq b", "a\\ne b",
      "a\\not=b", "a\\not\\equiv b", "\\cancel{p}", "\\bcancel{q}", "\\xcancel{q}",
      "\\sout{q}", "\\phase{q}", "\\angl{q}", "\\boxed{x}", "\\fbox{if true}",
      "\\text{if and only if}", "\\text{not equal}", "\\text{a b}", "\\text{a b}^2",
      "\\text{a \\& b}", "\\text{50\\% off}", "\\textbf{if true}", "\\text{a\\ b}",
      "\\text{a~b}", "\\text{a \\# b \\_ c}", "\\text{A \\textbf{big cat} slept}",
      "\\text{a \\(x\\) b}", "x\\mathllap{p}", "x\\mathrlap{p}", "x\\mathclap{p}",
      "\\reflectbox{abc}", "\\hbox{if true}", "\\text{a\\hspace{2pt}b}",
      "\\text{a\\,b}", "\\colorbox{red}{a b}", "\\fcolorbox{red}{blue}{a b}",
      "\\boxed{\\frac{a}{b}}", "\\text{up \\(\\frac{x}{y}\\) down}", "x∌A",
      "\\mathreflectbox{x}", "\\xrightarrow{v}", "\\xrightarrow[u]{v}"] do
    let test := mode ++ " visible alternative for " ++ term
    let some macroDoc := run ("\\newcommand{\\sample}{" ++ term ++ "}$\\sample$")
      | tests := tests.push (test, false); continue
    let some p := macroDoc.pages[0]? | tests := tests.push (test, false); continue
    let some f := (pageDisplayList macroDoc.fonts p).formulas[0]?
      | tests := tests.push (test, false); continue
    let expected := svgPages fonts.set macroDoc
    let label := escape f.source
    let page := (htmlPages fonts.set macroDoc).1
    tests := tests.push (test, !label.isEmpty && label != "Formula" && !has label "\\@" &&
      has page ("aria-label=\"" ++ label ++ "\"") && has page ("-a\">$" ++ label ++ "$") &&
      draw term == some expected && draw f.source == some expected)
  for (term, changed) in [("x\\notin A", "x\\in A"), ("a\\neq b", "a=b"),
      ("\\text{if true}", "\\text{iftrue}"), ("\\cancel{x}", "x"),
      ("\\cancel{x}", "\\bcancel{x}"), ("\\boxed{x}", "x")] do
    let a := draw term
    let b := draw changed
    tests := tests.push (mode ++ " drawing distinguishes " ++ term ++ " from " ++ changed,
      a.isSome && b.isSome && a != b)
  return tests

/-- A formula must own its own glyphs after paragraph, box, footnote and page placement.
Test both HTML views with inline and external styles. -/
private def documentChecks (fonts : Fonts) : IO (Array (String × Bool)) := do
  let tfms ← MathBoxChecks.mathTfms
  let src := "\\documentclass{article}\\begin{document}One $x$.\\par Two $y$.\\par " ++
    "Three $z$.\\footnote{Note $b$.}\\par Body \\mbox{Box $c$} end $d$.\\newpage " ++
    "Other $e$. $a+b=c$.\\end{document}"
  let mut tests := replayAlternatives fonts {}
  if tfms.contains "cmmi10" then
    tests := tests ++ replayAlternatives fonts { mathTfms := tfms }
  -- In the TeX-rule layout pmod supplies its own parentheses and mod. KaTeX calls pod.
  for useTeX in [false, true] do
    if useTeX && !tfms.contains "cmmi10" then continue
    let input := "\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++
      "\\newcommand{\\pod}[1]{\\phantom{#1}}$x+\\pmod{P}$\\end{document}"
    let .ok run := Doc.typesetDocumentWithSources input fonts.resolver
        { mathTfms := if useTeX then tfms else {} }
      | return #[("pmod alias layout", false)]
    let drawn := run.result.pages.any fun p =>
      (pageDisplayList run.result.fonts p).items.any fun
        | .glyph _ c .. => c == 'P' || c == '𝑃'
        | _ => false
    let html := (htmlPagesWithSources fonts.set run input).1
    tests := tests.push (s!"pmod argument follows drawn glyphs, TeX layout {useTeX}",
      drawn == useTeX && has html "aria-label=\"x+" &&
      has html "P)\"" == drawn && !has html "data-tex=\"")
  for continuous in [false, true] do
    let exact := "\\documentclass{article}\\begin{document}A $x$ and \\(x\\). " ++
      "\\[ a  + b \\] $$u+v$$ \\begin{equation}f  +g\\end{equation}\\end{document}"
    let .ok doc := Doc.typesetDocumentWithSources exact fonts.resolver
        { continuous, mathTfms := tfms }
      | return #[("document source map", false)]
    let lists := doc.result.pages.map (pageDisplayList doc.result.fonts)
    let index := formulaOriginIndex doc exact lists
    let labels := lists.flatMap (·.formulas)
    let literal := fun (origin : FormulaOrigin) =>
      match origin with
      | .literal raw => some raw
      | _ => none
    tests := tests.push (s!"shared formula index, continuous {continuous}",
      (labels.filter (fun f => literal (index.lookup f) == some "x")).size == 2 &&
      labels.all fun f => literal (index.lookup f) == literal (formulaOrigins doc exact lists f))
    let html := (htmlPagesWithSources fonts.set doc exact { externalStyles := true }).1
    let mismatch := (htmlPagesWithSources fonts.set doc (exact ++ " ")).1
    tests := tests.push (s!"exact document bodies and revision check, continuous {continuous}",
      doc.excerpts? exact == some #["x", "x", " a  + b ", "u+v", "f  +g"] &&
      (html.splitOn "data-tex=\"x\"").length == 3 &&
      [" a  + b ", "u+v", "f  +g"].all (fun v => has html ("data-tex=\"" ++ v ++ "\"")) &&
      !has mismatch "data-tex=\"" && has mismatch "data-tex-origin=\"reconstructed\"")
    let .ok r := Doc.typesetDocument src fonts.resolver { continuous, mathTfms := tfms }
      | return #[("formula ownership document", false)]
    let mut letters := ""
    let mut valid := true
    let mut seen := ""
    for p in r.pages do
      let dl := pageDisplayList r.fonts p
      let mut stop := 0
      for f in dl.formulas do
        if f.start < stop || f.start ≥ f.stop || f.stop > dl.items.size then valid := false
        stop := f.stop
        let glyphs := (dl.items.extract f.start f.stop).filterMap fun
          | .glyph _ c .. => some c
          | _ => none
        let normal := glyphs.map fun c =>
          if 0x1D44E ≤ c.toNat && c.toNat ≤ 0x1D467 then Char.ofNat (c.toNat - 0x1D44E + 97)
          else c
        let text := String.ofList normal.toList
        seen := seen ++ text
        if f.source.length == 1 then
          if text != f.source then valid := false
          letters := letters ++ f.source
      -- Put a known formula in the footer after a nonempty body.
      if let some line@(.hbox ..) := p.body.content.find? (fun n => match n with
        | .hbox _ _ _ _ ns _ => ns.any fun | .math .. => true | _ => false
        | _ => false) then
        let footer := pageDisplayList r.fonts { p with foot := some line }
        if footer.formulas.size ≤ dl.formulas.size ||
            (footer.formulas.drop dl.formulas.size).any
              (fun f => f.start < dl.items.size || f.stop > footer.items.size) then
          valid := false
    tests := tests.push (s!"formula glyph ownership, continuous {continuous}",
      valid && letters == "xyzcdbe" && seen == "xyzcdbea+b=c")
    for externalStyles in [false, true] do
      let html := (htmlPages fonts.set r { externalStyles }).1
      let count := fun (value : String) => (html.splitOn value).length - 1
      let once := ["x", "y", "z", "b", "c", "d", "e", "a+b=c"].all fun label =>
        count ("aria-label=\"" ++ label ++ "\"") == 1 &&
        count ("-a\">$" ++ label ++ "$ ") == 1
      tests := tests.push (s!"HTML alternatives, continuous {continuous}, CSS {externalStyles}",
        once && has html ">Three " && !has html "aria-label=\"\"" && !has html "-a\">$$ ")
  if tfms.contains "cmmi10" then
    let body := "\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++
      "{\\bfseries\\itshape Hello $\\text{Hello}$.}\\end{document}"
    let .ok r := Doc.typesetDocument body fonts.resolver { mathTfms := tfms }
      | return #[("bold italic formula text", false)]
    let some p := r.pages[0]? | return #[("missing bold italic page", false)]
    let dl := pageDisplayList r.fonts p
    let names := dl.items.filterMap fun
      | .glyph face 'H' .. => some face.family
      | _ => none
    tests := tests.push ("formula text inherits bold italic", names.size == 2 &&
      names[0]? == names[1]? && (names[0]?.getD "").contains "BoldItalic")
  return tests

/-- Runs the back ends' checks (with `update`, rewrites the goldens); prints the summaries,
returns the failures. -/
def run (update : Bool := false) : IO (Array String) := do
  let (fonts, missing) ← Fonts.load "fonts/newcomputermodern"
  if !missing.isEmpty then return missing.map (s!"fonts: " ++ ·)
  let g ← goldens fonts update
  let mut cs := checks fonts ++ privateUseChecks fonts.set ++ placementChecks fonts.set ++
    mathMLChecks ++ MathMLStyleChecks.checks
  cs := cs ++ (← documentChecks fonts)
  if let some ok ← formulaQuotes then
    cs := cs.push ("quotes: only proportional TeX text substitutes the closing quote", ok)
  for src in ["a\\ne b", "a\\not< b"] do
    if let some ok ← texOverlays fonts.set src (Char.ofNat 0x0338) then
      cs := cs.push (s!"not: the TeX-rule layout's slash of {src} is centred on the relation", ok)
  let bad := cs.filter (!·.2)
  IO.println s!"  back-end checks: {cs.size - bad.size} of {cs.size} hold"
  let shapes ← GlyphChecks.run fonts
  if shapes.isNone then IO.println "  glyphs of formulas: skipped (no metric files)"
  return g ++ bad.map (s!"check: " ++ ·.1) ++ (shapes.getD #[]).map ("formula glyphs: " ++ ·) ++
    (← ExportChecks.run)

end BackendChecks
