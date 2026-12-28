/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeXTest.MathBoxChecks

/-!
# Checks of colors in formulas

A color puts ink of another color in the same places. The checks look at the two layouts of
formulas:

* In the TeX-rule layout, `\color{red}` before a formula changes no node of the box list, and
  every character and rule is red. The formulas are those of `corpus/math-box/formulas.tsv`.
* `\textcolor{red}{…}` around a part of a formula (`parts`) changes no node of the box list either.
  The red items are those of the part, in the TeX-rule layout and in the KaTeX-compatible
  layout.

## Main definitions

* `MathColorChecks.run`: runs the checks and gives a line for each that does not hold.
-/

namespace MathColorChecks

open LeAnTeX LeAnTeX.TeXMath

/-- A node without its colors. -/
partial def plain : TeXMath.Node → TeXMath.Node
  | .char f c w h d _ => .char f c w h d
  | .glyph f c g w h d _ => .glyph f c g w h d
  | .rule w h d _ => .rule w h d
  | .box v w h d s g l => .box v w h d s g (l.map plain)
  | n => n

/-- The colors of the characters and rules of a list, in its order. -/
partial def colors (l : Array TeXMath.Node) : Array (Option String) :=
  l.flatMap fun
    | .char _ _ _ _ _ c | .glyph _ _ _ _ _ _ c | .rule _ _ _ c => #[c]
    | .box _ _ _ _ _ _ l => colors l
    | _ => #[]

/-- All nodes of a list as text, with the nodes in the boxes. -/
partial def nodeText (fs : Families) (l : Array TeXMath.Node) : String :=
  ";".intercalate (l.toList.map fun n =>
    MathBoxChecks.ourText fs n ++ (if n.isBox then s!"[{nodeText fs n.list}]" else ""))

/-- `true` if two lists are the same without the colors. -/
def sameBoxes (fs : Families) (a b : Array TeXMath.Node) : Bool :=
  nodeText fs (a.map plain) == nodeText fs (b.map plain)

/-- Formulas with a part in `⟨…⟩`, and the characters of the part that both layouts draw. A rule is
`-`. -/
def parts : List (String × String) := [
  ("⟨x⟩", "x"), ("⟨x⟩^2", "x"), ("⟨x⟩_1^2", "x"), ("⟨x^2⟩", "x2"), ("x^{⟨2⟩}", "2"),
  ("x_{⟨i⟩j}", "i"), ("⟨x^{2_i}⟩_k", "x2i"), ("a⟨+⟩b", "+"), ("a⟨{}+b⟩", "+b"),
  ("\\frac{⟨a⟩}{b}", "a"), ("⟨\\frac{a}{b}⟩", "a-b"), ("\\frac{⟨a⟩+c}{\\frac{1}{⟨2⟩}}", "a2"),
  ("⟨\\sum⟩_{i}^{n} k", "∑"), ("⟨\\sum_{i}^{n}⟩ k", "n∑i"), ("⟨\\int⟩_a^b", "∫"),
  ("\\sum_{⟨i⟩}^{n}", "i"), ("⟨\\lim⟩_{n}", "lim"), ("\\hat{⟨x⟩}", "x"), ("\\hat{⟨x⟩}^2", "x"),
  ("⟨\\hat{x}⟩", "^x"), ("⟨\\hat{x}⟩^2", "^x"), ("\\overline{⟨x⟩}", "x"), ("⟨\\overline{x}⟩", "-x"),
  ("⟨\\underline{x}⟩y", "x-"), ("\\mathrm{a⟨b⟩}", "b"), ("⟨\\mathrm{ab}⟩c", "ab"),
  ("⟨\\text{ab}⟩c", "ab"), ("⟨a⟩\\color{blue}b", "a"), ("⟨a\\textcolor{blue}{b}c⟩", "ac"),
  ("\\begin{matrix}⟨a⟩&b\\\\c&⟨d⟩\\end{matrix}", "ad"), ("⟨\\mathbf{v}\\cdot w⟩", "v⋅w"),
  ("\\mathop{⟨x⟩}\\limits_y", "x"), ("⟨\\binom{n}{k}⟩", "(nk)"), ("⟨(a⟩)", "(a"),
  ("\\left(⟨a⟩\\right)", "a"), ("⟨\\bigl(⟩a", "(")]

