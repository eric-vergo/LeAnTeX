/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Label
import LeAnTeX.Backend.Svg
import LeAnTeX.Backend.SvgPath
import LeAnTeX.Layout.Build
import LeAnTeX.Parse.Parser

/-!
# The parts of a label

The glyphs and the groups of a typeset label, each with a stable name, its box and its outline.
A program that animates a formula uses them: it draws the glyphs one after the other, it
colors or moves one part, and it changes one formula into another while the parts that the two
have in common stay.

## Parts

`Label.parts` gives the parts of a label in order (from left to right, a group before the parts
in it). A part is one of these:

* **A leaf**: one item of the display list. Its kind is `glyph`, `rule`, `path` or `image`,
  as the item. The glyphs of text and of formulas, fraction bars, radical signs and stretchy
  arrows are leaves.
* **A group**: a node of the parse tree of a formula that draws more than one item, such as a
  fraction, a base with its exponent, or the material of `\htmlId`.

A node that draws one item is one part: a leaf with the source text of the node (the `x` of
`x^2`). An item that a group draws itself is a leaf in that group (the bar of a fraction, each
letter of `\sin`).

Each part has these fields (`Label.Part`):

* `id`: its name, which no other part of the label has (see below).
* `kind`, and `node`: the KaTeX type of its parse node (`genfrac`, `supsub`, `mathord`, …).
* `tag` and `data`: the name that `\htmlId` gave, and the pairs of `\htmlData`.
* `path`: its position in the parse tree.
* `source` and `text`: the range of its source in the text of the label, in characters, and
  that text.
* `box`: the smallest rectangle that contains the control points of its outline, in scaled
  points. For a group, this is the box of all its leaves.
* `items`: the range of items of the display list that it covers. For a group, this is from
  its first item to its last. `leafCount` is the number of items of the group. The items of a
  group are consecutive, and the two agree, in all formulas of the test corpora but those with
  `\pmb` (which draws a copy of its glyphs first) and with the limits of `\operatorname*`.
* `outline`: for a leaf, its outline as a path. Each coordinate is a whole number of scaled
  points, with `x` to the right and `y` down from the baseline origin of the first line. The
  subpaths and the holes of a glyph are kept as the font has them. The path of one leaf is
  never merged with another. `clip` is the rectangle to which a stretchy image is cut.
* `color`: the color that the formula gave to a leaf.
* `parent`: the index of the group that it is in.

The outline of a leaf is the shape that the SVG back end draws for the item
(`LeAnTeX.Backend.pictureParts`): the same font, glyph, size, slant, reflection and position.
The coordinates are rounded to the nearest scaled point with whole-number arithmetic. No
floating-point number is used.

## Names

The `id` of a part is the first of these that no earlier part of the label has:

1. **The tag**: the name that `\htmlId{name}{…}` gives to its material.
2. **The source text**: the text of the part, as `text` for the first part with that text, and
   `text#k` for the `k`th part with that text (`k ≥ 2`, counted from left to right over all
   parts of the label, with or without a tag).
3. **The position**: `@` and the `path` of the part.

The path of a node of a formula starts with the index of its top-level node. Then, for each
step down, it has the type of the node and the role of the child (`0.frac.num`,
`0.supsub.sup`, `0.sqrt.body`), or the index of the child in a list. The children of a group
in braces have only their index (`0.frac.num.1` is the second node of the numerator). An item
that a group draws itself has the path of the group, `/` and its index among such items. The
paths of the second and later formulas of a label start with `f1:`, `f2:`, …. A glyph of the
text outside formulas has the path `t` and its index among such items.

What is stable:

* The ids are a function of the text of the label and its style. The same label gives the same
  ids, in each run and on each machine. They do not depend on the fonts.
* The ids of a label are distinct.
* A tag is the id of its part, unless an earlier part has the same tag.
* An id from the source text changes only when a part with the same text is added or removed
  before it. A change of other parts of the formula does not change it.
* An id from the position changes when a node is added or removed before it in the same
  group, or when the path to its group changes.

A formula has no parse tree here in two cases: the text layer laid it out with the rules of TeX
(`Settings.mathTfms`, which a label does not use), or its macros come from the text around it.
Its items are then leaves without groups, with the paths `f<k>/<i>`.

## Main definitions

* `Label.PartKind`, `Label.Part`, `Label.parts`.
* `Label.Part.find?`, `Label.Part.withText`, `Label.Part.topLevel`, `Label.Part.children`,
  `Label.Part.leaves`: look a part up by id or by source text, and list parts.
