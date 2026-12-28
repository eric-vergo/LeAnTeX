/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX

/-!
# The math style of MathML against the layout

For each formula of `formulas`, inline and in display mode, two style traces are compared:

* **Layout.** The KaTeX-compatible layout (`LeAnTeX.layout`) gives each symbol box the style it
  was laid out in (`Box.mathStyle`). The trace is each letter and digit of the symbols, with that
  style.
* **MathML.** The MathML of `LeAnTeX.Backend.mathML` is read as a tree, and the style of each
  token element (`mi`, `mn`, `mo`, `mtext`) is computed as a MathML Core renderer computes it:
  `displaystyle` and `scriptlevel` from the `math` element, the `mstyle` attributes and the
  user agent stylesheet's rules for fractions, scripts, roots and tables, and the cramped state
  from `math-shift` (the same stylesheet, and a `style` attribute). The trace is each letter and
  digit of the tokens, with that style.

The two traces must hold the same letters and digits, each in the same style of the eight
(display, text, script and scriptscript, each cramped or not). The formulas cover every style
transition: scripts, limits of operators, fractions, roots and their indices, accents, braces,
arrows with labels, arrays, the style commands, sizes and `\mathchoice`.
-/

namespace MathMLStyleChecks

open LeAnTeX LeAnTeX.Backend

/-- An element of the MathML that the writer produces: its tag, attributes and children. -/
inductive XNode where
  /-- An element. -/
  | elem (tag : String) (attrs : List (String × String)) (children : Array XNode)
  /-- Text. -/
  | text (s : String)
  deriving Inhabited

/-- The attributes of a start tag, from the text after its name: `name="value"` pairs. -/
def parseAttrs (s : String) : List (String × String) := Id.run do
  let parts := (s.splitOn "\"").toArray
  let mut out := []
  for i in [0:parts.size / 2] do
    let name := ((parts.getD (2 * i) "").trimAscii.toString.dropEnd 1).toString
    out := out ++ [(name, parts.getD (2 * i + 1) "")]
  return out

/-- Reads the elements of `s` up to the end tag of the parent (or the end).
The MathML writer escapes all text, so `<` and `>` occur only in tags. -/
partial def parseNodes (s : List Char) (acc : Array XNode) : Array XNode × List Char :=
  match s with
  | [] => (acc, [])
  | '<' :: '/' :: rest => (acc, (rest.dropWhile (· != '>')).drop 1)
  | '<' :: rest =>
    let tagText := String.ofList (rest.takeWhile (· != '>'))
    let rest := (rest.dropWhile (· != '>')).drop 1
    let name := (tagText.splitOn " ").headD ""
    let attrs := parseAttrs (tagText.drop name.length).toString
    let (children, rest) := parseNodes rest #[]
    parseNodes rest (acc.push (.elem name attrs children))
  | _ =>
    let t := s.takeWhile (· != '<')
    parseNodes (s.dropWhile (· != '<')) (acc.push (.text (String.ofList t)))

/-- The style a MathML Core renderer computes for an element: `math-style` (`displaystyle`),
`math-depth` (`scriptlevel`) and `math-shift` (compact for cramped). -/
structure Computed where
  /-- `displaystyle` is true. -/
  display : Bool
  /-- The script level. -/
  depth : Nat
  /-- `math-shift` is compact. -/
  compact : Bool

/-- The TeX style that a computed style shows: display or text at script level 0, script at
level 1, scriptscript at level 2. MathML Core makes each further level smaller still, which no
TeX style is: those levels are sizes 4, 5, … (shown as `SS-`). -/
def Computed.texStyle (c : Computed) : MathStyle :=
  let size := if c.depth == 0 then (if c.display then 0 else 1) else c.depth + 1
  ⟨2 * size + if c.compact then 1 else 0⟩

/-- The value of an attribute. -/
def attr (attrs : List (String × String)) (name : String) : Option String :=
  (attrs.find? (·.1 == name)).map (·.2)

/-- The style of an element after its own attributes (`displaystyle`, `scriptlevel`, and
`math-shift` in `style`). -/
def own (c : Computed) (attrs : List (String × String)) : Computed :=
  let c := match attr attrs "displaystyle" with
    | some "true" => { c with display := true }
    | some "false" => { c with display := false }
    | _ => c
  let c := match attr attrs "scriptlevel" with
    | some v =>
      if v.startsWith "+" then { c with depth := c.depth + (v.drop 1).toString.toNat! }
      else match v.toNat? with
        | some n => { c with depth := n }
        | none => c
    | none => c
  match attr attrs "style" with
  | some st =>
    if (st.splitOn "math-shift: compact").length > 1 then { c with compact := true }
    else if (st.splitOn "math-shift: normal").length > 1 then { c with compact := false }
    else c
  | none => c

