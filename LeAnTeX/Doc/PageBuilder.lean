/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Doc.VList

/-!
# The page builder

TeX's page builder (`tex.web` part 45). This code follows the published description of the
algorithm, *TeX: The Program* §980–§1028. The page builder works in this sequence:

1. Items move from the contributions to the current page, one at a time.
2. At every legal breakpoint, the cost of a break is computed. The cost comes from the
   badness of the page, the penalty and the penalties of the insertions. The best break so far
   is kept.
3. The page can be full (the cost is infinite), or a penalty can force a break. Then the page
   is cut at the best break and handed to the output. The material after the break goes back
   to the contributions.

* **Breakpoints**: glue after an item that is not discardable, a kern followed by glue, and a
  penalty below 10000. At the top of a page, glue, kerns and penalties are discarded. Before
  the first box, TeX's `\topskip` glue is inserted (its width minus the height of the box, at
  least 0).
* **Cost**: the badness when the page stretches (or shrinks) to `\vsize`. These rules also
  apply:
  * A penalty of -10000 or less forces the break with that cost.
  * A badness of 10000 or more (but finite) costs 100000 (TeX's `deplorable`).
  * If a page must shrink more than its shrink, the cost is TeX's `awful_bad`, and the page is
    cut at the best break found.
* **Depth**: if the depth of a box is more than `\maxdepth`, the excess is moved into the
  height of the page.
* **Insertions** (`VNode.ins`): the first insertion of a class on a page takes its `\skip`
  from the goal. Each insertion takes its height (scaled by `\count`) when it fits under the
  goal and under `\dimen`. If not, the insertion is split (TeX's `vert_break` at the height
  that is left), and the rest goes to the next page. Later insertions of that class then wait
  for the next page.
* **Labels** (`VNode.label`) and marks are kept on the page where they fall.
* **Floats** (`VNode.float`) are placed as LaTeX's output routine places them (its
  `\@specialoutput`, `\@addtocurcol`, `\@startcolumn`, `\@tryfcolumn` and `\@doclearpage`; see
  `Builder.output`). As in LaTeX, a float is a forced break with a special penalty. The output
  routine takes the page so far, finds the place of the float, and gives the page back.
* **The end**: the builder clears the last page as `\end{document}` does. It stops only when it
  holds nothing more (`Builder.holds`). Then it compares the pages with the list (`missing`). If a
  box, a part of an insertion or a float is not on them, the result is an error that names it.

Every length is an integer of sp, as in TeX. The work
is bounded. Each step does one of these operations:

* It moves an item from the contributions to the page.
* It discards an item.
* It cuts a page and gives it to the output routine.

`maxSteps` is the maximum number of steps.

## Main definitions

* `PageParams`, `InsertClass`: `\vsize`, `\maxdepth`, `\topskip`, and the `\skip`, `\count`
  and `\dimen` of an insertion class.
* `vertBreak`: TeX's `vert_break`.
* `PageOut`: a page as the builder hands it to the output (TeX's `\box255`, the boxes of the
  insertions and the penalty at the break).
* `Builder`: the state of the page builder; `Builder.step`: one step; `Builder.fire`: a cut.
* `FloatSt.addToPage`, `takeFloatPage`, `Builder.startPage`, `Builder.clearPage`: the rules for
  floats.
* `buildPages`: the whole contribution list into pages.
-/

namespace LeAnTeX.Doc

open LeAnTeX.Text

/-- TeX's `awful_bad`: a cost worse than any other. -/
def awfulBad : Int := 1073741823

/-- TeX's `deplorable`: the cost of a page whose badness is 10000 or more. -/
def deplorable : Int := 100000

/-- The parameters of an insertion class:

* `\skip n`: the space above the material of the class
* `\count n`: its magnification, 1000 for its natural height
* `\dimen n`: the maximum space that it takes on one page. -/
structure InsertClass where
  /-- `\skip n`. -/
  skip : Glue
  /-- `\count n`. -/
  count : Int := 1000
  /-- `\dimen n`. -/
  dimen : Int

