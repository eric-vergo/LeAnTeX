/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.LineBreak

/-!
# Lines from breaks

What TeX does after it chooses the breaks (its `post_line_break` and `hpack`). The result is
the nodes of each line, with `\leftskip` and `\rightskip`. Each line also has the glue setting
that makes the line as long as its line length.

* A line ends at its break:
  * glue at the break is replaced by `\rightskip`
  * a penalty stays
  * a kern stays, with width 0
  * a discretionary ends the line with its `pre` text.

  `\rightskip` ends each line, and `\leftskip` (when not zero) starts it.
* The next line starts with the `post` text of the broken discretionary. If there is no such
  discretionary, the discardable nodes (glue, penalties, explicit kerns) after the break are
  dropped, up to the next break.
* The glue of a line is set as TeX's `hpack` sets it. It is stretched or shrunk in the highest
  order of glue that has a nonzero total, by the ratio of the difference to the total. Finite
  shrink never goes past its total (an overfull line keeps glue set 1). The ratio is a
  `Float`: the quotient of the two integers, rounded to single precision, as LuaTeX stores it.

## Main definitions

* `Line`, `GlueSet`: a line and its glue setting.
* `lineRanges`: the nodes of the input that each line takes, and the nodes that are dropped
  between lines.
* `setLines`: the lines of a paragraph.
* `Line.excess`: how far a line is overfull.
* `lineOfNode`: the line that takes the vertical material made at each node.
-/

namespace LeAnTeX.Text

/-- How the glue of a box is set. It has `sign` (0 natural, 1 stretched, 2 shrunk), the order
of the glue that is set, and the ratio. -/
structure GlueSet where
  /-- 0 natural, 1 stretched, 2 shrunk. -/
  sign : Nat := 0
  /-- The order of the glue that is set. -/
  order : Nat := 0
  /-- The ratio. -/
  ratio : Float := 0
  deriving Inhabited, Repr

/-- A line of a paragraph. -/
structure Line where
  /-- Its nodes, `\leftskip` and `\rightskip` included. -/
  nodes : Array HNode
  /-- Its length (`\hsize`, or the length from the hanging indentation or from
  `\parshape`). -/
  width : Int
  /-- Its indentation from the left margin. -/
  indent : Int
  /-- Its natural width. -/
  natural : Int
  /-- Its height. -/
  height : Int
  /-- Its depth. -/
  depth : Int
  /-- The glue setting. -/
  glue : GlueSet
  deriving Inhabited

/-- `x / s`, calculated in double precision and rounded to single precision, as LuaTeX stores
a glue ratio (a 32-bit float). -/
def ratio32 (x s : Int) : Float := (Float.ofInt x / Float.ofInt s).toFloat32.toFloat