/-- The style of child `i` (from 0) of an element in style `c`, by MathML Core's user agent
stylesheet. -/
def childStyle (tag : String) (attrs : List (String × String)) (c : Computed) (i : Nat) :
    Computed :=
  let scripted := { c with display := false, depth := c.depth + 1 }
  match tag with
  | "mfrac" =>
    { display := false, depth := c.depth + (if c.display then 0 else 1),
      compact := c.compact || i == 1 }
  | "msqrt" => { c with compact := true }
  | "mroot" => if i == 0 then { c with compact := true }
    else { display := false, depth := c.depth + 2, compact := true }
  | "msub" | "msubsup" =>
    if i == 0 then c else if i == 1 then { scripted with compact := true } else scripted
  | "msup" => if i == 0 then c else scripted
  | "munder" | "mover" | "munderover" =>
    let accent := attr attrs "accent" == some "true"
    if i == 0 then (if accent && tag != "munder" then { c with compact := true } else c)
    else scripted
  | "mtable" => { c with display := false }
  | _ => c

/-- The faces of `LeAnTeX.Backend.mathAlphanumeric`. -/
def faces : List String := ["Math-Bold", "AMS-Regular", "Caligraphic-Regular", "Script-Regular",
  "Fraktur-Regular", "SansSerif-Regular", "Typewriter-Regular", "Math-Italic",
  "Math-BoldItalic", "SansSerif-Bold", "SansSerif-Italic", "Main-BoldItalic"]

/-- A mathematical alphanumeric character back as the letter or digit it styles; any other
character as it is. -/
def plain (c : Char) : Char := Id.run do
  if c.toNat < 0x2100 then return c
  for f in faces do
    for b in (List.range 128).map Char.ofNat ++ (List.range 0x60).map (Char.ofNat <| 0x391 + ·) do
      if mathAlphanumeric f b == some c then return b
  return c

/-- `true` for the characters that the traces compare: letters and digits, Greek letters, and
the mathematical operators (large operators among them, whose size follows the style). -/
def traced (c : Char) : Bool :=
  c.isAlphanum || (0x370 ≤ c.toNat && c.toNat ≤ 0x3FF) ||
    (0x2200 ≤ c.toNat && c.toNat ≤ 0x22FF) || (0x2A00 ≤ c.toNat && c.toNat ≤ 0x2AFF)