/-- A float as the page builder sees it. It has its box (a vertical box), the placements that
it permits (`h`, `t`, `b`, `p`), and its type (`figure`, `table`). Floats of one type keep their
order. -/
structure FloatSpec where
  /-- The box. -/
  box : VNode
  /-- `true` if the placement `h` is permitted. -/
  here : Bool := false
  /-- `true` if the placement `t` is permitted. -/
  top : Bool := true
  /-- `true` if the placement `b` is permitted. -/
  bottom : Bool := true
  /-- `true` if the placement `p` is permitted. -/
  page : Bool := true
  /-- `true` for the placement `!`: the limits on the number and the size of the floats of a page
  of text do not apply. -/
  force : Bool := false
  /-- `true` for the placement `H`: the box of the float is set where it is given, with no regard to
  the room. The list has the glue above and below it. -/
  exactly : Bool := false
  /-- The type. -/
  kind : String := "figure"
  /-- What an error calls the float (`Table 2`). -/
  name : String := ""
  /-- The penalty that LaTeX's output routine leaves where the float was given
  (`\interlinepenalty`, or 10000 directly after a heading, LaTeX's `\if@nobreak\nobreak`). A
  penalty of 10000 follows it. -/
  penalty : Int := 0
  /-- `\parskip` taken back after a float set here, when the float began between paragraphs
  (LaTeX's `\vskip-\parskip` in `\@addtocurcol`). The value is `none` when the float began in
  a paragraph. -/
  unskip : Option Glue := none
  deriving Inhabited

/-- The float after it was not set where it was given: a float that permits only `h` then permits
`t` too (LaTeX's "`h' float specifier changed to `ht'"). -/
def FloatSpec.whenDeferred (f : FloatSpec) : FloatSpec :=
  { f with top := f.top || f.here && !f.bottom && !f.page }

/-- `true` if the float permits only a page of floats. -/
def FloatSpec.onlyPage (f : FloatSpec) : Bool := f.page && !(f.here || f.top || f.bottom)

/-- The height that a float takes (the height and depth of its box). -/
def FloatSpec.size (f : FloatSpec) : Int := f.box.height + f.box.depth

/-- LaTeX's float parameters (by default, the values of the article class). Fractions are in
thousandths. -/
structure FloatParams where
  /-- `\floatsep`. -/
  floatSep : Glue := { width := 12 * 65536, stretch := 2 * 65536, shrink := 2 * 65536 }
  /-- `\textfloatsep`. -/
  textFloatSep : Glue := { width := 20 * 65536, stretch := 2 * 65536, shrink := 4 * 65536 }
  /-- `\intextsep`. -/
  inTextSep : Glue := { width := 12 * 65536, stretch := 2 * 65536, shrink := 2 * 65536 }
  /-- `\@fpsep`. -/
  fpSep : Glue := { width := 8 * 65536, stretch := 2 * 65536, stretchOrder := 1 }
  /-- `topnumber`. -/
  topNumber : Nat := 2
  /-- `bottomnumber`. -/
  bottomNumber : Nat := 1
  /-- `totalnumber`. -/
  totalNumber : Nat := 3
  /-- `\topfraction`. -/
  topFraction : Int := 700
  /-- `\bottomfraction`. -/
  bottomFraction : Int := 300
  /-- `\textfraction`. -/
  textFraction : Int := 200
  /-- `\floatpagefraction`. -/
  floatPageFraction : Int := 500
  deriving Inhabited

/-- LaTeX's records of the floats for the current page (`\@colroom`, `\@toproom`, `\@botroom`,
`\@topnum`, `\@botnum`, `\@colnum`, `\@textfloatsheight`, `\@toplist`, `\@botlist`,
`\@deferlist`). -/
structure FloatSt where
  /-- The room for text and floats. -/
  colRoom : Int := 0
  /-- The room left for top floats. -/
  topRoom : Int := 0
  /-- The room left for bottom floats. -/
  botRoom : Int := 0
  /-- The number of top floats that are still permitted. -/
  topNum : Nat := 0
  /-- The number of bottom floats that are still permitted. -/
  botNum : Nat := 0
  /-- The number of floats that are still permitted on the page. -/
  colNum : Nat := 0
  /-- The height of the floats set here. -/
  textFloatsHeight : Int := 0
  /-- The top floats. -/
  top : Array Nat := #[]
  /-- The floats set here, in the text (LaTeX's `\@midlist`). -/
  mid : Array Nat := #[]
  /-- The bottom floats. -/
  bot : Array Nat := #[]
  /-- The deferred floats, in order. -/
  deferred : Array Nat := #[]
  /-- `true` if `\maxdepth` is 0. LaTeX's `\@addtobot` sets it to 0, and it stays 0 until a
  page with text is put out. -/
  zeroMaxDepth : Bool := false
  deriving Inhabited

/-- The parameters of the page builder. -/
structure PageParams where
  /-- `\vsize`: the height of the text of the page. -/
  vsize : Int
  /-- `\maxdepth`. -/
  maxDepth : Int
  /-- `\topskip`. -/
  topSkip : Glue
  /-- The insertion classes, by number. -/
  inserts : Nat → Option InsertClass := fun _ => none
  /-- The maximum number of steps that the builder takes (each step moves, discards or
  cuts). -/
  maxSteps : Nat := 10000000
  /-- The floats, by index. -/
  floats : Array FloatSpec := #[]
  /-- The float parameters. -/
  fp : FloatParams := {}
  /-- `\baselineskip` where the output routine runs. A page whose floats leave less room than 1.5
  of it has no text. -/
  baselineSkip : Int := 786432
  /-- `true` to set each float where it is given, with no regard to the room. -/
  floatsHere : Bool := false

/-- The badness of a stretch or shrink of `t` with the total `s` (TeX's `badness`, the same
function as for the line breaker). -/
def vBadness (t s : Int) : Int := LeAnTeX.Text.badness t s

/-- `true` if the item before glue makes the glue a breakpoint (TeX's `precedes_break`: a box,
a rule, an insertion, a mark or a label). -/
def precedesBreak : Option VNode → Bool
  | some (.hbox ..) | some (.vbox ..) | some (.rule ..) | some (.ins ..) | some (.mark _)
  | some (.label _) | some (.float _) => true
  | _ => false

/-- The page so far: TeX's `page_total`, `page_depth`, `page_so_far` and `page_goal`. -/
structure Heights where
  /-- The height so far (`page_total`), without the depth of the last box. -/
  total : Int := 0
  /-- The depth of the last box. -/
  depth : Int := 0
  /-- The stretch so far, by order. -/
  stretch : Array Int := #[0, 0, 0, 0]
  /-- The shrink so far. -/
  shrink : Int := 0
  deriving Inhabited

/-- The cost of a break with penalty `pi`, with TeX's `insert_penalties` (TeX §974 and §1007).
The material so far has heights `hs`, and the goal is `goal`. -/
def breakCost (hs : Heights) (goal pi : Int) (insertPenalties : Int := 0) : Int :=
  let b :=
    if hs.total < goal then
      if hs.stretch.getD 1 0 != 0 || hs.stretch.getD 2 0 != 0 || hs.stretch.getD 3 0 != 0 then 0
      else vBadness (goal - hs.total) (hs.stretch.getD 0 0)
    else if hs.total - goal > hs.shrink then awfulBad
    else vBadness (hs.total - goal) hs.shrink
  if b < awfulBad then
    if pi ≤ -10000 then pi else if b < 10000 then b + pi + insertPenalties else deplorable
  else b

/-- Adds glue or a kern to the heights (TeX's `update_heights`). Infinite shrink is taken as
finite, as TeX takes it after its error. -/
def Heights.add (hs : Heights) : VNode → Heights
  | .glue g _ =>
    { hs with stretch := hs.stretch.modify g.stretchOrder (· + g.stretch),
              shrink := hs.shrink + g.shrink, total := hs.total + hs.depth + g.width,
              depth := 0 }
  | .kern w => { hs with total := hs.total + hs.depth + w, depth := 0 }
  | _ => hs

/-- TeX's `vert_break`: the best place to break `items` for a height `h` with depths at most
`d`. The result is the index of the break (`items.size` for the end) and the height plus depth
of the material before the break. -/
def vertBreak (items : Array VNode) (h d : Int) : Nat × Int := Id.run do
  let mut hs : Heights := {}
  let mut least := awfulBad
  let mut best := items.size
  let mut bestHd : Int := 0
  for i in [0:items.size + 1] do
    let p := items[i]?
    let pi? : Option Int := match p with
      | none => some (-10000)
      | some (.glue ..) => if precedesBreak (VNode.lastBefore? items i) then some 0 else none
      | some (.kern _) => match items[i + 1]? with
        | some (.glue ..) | none => some 0
        | _ => none
      | some (.penalty n) => some n
      | _ => none
    if let some pi := pi? then
      if pi < 10000 then
        let c := breakCost hs h pi
        if c ≤ least then
          best := i
          least := c
          bestHd := hs.total + hs.depth
        if c == awfulBad || pi ≤ -10000 then return (best, bestHd)
    match p with
    | some n@(.hbox ..) | some n@(.vbox ..) | some n@(.rule ..) =>
      hs := { hs with total := hs.total + hs.depth + n.height, depth := n.depth }
    | some n@(.glue ..) | some n@(.kern _) => hs := hs.add n
    | _ => pure ()
    if hs.depth > d then hs := { hs with total := hs.total + hs.depth - d, depth := d }
  return (best, bestHd)

/-- TeX's `prune_page_top`: removes the discardable items at the top of a split-off list. Then
it puts the `\splittopskip` glue before the first box. The width of this glue is its width minus
the height of the box, at least 0. -/
def pruneTop (items : Array VNode) (splitTop : Glue) : Array VNode := Id.run do
  let mut out := #[]
  let mut seenBox := false
  for n in items do
    if seenBox then out := out.push n
    else
      match n with
      | .hbox .. | .vbox .. | .rule .. =>
        let w := if splitTop.width > n.height then splitTop.width - n.height else 0
        out := out.push (.glue { splitTop with width := w } 11) |>.push n
        seenBox := true
      | .glue .. | .kern _ | .penalty _ => pure ()
      | n => out := out.push n
  return out

/-- The natural height plus depth of the material of an insertion (TeX's `height(ins)`). -/
def insHeight (content : Array VNode) : Int :=
  let m := vmeasure content
  m.height + m.depth

/-- A page as the builder hands it to the output. It has:

* the items up to the break (TeX's `\box255` before it is packed)
* the size it is packed to
* the material of the insertions, by class
* the penalty at the break (`\outputpenalty`, 10000 when the break was not at a penalty). -/
structure PageOut where
  /-- The items of the page. -/
  items : Array VNode
  /-- The height the page is packed to (TeX's `best_size`). -/
  size : Int
  /-- The material of each insertion class on the page. -/
  inserts : Array (Nat × Array VNode) := #[]
  /-- `\outputpenalty`. -/
  penalty : Int := 10000
  /-- The top floats. -/
  top : Array Nat := #[]
  /-- The bottom floats. -/
  bottom : Array Nat := #[]
  /-- For a page that has only floats: its floats. -/
  floatPage : Array Nat := #[]
  /-- The `\maxdepth` that the page was built with. -/
  maxDepth : Int := 1073741823
  /-- `true` for a page that `\clearpage` puts out because the rest of an insertion fills it. Its
  items are packed to `size`, and `\vfil` follows them (LaTeX's `\@doclearpage`). -/
  cleared : Bool := false
  deriving Inhabited

/-- The record of an insertion class on the current page (TeX's `page_ins` records). It has:

* the class
* the height that its material takes so far
* if it was split
* the index in the page of the last insertion that fits
* the best insertion at the best break
* for a split insertion, the place where its material is cut. -/
structure InsRecord where
  /-- The class. -/
  cls : Nat
  /-- The height taken so far. -/
  height : Int := 0
  /-- `true` if an insertion of the class was split on this page. -/
  split : Bool := false
  /-- The page index of the last insertion of the class that goes on this page. -/
  last : Option Nat := none
  /-- `last` at the best break so far. -/
  best : Option Nat := none
  /-- For a split insertion: its page index and the index in its material where it is cut. -/
  broken : Option (Nat × Nat) := none
  deriving Inhabited

/-- The state of the page builder. -/
structure Builder where
  /-- The contributions that are still to come, in reverse order (the next one last). -/
  contrib : Array VNode
  /-- The current page. -/
  page : Array VNode := #[]
  /-- `true` if the page has a box (TeX's `page_contents = box_there`). -/
  boxThere : Bool := false
  /-- `true` if the page has started (anything other than discarded items: a box or an
  insertion). -/
  started : Bool := false
  /-- The heights so far. -/
  hs : Heights := {}
  /-- `page_goal`. -/
  goal : Int := 0
  /-- `page_max_depth`. -/
  maxDepth : Int := 0
  /-- The least cost so far and the break with it (an index in `page`), with `page_goal` then. -/
  least : Int := awfulBad
  /-- The best break so far. -/
  best : Option Nat := none
  /-- `best_size`. -/
  bestSize : Int := 0
  /-- TeX's `insert_penalties`. -/
  insertPenalties : Int := 0
  /-- The insertion records. -/
  records : Array InsRecord := #[]
  /-- The pages cut so far. -/
  pages : Array PageOut := #[]
  /-- The `\vsize` of the page (the text height minus the space that the floats of the page
  take). -/
  vsize : Int := 0
  /-- The records of the floats. -/
  fl : FloatSt := {}
  /-- The floats given to the output routine and not yet placed (LaTeX's `\@currlist`). -/
  current : Array Nat := #[]
  /-- The page that the output routine holds while it places a float (LaTeX's `\@holdpg`). -/
  holdPage : Array VNode := #[]
  /-- The insertions of that page, by class (the boxes of the classes in TeX). -/
  holdInserts : Array (Nat × Array VNode) := #[]
  deriving Inhabited

/-- The mark directly after the box of the float `i` when the float is set in the text. It is not
before the box, because a page can be cut between an item and the `\topskip` glue of the box after
it (`precedesBreak`). No break is possible between the box and the mark. -/
def floatMark (i : Nat) : String := "@float" ++ toString i

/-- LaTeX's `\vbox{}` before a penalty that calls the output routine. The mark in it tells this
empty box from the boxes of the document. -/
def emptyBox : VNode := .vbox 0 0 0 0 #[.mark "@empty"] {}

/-- `true` for `emptyBox`. -/
def isEmptyBox : VNode → Bool
  | .vbox _ _ _ _ #[.mark "@empty"] _ => true
  | _ => false

/-- LaTeX's penalty for `\clearpage`. -/
def clearPenalty : Int := -10001

/-- LaTeX's penalty after a float in a paragraph. -/
def floatPenaltyInPar : Int := -10002

/-- LaTeX's penalty after a float between paragraphs. -/
def floatPenalty : Int := -10003

/-- LaTeX's penalty before a float: the output routine takes the page so far. -/
def holdPenalty : Int := -10004

/-- The material of two lists of insertions, by class: for each class, the first list's and then
the second's. -/
def mergeInserts (a b : Array (Nat × Array VNode)) : Array (Nat × Array VNode) :=
  b.foldl (init := a) fun acc (c, m) => match acc.findIdx? (·.1 == c) with
    | some i => acc.modify i fun (c, l) => (c, l ++ m)
    | none => acc.push (c, m)

namespace Builder

/-- The next contribution, if any. -/
def peek (b : Builder) : Option VNode := b.contrib.back?

/-- The contribution after the next one. -/
def peek2 (b : Builder) : Option VNode := b.contrib[b.contrib.size - 2]?

/-- Starts the specifications of a page (TeX's `freeze_page_specs`). -/
def freeze (b : Builder) (p : PageParams) : Builder :=
  { b with started := true, goal := b.vsize, hs := {},
           maxDepth := if b.fl.zeroMaxDepth then 0 else p.maxDepth,
           least := awfulBad, best := none }

/-- Takes the next contribution onto the page, with the depth limit (TeX's `contribute`). -/
def contribute (b : Builder) (n : VNode) : Builder :=
  let hs := if b.hs.depth > b.maxDepth then
    { b.hs with total := b.hs.total + b.hs.depth - b.maxDepth, depth := b.maxDepth }
    else b.hs
  { b with page := b.page.push n, contrib := b.contrib.pop, hs }

/-- Records a legal breakpoint at the next contribution with penalty `pi`. The `Bool` result
is `true` if the page must be cut there (TeX §1005). -/
def breakpoint (b : Builder) (pi : Int) : Builder × Bool := Id.run do
  if pi ≥ 10000 then return (b, false)
  let c := breakCost b.hs b.goal pi b.insertPenalties
  let c := if b.insertPenalties ≥ 10000 then awfulBad else c
  let mut b := b
  if c ≤ b.least then
    b := { b with best := some b.page.size, least := c, bestSize := b.goal,
                  records := b.records.map fun r => { r with best := r.last } }
  return (b, c == awfulBad || pi ≤ -10000)

/-- Takes an insertion onto the page (TeX §1008–§1010). -/
def insert (b : Builder) (p : PageParams) (n : VNode) : Builder := Id.run do
  let .ins cls content _ _ floatCost := n | return b.contribute n
  let some ic := p.inserts cls | return b.contribute n
  let mut b := if b.started then b else { b.freeze p with boxThere := false }
  let idx := b.page.size
  let ri ← match b.records.findIdx? (·.cls == cls) with
    | some i => pure i
    | none =>
      -- the material of the class that the output routine holds counts too
      let h := insHeight (((b.holdInserts.find? (·.1 == cls)).map (·.2)).getD #[])
      b := { b with records := b.records.push { cls, height := h },
                    goal := b.goal - ic.skip.width - h,
                    hs := { b.hs with stretch := b.hs.stretch.modify ic.skip.stretchOrder
                                        (· + ic.skip.stretch),
                                      shrink := b.hs.shrink + ic.skip.shrink } }
      pure (b.records.size - 1)
  let r := b.records.getD ri { cls }
  let h := insHeight content
  if r.split then
    b := { b with insertPenalties := b.insertPenalties + floatCost }
  else
    let delta := b.goal - b.hs.total - b.hs.depth + b.hs.shrink
    let hScaled := if ic.count == 1000 then h else h / 1000 * ic.count
    if (hScaled ≤ 0 || hScaled ≤ delta) && h + r.height ≤ ic.dimen then
      b := { b with goal := b.goal - hScaled,
                    records := b.records.modify ri fun r =>
                      { r with height := r.height + h, last := idx } }
    else
      -- split it (TeX §1010): the room left, in the class's own units
      let w0 := if ic.count ≤ 0 then awfulBad else b.goal - b.hs.total - b.hs.depth
      let w0 := if ic.count != 1000 && ic.count > 0 then w0 / ic.count * 1000 else w0
      let w := if w0 > ic.dimen - r.height then ic.dimen - r.height else w0
      let maxD := match n with | .ins _ _ _ md _ => md | _ => 0
      let (q, hd) := vertBreak content w maxD
      let hd' := if ic.count != 1000 then hd / 1000 * ic.count else hd
      let pen := match content[q]? with
        | none => -10000
        | some (.penalty k) => k
        | _ => 0
      b := { b with goal := b.goal - hd',
                    insertPenalties := b.insertPenalties + pen,
                    records := b.records.modify ri fun r =>
                      { r with height := r.height + hd, split := true, last := idx,
                               broken := some (idx, q) } }
  return b.contribute n

end Builder

/-- A fraction in thousandths of a length (LaTeX's `\topfraction\textheight`), with the fraction
in units of 1/65536 as TeX reads it. -/
def fracOf (k x : Int) : Int := x * ((k * 65536 + 500) / 1000) / 65536

/-- `true` if a list of floats has one of the type of `f`. -/
def PageParams.hasKind (p : PageParams) (l : Array Nat) (f : FloatSpec) : Bool :=
  l.any fun j => (p.floats[j]?.map FloatSpec.kind) == some f.kind

/-- The number of floats still permitted, for the float `f`: at least one for the placement `!`
(LaTeX's `\@flsetnum`). -/
def FloatSpec.allowed (f : FloatSpec) (n : Nat) : Nat := if f.force then max 1 n else n

/-- The part of the page that must be text (LaTeX's `\@flsettextmin`). -/
def FloatSpec.textMin (f : FloatSpec) (p : PageParams) : Int :=
  if f.force then 0 else fracOf p.fp.textFraction p.vsize

/-- A float at the bottom of the page, if it is permitted there and fits (LaTeX's `\@addtobot`).
`req` is the room that the page needs with the float. The result is the new float records. -/
def FloatSt.addToBottom (fl : FloatSt) (p : PageParams) (f : FloatSpec) (i : Nat) (req : Int) :
    Option FloatSt :=
  let sep := if fl.bot.isEmpty then p.fp.textFloatSep.width else p.fp.floatSep.width
  let num := f.allowed fl.botNum
  if f.bottom && num > 0 && fl.colRoom > req + sep && (f.force || fl.botRoom > f.size) then
    some { fl with bot := fl.bot.push i, botNum := num - 1, colNum := fl.colNum - 1,
                   botRoom := fl.botRoom - f.size - sep, colRoom := fl.colRoom - f.size - sep,
                   zeroMaxDepth := true }
  else none

/-- A float at the top or the bottom of the page, if it is permitted there and fits (LaTeX's
`\@addtotoporbot`). A float does not go to the top if a float of its type is in the text or at
the bottom of the page. As in LaTeX, the space for a try at the top still counts in the try at
the bottom. -/
def FloatSt.addToTopOrBottom (fl : FloatSt) (p : PageParams) (f : FloatSpec) (i : Nat)
    (req : Int) : Option FloatSt :=
  let sep := if fl.top.isEmpty then p.fp.textFloatSep.width else p.fp.floatSep.width
  let num := f.allowed fl.topNum
  if f.top && num > 0 then
    if fl.colRoom > req + sep && (f.force || fl.topRoom > f.size) &&
        !p.hasKind (fl.mid ++ fl.bot) f then
      some { fl with top := fl.top.push i, topNum := num - 1, colNum := fl.colNum - 1,
                     topRoom := fl.topRoom - f.size - sep, colRoom := fl.colRoom - f.size - sep }
    else fl.addToBottom p f i (req + sep)
  else fl.addToBottom p f i req

/-- LaTeX's `\@floatplacement` and the output of a page: nothing is on the next page yet. The room
for text and floats stays. -/
def FloatSt.nextPage (fl : FloatSt) (p : PageParams) : FloatSt :=
  { fl with topRoom := fracOf p.fp.topFraction p.vsize,
            botRoom := fracOf p.fp.bottomFraction p.vsize, topNum := p.fp.topNumber,
            botNum := p.fp.bottomNumber, colNum := p.fp.totalNumber, textFloatsHeight := 0,
            top := #[], mid := #[], bot := #[] }

/-- The floats of one page of floats, from the deferred floats, and the floats that are left
(LaTeX's `\@tryfcolumn`), or `none` if there is no such page. The page starts with the first float
that can go there and takes each later one that fits. If the page is not filled to
`\floatpagefraction`, the next float is tried as the first one. A float waits behind an earlier
float of its type.

With `force` (`\clearpage`), every float can go, and the page can have any filling. A float higher
than the page then has a page of its own. -/
def takeFloatPage (p : PageParams) (deferred : Array Nat) (force : Bool) :
    Option (Array Nat × Array Nat) := Id.run do
  let mut failed := #[]
  -- the types of the floats in `failed`
  let mut blocked : Array String := #[]
  for h : k in [0:deferred.size] do
    let i := deferred[k]
    let f := p.floats[i]?.getD default
    if blocked.contains f.kind || !(f.page || force) || f.size > p.vsize then
      failed := failed.push i
      if !blocked.contains f.kind then blocked := blocked.push f.kind
      continue
    let mut taken := #[i]
    let mut left := #[]
    let mut waits := blocked
    let mut total := f.size
    for j in deferred.extract (k + 1) deferred.size do
      let g := p.floats[j]?.getD default
      let sum := total + g.size + p.fp.fpSep.width
      if waits.contains g.kind || !(g.page || force) || sum > p.vsize then
        left := left.push j
        if !waits.contains g.kind then waits := waits.push g.kind
      else
        taken := taken.push j
        total := sum
    if force || total > fracOf p.fp.floatPageFraction p.vsize then
      return some (taken, failed ++ left)
    failed := failed.push i
    blocked := blocked.push f.kind
  if force then
    if let some i := deferred[0]? then return some (#[i], deferred.extract 1 deferred.size)
  return none

/-- Puts out pages of floats (`takeFloatPage`) while there are any. The result has the floats that
are left. -/
def Builder.floatPages (b : Builder) (p : PageParams) (deferred : Array Nat) (force : Bool) :
    Builder × Array Nat := Id.run do
  let mut b := b
  let mut deferred := deferred
  for _ in [0:deferred.size + 1] do
    let some (taken, rest) := takeFloatPage p deferred force | break
    b := { b with pages := b.pages.push { items := #[], size := p.vsize, floatPage := taken } }
    deferred := rest
  return (b, deferred)

/-- `true` if the floats of the page leave no room for text (a test in LaTeX's `\output`). -/
def FloatSt.full (fl : FloatSt) (p : PageParams) : Bool :=
  2 * fl.colRoom < 3 * p.baselineSkip && fl.colRoom < p.vsize

/-- Sets `\vsize` to the room that the floats leave, as LaTeX's `\output` does. The contributions
of the page become `out` and then those of the builder. If there is no room for text, a page without
text comes after `out` (LaTeX's `\@emptycol`). -/
def Builder.resume (b : Builder) (p : PageParams) (out : Array VNode) : Builder :=
  if b.fl.full p then
    { b with contrib := b.contrib ++ #[.penalty (-10000), emptyBox] ++ out.reverse }
  else { b with contrib := b.contrib ++ out.reverse, vsize := b.fl.colRoom }

/-- Starts the float records of a page (LaTeX's `\@startcolumn`). A page of floats is made
from the deferred floats while they fill at least `\floatpagefraction` of it (`\@tryfcolumn`).
Then the deferred floats go to the top or bottom of the new page where they fit, in order
(`\@addtonextcol`). A float waits behind an earlier float of its type. -/
def Builder.startPage (b : Builder) (p : PageParams) (deferred : Array Nat) : Builder := Id.run do
  let (b, deferred) := b.floatPages p deferred false
  let mut fl := ({ colRoom := p.vsize } : FloatSt).nextPage p
  for i in deferred do
    let placed := do
      let f ← (p.floats[i]?).map FloatSpec.whenDeferred
      let req := f.textMin p + f.size
      guard (!f.onlyPage && fl.colRoom > req && f.allowed fl.colNum > 0 &&
        !p.hasKind fl.deferred f)
      fl.addToTopOrBottom p f i req
    fl := placed.getD { fl with deferred := fl.deferred.push i }
  return { b with fl }

/-- The float `i` in the text: `\intextsep` above and below its box, with the mark of the float
directly after the box (`floatMark`). -/
def hereNodes (p : PageParams) (f : FloatSpec) (i : Nat) : Array VNode :=
  let back := match f.unskip with
    | some g =>
      #[VNode.glue { g with width := -g.width, stretch := -g.stretch, shrink := -g.shrink } 0]
    | none => #[]
  #[.glue p.fp.inTextSep 0, f.box, .mark (floatMark i), .penalty 0, .glue p.fp.inTextSep 0] ++
    back

/-- LaTeX's `\addpenalty` at the end of the page `l` that the output routine gives back: the
penalty goes before a skip that ends the page. -/
def addPenaltyTo (l : Array VNode) (pen : Int) : Array VNode :=
  match VNode.lastBefore? l l.size with
  | some (.glue g _) =>
    if g.width == 0 || pen ≥ 10000 then l.push (.penalty pen)
    else l ++ #[.glue { g with width := -g.width, stretch := -g.stretch, shrink := -g.shrink } 0,
      .penalty pen, .glue g 0]
  | _ => l.push (.penalty pen)

/-- LaTeX's `\@addtocurcol`: finds the place of the float `i`. `height` is the height of the page so
far with its insertions. The float is set in the text when `h` permits it and the page has room. If
not, it goes at the top or bottom of the page. If neither is possible, it is deferred. A float of a
type that has deferred floats is also deferred, and a float of a type that has floats at the bottom
of the page can go only to the bottom. The result has the new float records, and it is `true` if
the float is set in the text. -/
def FloatSt.addToPage (fl : FloatSt) (p : PageParams) (f : FloatSpec) (i : Nat) (height : Int) :
    FloatSt × Bool := Id.run do
  let later := ({ fl with deferred := fl.deferred.push i }, false)
  let req := max height (f.textMin p + fl.textFloatsHeight) + f.size
  if f.onlyPage || fl.colRoom ≤ req || f.allowed fl.colNum == 0 || p.hasKind fl.deferred f then
    return later
  if p.hasKind fl.bot f then return ((fl.addToBottom p f i req).map (·, false)).getD later
  let sep := p.fp.inTextSep.width
  if f.here && fl.colRoom > req + sep then
    return ({ fl with colNum := fl.colNum - 1, mid := fl.mid.push i,
                      textFloatsHeight := fl.textFloatsHeight + f.size + 2 * sep }, true)
  -- as in LaTeX, the space for the try in the text still counts
  let req := if f.here then req + sep else req
  return ((fl.addToTopOrBottom p f i req).map (·, false)).getD later

/-- A float in the contributions. LaTeX gives it to its output routine with two forced breaks,
which take the page so far (`Builder.output`): `\penalty-10004`, an empty box, and a penalty that
tells if the float is in a paragraph. If the page is too full already, the first break first puts
out a page that ends at its best break, and the float comes after it. A float with the placement
`H` is only its box, and with `PageParams.floatsHere` every other float is set in place without the
output routine. -/
def Builder.giveFloat (b : Builder) (p : PageParams) (i : Nat) : Builder := Id.run do
  let b := { b with contrib := b.contrib.pop }
  let some f := p.floats[i]? | return b
  if f.exactly then return { b with contrib := b.contrib ++ #[.mark (floatMark i), f.box] }
  if p.floatsHere then
    let nodes := #[.penalty f.penalty] ++ hereNodes p f i ++ #[.penalty 10000]
    return { b with contrib := b.contrib ++ nodes.reverse }
  let after := if f.unskip.isSome then floatPenalty else floatPenaltyInPar
  return { b with current := b.current.push i,
                  contrib := b.contrib ++ #[.penalty after, emptyBox, .penalty holdPenalty] }

/-- A page as TeX gives it to the output routine: its items, the material of its insertions, and
its height. -/
structure Cut where
  /-- The items. -/
  items : Array VNode
  /-- The material of the insertions, by class. -/
  inserts : Array (Nat × Array VNode)
  /-- The insertions that go on later pages. -/
  held : Array VNode
  /-- `\outputpenalty`. -/
  penalty : Int

/-- The second forced break after a float (LaTeX's `\@specialoutput`): places the float
(`FloatSt.addToPage`) and gives the page back to the contributions. There, it is built again with
the room that is left. The insertions of the page come back as one insertion after its items. `c`
is the page, which ends with the empty box, and `b` has what follows. -/
def Builder.placeFloat (b : Builder) (p : PageParams) (c : Cut) : Builder := Id.run do
  let i := b.current[0]?.getD p.floats.size
  let f := p.floats[i]?.getD default
  -- the empty box and the `\topskip` glue before it are taken off (`\lastbox`, `\unskip`)
  let page := b.holdPage ++ c.items.extract 0 (c.items.size - 2)
  let inserts := mergeInserts b.holdInserts c.inserts
  let height := inserts.foldl (init := insHeight page) fun h (n, m) =>
    h + insHeight m + ((p.inserts n).map (·.skip.width)).getD 0
  let (fl, here) := b.fl.addToPage p f i height
  -- `\insert\footins{\unvbox\footins}` with the plain `\splittopskip` and `\splitmaxdepth`
  let back := inserts.map fun (n, m) =>
    VNode.ins n m { width := 10 * 65536 } 1073741823 20000
  let out := addPenaltyTo (page ++ back) f.penalty
  let out := if here then out ++ hereNodes p f i else out
  return { b with fl, current := b.current.extract 1 b.current.size, holdPage := #[],
                  holdInserts := #[] }.resume p (out ++ c.held)

/-- The forced break of `\clearpage` (LaTeX's `\@doclearpage`).

* If the rest of an insertion is on the page, the page is put out with it, with its floats at the
  top and bottom, and `\clearpage` goes on after it. The room for text on the next page stays as it
  was, because LaTeX does not start a new column here.
* If not, every float that waits goes on pages of floats, and so do the floats given to the top or
  bottom of this page. The next page has the whole text height. Its `\maxdepth` stays 0 if one of
  these floats was at the bottom (`FloatSt.zeroMaxDepth`). LaTeX's `\vsplit` of the page leaves its
  labels and the `\write` of `\clearpage` at the top of the next page. After such an item, the page
  can be cut above its first box (`precedesBreak`), when that box has no room below a float. -/
def Builder.clearPage (b : Builder) (p : PageParams) (c : Cut) : Builder := Id.run do
  if c.inserts.isEmpty then
    let (b, _) := b.floatPages p (b.fl.top ++ b.fl.bot ++ b.fl.deferred) true
    let fl := if b.fl.top.isEmpty && b.fl.bot.isEmpty && b.fl.deferred.isEmpty then b.fl
      else b.fl.nextPage p
    let labels := c.items.filter fun n => n matches .label _
    return { b with fl := { fl with colRoom := p.vsize, deferred := #[] } }.resume p
      (labels.push (.mark "@write") ++ c.held)
  let page : PageOut :=
    { items := c.items, size := b.bestSize, inserts := c.inserts, penalty := c.penalty,
      top := b.fl.top, bottom := b.fl.bot, maxDepth := b.maxDepth, cleared := true }
  return { b with pages := b.pages.push page
                  fl := { b.fl.nextPage p with zeroMaxDepth := false } }.resume p
    (c.held.push (.mark "@clearpage"))

/-- The output routine (LaTeX's `\output`) on the page `c`. The forced breaks of a float and of
`\clearpage` have their own rules (`holdPenalty`, `placeFloat`, `clearPage`). For every other
break, the page is put out with its floats, and the next one starts. -/
def Builder.output (b : Builder) (p : PageParams) (c : Cut) : Builder :=
  if c.penalty == holdPenalty then
    { b with contrib := b.contrib ++ c.held.reverse, holdPage := c.items,
             holdInserts := c.inserts, vsize := 1073741823 }
  else if c.penalty == floatPenalty || c.penalty == floatPenaltyInPar then b.placeFloat p c
  else if c.penalty == clearPenalty then b.clearPage p c
  else
    let page : PageOut :=
      { items := b.holdPage ++ c.items, size := b.bestSize,
        inserts := mergeInserts b.holdInserts c.inserts, penalty := c.penalty, top := b.fl.top,
        bottom := b.fl.bot, maxDepth := b.maxDepth }
    ({ b with pages := b.pages.push page, holdPage := #[], holdInserts := #[] }.startPage p
      b.fl.deferred).resume p c.held

/-- Cuts the page at the best break (TeX's `fire_up`) and gives it to the output routine
(`Builder.output`). The parts are:

* the items of the page before the break
* the insertions that go on the page. Split insertions are cut. Their rest, and later
  insertions of their class, are kept for the next page.
* the contributions after the break: the held insertions, then the break and everything after
  it. -/
def Builder.fire (b : Builder) (p : PageParams) : Builder := Id.run do
  let cut := b.best.getD b.page.size
  let before := b.page.extract 0 cut
  -- the break and what follows it go back to the contributions; the break is then the next
  -- contribution, and a penalty broken at becomes 10000 (TeX keeps the node, now inert)
  let mut contrib := b.contrib ++ (b.page.extract cut b.page.size).reverse
  let mut penalty := 10000
  if let some (VNode.penalty k) := contrib.back? then
    penalty := k
    contrib := contrib.pop.push (.penalty 10000)
  let mut items := #[]
  let mut held := #[]
  let mut ins : Array (Nat × Array VNode) := #[]
  for h : i in [0:before.size] do
    let n := before[i]
    match n with
    | .ins cls content st md fc =>
      match b.records.find? (·.cls == cls) with
      | some r =>
        match r.best with
        | some bi =>
          if i < bi then ins := ins.push (cls, content)
          else if i == bi then
            match r.broken with
            | some (j, q) =>
              if j == i then
                ins := ins.push (cls, content.extract 0 q)
                let rest := pruneTop (content.extract q content.size) st
                if !rest.isEmpty then held := held.push (.ins cls rest st md fc)
              else ins := ins.push (cls, content)
            | none => ins := ins.push (cls, content)
          else held := held.push n
        | none => held := held.push n
      | none => held := held.push n
    | n => items := items.push n
  -- the page is empty now; the output routine sees its size and its `\maxdepth`
  let next := { b with contrib, page := #[], boxThere := false, started := false, hs := {},
                       records := #[], best := none, insertPenalties := 0 }
  return next.output p { items, inserts := mergeInserts #[] ins, held, penalty }

/-- One step of the page builder on the next contribution (TeX's `build_page` loop body). The
builder does not change when nothing is left. The builder is passed on and never kept next to
the result, so that its lists are changed in place. -/
def Builder.step (b : Builder) (p : PageParams) : Builder := Id.run do
  let some n := b.peek | return b
  match n with
  | .hbox .. | .vbox .. | .rule .. =>
    if !b.boxThere then
      let b := if b.started then b else b.freeze p
      let w := if p.topSkip.width > n.height then p.topSkip.width - n.height else 0
      -- the \topskip glue goes before the box and is taken next (a breakpoint only after an
      -- insertion, as in TeX, whose page head counts as glue)
      let g := VNode.glue { p.topSkip with width := w } 10
      return { b with boxThere := true, contrib := b.contrib.push g }
    let b := { b with hs := { b.hs with total := b.hs.total + b.hs.depth + n.height,
                                        depth := n.depth } }
    return b.contribute n
  | .mark "@clearpage" =>
    -- LaTeX's `\clearpage`, which ends the page first (`\newpage`)
    if b.boxThere then return { b with contrib := b.contrib.push (.penalty (-10000)) }
    -- the mark stands for LaTeX's `\write`, after which the glue above the box is a breakpoint
    return { b with contrib := b.contrib.pop ++
                      #[.penalty clearPenalty, emptyBox, .mark "@write"] }
  | .mark "@notop" =>
    -- the title of a document: no float goes to the top of its page (LaTeX's `\maketitle` sets
    -- `\@topnum` to zero)
    return { b with fl := { b.fl with topNum := 0 } }.contribute n
  | .mark t =>
    let some depth := prevDepthMark? t | return b.contribute n
    -- LaTeX's `\newpage`: `\vskip` back by `\prevdepth`, as far as `\maxdepth` lets it count
    let maxDepth := if b.fl.zeroMaxDepth then 0 else p.maxDepth
    let g := VNode.glue { width := -(max 0 (min maxDepth depth)) } 0
    return { b with contrib := b.contrib.pop.push g }
  | .label _ => return b.contribute n
  | .ins .. => return b.insert p n
  | .float i => return b.giveFloat p i
  | .glue .. | .kern _ | .penalty _ =>
    if !b.boxThere then return { b with contrib := b.contrib.pop }
    let pi? : Option Int := match n with
      | .glue .. =>
        if precedesBreak (VNode.lastBefore? b.page b.page.size) then some 0 else none
      | .kern _ => match b.peek2 with
        | some (.glue ..) => some 0
        | _ => none
      | .penalty k => some k
      | _ => none
    let mut b := b
    if let some pi := pi? then
      let (b', cutNow) := b.breakpoint pi
      b := b'
      if cutNow then return b.fire p
    match n with
    | .penalty _ => return b.contribute n
    | _ =>
      let hs := b.hs.add n
      return { b.contribute n with hs }

/-- The boxes of a list in order, by their sizes (width, height, depth). The result does not
include the boxes that the page builder adds (`emptyBox`, and a float set here, whose `floatMark`
follows it) or the material of insertions. -/
def boxSizes (items : Array VNode) : Array (Int × Int × Int) := Id.run do
  let mut out := #[]
  for n in items do
    match n with
    | .mark t => if t.startsWith "@float" then out := out.pop
    | .hbox .. | .vbox .. | .rule .. =>
      if !isEmptyBox n then out := out.push (n.extent, n.height, n.depth)
    | _ => pure ()
  return out

/-- The boxes of every page in order (see `boxSizes`). -/
def pagesBoxSizes (pages : Array PageOut) : Array (Int × Int × Int) :=
  pages.foldl (init := #[]) fun acc p => acc ++ boxSizes p.items

/-- `true` if the boxes on the pages have, in order, the sizes of the boxes of the input
(`boxSizes`). The page builder cuts the list. It adds only `\topskip` glue and discards only
glue, kerns and penalties. Thus the sizes of the boxes must come out unchanged and in order.
`buildPages_boxes` states that every result of `buildPages` passes this check. -/
def pagesPartition (items : Array VNode) (pages : Array PageOut) : Bool :=
  pagesBoxSizes pages == boxSizes items

/-- The boxes in the insertions of a list, in order: the class and the sizes of each box. -/
def insertSizes (items : Array VNode) : Array (Nat × Int × Int × Int) :=
  items.foldl (init := #[]) fun acc n => match n with
    | .ins c m _ _ _ => acc ++ (boxSizes m).map (c, ·)
    | _ => acc

/-- The boxes in the insertions of all pages, in order (see `insertSizes`). -/
def pagesInsertSizes (pages : Array PageOut) : Array (Nat × Int × Int × Int) :=
  pages.foldl (init := #[]) fun acc p =>
    p.inserts.foldl (init := acc) fun acc (c, m) => acc ++ (boxSizes m).map (c, ·)

/-- `true` if the pages have every box of every insertion of the list: for each class, the boxes
on the pages have, in order, the sizes of the boxes of the insertions. -/
def insertsComplete (items : Array VNode) (pages : Array PageOut) : Bool :=
  let want := insertSizes items
  let have_ := pagesInsertSizes pages
  want.size == have_.size && (want.map (·.1)).toList.eraseDups.all fun c =>
    want.filter (·.1 == c) == have_.filter (·.1 == c)

/-- The floats given in a list, by their marks (`floatMark`), sorted. -/
def givenFloats (items : Array VNode) : Array String :=
  (items.filterMap fun n => match n with
    | .float i => some (floatMark i)
    | _ => none).qsort (· < ·)

/-- The floats on the pages, by their marks, sorted: those in the text, at the top, at the bottom
and on pages of floats. -/
def placedFloats (pages : Array PageOut) : Array String :=
  (pages.foldl (init := #[]) fun acc p =>
    acc ++ (p.items.filterMap fun n => match n with
      | .mark t => if t.startsWith "@float" then some t else none
      | _ => none) ++ (p.top ++ p.bottom ++ p.floatPage).map floatMark).qsort (· < ·)

/-- `true` if each float of the list is on the pages, one time. -/
def floatsComplete (items : Array VNode) (pages : Array PageOut) : Bool :=
  placedFloats pages == givenFloats items

/-- What the pages do not hold as the list gives it, in words: empty exactly when the pages pass
`pagesPartition`, `insertsComplete` and `floatsComplete`. The floats that are on no page are
named. -/
def missing (items : Array VNode) (p : PageParams) (pages : Array PageOut) : List String :=
  let names := fun (_ : Unit) =>
    let placed := placedFloats pages
    (items.filterMap fun n => match n with
    | .float i =>
      if placed.contains (floatMark i) then none
      else some (((p.floats[i]?).map (·.name)).filter (· != "") |>.getD s!"float {i + 1}")
    | _ => none).toList
  (if pagesPartition items pages then [] else ["the boxes of the text"]) ++
  (if insertsComplete items pages then [] else ["the text of the footnotes"]) ++
  (if floatsComplete items pages then [] else
    [match names () with | [] => "the floats" | l => ", ".intercalate l])

/-- `true` while the builder still has material for a page after the last contribution: a page with
a box or an insertion, or floats that wait. -/
def Builder.holds (b : Builder) : Bool :=
  b.boxThere || b.page.any (· matches .ins ..) || !b.fl.top.isEmpty || !b.fl.bot.isEmpty ||
    !b.fl.deferred.isEmpty || !b.current.isEmpty || !b.holdPage.isEmpty || !b.holdInserts.isEmpty

/-- The loop of the page builder (see `buildPages`). As in LaTeX, the first page starts with what
the `\clearpage` of the class leaves (`Builder.clearPage`). -/
def buildPagesCore (items : Array VNode) (p : PageParams) :
    Except String (Array PageOut) := Id.run do
  let mut b := (({ contrib := items.reverse } : Builder).startPage p #[]).resume p #[.mark "@write"]
  for _ in [0:p.maxSteps] do
    if b.contrib.isEmpty then
      if !b.holds then return .ok b.pages
      -- the end of the document: what is left forces its pages
      b := { b with contrib := #[.mark "@clearpage"] }
    else b := b.step p
  return .error "page builder: too many steps"

/-- Builds the pages of a contribution list (`items` in order). TeX's page builder runs until
the list is used up. At the end, the builder clears the page as `\end{document}` does: the last
page is cut with a forced break, and then the rest of the insertions and every float that waits are
put out.

The result is the pages in order, or an error in one of these cases:

* the step cap is reached
* an insertion has a class without parameters
* something of the list is not on the pages. The error names it (`missing`).

The last check is on the result (`buildPages_boxes`, `buildPages_inserts`, `buildPages_floats`):
the pages have the boxes of the list, the boxes of its insertions and its floats. A penalty below
-10000 counts as -10000, because the lower ones are LaTeX's signals to its output routine. -/
def buildPages (items : Array VNode) (p : PageParams) :
    Except String (Array PageOut) :=
  let noClass := items.findSome? fun n => match n with
    | .ins c .. => if (p.inserts c).isNone then some c else none
    | _ => none
  let clamped := items.map fun n => match n with
    | .penalty k => .penalty (max (-10000) k)
    | n => n
  match noClass, buildPagesCore clamped p with
  | some c, _ => .error s!"page builder: the insertion class {c} has no parameters"
  | none, .error e => .error e
  | none, .ok pages =>
    match missing items p pages with
    | [] => .ok pages
    | l => .error s!"page builder: not on the pages: {"; ".intercalate l}"

end LeAnTeX.Doc
