/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.Pack

/-!
# Vertical lists

TeX's vertical lists: boxes from top to bottom, with glue, kerns and penalties between them.
TeX's main vertical list and the pages that TeX builds from it have this form. Lengths are in
sp.

* `VNode`: an item of a vertical list. A horizontal box holds an `HNode` list with its glue
  setting. (Each line of a paragraph is a horizontal box.) A vertical box holds a vertical
  list. An insertion holds the material of a footnote. `label` and `float` are what LaTeX keeps
  in the list for a `\label` and for a floating figure or table. These two items are resolved
  when the page is built.
* `vpack`: TeX's `vpack`. It puts a vertical list in a box of a given height (or its natural
  height). It limits the depth to a maximum and sets the glue as TeX sets it.
* `appendBox`: TeX's `append_to_vlist`. It adds a box below the list, with the interline glue
  (`\baselineskip`, `\lineskip`, `\lineskiplimit`) from the depth of the previous box.
* `positions`: the position of every item of a set vertical list, as TeX's `vlist_out` places
  it. The stretch or shrink of the glue is accumulated, and the running total is rounded.

## Implementation notes

TeX's glue orders are 0 (finite), 1 (`fil`), 2 (`fill`) and 3 (`filll`), as in `Glue`. A glue
ratio is the quotient rounded to single precision, as LuaTeX stores it (`ratio32`).
-/

namespace LeAnTeX.Doc

open LeAnTeX.Text

/-- An item of a vertical list. -/
inductive VNode where
  /-- A horizontal box: its width, height, depth, shift right, content and glue setting. -/
  | hbox (width height depth shift : Int) (content : Array HNode) (glue : GlueSet)
  /-- A vertical box: its width, height, depth, shift right, content and glue setting. -/
  | vbox (width height depth shift : Int) (content : Array VNode) (glue : GlueSet)
  /-- Glue, with LuaTeX's subtype (0 user glue, 1 `\lineskip`, 2 `\baselineskip`, 3
  `\parskip`, 10 `\topskip`). -/
  | glue (g : Glue) (subtype : Nat)
  /-- A kern. -/
  | kern (width : Int)
  /-- A penalty. -/
  | penalty (p : Int)
  /-- A rule: its width (`none` for the width of the box it is in), height and depth. -/
  | rule (width : Option Int) (height depth : Int)
  /-- An insertion of class `n`. LaTeX's footnotes are class 254 here. The insertion holds its
  material, the `\splittopskip` and `\splitmaxdepth` that apply, and its `\floatingpenalty`. -/
  | ins (n : Nat) (content : Array VNode) (splitTop : Glue) (splitMaxDepth : Int)
      (floatCost : Int)
  /-- Where a `\label` (or another reference to the page) was set: its key. -/
  | label (key : String)
  /-- A floating figure or table: its index in the document's table of floats. -/
  | float (index : Nat)
  /-- A mark: a heading's text for running heads. -/
  | mark (text : String)
  deriving Inhabited

namespace VNode

/-- The height of an item when a vertical list stacks it. This is the height of a box or a
rule, and 0 for other items. -/
def height : VNode → Int
  | hbox _ h _ _ _ _ | vbox _ h _ _ _ _ | rule _ h _ => h
  | _ => 0

/-- The depth of an item: the depth of a box or a rule, and 0 for other items. -/
def depth : VNode → Int
  | hbox _ _ d _ _ _ | vbox _ _ d _ _ _ | rule _ _ d => d
  | _ => 0

/-- The width of an item with its shift, that is, the part of the box width that the item
uses. -/
def extent : VNode → Int
  | hbox w _ _ s _ _ | vbox w _ _ s _ _ => w + s
  | rule (some w) _ _ => w
  | _ => 0