* `Label.Part.matching`: the parts that two labels have in common.
* `Label.Part.wellFormed`: the invariants of a list of parts, as a check.
-/

namespace LeAnTeX

open LeAnTeX.Backend

namespace Label

/-- What a part is: a leaf of the kind of its item, or a group. -/
inductive PartKind where
  /-- A glyph. -/
  | glyph
  /-- A filled rectangle (a fraction bar, an overline). -/
  | rule
  /-- A path picture of KaTeX (a radical sign, a stretchy arrow or brace). -/
  | path
  /-- An image. -/
  | image
  /-- A group of parts. -/
  | group
  deriving BEq, DecidableEq, Hashable, Inhabited, Repr

/-- A part of a typeset label (see the module docstring). -/
structure Part where
  /-- The name of the part. No other part of the label has it. -/
  id : String
  /-- Leaf or group. -/
  kind : PartKind
  /-- The KaTeX type of the parse node of the part, or `""` for an item without its own
  node. -/
  node : String := ""
  /-- The name that `\htmlId` gave. -/
  tag : Option String := none
  /-- The pairs that `\htmlData` gave, with the keys as written (without `data-`). -/
  data : Array (String × String) := #[]
  /-- The index of the formula of the part in the label, or `none` for a glyph of the text. -/
  formula : Option Nat := none
  /-- The position in the parse tree. -/
  path : String
  /-- The range of the source of the part in the text of the label, in characters, with the end
  exclusive. -/
  source : Option (Nat × Nat) := none
  /-- The source text of the part. -/
  text : Option String := none
  /-- The box of the control points of the outline, in sp, with `y` down. -/
  box : Bounds Int
  /-- The items of the display list from the first to the last of the part, as a range with the
  end exclusive. -/
  items : Nat × Nat
  /-- The number of items of the part. -/
  leafCount : Nat := 1
  /-- The outline of a leaf, in sp, with `y` down. A group has no outline of its own. -/
  outline : Path Int := {}
  /-- The rectangle to which the outline is cut when it is drawn. -/
  clip : Option (Bounds Int) := none
  /-- The color of a leaf, as the formula gave it. -/
  color : Option String := none
  /-- The index of the group that the part is in. -/
  parent : Option Nat := none
  deriving Inhabited

namespace Part

/-- `true` if the part is a group. -/
def isGroup (p : Part) : Bool := p.kind == .group

/-- The outline of the part as SVG path data in sp, with absolute commands. -/
def pathData (p : Part) : String := p.outline.svgData toString

end Part

/-! ## The parse tree with its positions -/

namespace Parts

/-- A node of the parse tree of a formula, by its number in the order of the tree (a node before
the nodes in it). -/
structure NodeInfo where
  /-- The position (see the module docstring). -/
  path : String
  /-- The KaTeX type. -/
  type : String
  /-- The source range in the text of the formula (UTF-16 code units), when the node has one
  there. A node that a macro made has none. -/
  loc : Option SourceRange
  /-- The attributes of an `html` node. -/
  attrs : Array (String × String)
  /-- The node that this node is in. -/
  parent : Option Nat
  /-- One more than the number of the last node in this node. -/
  stop : Nat
  deriving Inhabited

/-- The source of the numbers that stand for locations while the parts are found. -/
def numbered : Source := ⟨0xFFFFFFFFFFFFFFFF, ""⟩

/-- The name of the type of a node in a path: `frac` for a fraction, and the KaTeX type for the
other nodes. -/
def typeName (n : Node) : String :=
  match n with
  | .genfrac .. => "frac"
  | n => n.type