/-- The trace of the MathML: each traced character of a token element, with its style. -/
partial def mathMLTrace (c : Computed) : XNode → Array (Char × MathStyle)
  | .text _ => #[]
  | .elem tag attrs children =>
    let c := if tag == "math" then { c with display := attr attrs "display" == some "block" }
      else own c attrs
    if tag == "annotation" then #[]
    else if ["mi", "mn", "mo", "mtext"].contains tag then
      children.foldl (init := #[]) fun acc ch => match ch with
        | .text s => acc ++ ((s.toList.map plain).filter traced).toArray.map (·, c.texStyle)
        | _ => acc
    else
      (children.zipIdx.map fun (ch, i) => mathMLTrace (childStyle tag attrs c i) ch).flatten

/-- The trace of the layout: each traced character of a symbol, with its style. -/
partial def layoutTrace (b : Box) : Array (Char × MathStyle) :=
  let own := match b.kind, b.mathStyle with
    | .symbol t _, some st => (t.toList.filter traced).toArray.map (·, st)
    | _, _ => #[]
  own ++ (b.children.map layoutTrace).flatten

/-- A style as `D`, `T'`, … -/
def styleName (s : MathStyle) : String :=
  (#["D", "T", "S", "SS"].getD s.size "SS-") ++ if s.cramped then "'" else ""

/-- A trace, sorted, as text. -/
def showTrace (t : Array (Char × MathStyle)) : String :=
  " ".intercalate ((t.qsort fun a b => a.1 < b.1 || a.1 == b.1 && a.2.id < b.2.id).toList.map
    fun (c, s) => s!"{c}:{styleName s}")

/-- The two traces of a formula, as text: the layout's and the MathML's. -/
def traces (src : String) (display : Bool) : Option (String × String) := do
  let settings : Settings := { displayMode := display }
  let box ← (layout src settings).result.toOption
  let mml ← (mathML src settings).toOption
  let (nodes, _) := parseNodes mml.toList #[]
  let root : Computed := { display := false, depth := 0, compact := false }
  let mt := (nodes.map (mathMLTrace root ·)).flatten
  return (showTrace (layoutTrace box), showTrace mt)

/-- The formulas: every style transition of the layout. -/
def formulas : Array String := #[
  "a^{b^{c}}_{d_{e}}", "a_{b^{c}}", "\\frac{a}{b}", "\\frac{\\frac{a}{b}}{\\frac{c}{d}}",
  "x^{\\frac{a}{b}}", "\\frac{a^{b}}{c_{d}}", "\\sqrt{a}", "\\sqrt[b]{a^{c}}", "x^{\\sqrt[b]{a}}",
  "\\sum_{a}^{b} c", "\\sum\\limits_{a}^{b} c", "\\int\\nolimits_{a}^{b} c", "\\lim_{a} b",
  "\\operatorname*{f}_{a}^{b}", "\\operatorname{g}_{a}^{b}", "\\mathop{x}\\limits_{a}^{b}",
  "x^{\\displaystyle a}", "\\scriptstyle a \\textstyle b \\scriptscriptstyle c \\displaystyle d",
  "x^{\\dfrac{a}{b}}", "\\tfrac{a}{b}", "\\dfrac{a}{b}", "\\binom{a}{b}", "\\cfrac{a}{b}",
  "\\mathchoice{a}{b}{c}{d}", "x^{\\mathchoice{a}{b}{c}{d}}", "x^{y^{\\mathchoice{a}{b}{c}{d}}}",
  "\\frac{\\mathchoice{a}{b}{c}{d}}{e}", "\\hat{a}", "\\widehat{a^{b}}", "\\overline{a^{b}}",
  "\\underline{a^{b}}", "\\overbrace{a}^{b}", "\\underbrace{a}_{b}", "\\xrightarrow[a]{b}",
  "\\begin{matrix} a & b \\\\ c & d \\end{matrix}", "x^{\\begin{matrix} a \\end{matrix}}",
  "\\begin{aligned} a &= b \\end{aligned}", "\\left( a^{b} \\right)", "{\\large a^{b}}",
  "x^{\\large a}", "\\text{a} x^{\\text{b}}", "\\phantom{a} b", "\\boxed{a^{b}}",
  "\\color{red} a^{b}", "\\mathbf{a}^{b}", "a_{b_{c_{d}}}", "a^{b^{c^{d^{e}}}}",
  "x_{\\sqrt[a]{b}}", "x^{y^{\\frac{a}{b}}}", "\\sum_{a}^{b}", "\\int_{a}^{b} c", "\\prod_{a} b",
  "x^{\\sum_{a} b}", "\\alpha^{\\beta_{\\gamma}}", "\\mathbb{R}^{n}", "\\mathcal{A}_{b}",
  "\\mathfrak{g}^{a}", "a \\le b^{c \\in d}", "\\text{a $\\frac{b}{c}$}", "x^{\\text{a $b^{c}$}}",
  "\\varinjlim_{a}", "\\overgroup{a}^{b}", "\\overbrace{a^{b}}^{c}",
  "\\underbrace{a}_{\\frac{b}{c}}",
  "\\xrightleftharpoons[a]{b}", "\\begin{array}{c} \\displaystyle a \\end{array}",
  "\\begin{matrix} \\frac{a}{b} \\end{matrix}"]

/-- `true` if an `mstyle` holds, as its only content (through `mrow`s with one child), another
`mstyle`: the outer one is redundant or cancelled. -/
partial def nestedMstyle : XNode → Bool
  | .text _ => false
  | .elem tag _ children =>
    let rec only : XNode → Bool
      | .elem "mstyle" .. => true
      | .elem "mrow" _ #[c] => only c
      | _ => false
    (tag == "mstyle" && children.size == 1 && only children[0]!) || children.any nestedMstyle

/-- The checks: the two traces of each formula agree, inline and in display mode. -/
def checks : Array (String × Bool) := Id.run do
  let mut out := #[]
  for src in formulas do
    for display in [false, true] do
      let mode := if display then "display" else "inline"
      match traces src display with
      | some (l, m) =>
        out := out.push (s!"mathml style ({mode}) {src}: layout [{l}] mathml [{m}]", l == m)
      | none => out := out.push (s!"mathml style ({mode}) {src}: not laid out or written", false)
      let mml := ((mathML src { displayMode := display }).toOption.getD "")
      let (nodes, _) := parseNodes mml.toList #[]
      out := out.push (s!"mathml style ({mode}) {src}: no mstyle holds only another",
        !nodes.any nestedMstyle)
  return out

end MathMLStyleChecks
