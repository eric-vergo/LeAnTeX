/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.Node

/-!
# Breaking a paragraph into lines

TeX's line breaker: the total-fit algorithm of Knuth and Plass, as TeX runs it, on a horizontal
list in scaled points. The input is the list of the paragraph (it ends with `\penalty10000` and
`\parfillskip`, as in TeX) and the parameters. The line breaker chooses the breaks with the
fewest total demerits by the rules of TeX. For each paragraph of the recorded corpus, it gives
the same breaks and the same demerits as LuaLaTeX. When two choices tie, it uses the order of
preference of TeX.

## What TeX does, and what this module does

* **Legal breakpoints.** These are:
  * glue after a non-discardable node (a glyph, a box, a rule, a discretionary, a font kern)
  * an explicit kern or italic correction that glue follows
  * a penalty below 10000
  * a discretionary
  * the end of the paragraph.
* **Badness** of a line comes from its shortfall and its stretch or shrink (TeX's `badness`,
  an approximation of 100 (t/s)³ in integers). A line with infinite stretch has badness 0.
* **Fitness classes**: very loose (badness above 99 when stretched), loose (above 12), decent,
  tight (above 12 when shrunk).
* **Demerits**: `(\linepenalty + b)²` (10⁸ when that sum reaches 10000), with these terms:
  * plus the square of a positive penalty
  * minus the square of a negative penalty above -10000
  * plus `\doublehyphendemerits` for two hyphenated lines in a row
  * plus `\finalhyphendemerits` when the second-last line ends hyphenated
  * plus `\adjdemerits` between lines whose fitness classes are not adjacent.
* **Passes.**
  * A first pass with `\pretolerance`. It does not break at the hyphenation points that the
    patterns found. It is skipped when `\pretolerance` is negative.
  * A second pass with `\tolerance`.
  * When `\emergencystretch` is positive, a third pass with that much more stretch on each
    line.

  On the last pass, if no break can make a line feasible, the line breaker accepts an overfull
  or underfull line, as TeX does.
* **Looseness**: from the feasible solutions, the one whose line count is nearest to the
  optimum plus `\looseness`.
* **Line lengths**: `\hsize`, `\hangindent` with `\hangafter`, and `\parshape`. `\leftskip`
  and `\rightskip` are on each line.
* **Discretionaries**: a break ends the line with the `pre` text and starts the next line with
  the `post` text. When `post` is empty, the discardable nodes after the discretionary are
  dropped, as after any break.

This module does not do these:

