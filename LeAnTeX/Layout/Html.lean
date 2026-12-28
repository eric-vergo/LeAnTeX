/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Layout.Common

/-!
# Lists of atoms

KaTeX's `buildExpression`. It lays out a list of parse nodes side by side. It applies the rules
of TeX for binary operators (TeXbook Appendix G, rules 5 and 6). It also applies the spacing
between atom classes (rule 20, the table on page 170).

## Main definitions

* `BuildCtx`: the function that the builder of a construct calls back, that is, the layout of
  a node in given options.
* `RealGroup`: the kind of a list, that is, a group of its own, a part of a group, or the whole
  formula.
* `buildExpressionWith`: KaTeX's `buildExpression`, with a given function that lays out one
  node.
* `getTypeOfDomTree`, `makeNullDelimiter`: helper functions that some builders share.

## Implementation notes

KaTeX inserts the spaces with a walk over the boxes that it laid out. A callback of the walk
changes classes and puts glue into the array that holds the previous box. The walk goes down
into document fragments, links and `enclosing` spans.

LeAnTeX does the walk in a different way:

1. The walk makes a list of the boxes that it visits, with their paths.
2. It decides the class changes and the insertions on that list.
3. It applies the changes to the tree. Class changes come first. Then the insertions come,
   deepest first and from right to left. Thus an earlier edit does not make a recorded path
   incorrect.

## References

* KaTeX's `src/buildHTML.ts` and `src/spacingData.ts` (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX

/-- The kind of a list: a group of its own (`true`), a part of a group, or the whole formula.

* No spaces are inserted in a part of a group (`false`), as for the body of `\color`.
* In the whole formula (`"root"`), `\newline` starts the line again. -/
inductive RealGroup where
  /-- Part of a group. -/
  | no
  /-- A group of its own. -/
  | yes
  /-- The whole formula. -/
  | root
  deriving BEq, Inhabited

