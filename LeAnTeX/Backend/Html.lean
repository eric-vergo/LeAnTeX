/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Backend.Svg
import LeAnTeX.Doc.Front

/-!
# The HTML back end

A display list of the text layer as HTML. The text is real text, which a reader can select,
copy and search, in the fonts that it was set in. Each run of glyphs is at the place where TeX
put it. Each formula is an inline SVG picture (`LeAnTeX.Backend.Svg`) with a text alternative.

* **Runs.** A run is a sequence of glyphs of one font, size and color. The glyphs are at the
  positions that the advances and kerning of the font give. The back end writes a run as one `span`
  at the position of the run. A gap (an interword space, stretched or shrunk) or any other move
  starts a new run. Thus justified and hyphenated lines keep the TeX positions, and the browser
  shapes each run with the same font. The ligatures and kerning of the run are those that the
  text layer applied. A run followed by a gap of at least a sixth of its size ends with a
  space, thus copied text has its spaces. The back end writes a ligature character (`ﬁ`, `ﬂ`,
  …, U+FB00–U+FB06) as its letters, and the browser makes the ligature again.
* **Units.** Lengths are written in CSS `pt` (1/72 inch), converted from TeX points
  (1/72.27 inch). Thus the text has the TeX size.
* **Baselines.** The back end places a run by its baseline, without the ascent of the font. The
  box of the run is a baseline-aligned flex box. Its first item is an empty strut two ems tall
  (`.ltx-w` in the style sheet). Thus the top of the box is two ems above the baseline.
* **Fonts.** There is one `@font-face` for each font that is used. It loads the font file from
  `HtmlOptions.fontUrl` (the files of `fonts/newcomputermodern`). The page refers to no other
  resource. Slanted fonts are skewed (`transform`). Small capitals use the `smcp` feature of
  the font.
* **Formulas** (`DisplayList.formulas`) have one accessible SVG picture and can have
  continuation pictures hidden from assistive technology. The alternative and copy text
  use normalized TeX when safe. Source-aware writers also include a verified original
  body as `data-tex` where available. One picture per line draws other rules and outlines.
* **Policy.** The page has no script and no event handler. It has one style sheet (`<style>`
  in the head) and positions in `style` attributes. The page works under a content security
  policy that forbids scripts and lets the page use its own styles and fonts
  (`script-src 'none'; style-src 'unsafe-inline'; font-src <fonts>`). All text from TeX source
  is escaped.

## Main definitions

* `HtmlOptions`, `htmlFragment`, `htmlStyleSheet`, `htmlDocument`.
-/

namespace LeAnTeX.Backend

open LeAnTeX.OpenType

/-- How a display list is written as HTML. -/
structure HtmlOptions where
  /-- The length of the em of the display list, in sp (ten points). -/
  em : Int := 10 * 65536
  /-- Where the font files are, as a URL prefix (a directory, without the final `/`). -/
  fontUrl : String := "fonts/newcomputermodern"
  /-- The title of the page (`htmlDocument`). -/
  title : String := ""
  /-- The language of the page. -/
  lang : String := "en"
  /-- The prefix of the ids and classes that the pictures of the fragment use, for pages that
  hold more than one fragment. -/
  idPrefix : String := "ltx"
  /-- The prefix of the ids of the images. All fragments of one page use the same prefix. -/
  imagePrefix : String := "ltx-i-"
  /-- Put positions and sizes into style-sheet rules instead of `style` attributes. The rules
  use the classes `<idPrefix>-s<n>`, and `htmlFragment` returns them with the fragment. -/
  externalStyles : Bool := false
  /-- `true` if the fragment writes the definitions of its images (one time, in a hidden
  `<svg>`). It is `false` when the page writes them one time for all its fragments. -/
  writeImageDefs : Bool := true
  deriving Inhabited