* `\lastlinefit` (TeX's ε-TeX extension, 0 in LaTeX)
* margin kerning and font expansion (pdfTeX's and LuaTeX's extensions, off in LaTeX)
* insertions, marks and adjust material (the work of a document layer)
* math nodes (a formula is an unbreakable box, see `HNode.math`).

## Main definitions

* `Params`: the parameters, with LaTeX's defaults.
* `breakParagraph`: the breaks, the demerits and the pass that found them. They are checked
  (`checkBreaks`) before they are returned.
* `legalBreak`: `true` if an index of a list is a legal breakpoint.

## Implementation notes

TeX keeps the active breakpoints in a list, with *delta nodes* between them that hold
differences of widths. Here each active breakpoint stores the totals (width, stretch of each
order, shrink) of the material before the place where its line starts. The totals of a line
are the difference of two prefix sums. These are the same integers, thus the badness is the
same. The active list is an array in the order of TeX. New breakpoints are inserted where TeX
inserts them, thus ties are resolved as in TeX.

The work has a limit:

* the input can have at most `Params.maxNodes` nodes
* the active list can have at most `Params.maxActive` breakpoints
* all passes together can take at most `Params.maxWork` steps. A step is a visit of an active
  breakpoint. An insertion or removal counts as the length of the list. With
  `Params.forcedOnly`, a step is a node.

If the work goes past any of these limits, `breakParagraph` returns an error that names the
limit. A pass stops at the step that goes past the budget. Outside these steps, a pass does a
constant amount of work for each node, the nodes of the discretionary texts included: the start of
the line after each break comes from one backward pass over the list (`keptTable`). Thus the
work of a paragraph is at most `maxWork` plus a constant times its number of nodes, for all
parameters. The number of steps of each result is at most `maxWork` (`breakParagraph_work` in
`LeAnTeX.Text.Proofs`). The constant for each node comes from the reading of the program. Without
the step budget, a paragraph with `\tolerance=10000` and a wide `\hsize` keeps thousands of
breakpoints active. Then its work grows with their product.

## References

* Donald E. Knuth and Michael F. Plass, "Breaking paragraphs into lines", *Software—Practice and
  Experience* 11 (1981), 1119–1184.
* Donald E. Knuth, *TeX: The Program* (`tex.web`), parts 38 and 39, and *The TeXbook*,
  chapter 14: the specification that this module follows. The module is written from the
  published description, and no program text is copied.
-/

namespace LeAnTeX.Text

/-- The parameters of the line breaker, with LaTeX's defaults at `\hsize` 345 pt. -/
structure Params where
  /-- `\hsize`. -/
  hsize : Int := 345 * 65536
  /-- `\pretolerance`. A negative value skips the first pass. -/
  pretolerance : Int := 100
  /-- `\tolerance`. -/
  tolerance : Int := 200
  /-- `\looseness`. -/
  looseness : Int := 0
  /-- `\linepenalty`. -/
  linePenalty : Int := 10
  /-- `\adjdemerits`. -/
  adjDemerits : Int := 10000
  /-- `\doublehyphendemerits`. -/
  doubleHyphenDemerits : Int := 10000
  /-- `\finalhyphendemerits`. -/
  finalHyphenDemerits : Int := 5000
  /-- `\emergencystretch`. -/
  emergencyStretch : Int := 0
  /-- `\leftskip`. -/
  leftSkip : Glue := {}
  /-- `\rightskip`. -/
  rightSkip : Glue := {}
  /-- `\hangindent`. -/
  hangIndent : Int := 0
  /-- `\hangafter`. -/
  hangAfter : Int := 1
  /-- `\parshape`: an indentation and a length for each line, with the last pair repeated.
  Empty for no `\parshape`. -/
  parShape : Array (Int × Int) := #[]
  /-- `\prevgraf` before the paragraph (lines of an earlier part of it). -/
  prevGraf : Nat := 0
  /-- Break only at the forced breaks: each penalty of -10000 or less that is a legal
  breakpoint, and the end. The lines are not compared with `hsize`: a line that is too long is
  not broken. A label at its natural width is set so (`LeAnTeX.typesetLabel`): its lines end
  only where its text ends them. TeX has no such parameter. -/
  forcedOnly : Bool := false
  /-- The maximum number of nodes that the line breaker accepts. -/
  maxNodes : Nat := 1000000
  /-- The maximum number of active breakpoints at any time. -/
  maxActive : Nat := 20000
  /-- The maximum number of steps that all passes together can take. A step is a visit of an
  active breakpoint at a legal breakpoint. The insertion or removal of an active breakpoint
  counts as many steps as the length of the active list. -/
  maxWork : Nat := 20000000
  deriving Inhabited, Repr

/-- The reason that a paragraph cannot be broken. -/
inductive BreakError where
  /-- More nodes than `Params.maxNodes`. -/
  | tooManyNodes (n : Nat)
  /-- More active breakpoints than `Params.maxActive`. -/
  | tooManyActive
  /-- More steps than `Params.maxWork`. -/
  | tooMuchWork (limit : Nat)
  /-- The text of a discretionary holds a node other than a glyph, kern, box or rule. -/
  | improperDiscretionary (index : Nat)
  /-- A glue order above 3, or a `\parshape` entry with a negative length. -/
  | badParameter (what : String)
  deriving BEq, Inhabited, Repr

/-- The message of a `BreakError`. -/
def BreakError.message : BreakError → String
  | .tooManyNodes n => s!"paragraph too long: {n} nodes"
  | .tooManyActive => "too many active breakpoints"
  | .tooMuchWork n => s!"paragraph too costly to break: more than {n} steps"
  | .improperDiscretionary i => s!"improper discretionary list at node {i}"
  | .badParameter w => s!"bad parameter: {w}"

/-- How a line ends. -/
structure Break where
  /-- The node that the line breaks at, or the size of the list for the end of the
  paragraph. -/
  pos : Nat
  /-- The fitness class of the line: 0 very loose, 1 loose, 2 decent, 3 tight. -/
  fitness : Nat
  /-- `true` if the break is at a discretionary (or the end of the paragraph). -/
  hyphenated : Bool
  deriving BEq, Inhabited, Repr

/-- The breaks that TeX chooses. -/
structure Breaks where
  /-- The breaks, one for each line, in order. The last break is at the end of the
  paragraph. -/
  breaks : Array Break
  /-- The total demerits of the chosen breaks. -/
  demerits : Int
  /-- The pass that found the breaks: 1, 2, or 3 (with `\emergencystretch`). -/
  pass : Nat
  /-- Notes for the user: glue with infinite shrink made finite, as TeX does. -/
  warnings : Array String
  /-- The steps that all passes took (see `Params.maxWork`). -/
  work : Nat := 0
  deriving Inhabited

/-- TeX's `inf_bad`. -/
def infBad : Int := 10000

/-- TeX's `awful_bad`. -/
def awfulBad : Int := 0x3FFFFFFF

/-- TeX's badness of a line with shortfall or excess `t` against stretch or shrink `s`. It is
about `100 (t/s)³`, at most 10000, in the integer approximation of TeX. -/
def badness (t s : Int) : Int :=
  if t == 0 then 0
  else if s ≤ 0 then infBad
  else
    let r := if t ≤ 7230584 then (t * 297) / s
      else if s ≥ 1663497 then t / (s / 297) else t
    if r > 1290 then infBad else (r * r * r + 0x20000) / 0x40000

/-- The totals of a stretch of material: width, stretch of each order, finite shrink. -/
structure Totals where
  /-- The natural width. -/
  w : Int := 0
  /-- Finite stretch. -/
  s0 : Int := 0
  /-- `fil` stretch. -/
  s1 : Int := 0
  /-- `fill` stretch. -/
  s2 : Int := 0
  /-- `filll` stretch. -/
  s3 : Int := 0
  /-- Shrink. -/
  sh : Int := 0
  deriving BEq, Inhabited, Repr

instance : Add Totals :=
  ⟨fun a b => ⟨a.w + b.w, a.s0 + b.s0, a.s1 + b.s1, a.s2 + b.s2, a.s3 + b.s3, a.sh + b.sh⟩⟩
instance : Sub Totals :=
  ⟨fun a b => ⟨a.w - b.w, a.s0 - b.s0, a.s1 - b.s1, a.s2 - b.s2, a.s3 - b.s3, a.sh - b.sh⟩⟩

/-- The totals of one glue. -/
def Totals.ofGlue (g : Glue) : Totals :=
  let s := g.stretch
  { w := g.width, sh := g.shrink
    s0 := if g.stretchOrder == 0 then s else 0, s1 := if g.stretchOrder == 1 then s else 0
    s2 := if g.stretchOrder == 2 then s else 0, s3 := if g.stretchOrder == 3 then s else 0 }

/-- The totals of one node outside the text of a discretionary (only widths, but stretch and
shrink for glue). -/
def Totals.ofNode : HNode → Totals
  | .glue g _ => Totals.ofGlue g
  | n => { w := n.width }

/-- The glue with its shrink made finite, if its shrink is infinite (TeX's `finite_shrink`). -/
def Glue.finiteShrink (g : Glue) : Glue :=
  if g.shrinkOrder != 0 && g.shrink != 0 then { g with shrinkOrder := 0 } else g

/-- `true` if node `i` of `items` is a legal breakpoint by the rules of TeX. `prevBreakable`
tells if the node before it is a node that a glue can follow with a break. The hyphenation
points of the patterns are legal only when `hyphenate` is `true`. The end of the list
(`i = items.size`) is legal. -/
def legalAt (items : Array HNode) (i : Nat) (prevBreakable hyphenate : Bool) : Bool :=
  match items[i]? with
  | none => i == items.size
  | some (.glue ..) => prevBreakable
  | some (.kern _ k) => (k == .explicit || k == .italic) &&
      match items[i + 1]? with | some (.glue ..) => true | _ => false
  | some (.penalty p) => p < 10000
  | some (.disc _ _ _ _ k) => hyphenate || k != .syllable
  | _ => false

/-- `true` if glue after this node is a legal breakpoint: after a glyph, box, rule, formula,
discretionary or font kern. -/
def precedesBreak : HNode → Bool
  | .glyph .. | .box .. | .rule .. | .math .. | .disc .. => true
  | .kern _ k => !(k == .explicit || k == .italic)
  | _ => false

/-- `true` if node `i` of `items` is a legal breakpoint in the second pass (all hyphenation
points are permitted). -/
def legalBreak (items : Array HNode) (i : Nat) : Bool :=
  legalAt items i (i > 0 && (items[i - 1]?.map precedesBreak).getD false) true

/-- The first index at or after `j` that holds a node that is not dropped at the start of a
line. If there is no such index, the result is the size of the list, or `j` past the end. -/
def firstKept (items : Array HNode) (j : Nat) : Nat :=
  if h : j < items.size then
    if items[j].discardable then firstKept items (j + 1) else j
  else j
termination_by items.size - j

/-- The loop of `keptTable`, from node `k` back to the first node. `next` is the first kept
index at or after `k`, and `acc` holds the first kept indices from the end back to `k`. -/
def keptGo (items : Array HNode) : (k next : Nat) → Array Nat → Array Nat
  | 0, _, acc => acc
  | k + 1, next, acc =>
    let next := if (items[k]?.map HNode.discardable).getD false then next else k
    keptGo items k next (acc.push next)

/-- `firstKept items j` for each `j` up to the size of the list, from one backward pass: the
time is linear in the list (`keptTable_getElem?` in `LeAnTeX.Text.Proofs`). -/
def keptTable (items : Array HNode) : Array Nat :=
  (keptGo items items.size items.size #[items.size]).reverse

namespace LineBreak

/-- An active breakpoint. It has the line number of the line that starts after it, its fitness
class and kind, its total demerits and its passive record. It also has the totals of the
material before the start of its line. -/
structure Active where
  /-- The number of the line that starts here. -/
  line : Nat
  /-- The fitness class of the line that ends here. -/
  fitness : Nat
  /-- `true` if this is a discretionary break. -/
  hyphenated : Bool
  /-- The total demerits of the best path to here. -/
  total : Int
  /-- The passive record of the break, or `none` for the start of the paragraph. -/
  passive : Option Nat
  /-- The totals before the start of the line. -/
  start : Totals
  deriving Inhabited

/-- A break that an active breakpoint goes through: its node and the break before it. -/
structure Passive where
  /-- The node. -/
  pos : Nat
  /-- The fitness class of the line. -/
  fitness : Nat
  /-- `true` if it is a discretionary break. -/
  hyphenated : Bool
  /-- The break before, or `none` for the start of the paragraph. -/
  prev : Option Nat
  deriving Inhabited

/-- The state of a pass. -/
structure State where
  /-- The active breakpoints, in TeX's order. -/
  act : Array Active
  /-- All recorded breaks. -/
  passive : Array Passive := #[]
  /-- For each fitness class, the fewest demerits of a feasible break at the current node. -/
  minimal : Array Int := #[awfulBad, awfulBad, awfulBad, awfulBad]
  /-- For each fitness class, the passive record of the break before that break. -/
  bestPlace : Array (Option Nat) := #[none, none, none, none]
  /-- For each fitness class, the line number of the line that ends there. -/
  bestPlLine : Array Nat := #[0, 0, 0, 0]
  /-- The least of `minimal`. -/
  minimum : Int := awfulBad
  /-- `true` if the active list became larger than its cap. -/
  overflow : Bool := false
  /-- The steps taken so far (see `Params.maxWork`). -/
  work : Nat := 0
  deriving Inhabited

/-- The data of a pass other than its state. -/
structure Pass where
  /-- The parameters. -/
  p : Params
  /-- `\leftskip` and `\rightskip`, with the emergency stretch on the third pass. -/
  background : Totals
  /-- The badness above which a line is infeasible. -/
  threshold : Int
  /-- `true` if this is the last pass. -/
  final : Bool
  /-- The last line whose length is special (hanging indentation or `\parshape`). -/
  lastSpecial : Nat
  /-- The last line whose length has an effect on which breaks are equivalent (TeX's
  `easy_line`). -/
  easyLine : Nat
  /-- The length of the lines after `lastSpecial`. -/
  secondWidth : Int
  /-- The length of the lines up to `lastSpecial` without `\parshape`. -/
  firstWidth : Int

/-- The length of line `l` (TeX's line width computation). -/
def Pass.lineWidth (ps : Pass) (l : Nat) : Int :=
  if l > ps.lastSpecial then ps.secondWidth
  else if ps.p.parShape.isEmpty then ps.firstWidth
  else ((ps.p.parShape[l - 1]?).map (·.2)).getD ps.secondWidth

/-- The demerits of a line of badness `b` that ends at a break of penalty `pi`. This is TeX's
formula without the two hyphen terms and the fitness term. -/
def lineDemerits (linePenalty b pi : Int) : Int :=
  let d := linePenalty + b
  let d := if d.natAbs ≥ 10000 then 100000000 else d * d
  if pi > 0 then d + pi * pi else if pi > -10000 && pi != 0 then d - pi * pi else d

/-- The badness and fitness class of a line with these totals against length `width` (TeX's
calculation). The badness is `inf_bad + 1` for a line that cannot shrink enough. -/
def fit (t : Totals) (width : Int) : Int × Nat :=
  let shortfall := width - t.w
  if shortfall > 0 then
    if t.s1 != 0 || t.s2 != 0 || t.s3 != 0 then (0, 2)
    else if shortfall > 7230584 && t.s0 < 1663497 then (infBad, 0)
    else
      let b := badness shortfall t.s0
      (b, if b > 12 then (if b > 99 then 0 else 1) else 2)
  else
    let b := if -shortfall > t.sh then infBad + 1 else badness (-shortfall) t.sh
    (b, if b > 12 then 3 else 2)

/-- Inserts the new active breakpoints for the best feasible breaks found at node `pos` before
position `j` of the active list. Returns the state and the position after the new
breakpoints. -/
def createActive (ps : Pass) (s : State) (j pos : Nat) (hyph : Bool) (start : Totals) :
    State × Nat := Id.run do
  let mut s := s
  let mut j := j
  let adj := ps.p.adjDemerits.natAbs
  s := { s with minimum := if (adj : Int) ≥ awfulBad - s.minimum then awfulBad - 1
    else s.minimum + adj }
  for fc in [0:4] do
    let m := s.minimal[fc]?.getD awfulBad
    if m ≤ s.minimum then
      if s.act.size ≥ ps.p.maxActive then
        s := { s with overflow := true }
      else
        let q := s.passive.size
        let pv : Passive :=
          { pos, fitness := fc, hyphenated := hyph, prev := s.bestPlace[fc]?.getD none }
        s := { s with passive := s.passive.push pv }
        let a : Active :=
          { line := s.bestPlLine[fc]?.getD 0 + 1, fitness := fc, hyphenated := hyph,
            total := m, passive := some q, start }
        s := { s with act := s.act.insertIdxIfInBounds j a, work := s.work + s.act.size }
        j := j + 1
    s := { s with minimal := s.minimal.setIfInBounds fc awfulBad }
  return ({ s with minimum := awfulBad }, j)

/-- TeX's `try_break` at node `pos` with penalty `pi`. `cur` holds the totals of the material up
to the break (with the `pre` text of a discretionary). `start` holds the totals before the
start of a line after the break. -/
def tryBreak (ps : Pass) (s : State) (pi : Int) (hyph : Bool) (pos : Nat) (atEnd : Bool)
    (cur start : Totals) : State := Id.run do
  if pi.natAbs ≥ 10000 && pi > 0 then return s
  let pi := if pi ≤ -10000 then -10000 else pi
  let mut s := s
  let mut j := 0
  let mut oldL := 0
  let mut lineWidth : Int := 0
  let fuel := 8 * (s.act.size + 2)
  for _ in [0:fuel] do
    s := { s with work := s.work + 1 }
    -- `runPass` gives the error
    if s.work > ps.p.maxWork then break
    let atLast := j ≥ s.act.size
    let l := (s.act[j]?.map (·.line)).getD 0
    if atLast || l > oldL then
      if s.minimum < awfulBad && (oldL != ps.easyLine || atLast) then
        let (s', j') := createActive ps s j pos hyph start
        s := s'; j := j'
      if j ≥ s.act.size then break
      if l > ps.easyLine then
        lineWidth := ps.secondWidth; oldL := 0x3FFFFFFE
      else
        oldL := l; lineWidth := ps.lineWidth l
    let some r := s.act[j]? | break
    let t := cur - r.start + ps.background
    let (b, fc) := fit t lineWidth
    let mut artificial := false
    let mut stays := true
    let mut consider := true
    if b > infBad || pi == -10000 then
      if ps.final && s.minimum == awfulBad && s.act.size == 1 && j == 0 then
        artificial := true
      else if b > ps.threshold then consider := false
      stays := false
    else if b > ps.threshold then consider := false
    if consider then
      let d := if artificial then 0 else
        let d := lineDemerits ps.p.linePenalty b pi
        let d := if hyph && r.hyphenated then
          d + (if atEnd then ps.p.finalHyphenDemerits else ps.p.doubleHyphenDemerits) else d
        if (fc : Int) - r.fitness > 1 || (r.fitness : Int) - fc > 1 then
          d + ps.p.adjDemerits else d
      let d := d + r.total
      if d ≤ s.minimal[fc]?.getD awfulBad then
        s := { s with
          minimal := s.minimal.setIfInBounds fc d
          bestPlace := s.bestPlace.setIfInBounds fc r.passive
          bestPlLine := s.bestPlLine.setIfInBounds fc l
          minimum := min s.minimum d }
    if stays then j := j + 1
    else s := { s with act := s.act.eraseIdxIfInBounds j, work := s.work + s.act.size }
  return s

/-- The result of one pass: the steps taken up to now (from `work`, the steps of the earlier
passes). If the pass got to the end of the paragraph with breakpoints left, the result also has
the active list after the final break. `prefixes` holds the totals before each node, and `kept`
is `keptTable items`. -/
def runPass (ps : Pass) (items : Array HNode) (prefixes : Array Totals) (kept : Array Nat)
    (hyphenate : Bool)
    (work : Nat := 0) : Except BreakError (Nat × Option State) := Id.run do
  let n := items.size
  let pre := fun (i : Nat) => prefixes[i]?.getD default
  let lineStart := fun (i : Nat) => pre (kept[i]?.getD n)
  let initial : Active :=
    { line := ps.p.prevGraf + 1, fitness := 2, hyphenated := false, total := 0,
      passive := none, start := {} }
  let mut s : State := { act := #[initial], work }
  let mut prevBreakable := false
  for i in [0:n] do
    if s.act.isEmpty then break
    let node := items[i]?.getD default
    if legalAt items i prevBreakable hyphenate then
      match node with
      | .disc pen pr po _ _ =>
        let cur := pre i + { w := listWidth pr }
        let start := if po.isEmpty then lineStart (i + 1)
          else pre (i + 1) - { w := listWidth po }
        s := tryBreak ps s pen true i false cur start
      | _ =>
        let pen := match node with | .penalty p => p | _ => 0
        s := tryBreak ps s pen false i false (pre i) (lineStart i)
      if s.overflow then return .error .tooManyActive
      if s.work > ps.p.maxWork then return .error (.tooMuchWork ps.p.maxWork)
    prevBreakable := precedesBreak node
  if s.act.isEmpty then return .ok (s.work, none)
  s := tryBreak ps s (-10000) true n true (pre n) (pre n)
  if s.overflow then return .error .tooManyActive
  if s.work > ps.p.maxWork then return .error (.tooMuchWork ps.p.maxWork)
  return .ok (s.work, if s.act.isEmpty then none else some s)

/-- The breaks of an active breakpoint, from the start of the paragraph. -/
def chain (s : State) (a : Active) : Array Break := Id.run do
  let mut out := #[]
  let mut q := a.passive
  for _ in [0:s.passive.size + 1] do
    match q with
    | none => break
    | some k =>
      let some pv := s.passive[k]? | break
      out := out.push { pos := pv.pos, fitness := pv.fitness, hyphenated := pv.hyphenated }
      q := pv.prev
  return out.reverse

/-- The chosen breakpoint and if the requested looseness was met. The chosen breakpoint has the
fewest demerits (the first of equals). Then it is the one whose line count best meets
`\looseness`. -/
def best (looseness : Int) (act : Array Active) : Active × Bool := Id.run do
  let mut bestA := act[0]?.getD default
  let mut fewest := awfulBad
  for a in act do
    if a.total < fewest then fewest := a.total; bestA := a
  if looseness == 0 then return (bestA, true)
  let bestLine : Int := bestA.line
  let mut actual : Int := 0
  for a in act do
    let diff := (a.line : Int) - bestLine
    if (diff < actual && looseness ≤ diff) || (diff > actual && looseness ≥ diff) then
      bestA := a; actual := diff; fewest := a.total
    else if diff == actual && a.total < fewest then
      bestA := a; fewest := a.total
  return (bestA, actual == looseness)

end LineBreak

/-- `true` if a list of numbers is strictly increasing. -/
def increasing : List Nat → Bool
  | a :: b :: t => a < b && increasing (b :: t)
  | _ => true

/-- The checks that `breakParagraph` does on its result before it returns it. Each break is a
legal breakpoint of `items` or the end. The breaks increase. The last break is at the end. -/
def checkBreaks (items : Array HNode) (r : Breaks) : Except BreakError Breaks :=
  if r.breaks.all (fun b => b.pos == items.size || legalBreak items b.pos) &&
      increasing (r.breaks.toList.map (·.pos)) && (r.breaks.back?.map (·.pos)) == some items.size
  then .ok r
  else .error (.badParameter "internal: the breaks found are not a breaking of the list")

open LineBreak in
/-- The line breaker before its result is checked (`breakParagraph`). -/
def breakParagraphCore (items : Array HNode) (p : Params := {}) : Except BreakError Breaks := do
  if items.size > p.maxNodes then throw (.tooManyNodes items.size)
  let mut warnings := #[]
  let mut nodes := #[]
  for h : i in [0:items.size] do
    let n := items[i]
    match n with
    | .disc _ pr po rp _ =>
      if !(pr.all (·.allowedInDisc) && po.all (·.allowedInDisc) && rp.all (·.allowedInDisc))
      then throw (.improperDiscretionary i)
      nodes := nodes.push n
    | .glue g st =>
      if g.stretchOrder > 3 || g.shrinkOrder > 3 then throw (.badParameter "glue order")
      if g.finiteShrink != g then
        warnings := warnings.push s!"infinite glue shrinkage found in a paragraph (node {i})"
      nodes := nodes.push (.glue g.finiteShrink st)
    | _ => nodes := nodes.push n
  if p.parShape.any (·.2 < 0) then throw (.badParameter "parshape")
  if p.forcedOnly then
    let mut breaks : Array Break := #[]
    for h : i in [0:items.size] do
      if let .penalty k := items[i] then
        if k ≤ -10000 && legalBreak items i then
          breaks := breaks.push { pos := i, fitness := 2, hyphenated := false }
    breaks := breaks.push { pos := items.size, fitness := 2, hyphenated := true }
    return { breaks, demerits := 0, pass := 1, warnings, work := items.size }
  let mut prefixes : Array Totals := Array.mkEmpty (nodes.size + 1)
  let mut acc : Totals := {}
  prefixes := prefixes.push acc
  for n in nodes do
    acc := acc + Totals.ofNode n
    prefixes := prefixes.push acc
  let kept := keptTable nodes
  let bg := Totals.ofGlue p.leftSkip.finiteShrink + Totals.ofGlue p.rightSkip.finiteShrink
  let (lastSpecial, firstWidth, secondWidth) :=
    if !p.parShape.isEmpty then
      (p.parShape.size - 1, p.hsize, ((p.parShape.back?.map (·.2)).getD p.hsize))
    else if p.hangIndent == 0 then (0, p.hsize, p.hsize)
    else if p.hangAfter < 0 then (p.hangAfter.natAbs, p.hsize - p.hangIndent.natAbs, p.hsize)
    else (p.hangAfter.natAbs, p.hsize, p.hsize - p.hangIndent.natAbs)
  let easyLine := if p.looseness == 0 then lastSpecial else 0x3FFFFFFF
  let mk := fun (bgr : Totals) (th : Int) (final : Bool) => (
    { p, background := bgr, threshold := min th infBad, final, lastSpecial, easyLine,
      secondWidth, firstWidth } : Pass)
  -- the passes TeX would run, in order: (pass number, pass, hyphenation points allowed)
  let second := mk bg p.tolerance (p.emergencyStretch ≤ 0)
  let third := mk (bg + { s0 := p.emergencyStretch }) p.tolerance true
  let passes := (if p.pretolerance ≥ 0 then #[(1, mk bg p.pretolerance false, false)] else #[])
    ++ #[(2, second, true)] ++ (if p.emergencyStretch > 0 then #[(3, third, true)] else #[])
  let mut result : Option Breaks := none
  let mut work := 0
  for (num, ps, hyphenate) in passes do
    let (w, r) ← runPass ps nodes prefixes kept hyphenate work
    work := w
    match r with
    | none => pure ()
    | some s =>
      let (a, met) := best p.looseness s.act
      if met || ps.final then
        result := some { breaks := chain s a, demerits := a.total, pass := num, warnings, work }
        break
  match result with
  | some r => return r
  | none => throw (.badParameter "internal: no pass reached the end")

/-- Breaks a paragraph into lines as TeX does (see the module docstring). `items` is the
horizontal list of the paragraph. Usually it ends with `\penalty10000` and `\parfillskip`. The
breaks of the result are legal breakpoints of `items` (`legalBreak`) or the end, in increasing
order. The last break is at the end (`checkBreaks`, proved in `LeAnTeX.Text.Proofs`). The
steps of the result are at most `p.maxWork`. The result is an error for an input past the caps or
for a malformed discretionary. -/
def breakParagraph (items : Array HNode) (p : Params := {}) : Except BreakError Breaks :=
  (breakParagraphCore items p).bind fun r =>
    if r.work > p.maxWork then .error (.tooMuchWork p.maxWork) else checkBreaks items r

end LeAnTeX.Text