/-- The function that a builder calls back (KaTeX's `buildGroup`). It lays out one node in the
given options. When `baseOptions` (the options of the parent) has a different size, the result
is wrapped in a size change. -/
structure BuildCtx where
  /-- Lays out a node. The arguments are the node, its options and the options of the parent. -/
  group : Node → Options → Option Options → BuildM Box

/-- The atom class of a box (`getTypeOfDomTree`). This is its first class, if that class is
one of the eight atom classes. -/
def atomType (classes : Array String) : Option String :=
  match classes[0]? with
  | some c => if ["mord", "mop", "mbin", "mrel", "mopen", "mclose", "mpunct",
      "minner"].contains c then some c else none
  | none => none

/-- `true` if a box is a partial group into which the spacing walk goes down
(`checkPartialGroup`). -/
def isPartialGroup (b : Box) : Bool :=
  b.kind == .fragment || b.kind == .anchor || (b.kind == .span && b.hasClass "enclosing")

/-- The box at the left or the right end of a box, through partial groups
(`getOutermostNode`). -/
def outermost (b : Box) (right : Bool) : Box := Id.run do
  let mut cur := b
  -- each step goes one level down; the depth of a box tree bounds the steps
  for _ in [0:1 <<< 16] do
    if isPartialGroup cur then
      let next := if right then cur.children.back? else cur.children[0]?
      match next with
      | some c => cur := c
      | none => break
    else break
  return cur

/-- The atom class of a box, seen from one side (`getTypeOfDomTree` with a side). -/
def getTypeOfDomTree (b : Box) (side : Option Bool := none) : Option String :=
  match side with
  | some right => atomType (outermost b right).classes
  | none => atomType b.classes

/-- The space in mu between atoms of two classes, in display and text style (`spacings`). -/
def atomSpacing (left right : String) : Option Nat :=
  match left, right with
  | "mord", "mop" | "mord", "minner" => some 3
  | "mord", "mbin" => some 4
  | "mord", "mrel" => some 5
  | "mop", "mord" | "mop", "mop" | "mop", "minner" => some 3
  | "mop", "mrel" => some 5
  | "mbin", "mord" | "mbin", "mop" | "mbin", "mopen" | "mbin", "minner" => some 4
  | "mrel", "mord" | "mrel", "mop" | "mrel", "mopen" | "mrel", "minner" => some 5
  | "mclose", "mop" | "mclose", "minner" => some 3
  | "mclose", "mbin" => some 4
  | "mclose", "mrel" => some 5
  | "mpunct", "mrel" => some 5
  | "mpunct", _ =>
    if ["mord", "mop", "mopen", "mclose", "mpunct", "minner"].contains right then some 3
    else none
  | "minner", "mbin" => some 4
  | "minner", "mrel" => some 5
  | "minner", _ =>
    if ["mord", "mop", "mopen", "mpunct", "minner"].contains right then some 3 else none
  | _, _ => none

/-- The space between atoms in script and scriptscript style (`tightSpacings`). -/
def tightAtomSpacing (left right : String) : Option Nat :=
  match left, right with
  | "mord", "mop" | "mop", "mord" | "mop", "mop" | "mclose", "mop" | "minner", "mop" => some 3
  | _, _ => none

/-- A null delimiter: an empty span 0.12 em wide at the base size (`makeNullDelimiter`). -/
def makeNullDelimiter (o : Options) (classes : Array String) : Box :=
  makeSpan (classes ++ #["nulldelimiter"] ++ o.baseSizingClasses)

/-! ### The medium space of a line -/

/-- The medium space of a line of a formula, in em: 4mu in text style (TeX's `\medmuskip`). -/
def mediumSpaceWidth : Em := Em.ofRatio 4 18

/-- Changes the medium spaces of a line of a formula with `f`, and collects them. The walk goes
from the box of the formula through the boxes of its bases and the parts of a group. It does not go
into the boxes of atoms, because glue there is set. `fuel` is the limit of the nesting. -/
def walkMediumSpaces (f : Em → StateM Em Em) : Nat → Box → StateM Em Box
  | 0, b => return b
  | fuel + 1, b => do
    let children ← b.children.mapM fun c => do
      if c.classes == #["mspace"] && c.children.isEmpty then
        let w := match c.style.get? "marginRight" with
          | some (.em w) => w
          | _ => 0
        if w == mediumSpaceWidth then return c.setStyle "marginRight" (← f w) else return c
      else if isPartialGroup c || c.hasClass "katex" || c.hasClass "katex-html" ||
          c.hasClass "katex-base" then walkMediumSpaces f fuel c
      else return c
    return { b with children }

/-- The sum of the medium spaces on the line of a formula. This is the length that the line can
shrink by: the shrink of TeX's `\medmuskip` is its width, and the other spaces do not shrink. -/
def Box.mediumSpace (b : Box) : Em :=
  ((walkMediumSpaces (fun w => do modify (· + w); return w) (1 <<< 16) b).run 0).2

/-- The box of a formula with the medium spaces of its line made narrower by `less` together, or by
all of their width when `less` is more than that. The running total is rounded, as TeX rounds the
glue of a box. -/
def Box.shrinkMediumSpace (b : Box) (less : Em) : Box :=
  let all := b.mediumSpace
  let less := min less all
  let part := fun (x : Em) => Em.roundDiv (x.raw * less.raw) all.raw
  ((walkMediumSpaces (fun w => do
    let before ← get
    set (before + w)
    return ⟨w.raw - (part (before + w) - part before)⟩) (1 <<< 16) b).run 0).1

/-! ### The spacing walk -/

/-- A box that the spacing walk visits: its path through partial groups, its classes, and if
it is a space or a line break. -/
structure WalkLeaf where
  /-- Indices from the list down to the box. -/
  path : Array Nat
  /-- The classes of the box. -/
  classes : Array String
  /-- An `mspace` box. The rules skip it, but glue can follow it. -/
  isSpace : Bool
  /-- A `\newline`. -/
  isNewline : Bool
  /-- `true` if the box has `mtight`. -/
  tight : Bool
  deriving Inhabited

/-- The boxes of a list in the order of the walk, which goes down into partial groups. `fuel`
is the limit of the nesting. -/
def walkLeaves : Nat → Array Box → Array Nat → Array WalkLeaf
  | 0, _, _ => #[]
  | fuel + 1, xs, pre => Id.run do
    let mut out := #[]
    for h : i in [0:xs.size] do
      let b := xs[i]
      if isPartialGroup b then
        out := out ++ walkLeaves fuel b.children (pre.push i)
      else
        out := out.push
          { path := pre.push i, classes := b.classes, isSpace := b.hasClass "mspace",
            isNewline := b.hasClass "katex-newline", tight := b.hasClass "mtight" }
    return out

/-- Applies `f` to the array of children at `path` (the list itself for the empty path). -/
def modifyArrayAt (xs : Array Box) : List Nat → (Array Box → Array Box) → Array Box
  | [], f => f xs
  | i :: rest, f =>
    if h : i < xs.size then
      let b := xs[i]
      xs.set i { b with children := modifyArrayAt b.children rest f }
    else xs

/-- Applies `f` to the box at `path`. -/
def modifyBoxAt (xs : Array Box) (path : Array Nat) (f : Box → Box) : Array Box :=
  match path.back? with
  | some i => modifyArrayAt xs path.pop.toList fun ys => ys.modify i f
  | none => xs

/-- Applies the `mbin` and `mrel` rules (TeXbook rules 5 and 6) and the spacing (rule 20) to a
list (KaTeX's two `traverseNonSpaceNodes` passes). The classes of the boxes before and after the
list are given as assumptions. -/
def insertSpacing (groups : Array Box) (o glueOptions : Options) (isRoot : Bool)
    (before after : String) : BuildM (Array Box) := do
  let leaves := walkLeaves (1 <<< 16) groups #[]
  let n := leaves.size
  -- pass 1: a binary operator after nothing, an operator, a relation, an opening or punctuation,
  -- or before a relation, a closing or punctuation, becomes an ordinary atom
  let leftCancel := ["leftmost", "mbin", "mopen", "mrel", "mop", "mpunct"]
  let rightCancel := ["rightmost", "mrel", "mclose", "mpunct"]
  let mut cls := leaves.map (·.classes)
  let mut prev : Option Nat := none
  let mut prevDummy : Array String := #[before]
  for i in [0:n + 1] do
    let isNext := i == n
    if !isNext && (leaves.getD i default).isSpace then
      if isRoot && (leaves.getD i default).isNewline then
        prev := none
        prevDummy := #["leftmost"]
      continue
    let nodeCls := if isNext then #[after] else (cls.getD i #[])
    let prevCls := match prev with
      | some j => (cls.getD j #[])
      | none => prevDummy
    if prevCls[0]? == some "mbin" && rightCancel.contains (nodeCls[0]?.getD "") then
      match prev with
      | some j => cls := cls.modify j (·.setIfInBounds 0 "mord")
      | none => prevDummy := prevDummy.setIfInBounds 0 "mord"
    else if nodeCls[0]? == some "mbin" && leftCancel.contains (prevCls[0]?.getD "") then
      if !isNext then cls := cls.modify i (·.setIfInBounds 0 "mord")
    prev := if isNext then prev else some i
  -- pass 2: glue between atoms, after the box visited last before the right one
  let mut inserts : Array (Array Nat × Nat × Box) := #[]
  let mut prev2 : Option Nat := none
  let mut prevDummy2 : Array String := prevDummy
  prevDummy2 := #[before]
  let mut insertAfter : Option (Array Nat) := none
  for i in [0:n + 1] do
    let isNext := i == n
    let isSpace := !isNext && (leaves.getD i default).isSpace
    if !isSpace then
      let nodeCls := if isNext then #[after] else (cls.getD i #[])
      let prevCls := match prev2 with
        | some j => (cls.getD j #[])
        | none => prevDummy2
      let tight := !isNext && (leaves.getD i default).tight
      let space := match atomType prevCls, atomType nodeCls with
        | some a, some b => if tight then tightAtomSpacing a b else atomSpacing a b
        | _, _ => none
      if let some mu := space then
        let glue ← makeGlue ⟨mu.toFloat, "mu"⟩ glueOptions
        match insertAfter with
        | some p => inserts := inserts.push (p.pop, (p.back?.getD 0) + 1, glue)
        | none =>
          let frame := if isNext then #[] else (leaves.getD i default).path.pop
          inserts := inserts.push (frame, 0, glue)
      if !isNext then prev2 := some i
    else if isRoot && (leaves.getD i default).isNewline then
      prev2 := none
      prevDummy2 := #["leftmost"]
    if !isNext then insertAfter := some (leaves.getD i default).path
  let _ := o
  -- apply: class changes, then insertions deepest first and right to left
  let mut out := groups
  for i in [0:n] do
    if (cls.getD i #[]) != (leaves.getD i default).classes then
      let c := (cls.getD i #[])
      out := modifyBoxAt out (leaves.getD i default).path fun b => { b with classes := c }
  let sorted := inserts.qsort fun (p, i, _) (q, j, _) =>
    p.size > q.size || (p.size == q.size && (p.toList > q.toList ||
      (p.toList == q.toList && i > j)))
  for (frame, idx, glue) in sorted do
    out := modifyArrayAt out frame.toList fun ys => ys.insertIdxIfInBounds idx glue
  return out

/-- KaTeX's `buildExpression`. It lays out each node and flattens fragments. It merges adjacent
symbols. For a real group, it applies the binary-operator rules and the spacing, with the
classes `surrounding` assumed on each side. -/
def buildExpressionWith (ctx : BuildCtx) (expression : Array Node) (o : Options)
    (isRealGroup : RealGroup) (surrounding : Option String × Option String := (none, none)) :
    BuildM (Array Box) := do
  let mut groups := #[]
  for n in expression do
    let out ← ctx.group n o none
    if out.isFragment then groups := groups ++ out.children else groups := groups.push out
  groups := tryCombineChars groups
  if isRealGroup == .no then return groups
  let glueOptions := match expression with
    | #[.sizing _ _ size _] => o.havingSize size
    | #[.styling _ _ style _ _] => o.havingStyle (MathStyle.ofName style)
    | _ => o
  insertSpacing groups o glueOptions (isRealGroup == .root)
    (surrounding.1.getD "leftmost") (surrounding.2.getD "rightmost")

/-- A node laid out in `o`, or an empty span if there is no node. -/
def BuildCtx.groupOpt (ctx : BuildCtx) (n : Option Node) (o : Options)
    (base : Option Options := none) :
    BuildM Box :=
  match n with
  | some n => ctx.group n o base
  | none => pure (makeSpan)

/-- `buildExpression` through the context. -/
def BuildCtx.expr (ctx : BuildCtx) (expression : Array Node) (o : Options) (isRealGroup : RealGroup)
    (surrounding : Option String × Option String := (none, none)) : BuildM (Array Box) :=
  buildExpressionWith ctx expression o isRealGroup surrounding

end LeAnTeX