/-- A character without its style: the letter of a letter of a math alphabet, and one name for the
characters that the two layouts draw for the same symbol. -/
def base (c : Char) : String :=
  let n := c.toNat
  if 0x1D44E ≤ n && n ≤ 0x1D467 then (Char.ofNat (n - 0x1D44E + 97)).toString
  else if c == 'ˆ' || c == '\u0302' then "^"
  else if c == '·' || c == '∙' then "⋅"
  else c.toString

/-- The red items as text (a glyph as its `base`, a rule as `-`), sorted. -/
def redItems (l : Array LeAnTeX.Item) : List Char :=
  let s := String.join (l.toList.filterMap fun
    | .glyph _ c _ _ _ _ _ (some "red") _ => some (base c)
    | .rule _ _ _ _ (some "red") _ => some "-"
    | _ => none)
  s.toList.mergeSort (· ≤ ·)

/-- Runs the checks. Without the metric files of TeX, those of the TeX-rule layout are left out. -/
def run : IO (Array String) := do
  let mut fails := #[]
  let plainOf := fun (s : String) => (s.replace "⟨" "").replace "⟩" ""
  let redOf := fun (s : String) => (s.replace "⟨" "\\textcolor{red}{").replace "⟩" "}"
  let sorted := fun (s : String) => s.toList.mergeSort (· ≤ ·)
  for (s, want) in parts do
    match (LeAnTeX.layout (redOf s)).result with
    | .error _ => fails := fails.push s!"colors, KaTeX-compatible layout: {redOf s}: an error"
    | .ok b =>
      let got := redItems (DisplayList.ofBox b {}).items
      if got != sorted want then
        fails := fails.push s!"colors, KaTeX-compatible layout: {redOf s}: red are \
          '{String.ofList got}', not '{want}'"
  let .ok m ← MathBoxChecks.fontSet
    | do
      IO.println "  colors in formulas: the TeX-rule layout is not checked (no metric files)"
      return fails
  let .ok fs := m.families 655360 | return fails.push "colors: no families at 10 points"
  let layout := fun (s : String) (display : Bool) => MathBoxChecks.texLayout m fs 10 s display
  for (s, want) in parts do
    match layout (plainOf s) true, layout (redOf s) true with
    | .ok a, .ok b =>
      if !sameBoxes fs a b then fails := fails.push s!"colors: {redOf s} changes a box"
      let got := redItems (itemsOf fs 400 false b {} 0 0 0 0 0)
      if got != sorted want then
        fails := fails.push s!"colors, TeX-rule layout: {redOf s}: red are \
          '{String.ofList got}', not '{want}'"
    | _, .error e | .error e, _ => fails := fails.push s!"colors: {redOf s}: {e}"
  let mut whole := 0
  for line in (← IO.FS.readFile "corpus/math-box/formulas.tsv").splitOn "\n" do
    let some src := (line.splitOn "\t")[1]? | continue
    if (src.splitOn "color").length > 1 then continue
    let .ok a := layout src true | continue
    match layout ("\\color{red}" ++ src) true with
    | .error e => fails := fails.push s!"colors: \\color\{red}{src}: {e}"
    | .ok b =>
      whole := whole + 1
      if !sameBoxes fs a b then fails := fails.push s!"colors: \\color\{red}{src} changes a box"
      if (colors b).any (· != some "red") then
        fails := fails.push s!"colors: \\color\{red}{src} leaves ink without the color"
  if whole < 1000 then fails := fails.push s!"colors: only {whole} formulas of the corpus"
  IO.println s!"  colors in formulas: {parts.length} parts in two layouts, {whole} whole formulas; \
    {fails.size} faults"
  return fails

end MathColorChecks