/-- `true` if the item is a box or a rule (TeX's `hlist`, `vlist` and `rule` nodes). -/
def isBox : VNode → Bool
  | hbox .. | vbox .. | rule .. => true
  | _ => false

/-- `true` if TeX discards the item after a page break, that is, for glue, kerns and
penalties. -/
def discardable : VNode → Bool
  | glue .. | kern _ | penalty _ => true
  | _ => false

/-- The first character of the key of an anchor that only the page numbering reads
(`PageOp`). A label of the source cannot have this character. -/
def silentPrefix : Char := '\n'

/-- `true` for an item that records something about the page and that TeX does not have in its
list: the anchor of a `PageOp`, and the mark `@notop` of the title. The commands that look at
the last item of a list, and the breakpoints of the page builder, look past such an item. -/
def silent : VNode → Bool
  | label k => k.toList.head? == some silentPrefix
  | mark t => t == "@notop"
  | _ => false

/-- The last item before index `n` of a list that is not silent. -/
def lastBefore? (l : Array VNode) (n : Nat) : Option VNode := Id.run do
  for i in [0:min n l.size] do
    let some x := l[min n l.size - 1 - i]? | break
    if !x.silent then return some x
  return none

/-- How deep lists are nested in an item: 0 for an item that holds no list. The lists of a
horizontal box count too. -/
def nesting : VNode → Nat
  | hbox _ _ _ _ c _ => listLevels c
  | vbox _ _ _ _ c _ | ins _ c _ _ _ =>
    1 + c.attach.foldl (fun m ⟨n, _⟩ => max m n.nesting) 0
  | _ => 0

/-- The levels of a vertical list and of the lists nested in it (see `listLevels`). -/
def levels (l : Array VNode) : Nat := l.foldl (fun m n => max m n.nesting) 0 + 1

end VNode

/-- The mark that `\newpage` leaves: it has the `\prevdepth` of the list there. -/
def prevDepthMark (depth : Int) : String := "@prevdepth" ++ toString depth

/-- The `\prevdepth` in the mark of a `\newpage`. -/
def prevDepthMark? (t : String) : Option Int :=
  if t.startsWith "@prevdepth" then (t.drop 10).toString.toInt? else none

/-- The anchors (labels) in a vertical list and in the lists nested in it, to a depth of `fuel`
levels. -/
def anchorsOf (items : Array VNode) : Nat → Array String
  | 0 => #[]
  | fuel + 1 => items.foldl (init := #[]) fun acc n => match n with
    | .label k => acc.push k
    | .vbox _ _ _ _ c _ => acc ++ anchorsOf c fuel
    | .ins _ c _ _ _ => acc ++ anchorsOf c fuel
    | _ => acc

/-- The natural measures of a vertical list, as TeX's `vpack` takes them:

* the natural height (the heights and depths of the boxes, glue and kerns, but not the depth
  of the last box)
* the stretch and shrink in each order
* the depth of the last item
* the widest item. -/
structure VMeasure where
  /-- The natural height, without the depth of the last item. -/
  height : Int := 0
  /-- The depth of the last item (0 after glue or a kern). -/
  depth : Int := 0
  /-- The stretch, by order. -/
  stretch : Array Int := #[0, 0, 0, 0]
  /-- The shrink, by order. -/
  shrink : Array Int := #[0, 0, 0, 0]
  /-- The widest item, its shift included. -/
  width : Int := 0
  deriving Inhabited

/-- The measures of a vertical list (TeX's `vpack`, before the glue is set). -/
def vmeasure (items : Array VNode) : VMeasure := Id.run do
  let mut m : VMeasure := {}
  for n in items do
    match n with
    | .hbox .. | .vbox .. | .rule .. =>
      m := { m with height := m.height + m.depth + n.height, depth := n.depth,
                    width := max m.width n.extent }
    | .glue g _ =>
      m := { m with height := m.height + m.depth + g.width, depth := 0,
                    stretch := m.stretch.modify g.stretchOrder (· + g.stretch),
                    shrink := m.shrink.modify g.shrinkOrder (· + g.shrink) }
    | .kern w => m := { m with height := m.height + m.depth + w, depth := 0 }
    | _ => pure ()
  return m

/-- A set vertical box (TeX's `vpack`). It has its width, height, depth, content and glue
setting. It also has the badness of the setting. -/
structure VBox where
  /-- The width. -/
  width : Int
  /-- The height. -/
  height : Int
  /-- The depth. -/
  depth : Int
  /-- The content. -/
  content : Array VNode
  /-- The glue setting. -/
  glue : GlueSet
  /-- The badness of the setting (TeX's `badness`). It is 0 for a natural setting or a setting
  in infinite glue. If the necessary shrink is more than the total shrink, this code does not
  use TeX's 1000000. The badness is then the badness of the total. -/
  badness : Int := 0
  deriving Inhabited

/-- The highest order with nonzero stretch (or shrink) among four totals. -/
def highestOrder (totals : Array Int) : Nat :=
  if totals.getD 3 0 != 0 then 3 else if totals.getD 2 0 != 0 then 2
  else if totals.getD 1 0 != 0 then 1 else 0

/-- TeX's `vpack`: `items` in a box of height `target` (`none` for the natural height). The
depth is limited to `maxDepth`, and the excess moves into the height, as in TeX. The glue is set
in the highest order that has stretch (or shrink). Finite shrink is never more than its
total. -/
def vpack (items : Array VNode) (target : Option Int := none)
    (maxDepth : Int := 1073741823) : VBox :=
  let m := vmeasure items
  let (natural, depth) := if m.depth > maxDepth then (m.height + m.depth - maxDepth, maxDepth)
    else (m.height, m.depth)
  let h := target.getD natural
  let x := h - natural
  let glue : GlueSet :=
    if x > 0 then
      let o := highestOrder m.stretch
      let s := m.stretch.getD o 0
      if s != 0 then { sign := 1, order := o, ratio := ratio32 x s } else {}
    else if x < 0 then
      let o := highestOrder m.shrink
      let s := m.shrink.getD o 0
      if s == 0 then {}
      else if o == 0 && -x > s then { sign := 2, order := 0, ratio := 1 }
      else { sign := 2, order := o, ratio := ratio32 (-x) s }
    else {}
  let bad :=
    if x > 0 then
      if highestOrder m.stretch != 0 then 0 else badness x (m.stretch.getD 0 0)
    else if x < 0 then
      if highestOrder m.shrink != 0 then 0 else badness (-x) (m.shrink.getD 0 0)
    else 0
  { width := m.width, height := h, depth, content := items, glue, badness := bad }

/-- The box as a list item. -/
def VBox.toNode (b : VBox) (shift : Int := 0) : VNode :=
  .vbox b.width b.height b.depth shift b.content b.glue

/-- The interline parameters: `\baselineskip`, `\lineskip`, `\lineskiplimit`. -/
structure Interline where
  /-- `\baselineskip`. -/
  baselineSkip : Glue := { width := 12 * 65536 }
  /-- `\lineskip`. -/
  lineSkip : Glue := { width := 65536 }
  /-- `\lineskiplimit`. -/
  lineSkipLimit : Int := 0
  deriving Inhabited

/-- The value of `\prevdepth` that stops interline glue (TeX's `ignore_depth`, -1000 pt). -/
def ignoreDepth : Int := -65536000

/-- The interline glue of TeX's `append_to_vlist`, for a box of `height` below a list whose
last box has depth `prevDepth`. The glue is `\baselineskip` minus the depth and the height. If
that is less than `\lineskiplimit`, the glue is `\lineskip`. The result is `none` if
`prevDepth` is `ignoreDepth` or less. -/
def interlineGlue (p : Interline) (prevDepth height : Int) : Option VNode :=
  if prevDepth ≤ ignoreDepth then none
  else
    let d := p.baselineSkip.width - prevDepth - height
    if d < p.lineSkipLimit then some (.glue p.lineSkip 1)
    else some (.glue { p.baselineSkip with width := d } 2)

/-- Appends a box (TeX's `append_to_vlist`). The function adds the interline glue first
(`interlineGlue`), then the box. It returns the list and the new `\prevdepth`, which is the
depth of the box. -/
def appendBox (list : Array VNode) (p : Interline) (prevDepth : Int) (b : VNode) :
    Array VNode × Int :=
  let list := match interlineGlue p prevDepth b.height with
    | some g => list.push g
    | none => list
  (list.push b, b.depth)

/-- A float rounded to the nearest integer, in the range ±2³⁰ (the bound of TeX's
`vet_glue`). -/
def roundGlue (v : Float) : Int :=
  let v := if v > 1073741823 then 1073741823 else if v < -1073741823 then -1073741823 else v
  let r := (v.abs + 0.5).floor
  let n : Int := r.toUInt64.toNat
  if v < 0 then -n else n

/-- The sizes of the glue items of a box set with `g`, in order, from the specifications of
the glue items. This follows TeX's `vlist_out` and `hlist_out`: the stretch or shrink of the
set order is accumulated, and the running total is rounded. -/
def glueSizes (g : GlueSet) (glues : Array Glue) : Array Int := Id.run do
  let mut out := #[]
  let mut total : Float := 0
  let mut done : Int := 0
  for gl in glues do
    let mut w := gl.width
    if g.sign == 1 && gl.stretchOrder == g.order then
      total := total + Float.ofInt gl.stretch
      let now := roundGlue (g.ratio * total)
      w := w + now - done
      done := now
    else if g.sign == 2 && gl.shrinkOrder == g.order then
      total := total - Float.ofInt gl.shrink
      let now := roundGlue (g.ratio * total)
      w := w + now - done
      done := now
    out := out.push w
  return out

/-- The positions of the items of a vertical box set with `g` (TeX's `vlist_out`). For each
item, the result is the distance of its top below the top of the box. The baseline of a box is
its top plus its height. -/
def positions (items : Array VNode) (g : GlueSet) : Array Int := Id.run do
  let glues := items.filterMap fun n => match n with | .glue gl _ => some gl | _ => none
  let sizes := glueSizes g glues
  let mut out := #[]
  let mut y : Int := 0
  let mut k := 0
  for n in items do
    out := out.push y
    match n with
    | .hbox .. | .vbox .. | .rule .. => y := y + n.height + n.depth
    | .glue .. =>
      y := y + sizes.getD k 0
      k := k + 1
    | .kern w => y := y + w
    | _ => pure ()
  return out

end LeAnTeX.Doc
