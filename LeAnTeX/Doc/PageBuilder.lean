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
  `\@addtocurcol`, `\@startcolumn`, `\@tryfcolumn` and `\@doclearpage`, see `placeFloat`).

Every length is an integer of sp, as in TeX. The work
is bounded. Each step does one of these operations:

* It moves an item from the contributions to the page.
* It discards an item.
* It cuts a page. A cut moves at least one item into the page, or the work ends when nothing
  is left.

`maxSteps` is the maximum number of steps.

## Main definitions

* `PageParams`, `InsertClass`: `\vsize`, `\maxdepth`, `\topskip`, and the `\skip`, `\count`
  and `\dimen` of an insertion class.
* `vertBreak`: TeX's `vert_break`.
* `PageOut`: a page as the builder hands it to the output (TeX's `\box255`, the boxes of the
  insertions and the penalty at the break).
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
  /-- The type. -/
  kind : String := "figure"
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
  deriving Inhabited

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
      b := { b with records := b.records.push { cls },
                    goal := b.goal - ic.skip.width,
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

/-- A fraction in thousandths of a length (LaTeX's `\topfraction\textheight`). -/
def fracOf (k x : Int) : Int := x * k / 1000

/-- Starts the float records of a page (LaTeX's `\@startcolumn`). A page of floats is made
from the deferred floats while they fill at least `\floatpagefraction` of it (`\@tryfcolumn`).
Then the deferred floats go to the top or bottom of the new page where they fit, in order. A
float waits behind an earlier float of its type. -/
def Builder.startPage (b : Builder) (p : PageParams) (deferred : Array Nat) : Builder := Id.run do
  let fp := p.fp
  let mut b := b
  let mut deferred := deferred
  for _ in [0:deferred.size + 1] do
    let (taken, rest, total) := takeFloatPage p deferred false
    if taken.isEmpty || total < fracOf fp.floatPageFraction p.vsize then break
    b := { b with pages := b.pages.push { items := #[], size := p.vsize, floatPage := taken } }
    deferred := rest
  let mut fl : FloatSt :=
    { colRoom := p.vsize, topRoom := fracOf fp.topFraction p.vsize,
      botRoom := fracOf fp.bottomFraction p.vsize, topNum := fp.topNumber,
      botNum := fp.bottomNumber, colNum := fp.totalNumber }
  for i in deferred do
    let some f := (p.floats[i]?).map FloatSpec.whenDeferred | continue
    let req := fracOf fp.textFraction p.vsize + f.size
    let blocked := fl.deferred.any fun j => (p.floats[j]?.map FloatSpec.kind) == some f.kind
    if fl.colRoom > req && fl.colNum > 0 && !blocked then
      match topOrBottom p fl f i req with
      | some fl' => fl := fl'
      | none => fl := { fl with deferred := fl.deferred.push i }
    else fl := { fl with deferred := fl.deferred.push i }
  return { b with fl, vsize := fl.colRoom }
where
  /-- A float at the top or the bottom of the page, if it is permitted there and fits (LaTeX's
  `\@addtotoporbot`). A float does not go to the top if a float of its type is in the text or at
  the bottom of the page. The result is the new float records. -/
  topOrBottom (p : PageParams) (fl : FloatSt) (f : FloatSpec) (i : Nat) (req : Int) :
      Option FloatSt :=
    let fp := p.fp
    let tsep := if fl.top.isEmpty then fp.textFloatSep.width else fp.floatSep.width
    let bsep := if fl.bot.isEmpty then fp.textFloatSep.width else fp.floatSep.width
    let sameKind := fun (j : Nat) => (p.floats[j]?.map FloatSpec.kind) == some f.kind
    if f.top && fl.topNum > 0 && f.size ≤ fl.topRoom && fl.colRoom ≥ req + tsep &&
        !(fl.mid ++ fl.bot).any sameKind then
      some { fl with top := fl.top.push i, topNum := fl.topNum - 1, colNum := fl.colNum - 1,
                     topRoom := fl.topRoom - f.size - fp.floatSep.width,
                     colRoom := fl.colRoom - f.size - tsep }
    else if f.bottom && fl.botNum > 0 && f.size ≤ fl.botRoom && fl.colRoom ≥ req + bsep then
      some { fl with bot := fl.bot.push i, botNum := fl.botNum - 1, colNum := fl.colNum - 1,
                     botRoom := fl.botRoom - f.size - fp.floatSep.width,
                     colRoom := fl.colRoom - f.size - bsep, zeroMaxDepth := true }
    else none
  /-- The floats of a page of floats, from the deferred floats, in order. With `force`, every
  float can go. If not, only the floats that permit `p` can go. The result has these floats,
  the floats that are left, and the height that these floats fill. -/
  takeFloatPage (p : PageParams) (deferred : Array Nat) (force : Bool) :
      Array Nat × Array Nat × Int := Id.run do
    let mut taken := #[]
    let mut rest := #[]
    let mut total : Int := 0
    for i in deferred do
      let some f := p.floats[i]? | continue
      let blocked := rest.any fun j => (p.floats[j]?.map FloatSpec.kind) == some f.kind
      let add := if taken.isEmpty then f.size else f.size + p.fp.fpSep.width
      if (f.page || force) && !blocked && total + add ≤ p.vsize then
        taken := taken.push i
        total := total + add
      else rest := rest.push i
    if force && taken.isEmpty then
      if let some i := rest[0]? then return (#[i], rest.extract 1 rest.size, 0)
    return (taken, rest, total)

/-- A float found on the page (LaTeX's `\@addtocurcol`). The float is set here (with
`\intextsep` above and below) when `h` permits it and the page has room. If not, the float goes
at the top or bottom of the page. If neither is possible, the float is deferred. A float of a
type that has deferred floats is also deferred, and a float of a type that has floats at the
bottom of the page can go only to the bottom. When the room of the page changes, the page so far
goes back to the contributions. There, it is built again with the new goal, as LaTeX's output
routine gives it back. -/
def Builder.placeFloat (b : Builder) (p : PageParams) (i : Nat) : Builder := Id.run do
  let fp := p.fp
  let b := { b with contrib := b.contrib.pop }
  let some f := p.floats[i]? | return b
  let fl := b.fl
  let textMin := fracOf fp.textFraction p.vsize + fl.textFloatsHeight
  let req := max b.hs.total textMin + f.size
  let sameKind := fun (j : Nat) => (p.floats[j]?.map FloatSpec.kind) == some f.kind
  let blocked := fl.deferred.any sameKind
  let restart := fun (b : Builder) (fl : FloatSt) (here : Array VNode) =>
    ({ contrib := b.contrib ++ here.reverse ++ b.page.reverse, pages := b.pages, fl,
       vsize := fl.colRoom } : Builder)
  if fl.colRoom > req && fl.colNum > 0 && !blocked then
    if f.here && fl.colRoom > req + fp.inTextSep.width && !fl.bot.any sameKind then
      let fl := { fl with colNum := fl.colNum - 1, mid := fl.mid.push i,
                          textFloatsHeight := fl.textFloatsHeight + f.size +
                            2 * fp.inTextSep.width }
      let back := match f.unskip with
        | some g =>
          let neg : Glue := { g with width := -g.width, stretch := -g.stretch, shrink := -g.shrink }
          #[VNode.glue neg 0]
        | none => #[]
      let here := #[VNode.penalty f.penalty, .glue fp.inTextSep 0, .mark "@float", f.box,
        .penalty 0, .glue fp.inTextSep 0] ++ back ++ #[.penalty 10000]
      return restart b fl here
    match Builder.startPage.topOrBottom p fl f i req with
    | some fl => return restart b fl #[.penalty f.penalty, .penalty 10000]
    | none => pure ()
  return { b with fl := { fl with deferred := fl.deferred.push i },
                  contrib := b.contrib ++ #[.penalty 10000, .penalty f.penalty] }

/-- Puts out every deferred float on pages of floats (LaTeX's `\clearpage`). When no text came
to the page, the floats already given to its top or bottom also go on these pages. The page
after them starts with the whole text height, because it has none of these floats. Its
`\maxdepth` stays 0 if one of them was at the bottom (`FloatSt.zeroMaxDepth`). -/
def Builder.flushFloats (b : Builder) (p : PageParams) : Builder := Id.run do
  let zeroMaxDepth := b.fl.zeroMaxDepth
  let mut b := b
  let mut deferred := (b.fl.top ++ b.fl.bot ++ b.fl.deferred).qsort (· < ·)
  for _ in [0:deferred.size + 1] do
    if deferred.isEmpty then break
    let (taken, rest, _) := Builder.startPage.takeFloatPage p deferred true
    b := { b with pages := b.pages.push { items := #[], size := p.vsize, floatPage := taken } }
    deferred := rest
  b := b.startPage p #[]
  return { b with fl := { b.fl with zeroMaxDepth } }

/-- Cuts the page at the best break (TeX's `fire_up`). The result has:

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
  -- the material of each class, in order
  let classes := ins.foldl (init := #[]) fun acc (c, _) =>
    if acc.contains c then acc else acc.push c
  let merged := classes.map fun c =>
    (c, ins.foldl (init := #[]) fun acc (c', m) => if c' == c then acc ++ m else acc)
  let page : PageOut :=
    { items, size := b.bestSize, inserts := merged, penalty, top := b.fl.top,
      bottom := b.fl.bot }
  let nb : Builder := { contrib := contrib ++ held.reverse, pages := b.pages.push page }
  return nb.startPage p b.fl.deferred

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
  | .mark "@pagedepth" =>
    -- `\vskip -\pagedepth` (LaTeX's `\newpage`): the depth of the page's last box, as far
    -- as `\maxdepth` lets it count; nothing on a page with bottom floats (as LuaLaTeX shows:
    -- the output routine that placed them gave the page back after its last box)
    -- A skip after a list clears the accumulated page depth but preserves the depth
    -- of its last box. A rule resets that depth.
    let mut depth := 0
    if b.boxThere && b.fl.bot.isEmpty then
      for i in [0:b.page.size] do
        let some n := b.page[b.page.size - 1 - i]? | break
        if let .rule .. := n then break
        if n.isBox then
          depth := max 0 (min b.maxDepth n.depth)
          break
    let g := VNode.glue { width := -depth } 0
    return { b with contrib := b.contrib.pop.push g }
  | .mark "@clearpage" =>
    if !b.page.all VNode.silent then return b.contribute n
    return { b with contrib := b.contrib.pop }.flushFloats p
  | .mark "@notop" =>
    -- the title of a document: no float goes to the top of its page (LaTeX's `\maketitle` sets
    -- `\@topnum` to zero)
    return { b with fl := { b.fl with topNum := 0 } }.contribute n
  | .label _ | .mark _ => return b.contribute n
  | .ins .. => return b.insert p n
  | .float i => return b.placeFloat p i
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
include the boxes of floats set here (each follows a `@float` mark) or the material of
insertions. -/
def boxSizes (items : Array VNode) : Array (Int × Int × Int) := Id.run do
  let mut out := #[]
  let mut skip := false
  for n in items do
    match n with
    | .mark "@float" => skip := true
    | .hbox .. | .vbox .. | .rule .. =>
      if skip then skip := false else out := out.push (n.extent, n.height, n.depth)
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

/-- The loop of the page builder (see `buildPages`). -/
def buildPagesCore (items : Array VNode) (p : PageParams) :
    Except String (Array PageOut) := Id.run do
  let mut b : Builder := ({ contrib := items.reverse } : Builder).startPage p #[]
  for _ in [0:p.maxSteps] do
    if b.contrib.isEmpty then
      if b.page.isEmpty || !b.boxThere then
        return .ok (if b.fl.deferred.isEmpty then b.pages else (b.flushFloats p).pages)
      -- the end of the document: what is left forces a page
      b := { b with contrib := #[.penalty (-10000)] }
    else b := b.step p
  return .error "page builder: too many steps"

/-- Builds the pages of a contribution list (`items` in order). TeX's page builder runs until
the list is used up. At the end, the last page is cut as `\end` cuts it: a page with material
left is cut with a forced break. The result is the pages in order, or an error when the step
cap is reached. The result is checked before it is returned (`pagesPartition`,
`buildPages_boxes`). The check is that the boxes on the pages have the sizes of the boxes of
the list, in order. -/
def buildPages (items : Array VNode) (p : PageParams) :
    Except String (Array PageOut) :=
  match buildPagesCore items p with
  | .ok pages =>
    if pagesPartition items pages then .ok pages
    else .error "page builder: the pages do not hold the list's boxes"
  | .error e => .error e

end LeAnTeX.Doc