/-- A run of text. It has the name of its font, its size (sp), slant, small capitals, color,
position and text. The position is in sp, in the box of the fragment. -/
structure HtmlRun where
  /-- The name of the font. -/
  font : String
  /-- The size, in sp. -/
  size : Int
  /-- The slant, in thousandths. -/
  slant : Int
  /-- Small capitals. -/
  smallCaps : Bool
  /-- The color, if there is one. -/
  color : Option String
  /-- The left end of the baseline of the run. -/
  x : Int
  /-- The baseline. -/
  y : Int
  /-- The text. -/
  text : String
  deriving Inhabited

/-- A character as the back end writes it into HTML text. Ligature characters become their
letters. -/
def htmlChars (c : Char) : String :=
  match c.toNat with
  | 0xFB00 => "ff" | 0xFB01 => "fi" | 0xFB02 => "fl" | 0xFB03 => "ffi" | 0xFB04 => "ffl"
  | 0xFB05 | 0xFB06 => "st"
  | _ => String.singleton c

/-- A string as a CSS string literal. The literal is quoted, and `"`, `\`, `<` and each
character outside printable ASCII are CSS escapes. -/
def cssString (s : String) : String :=
  let esc := fun (c : Char) =>
    if c.toNat < 0x20 || c.toNat > 0x7E || c == '"' || c == '\\' || c == '<' then
      "\\" ++ String.ofList (Nat.toDigits 16 c.toNat) ++ " "
    else String.singleton c
  "\"" ++ String.join (s.toList.map esc) ++ "\""

/-- The font family name that a page gives to a font file. -/
def familyOf (font : String) : String := "LeAnTeX " ++ (font.dropSuffix ".otf").toString

/-- The runs of text for a display list drawn with the fonts of `fs`. The result also has the
items of each line that are drawn as pictures (outside formulas). Positions are in the box of the
fragment: from its left edge, with the first baseline at `top` sp below its top. -/
def htmlRuns (fs : FontSet) (dl : DisplayList) (em top : Int) :
    Array HtmlRun × Array (Array Nat) := Id.run do
  let sp := spOf em
  let inFormula := fun (i : Nat) => dl.formulas.any fun f => f.start ≤ i && i < f.stop
  let mut runs : Array HtmlRun := #[]
  let mut others : Array (Array Nat) := #[]
  for (line, lx, ly) in linePlacement dl em do
    let mut cur : Option (HtmlRun × Int) := none
    let mut rest : Array Nat := #[]
    for i in [line.start:line.stop] do
      if inFormula i then continue
      let some it := dl.items[i]? | continue
      match it with
      | .glyph face c x y size _ false col _ =>
        let some name := face.font | rest := rest.push i; continue
        let some r := fs.resolve face c | continue
        if r.font != name then rest := rest.push i; continue
        let some f := fs.fonts[name]? | continue
        let s := sp size
        let gx := lx + sp x
        let gy := top + ly + sp y
        let adv := Em.roundDiv ((f.advance r.glyph : Int) * s) f.unitsPerEm
        let fresh : HtmlRun := ⟨name, s, face.slant, face.smallCaps, col, gx, gy, htmlChars c⟩
        match cur with
        | some (run, endX) =>
          if run.font == name && run.size == s && run.color == col && run.y == gy &&
              run.slant == face.slant && run.smallCaps == face.smallCaps && endX == gx then
            cur := some ({ run with text := run.text ++ htmlChars c }, gx + adv)
          else
            let gap := gx - endX
            runs := runs.push <|
              if gap ≥ run.size / 6 && run.y == gy then { run with text := run.text ++ " " }
              else run
            cur := some (fresh, gx + adv)
        | none => cur := some (fresh, gx + adv)
        -- the kerning to the next glyph moves where the next one is expected
        if let some (run, endX) := cur then
          match dl.items[i + 1]? with
          | some (.glyph f2 c2 _ _ _ _ _ _ _) =>
            if let some r2 := fs.resolve f2 c2 then
              if r2.font == name then
                let k := Em.roundDiv (f.kerning r.glyph r2.glyph * s) f.unitsPerEm
                cur := some (run, endX + k)
          | _ => pure ()
      | .glyph .. => pure ()
      | _ => rest := rest.push i
    if let some (r, _) := cur then runs := runs.push r
    others := others.push rest
  return (runs, others)

/-- The fonts the runs use, in order of first use. -/
private def runFonts (runs : Array HtmlRun) : Array String :=
  runs.foldl (fun acc r => if acc.contains r.font then acc else acc.push r.font) #[]

/-- The style sheet of a fragment whose runs use `fonts`. It holds the `@font-face` rules and
the classes of `htmlFragment`. -/
def htmlStyleSheet (fonts : Array String) (opts : HtmlOptions := {}) : String := Id.run do
  let p := cssIdent opts.idPrefix
  let mut out : Array String := #[]
  for f in fonts do
    out := out.push s!"@font-face \{ font-family: {cssString (familyOf f)}; \
      src: url({cssString (opts.fontUrl ++ "/" ++ f)}) format(\"opentype\"); }"
  for h : i in [0:fonts.size] do
    out := out.push s!".{p}-f{i} \{ font-family: {cssString (familyOf fonts[i])}, serif; }"
  out := out ++ #[
    s!".{p} \{ position: relative; margin: 1em 0; color: inherit; }",
    s!".{p}-w \{ position: absolute; display: inline-flex; align-items: baseline; \
      margin-top: -2em; white-space: pre; line-height: 1; font-kerning: normal; \
      font-variant-ligatures: common-ligatures; transform-origin: 0 2em; }",
    s!".{p}-w::before \{ content: \"\"; height: 2em; }",
    s!".{p}-m, .{p}-g \{ position: absolute; overflow: visible; }",
    s!".{p}-a \{ position: absolute; width: 1px; height: 1px; overflow: hidden; \
      clip-path: inset(50%); white-space: nowrap; }"]
  return "\n".intercalate out.toList

/-- An `<svg>` of no size that holds definitions for the pictures of a page. -/
def hiddenSvg (defs : String) : String :=
  "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"0\" height=\"0\" aria-hidden=\"true\">" ++
    defs ++ "</svg>"

/-- Visible parser handlers and symbols can contribute their TeX to an alternative.
Expansion primitives are opaque. Admit only known visible built-in aliases, since a
string macro can branch or skip an argument just as a native macro can. -/
private def visibleCommand (name : String) (custom : Bool) : Bool := Id.run do
  if Tables.nativeMacros.contains name || Tables.builtinStringMacros.contains name then
    return ["\\dots", "\\dotso", "\\dotsc", "\\cdots", "\\ldots", "\\vdots", "\\ddots",
      "\\limsup", "\\liminf", "\\injlim", "\\projlim", "\\argmin", "\\argmax", "\\plim",
      "\\varlimsup", "\\varliminf", "\\varinjlim", "\\varprojlim", "\\imath", "\\jmath",
      "\\varGamma", "\\varDelta", "\\varTheta", "\\varLambda", "\\varXi", "\\varPi",
      "\\varSigma", "\\varUpsilon", "\\varPhi", "\\varPsi", "\\varOmega", "\\Bbbk",
      "\\ulcorner", "\\urcorner", "\\llcorner", "\\lrcorner", "\\notni", "\\coloneqq",
      "\\operatorname", "\\boxed", "\\substack", "\\underbar", "\\dddot", "\\ddddot",
      "\\bra", "\\ket", "\\braket", "\\Bra", "\\Ket", "\\llap", "\\rlap", "\\clap",
      "\\mod", "\\pod", "\\pmod", "\\bmod", "\\not", "\\ne", "\\neq", "\\notin",
      "\\N", "\\R", "\\Z", "\\Q", "\\C", "\\Complex", "\\Reals", "\\TeX", "\\LaTeX",
      "\\KaTeX", "\\colon", "\\iff", "\\implies", "\\impliedby", "\\to", "\\gets",
      "\\,", "\\:", "\\;", "\\!", "\\ ", "\\quad", "\\qquad", "\\enspace",
      "\\thinspace", "\\medspace", "\\thickspace", "\\lbrace", "\\rbrace",
      "\\{", "\\}", "\\%", "\\&", "\\#", "\\_", "\\$"].contains name
  if let some fn := Tables.functions[name]? then
    return ["accent", "accentUnder", "xArrow", "mclass", "pmb", "cr", "delimsizing",
      "leftright-right", "leftright", "middle", "text", "environment", "font", "genfrac",
      "infix", "horizBrace", "hbox", "kern", "lap", "styling", "op", "operatorname",
      "overline", "raisebox", "reflectbox", "rule", "sizing", "smash", "sqrt", "underline",
      "vcenter", "color", "enclose"].contains fn.type
  if Tables.mathSymbols.contains name || Tables.textSymbols.contains name then return true
  -- The text front end separately checks the definitions of user macros. Never accept
  -- unknown commands on that basis in a raw title or a literal source attribute.
  return ["\\textsc", "\\textsl", "\\[", "\\]", "\\(", "\\)", "\\limits",
    "\\nolimits", "\\displaystyle"].contains name || custom

/-- Keep exact token spellings, including spaces consumed after a control word. Read a
percent token ourselves so we can omit the entire comment while retaining the original
spelling of escaped percent and verbatim tokens. Fail closed on lexer errors. -/
private def alternativeTeX (source : String) (custom verbatim : Bool) : Option String := Id.run do
  let mut lx := (Lexer.ofSource ⟨0, source⟩).setCatcode "%" 12
  let mut start := 0
  let mut out := ""
  for _ in [0:lx.chars.size + 1] do
    if lx.pos == lx.chars.size then
      if start == 0 then return some source
      return some (out ++ String.ofList (lx.chars.extract start lx.pos).toList)
    let .ok (token, next, _) := lx.lex .ignore | return none
    let name := token.text
    if name == "%" || (!verbatim && lx.chars[lx.pos]? == some '%') then
      out := out ++ String.ofList (lx.chars.extract start lx.pos).toList
      start := next.pos
      for i in [start:lx.chars.size] do
        start := i + 1
        if lx.chars[i]? == some '\n' then break
      lx := { next with pos := start }
    else
      if name.startsWith "\\" then
        let verb := name.startsWith "\\verb" && name.length ≥ 7 &&
          !(name.toList[5]?.any Char.isAlpha)
        if verb then
          if !verbatim then return none
        else if !visibleCommand name custom then return none
      lx := next
  return none

/-- Public TeX spelling for standalone math, or no spelling for opaque input. -/
def visibleTeX (source : String) : Option String := alternativeTeX source false true

/-- A text fragment uses the text tokenizer's comment rules, even inside math. -/
def fragmentTitle? (source : String) : Option String := alternativeTeX source false false

/-- What may be shown in addition to the drawing of a formula. -/
inductive FormulaOrigin where
  /-- The verified original body. -/
  | literal (raw : String)
  /-- Only the normalized spelling. -/
  | reconstructed
  /-- No TeX, because it may include an invisible argument. -/
  | hidden

/-- Compute literal spellings only where a single spelling accounts for every printed
occurrence. Page order can differ from source order, for instance with footnotes and floats.
If any occurrence is ambiguous, use the normalized spelling throughout that group. -/
def formulaOrigins {α : Type} (run : Text.Sourced α) (source : String)
    (lists : Array DisplayList) : Formula → FormulaOrigin := Id.run do
  let bodies := (run.excerpts? source).getD #[]
  let mut counts : Std.HashMap (Bool × String) Nat := {}
  for dl in lists do
    for f in dl.formulas do
      let key := (f.display, f.source)
      counts := counts.insert key (counts.getD key 0 + 1)
  let mut origins : Std.HashMap (Bool × String) (Nat × Option String) := {}
  for span in run.spans, raw in bodies do
    let key := (span.display, span.normalized)
    let (n, prev) := origins.getD key (0, some raw)
    let exact := !span.custom && prev == some raw && visibleTeX raw == some raw
    origins := origins.insert key (n + 1, if exact then some raw else none)
  return fun f => Id.run do
    if !run.masked.isEmpty && (Text.tokenize f.source).any (fun
        | .cs name _ => run.masked.contains name
        | _ => false) then return .hidden
    let key := (f.display, f.source)
    let some (n, some raw) := origins[key]? | return .reconstructed
    if counts[key]? != some n then return .reconstructed
    return .literal raw

/-- Serialize the verified body without losing a carriage return to HTML preprocessing.
Comments, hidden arguments and characters the writer would drop preclude a literal. -/
private def originAttributes (literal : FormulaOrigin) : String := Id.run do
  if let .literal raw := literal then
    if raw.toList.all xmlChar && visibleTeX raw == some raw then
      let value := (escape raw).replace "\r" "&#13;"
      return s!"data-tex-origin=\"literal\" data-tex=\"{value}\""
  return "data-tex-origin=\"reconstructed\""

/-- Render a fragment with a verified source lookup for the same display lists. -/
def htmlFragmentWithOrigins (origin : Formula → FormulaOrigin)
    (fs : FontSet) (dl : DisplayList) (opts : HtmlOptions := {}) :
    String × Array String × Array String := Id.run do
  let p := cssIdent opts.idPrefix
  let em := opts.em
  let sp := spOf em
  let top := sp dl.height
  let placed := linePlacement dl em
  let bottom := placed.foldl (fun acc (l, _, ly) => max acc (top + ly + sp l.depth)) top
  let (runs, others) := htmlRuns fs dl em top
  let fonts := runFonts runs
  let mut out : Array String := #[]
  let mut css : Array String := #[]
  -- the class and style of an element: as attributes, or as a class with a rule of its own
  let styled := fun (cls style : String) (css : Array String) =>
    if opts.externalStyles then
      let name := s!"{p}-s{css.size}"
      (s!"class=\"{escape cls} {escape name}\"", css.push s!".{name} \{ {style} }")
    else (s!"class=\"{escape cls}\" style=\"{escape style}\"", css)
  -- a list can have a width below 0 (a label of negative natural width): the size is never
  -- negative
  let (a, c) := styled p
    s!"width:{bpText (max 0 (sp dl.width))}pt;height:{bpText (max 0 bottom)}pt" css
  css := c
  out := out.push s!"<div {a}>"
  if opts.writeImageDefs then
    let d := imageDefs #[dl] (cssIdent opts.imagePrefix)
    if !d.isEmpty then out := out.push (hiddenSvg d)
  for r in runs do
    let fi := (fonts.idxOf? r.font).getD 0
    let mut style := s!"left:{bpText r.x}pt;top:{bpText r.y}pt;font-size:{bpText r.size}pt"
    if r.slant != 0 then
      style := style ++ s!";transform:matrix(1,0,{fixed (-r.slant) 1000 3},1,0,0)"
    if r.smallCaps then style := style ++ ";font-feature-settings:\"smcp\""
    if let some c := r.color.bind cssColor? then style := style ++ s!";color:{c}"
    let (a, c) := styled s!"{p}-w {p}-f{fi}" style css
    css := c
    out := out.push s!"<span {a}>{escape r.text}</span>"
  -- Only the first part of a formula has a source. Its label names the whole formula.
  -- Keep the copyable text out of the accessibility tree to avoid a second announcement.
  for h : k in [0:dl.formulas.size] do
    let f := dl.formulas[k]
    let some (_, lx, ly) := placed.find? fun (l, _, _) => l.start ≤ f.start && f.start < l.stop
      | continue
    let sub : DisplayList :=
      { width := f.width, height := f.height, depth := f.depth,
        items := (dl.items.extract f.start f.stop).map (Item.shift (-f.x) (-f.y)) }
    let provenance := origin f
    let alternative := match provenance with
      | .hidden => none
      | .literal _ => visibleTeX f.source
      | .reconstructed => alternativeTeX f.source true false
    let title := alternative.getD "Formula"
    let pad := 2 * 65536
    let svg := svgElement fs sub
      { em, padding := pad, title, desc := "Formula", idPrefix := s!"{p}-f{k}-",
        imagePrefix := cssIdent opts.imagePrefix, writeImageDefs := false }
    let left := lx + sp f.x - pad
    let ftop := top + ly + sp f.y - sp f.height - pad
    let (a, c) := styled s!"{p}-m" s!"left:{bpText left}pt;top:{bpText ftop}pt" css
    css := c
    let label := if title.isEmpty then "aria-hidden=\"true\""
      else s!"aria-label=\"{escape title}\" {originAttributes provenance}"
    let svg := svg.replace "<svg xmlns=\"http://www.w3.org/2000/svg\""
      s!"<svg {a} {label} xmlns=\"http://www.w3.org/2000/svg\""
    out := out.push svg
    let some tex := alternative | continue
    if tex.isEmpty then continue
    let delim := if f.display then ("\\[", "\\]") else ("$", "$")
    out := out.push s!"<span aria-hidden=\"true\" class=\"{escape p}-a\">{escape (delim.1 ++ tex ++ delim.2)} \
      </span>"
  -- rules and outline glyphs outside formulas, a picture per line
  for h : k in [0:others.size] do
    let idx := others[k]
    if idx.isEmpty then continue
    let some (line, lx, ly) := placed[k]? | continue
    let sub : DisplayList :=
      { width := line.width, height := line.height, depth := line.depth,
        items := idx.filterMap (dl.items[·]?) }
    let pad := 2 * 65536
    let svg := svgElement fs sub
      { em, padding := pad, desc := "", idPrefix := s!"{p}-l{k}-",
        imagePrefix := cssIdent opts.imagePrefix, writeImageDefs := false }
    let left := lx - pad
    let ltop := top + ly - sp line.height - pad
    let (a, c) := styled s!"{p}-g" s!"left:{bpText left}pt;top:{bpText ltop}pt" css
    css := c
    out := out.push (svg.replace "<svg xmlns=\"http://www.w3.org/2000/svg\""
      s!"<svg {a} aria-hidden=\"true\" xmlns=\"http://www.w3.org/2000/svg\"")
  out := out.push "</div>"
  return ("\n".intercalate out.toList, fonts, css)

/-- The display list as an HTML fragment (a `div`) and the fonts that it uses (for
`htmlStyleSheet`). See the module docstring. With `opts.externalStyles`, the third component
holds the style-sheet rules that replace the `style` attributes. Then each element gets its own
class. Without `opts.externalStyles`, the third component is empty. The back end writes both
forms from the same values. -/
def htmlFragment (fs : FontSet) (dl : DisplayList) (opts : HtmlOptions := {}) :
    String × Array String × Array String :=
  htmlFragmentWithOrigins (fun _ => .reconstructed) fs dl opts

/-- Render a full HTML page with a verified source lookup for this display list. -/
def htmlDocumentWithOrigins (origin : Formula → FormulaOrigin)
    (fs : FontSet) (dl : DisplayList) (opts : HtmlOptions := {}) : String :=
  let (body, fonts, _) := htmlFragmentWithOrigins origin fs dl { opts with externalStyles := false }
  s!"<!DOCTYPE html>\n<html lang=\"{escape opts.lang}\">\n<head>\n<meta charset=\"utf-8\">\n\
    <meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">\n\
    <title>{escape opts.title}</title>\n<style>\n{htmlStyleSheet fonts opts}\n</style>\n\
    </head>\n<body>\n{body}\n</body>\n</html>\n"

/-- The display list as an HTML page: the fragment with its style sheet. -/
def htmlDocument (fs : FontSet) (dl : DisplayList) (opts : HtmlOptions := {}) : String :=
  htmlDocumentWithOrigins (fun _ => .reconstructed) fs dl opts

end LeAnTeX.Backend