/-- The node `n` with the location of each node in it replaced by the number of the node. The
state collects the nodes. `path` is the position of `n`, and `parent` is the node that `n` is
in. `fuel` is the limit of the depth. -/
def number : Nat → String → Option Nat → Node → StateM (Array NodeInfo) Node
  | 0, _, _, n => pure n
  | fuel + 1, path, parent, n => do
    let i := (← get).size
    let loc := match n.loc with
      | .at l => if l.src.id == 0 then some (l.start, l.stop) else none
      | _ => none
    let attrs := match n with
      | .html _ _ a _ => a
      | _ => #[]
    modify (·.push { path, type := n.type, loc, attrs, parent, stop := i + 1 })
    let l : OLoc := .at ⟨numbered, i, i⟩
    let ty := typeName n
    let one := fun (role : String) (c : Node) => number fuel s!"{path}.{ty}.{role}" (some i) c
    let opt := fun (role : String) (c : Option Node) => match c with
      | some c => some <$> one role c
      | none => pure none
    let many := fun (pre : String) (cs : Array Node) => do
      let mut out := Array.mkEmpty cs.size
      for h : k in [0:cs.size] do
        out := out.push (← number fuel s!"{pre}.{k}" (some i) cs[k])
      return out
    let list := many s!"{path}.{ty}"
    let n' ← match n with
      | .array m _ a b c d e body g hl tags lq => do
        let mut rows := Array.mkEmpty body.size
        for h : r in [0:body.size] do
          rows := rows.push (← many s!"{path}.{ty}.{r}" body[r])
        let tags' ← match tags with
          | none => pure none
          | some ts => do
            let mut out := Array.mkEmpty ts.size
            for h : k in [0:ts.size] do
              match ts[k] with
              | .inl v => out := out.push (.inl v)
              | .inr ns => out := out.push (.inr (← many s!"{path}.{ty}.tag{k}" ns))
            pure (some out)
        pure (Node.array m l a b c d e rows g hl tags' lq)
      | .cdlabel m _ side label => return .cdlabel m l side (← one "label" label)
      | .cdlabelparent m _ fragment => return .cdlabelparent m l (← one "fragment" fragment)
      | .color m _ color body => return .color m l color (← list body)
      | .colorToken m _ color => pure (.colorToken m l color)
      | .op m _ limits a b c symbol name body => do
        let body' ← match body with
          | some b => some <$> list b
          | none => pure none
        pure (.op m l limits a b c symbol name body')
      | .ordgroup m _ body semisimple => return .ordgroup m l (← many path body) semisimple
      | .raw m _ s => pure (.raw m l s)
      | .size m _ v blank => pure (.size m l v blank)
      | .styling m _ style reset body => return .styling m l style reset (← list body)
      | .supsub m _ base sup sub =>
        return .supsub m l (← opt "base" base) (← opt "sup" sup) (← opt "sub" sub)
      | .tag m _ body tag =>
        return .tag m l (← many s!"{path}.{ty}.body" body) (← many s!"{path}.{ty}.tag" tag)
      | .text m _ body font => return .text m l (← list body) font
      | .url m _ url => pure (.url m l url)
      | .verb m _ body star => pure (.verb m l body star)
      | .sym m _ group text => pure (.sym m l group text)
      | .accent m _ label a b base => return .accent m l label a b (← one "base" base)
      | .accentUnder m _ label base => return .accentUnder m l label (← one "base" base)
      | .cr m _ newLine size => pure (.cr m l newLine size)
      | .delimsizing m _ size mclass delim => pure (.delimsizing m l size mclass delim)
      | .enclose m _ label bg border body =>
        return .enclose m l label bg border (← one "body" body)
      | .environment m _ name nameGroup =>
        return .environment m l name (← one "name" nameGroup)
      | .font m _ font body => return .font m l font (← one "body" body)
      | .genfrac m _ continued numer denom bar left right size =>
        return .genfrac m l continued (← one "num" numer) (← one "den" denom) bar left right
          size
      | .hbox m _ body => return .hbox m l (← list body)
      | .horizBrace m _ label isOver base =>
        return .horizBrace m l label isOver (← one "base" base)
      | .href m _ href body => return .href m l href (← list body)
      | .html m _ attributes body => return .html m l attributes (← list body)
      | .htmlmathml m _ html mathml =>
        return .htmlmathml m l (← many s!"{path}.{ty}.html" html)
          (← many s!"{path}.{ty}.mathml" mathml)
      | .includegraphics m _ alt w h th src => pure (.includegraphics m l alt w h th src)
      | .infix m _ replaceWith size token => pure (.infix m l replaceWith size token)
      | .internal m _ => pure (.internal m l)
      | .kern m _ dimension => pure (.kern m l dimension)
      | .lap m _ alignment body => return .lap m l alignment (← one "body" body)
      | .leftright m _ body left right color =>
        return .leftright m l (← list body) left right color
      | .leftrightRight m _ delim color => pure (.leftrightRight m l delim color)
      | .mathchoice m _ d t s ss =>
        return .mathchoice m l (← many s!"{path}.{ty}.display" d)
          (← many s!"{path}.{ty}.text" t) (← many s!"{path}.{ty}.script" s)
          (← many s!"{path}.{ty}.scriptscript" ss)
      | .middle m _ delim => pure (.middle m l delim)
      | .mclass m _ mclass body box => return .mclass m l mclass (← list body) box
      | .operatorname m _ body a b c => return .operatorname m l (← list body) a b c
      | .overline m _ body => return .overline m l (← one "body" body)
      | .underline m _ body => return .underline m l (← one "body" body)
      | .phantom m _ body => return .phantom m l (← list body)
      | .vphantom m _ body => return .vphantom m l (← one "body" body)
      | .pmb m _ mclass body => return .pmb m l mclass (← list body)
      | .raisebox m _ dy body => return .raisebox m l dy (← one "body" body)
      | .rule m _ shift width height => pure (.rule m l shift width height)
      | .sizing m _ size body => return .sizing m l size (← list body)
      | .smash m _ body h d => return .smash m l (← one "body" body) h d
      | .sqrt m _ body index => return .sqrt m l (← one "body" body) (← opt "index" index)
      | .vcenter m _ body => return .vcenter m l (← one "body" body)
      | .xArrow m _ label body below => do
        let below' ← match below with
          | some b => some <$> opt "below" b
          | none => pure none
        pure (.xArrow m l label (← opt "body" body) below')
      | .reflectbox m _ body => return .reflectbox m l (← one "body" body)
    modify fun a => a.modify i fun x => { x with stop := a.size }
    return n'

/-- The parse tree of a formula with numbers for locations (`number`), and its nodes. -/
def numberTree (tree : Array Node) : Array Node × Array NodeInfo := Id.run do
  let mut nodes : Array NodeInfo := #[]
  let mut out := Array.mkEmpty tree.size
  for h : k in [0:tree.size] do
    let (n, ns) := (number (1 <<< 20) (toString k) none tree[k]).run nodes
    nodes := ns
    out := out.push n
  return (out, nodes)

/-- The source range of an item. -/
def itemSource : Item → Option SourceRange
  | .glyph _ _ _ _ _ _ _ _ s | .rule _ _ _ _ _ s | .path _ _ _ _ _ _ _ _ _ s => s
  | .image .. => none

/-- `true` if two items are the same drawing operation of a formula laid out two times: the
same kind, and for glyphs the same face and character. -/
def sameShape : Item → Item → Bool
  | .glyph f c _ _ _ _ sh _ _, .glyph f' c' _ _ _ _ sh' _ _ => f == f' && c == c' && sh == sh'
  | .rule .., .rule .. => true
  | .path d .., .path d' .. => d == d'
  | .image i .., .image i' .. => i == i'
  | _, _ => false

/-- The parse tree of a formula for its parts: the nodes, and for each item the node that drew
it. -/
structure Tree where
  /-- The nodes, a node before the nodes in it. -/
  nodes : Array NodeInfo
  /-- For each item of the formula, the innermost node that it comes from. -/
  itemNode : Array (Option Nat)

/-- The tree of the formula `src` under `settings`, whose items in a display list are `items`.
The formula is laid out again with numbers in place of the locations of its nodes. Thus each
item names its node exactly, also where a macro gives two nodes the same location. The result
is `none` if the formula does not parse or lay out, or if the new layout does not give the
items `items` (the same number of items, of the same kinds, faces and characters). -/
def tree? (src : String) (settings : LeAnTeX.Settings) (items : Array Item) : Option Tree := do
  let p := parse src { settings with nodeRanges := true }
  let tree ← p.result.toOption
  let (numbered, nodes) := numberTree tree
  let (box, _) ← ((buildHTMLTree numbered settings).run p.warnings).toOption
  let dl := DisplayList.ofBox box
  if dl.items.size != items.size then none
  if !(dl.items.zip items).all fun (a, b) => sameShape a b then none
  let itemNode := dl.items.map fun it => match itemSource it with
    | some (a, b) => if a == b && a < nodes.size then some a else none
    | none => none
  return { nodes, itemNode }

/-! ## The source of a formula in the text of a label -/

/-- A formula in the text of a label: its source as the text layer gives it to the math layout,
and for each token its range in that source (UTF-16 code units) and its range in the text of
the label (characters). -/
structure Span where
  /-- The source of the formula as the math layout reads it. -/
  source : String
  /-- The tokens: start and end in `source`, start and end in the text of the label. -/
  tokens : Array (Nat × Nat × Nat × Nat)
  deriving Inhabited

/-- The formulas that the text of a label writes between `$ … $`, `$$ … $$`, `\( … \)` and
`\[ … \]`, in order. A formula that a macro makes is not found. -/
def spans (text : String) : Array Span := Id.run do
  let toks := Text.tokenize text
  let mut out : Array Span := #[]
  let mut i := 0
  for _ in [0:toks.size + 1] do
    if i ≥ toks.size then break
    let t := toks[i]?.getD default
    let dollar := t.isChar '$' 3
    if !(dollar || t.isCs "(" || t.isCs "[") then i := i + 1; continue
    let double := dollar && ((toks[i + 1]?.map (·.isChar '$' 3)).getD false)
    let close : Text.Tok → Bool := if dollar then (·.isChar '$' 3)
      else if t.isCs "(" then (·.isCs ")") else (·.isCs "]")
    let mut j := i + (if double then 2 else 1)
    let mut source := ""
    let mut at_ := 0
    let mut tokens := #[]
    for _ in [0:toks.size] do
      let some u := toks[j]? | break
      if close u then break
      let piece := u.text
      let len := utf16Length piece
      -- the length of the token as it is written: a control sequence has no space after it
      let written := match u with
        | .cs n _ => n.length + 1
        | _ => 1
      tokens := tokens.push (at_, at_ + len, u.pos, u.pos + written)
      source := source ++ piece
      at_ := at_ + len
      j := j + 1
    out := out.push { source, tokens }
    i := j + (if double then 2 else 1)
  return out

/-- The range in the text of the label (characters) of the range `[a, b)` of the source of a
formula (UTF-16 code units), if the range starts and ends in tokens of the formula. -/
def Span.range (s : Span) (a b : Nat) : Option (Nat × Nat) := do
  if b ≤ a then none
  let (ta, _, pa, _) ← s.tokens.find? fun (x, y, _, _) => x ≤ a && a < y
  let (tb, te, pb, pe) ← s.tokens.find? fun (x, y, _, _) => x < b && b ≤ y
  -- an end inside a token keeps its offset; the end of a token is the end of what is written
  let stop := if b == te then pe else min pe (pb + (b - tb))
  let start := pa + (a - ta)
  if start < stop then some (start, stop) else none

/-- The characters `[a, b)` of a text. -/
def slice (text : String) (a b : Nat) : String :=
  String.ofList ((text.toList.drop a).take (b - a))

/-! ## The outline of an item -/

/-- A rectangle as a closed path. -/
def rectPath (x y w h : Int) : Path Int :=
  ⟨#[.move ⟨x, y⟩, .line ⟨x + w, y⟩, .line ⟨x + w, y + h⟩, .line ⟨x, y + h⟩, .close]⟩

/-- The intersection of two boxes. A box that the other does not meet becomes empty at its
nearest corner. -/
def clipBox (b c : Bounds Int) : Bounds Int :=
  let x0 := max b.xMin c.xMin
  let y0 := max b.yMin c.yMin
  ⟨x0, y0, max x0 (min b.xMax c.xMax), max y0 (min b.yMax c.yMax)⟩

/-- The missing-glyph box (`LeAnTeX.Backend.notdefPath`) at the origin `(ox, oy)` and the size
`s`, in sp. -/
def notdefOutline (ox oy s : Int) : Path Int :=
  match SvgPath.parse notdefPath with
  | some p =>
    ⟨p.cmds.map (·.map id) |>.map fun c =>
      let pt := fun (q : Point Int) =>
        (⟨ox + Em.roundDiv (q.x * s) 1000000, oy + Em.roundDiv (q.y * s) 1000000⟩ : Point Int)
      match c with
      | .move q => .move (pt q)
      | .line q => .line (pt q)
      | .quad a q => .quad (pt a) (pt q)
      | .cubic a b q => .cubic (pt a) (pt b) (pt q)
      | .close => .close⟩
  | none => {}

/-- The shape of item `i` of a display list as the SVG back end draws it with the fonts `fs`:
its kind, its outline in sp, its clip rectangle and its color. `(lx, ly)` is the origin of the
line of the item, `em` is the em of the list in sp, and `mirrored` is `true` if the item is
drawn reflected. -/
def itemShape (fs : FontSet) (it : Item) (em lx ly : Int) (mirrored : Bool) :
    PartKind × Path Int × Option (Bounds Int) × Option String :=
  let sp := spOf em
  match it with
  | .glyph face c x y size _ shadow col _ =>
    let s := sp size
    let (ox, oy) := (lx + sp x, ly + sp y)
    let drawn : Option (Path Int × Int) := do
      let r ← fs.resolve face c
      let f ← fs.fonts[r.font]?
      let p ← (f.outline r.glyph).toOption
      return (p, f.unitsPerEm)
    match drawn with
    | none => (.glyph, notdefOutline ox oy s, none, col)
    | some (p, upem) =>
      let pl := fs.placement face c
      let dx := (if shadow then Em.roundDiv (s * 2) 100 else 0) + Em.roundDiv (pl.dx * s) upem
      let dy := (if shadow then Em.roundDiv s 100 else 0) - Em.roundDiv (pl.dy * s) upem
      let den := 65536 * upem * 1000
      let sign : Int := if mirrored then -1 else 1
      let pt := fun (q : Point Int) =>
        (⟨ox + dx + Em.roundDiv (sign * q.x * s * 1000 + face.slant * q.y * s) den,
          oy + dy - Em.roundDiv (q.y * s * pl.yScale) den⟩ : Point Int)
      let out : Path Int := ⟨p.cmds.map fun
        | .move q => .move (pt q)
        | .line q => .line (pt q)
        | .quad a q => .quad (pt a) (pt q)
        | .cubic a b q => .cubic (pt a) (pt b) (pt q)
        | .close => .close⟩
      (.glyph, out, none, col)
  | .rule x y w h col _ => (.rule, rectPath (lx + sp x) (ly + sp y) (sp w) (sp h), none, col)
  | .path data vb par x y w h clip col _ =>
    let (px, py, pw, ph) := (lx + sp x, ly + sp y, sp w, sp h)
    let fitted : Option (Path Int) := do
      let p ← SvgPath.parse data
      let ns ← SvgPath.numbers vb
      if ns.size != 4 then none
      let n := fun (k : Nat) => ns[k]?.getD 0
      return SvgPath.fit p (n 0, n 1, n 2, n 3) par px py pw ph mirrored
    let clipBox : Option (Bounds Int) := clip.map fun (cx, cy, cw, ch) =>
      let x0 := lx + sp cx
      let x0 := if mirrored then 2 * px + pw - x0 - sp cw else x0
      ⟨x0, ly + sp cy, x0 + sp cw, ly + sp cy + sp ch⟩
    -- path data that cannot be read is drawn as the rectangle of the item
    (.path, fitted.getD (rectPath px py pw ph), clipBox, col)
  | .image _ _ x y w h => (.image, rectPath (lx + sp x) (ly + sp y) (sp w) (sp h), none, none)

end Parts

/-! ## The parts -/

open Parts in
/-- The parts of a label before they have their ids: the id of each part is its path. -/
def rawParts (fs : FontSet) (l : Label) : Array Part := Id.run do
  let dl := l.list
  let em := Label.em
  let mirroredAt := fun (i : Nat) => dl.mirrored.any fun (a, b) => a ≤ i && i < b
  -- the shape and the box of each item
  let mut shapes :
      Array (PartKind × Path Int × Option (Bounds Int) × Option String × Bounds Int) :=
    Array.replicate dl.items.size default
  for (line, lx, ly) in linePlacement dl em do
    for i in [line.start:line.stop] do
      let some it := dl.items[i]? | continue
      let (kind, outline, clip, color) := itemShape fs it em lx ly (mirroredAt i)
      let box := match outline.controlBounds, clip with
        | some b, some c => clipBox b c
        | some b, none => b
        | none, _ => ⟨lx, ly, lx, ly⟩
      shapes := shapes.setIfInBounds i (kind, outline, clip, color, box)
  let leaf := fun (i : Nat) (path : String) (formula : Option Nat) (parent : Option Nat) =>
    let (kind, outline, clip, color, box) := shapes[i]?.getD default
    ({ id := path, kind, formula, path, box, items := (i, i + 1), outline, clip, color, parent }
      : Part)
  let sources := spans l.source
  let mut out : Array Part := #[]
  let mut textIndex := 0
  let mut i := 0
  for h : k in [0:dl.formulas.size + 1] do
    let stop := (dl.formulas[k]?.map (·.start)).getD dl.items.size
    -- the items of the text before formula `k`
    for j in [i:stop] do
      let p := leaf j s!"t{textIndex}" none none
      let text := match dl.items[j]? with
        | some (.glyph _ c ..) => some (String.singleton c)
        | _ => none
      out := out.push { p with text }
      textIndex := textIndex + 1
    let some f := dl.formulas[k]? | break
    i := max stop f.stop
    let pre := if k == 0 then "" else s!"f{k}:"
    let settings : LeAnTeX.Settings := { l.style.settings.math with displayMode := f.display }
    let items := dl.items.extract f.start f.stop
    let some tree := tree? f.source settings items | do
      for j in [f.start:f.stop] do
        out := out.push (leaf j s!"f{k}/{j - f.start}" (some k) none)
    let span := (sources[k]?).bind fun s => if s.source == f.source then some s else none
    let nodes := tree.nodes
    -- for each node: the items that it draws itself, and those of the nodes in it
    let mut own : Array (Array Nat) := Array.replicate nodes.size #[]
    let mut loose : Array Nat := #[]
    for h : j in [0:tree.itemNode.size] do
      match tree.itemNode[j] with
      | some n => own := own.modify n (·.push (f.start + j))
      | none => loose := loose.push (f.start + j)
    let mut count : Array Nat := own.map (·.size)
    let mut first : Array Nat := own.map fun a => a[0]?.getD dl.items.size
    let mut last : Array Nat := own.map fun a => (a.back?.map (· + 1)).getD 0
    let mut boxes : Array (Option (Bounds Int)) := own.map fun a =>
      a.foldl (init := none) fun b j =>
        let jb := (shapes[j]?.getD default).2.2.2.2
        some (match b with | some b => b.union jb | none => jb)
    -- a node has a greater number than the node that it is in
    for r in [0:nodes.size] do
      let n := nodes.size - 1 - r
      let some parent := (nodes[n]?).bind (·.parent) | continue
      count := count.modify parent (· + count[n]?.getD 0)
      first := first.modify parent (min · (first[n]?.getD 0))
      last := last.modify parent (max · (last[n]?.getD 0))
      boxes := boxes.modify parent fun b => match b, boxes[n]?.join with
        | some b, some c => some (b.union c)
        | some b, none => some b
        | none, c => c
    -- the parts, a node before the nodes in it
    let mut partOf : Array (Option Nat) := Array.replicate nodes.size none
    for h : n in [0:nodes.size] do
      if count[n]?.getD 0 == 0 then continue
      let info := nodes[n]
      let parent := info.parent.bind fun p => partOf[p]?.join
      let tag := (info.attrs.find? (·.1 == "id")).map (·.2)
      let data := info.attrs.filterMap fun (key, v) =>
        if key.startsWith "data-" then some ((key.drop 5).toString, v) else none
      let source := info.loc.bind fun (a, b) => span.bind (·.range a b)
      let text := match source, info.loc with
        | some (a, b), _ => some (slice l.source a b)
        | none, some (a, b) => some (utf16Slice f.source a b)
        | none, none => none
      let path := pre ++ info.path
      let mine := own[n]?.getD #[]
      partOf := partOf.setIfInBounds n (some out.size)
      if count[n]?.getD 0 == 1 && mine.size == 1 then
        let p := leaf (mine[0]?.getD 0) path (some k) parent
        out := out.push { p with node := info.type, tag, data, source, text }
      else
        let me := out.size
        out := out.push
          { id := path, kind := .group, node := info.type, tag, data, formula := some k, path
            source, text, box := (boxes[n]?.join).getD ⟨0, 0, 0, 0⟩
            items := (first[n]?.getD 0, last[n]?.getD 0)
            leafCount := count[n]?.getD 0, parent }
        for h : q in [0:mine.size] do
          out := out.push (leaf mine[q] s!"{path}/{q}" (some k) (some me))
    for h : q in [0:loose.size] do
      out := out.push (leaf loose[q] s!"{pre}/{q}" (some k) none)
  return out

/-- The parts with their ids (see "Names" in the module docstring). -/
def nameParts (parts : Array Part) : Array Part := Id.run do
  let mut used : Std.HashSet String := {}
  let mut ids : Array (Option String) := Array.replicate parts.size none
  -- the tags, in order
  for h : i in [0:parts.size] do
    if let some t := parts[i].tag then
      if !t.isEmpty && !used.contains t then
        used := used.insert t
        ids := ids.setIfInBounds i (some t)
  -- the source texts, with the number of the occurrence
  let mut seen : Std.HashMap String Nat := {}
  for h : i in [0:parts.size] do
    let some t := parts[i].text | continue
    if t.isEmpty then continue
    let k := seen.getD t 0 + 1
    seen := seen.insert t k
    if (ids[i]?.join).isSome then continue
    let id := if k == 1 then t else s!"{t}#{k}"
    if !used.contains id then
      used := used.insert id
      ids := ids.setIfInBounds i (some id)
  -- the positions
  let mut out := Array.mkEmpty parts.size
  for h : i in [0:parts.size] do
    match ids[i]?.join with
    | some id => out := out.push { parts[i] with id }
    | none =>
      let mut id := "@" ++ parts[i].path
      for _ in [0:parts.size + 1] do
        if used.contains id then id := id ++ "'" else break
      used := used.insert id
      out := out.push { parts[i] with id }
  return out

/-- The parts of a label drawn with the fonts `fonts` (see the module docstring). -/
def parts (fonts : Fonts) (l : Label) : Array Part := nameParts (rawParts fonts.set l)

namespace Part

/-- The part with the id `id`. -/
def find? (ps : Array Part) (id : String) : Option Part := ps.find? (·.id == id)

/-- The parts whose source text is `text`, from left to right. -/
def withText (ps : Array Part) (text : String) : Array Part := ps.filter (·.text == some text)

/-- The parts that are in no group: the glyphs of the text, and the top-level nodes of the
formulas. -/
def topLevel (ps : Array Part) : Array Part := ps.filter (·.parent.isNone)

/-- The parts that are directly in the part at index `i`. -/
def children (ps : Array Part) (i : Nat) : Array Part := ps.filter (·.parent == some i)

/-- The index of a part. -/
def index? (ps : Array Part) (id : String) : Option Nat := ps.findIdx? (·.id == id)

/-- `true` if the part at index `j` is in the part at index `i`, at any depth. -/
def within (ps : Array Part) (i j : Nat) : Bool := Id.run do
  let mut cur := (ps[j]?).bind (·.parent)
  for _ in [0:ps.size] do
    match cur with
    | none => return false
    | some c =>
      if c == i then return true
      cur := (ps[c]?).bind (·.parent)
  return false

/-- The leaves of the part with the id `id`: the part itself if it is a leaf, and the leaves in
it at any depth if it is a group, in order. -/
def leaves (ps : Array Part) (id : String) : Array Part :=
  match index? ps id with
  | none => #[]
  | some i =>
    if !(ps[i]?.map (·.isGroup)).getD false then (ps[i]?).toArray
    else (ps.zipIdx.filter fun (p, j) => !p.isGroup && within ps i j).map (·.1)

/-- `true` if the id of the part comes from its tag or from its source text, not from its
position. -/
def named (p : Part) : Bool := p.tag == some p.id || (p.text.isSome && !p.id.startsWith "@")

/-- The parts that two labels have in common, as pairs of a part of `a` and the part of `b`
with the same id. Only ids from a tag or from the source text count: a position is not a
reason to match. A pair in a group that is itself in a pair is left out, so each pair is the
largest part that matches. The pairs are in the order of `a`. -/
def matching (a b : Array Part) : Array (Part × Part) := Id.run do
  let mut byId : Std.HashMap String Part := {}
  for p in b do
    if p.named then byId := byId.insert p.id p
  let mut matched : Array Bool := Array.replicate a.size false
  let mut out := #[]
  for h : i in [0:a.size] do
    let p := a[i]
    let inMatched := (p.parent.bind (matched[·]?)).getD false
    if inMatched then
      matched := matched.setIfInBounds i true
      continue
    if !p.named then continue
    if let some q := byId[p.id]? then
      matched := matched.setIfInBounds i true
      out := out.push (p, q)
  return out

/-- The invariants of the parts of a display list with `items` items, as a check:

* the ids are distinct and not empty
* each item is in exactly one leaf, and the leaves are in the order of the items of their
  formula
* the parent of a part is a group before it, and the range and the box of a group contain
  those of each part in it. -/
def wellFormed (ps : Array Part) (items : Nat) : Bool := Id.run do
  let mut ids : Std.HashSet String := {}
  let mut covered : Array Nat := Array.replicate items 0
  for h : i in [0:ps.size] do
    let p := ps[i]
    if p.id.isEmpty || ids.contains p.id then return false
    ids := ids.insert p.id
    if p.items.1 ≥ p.items.2 || p.items.2 > items then return false
    if !p.isGroup then
      if p.items.2 != p.items.1 + 1 || p.leafCount != 1 then return false
      covered := covered.modify p.items.1 (· + 1)
    if let some j := p.parent then
      let some g := ps[j]? | return false
      if j ≥ i || !g.isGroup then return false
      if p.items.1 < g.items.1 || p.items.2 > g.items.2 then return false
      if p.box.xMin < g.box.xMin || p.box.xMax > g.box.xMax || p.box.yMin < g.box.yMin ||
          p.box.yMax > g.box.yMax then return false
  return covered.all (· == 1)

end Part

end Label

end LeAnTeX