/-- The glue setting of a list in a box `width` long (TeX's `hpack`). It comes from the natural
width of the list and its totals of stretch and shrink of each order. -/
def hpackGlue (natural width : Int) (stretch shrink : Array Int) : GlueSet :=
  let x := width - natural
  let order (a : Array Int) : Nat :=
    if a[3]?.getD 0 != 0 then 3 else if a[2]?.getD 0 != 0 then 2
    else if a[1]?.getD 0 != 0 then 1 else 0
  if x == 0 then {}
  else if x > 0 then
    let o := order stretch
    let s := stretch[o]?.getD 0
    if s != 0 then { sign := 1, order := o, ratio := ratio32 x s }
    else { order := o }
  else
    let o := order shrink
    let s := shrink[o]?.getD 0
    -- TeX sets the ratio to 1 for an overfull list even when it has no shrink to set
    if s == 0 then { order := o, ratio := if o == 0 then 1 else 0 }
    else if s < -x && o == 0 then { sign := 2, order := o, ratio := 1 }
    else { sign := 2, order := o, ratio := ratio32 (-x) s }

/-- The natural width, the stretch and shrink of each order, the height and the depth of a
list of nodes. -/
def measure (nodes : Array HNode) : Int × Array Int × Array Int × Int × Int :=
  nodes.foldl (init := (0, #[0, 0, 0, 0], #[0, 0, 0, 0], 0, 0)) fun (w, st, sh, h, d) n =>
    let (st, sh) := match n with
      | .glue g _ =>
        (st.modify g.stretchOrder (· + g.stretch), sh.modify g.shrinkOrder (· + g.shrink))
      | _ => (st, sh)
    let (h, d) := match n with
      | .disc _ _ _ r _ => r.foldl (init := (h, d)) fun (h, d) m => (max h m.height, max d m.depth)
      | _ => (max h n.height, max d n.depth)
    (w + n.width, st, sh, h, d)

/-- How far a line is overfull, as TeX's `hpack` reports it: its natural width less its length and
less its total shrink. The result is 0 for a line that fits, or that has infinite shrink. TeX
reports only an excess above `\hfuzz`. This is the exact excess. -/
def Line.excess (l : Line) : Int :=
  if l.natural ≤ l.width then 0
  else
    let (_, _, shrink, _, _) := measure l.nodes
    if shrink.any (· != 0) (start := 1) then 0
    else max 0 (l.natural - l.width - shrink[0]?.getD 0)

/-- `pruneFrom` with at most `fuel` steps. -/
def pruneGo (items : Array HNode) (stop : Nat) : Nat → Nat → Nat
  | 0, k => k
  | fuel + 1, k =>
    if k ≥ stop then k
    else match items[k]? with
      | some n => if n.discardable then pruneGo items stop fuel (k + 1) else k
      | none => k

/-- The first index at or after `j` that holds a node that a line keeps at its start (TeX's
pruning after a break). The search stops at `stop` (the next break) and at the end of the
list. -/
def pruneFrom (items : Array HNode) (j stop : Nat) : Nat := pruneGo items stop items.size j

/-- The start of the line after a break at node `b`, when the next break is at `next`. The line
starts after the break and after the nodes pruned there (no nodes are pruned after a
discretionary with a `post` text). -/
def nextStart (items : Array HNode) (b next : Nat) : Nat :=
  match items[b]? with
  | some (.disc _ _ po _ _) => if po.isEmpty then pruneFrom items (b + 1) next else b + 1
  | some (.glue ..) | some (.penalty _) | some (.kern ..) => pruneFrom items (b + 1) next
  | _ => b + 1

/-- For each line, the range of input nodes that it holds, from the breaks in increasing order.
The range is `start`, `stop`, where `stop` is the index of the break of the line. The first line
starts at 0. Each later line starts where `nextStart` puts it. -/
def lineRanges (items : Array HNode) (breaks : Array Nat) : Array (Nat × Nat) :=
  Array.ofFn fun (k : Fin breaks.size) =>
    (match k.val with
      | 0 => 0
      | j + 1 => nextStart items (breaks[j]?.getD 0) breaks[k],
     breaks[k])

/-- For each position in the list up to the last break, the line that takes the vertical material
made before that node. This is the first line whose break is at or after the node. A break removes
glue and penalties from the start of the next line. Material made in them goes with the line before,
as LuaTeX moves a `\vadjust` there. `ranges` comes from `lineRanges`. The time is linear in the
list. -/
def lineOfNode (ranges : Array (Nat × Nat)) : Array Nat := Id.run do
  let mut out := #[]
  for h : k in [0:ranges.size] do
    let (a, b) := ranges[k]
    for i in [out.size:b + 1] do
      out := out.push (if k > 0 && i < a then k - 1 else k)
  return out

/-- The lines of a paragraph broken at `breaks` (from `breakParagraph`), with their glue set
for their lengths. -/
def setLines (items : Array HNode) (p : Params) (breaks : Array Break) : Array Line := Id.run do
  let ranges := lineRanges items (breaks.map (·.pos))
  let mut out := #[]
  let mut post : Array HNode := #[]
  for h : k in [0:ranges.size] do
    let (a, b) := ranges[k]
    let l := p.prevGraf + k + 1
    let (indent, width) := lineShape p l
    let body := post ++ items.extract a b
    let (ending, nextPost) := match items[b]? with
      | some (.glue ..) => (#[], #[])
      | some (.kern _ kk) => (#[HNode.kern 0 kk], #[])
      | some (.disc _ pr po _ _) => (pr, po)
      | some n => (#[n], #[])
      | none => (#[], #[])
    post := nextPost
    let ls := if p.leftSkip == ({} : Glue) then #[] else #[HNode.glue p.leftSkip 8]
    let nodes := ls ++ body ++ ending ++ #[HNode.glue p.rightSkip 9]
    let (natural, st, sh, ht, dp) := measure nodes
    let line : Line :=
      { nodes, width, indent, natural, height := ht, depth := dp,
        glue := hpackGlue natural width st sh }
    out := out.push line
  return out
where
  /-- The indentation and length of line `l` (hanging indentation or `\parshape`). -/
  lineShape (p : Params) (l : Nat) : Int × Int :=
    if !p.parShape.isEmpty then
      (p.parShape[l - 1]?.getD ((p.parShape.back?).getD (0, p.hsize)))
    else if p.hangIndent == 0 then (0, p.hsize)
    else
      let special := if p.hangAfter < 0 then l ≤ p.hangAfter.natAbs else l > p.hangAfter.natAbs
      if !special then (0, p.hsize)
      else (if p.hangIndent ≥ 0 then p.hangIndent else 0, p.hsize - p.hangIndent.natAbs)

end LeAnTeX.Text
