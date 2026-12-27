/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Backend.Label
import LeAnTeX.Backend.Svg
import LeAnTeX.Backend.SvgPath
import LeAnTeX.Layout.Build
import LeAnTeX.Parse.Parser

/-!
# The pieces of a label

The glyphs and the groups of a typeset label, each with a stable name, its box and its outline.
A program that animates a formula uses them: it draws the glyphs one after the other, it
colors or moves one piece, and it changes one formula into another while the pieces that the
two have in common stay.

The word is "piece" because `LeAnTeX.Part` and `DisplayList.parts` are the unbreakable parts
of a formula, which are a different thing.

## Pieces

`Label.pieces` gives the pieces of a label in order (from left to right, a group before the
pieces in it). A piece is one of these:

* **A leaf**: one item of the display list that has ink. Its kind is `glyph`, `rule`, `path`
  or `image`, as the item. The glyphs of text and of formulas, fraction bars, radical signs
  and stretchy arrows are leaves.
* **A group**: a node of the parse tree of a formula that is not one leaf, such as a fraction,
  a base with its exponent, braces around one letter, or the material of `\htmlId`. A number
  is a group too (see below).

The pieces follow the source, not the boxes of the layout:

* Each symbol of the source that draws one item is one leaf, with the source text of the
  symbol. The layout joins adjacent letters and digits into one box (`ab`, `100`, the letters
  of `\text{ab}`). The pieces do not: each of them is a leaf of its own.
* A node that draws one item is a leaf, and a node around it is a group with that one leaf
  (`{x}` is a group, and the `x` in it is a leaf). But a node around one leaf that is written
  with the same text is not a piece: the `1` of `\frac12` is one leaf, not a group and a leaf.
* **Macros.** A node that one macro call makes has the source text of the call: `\neq` is a
  group with the name `\neq`, and a user macro `\A` that gives one symbol is a leaf `\A`. The
  pieces in such a group have no source text. For a macro with arguments, the text is the name
  of the macro without its arguments (`\rlap{x}` is `\rlap`); the arguments keep their own
  text. If a call makes more than one node side by side, none of them has a source text.
* A prime is a leaf with the text `'`. An operator with limits has its own leaf (`\sum`) in
  text style and in display style.
* An item that a group draws itself is a leaf in that group: the bar of a fraction, a
  delimiter of `\left … \right`, each letter of `\sin`. Such a leaf has no source text.
* **Numbers.** A number is a group of its digits: a longest run of adjacent digits, with at
  most one decimal point between two digits (`100`, `3.14`). Its source text is the number.
  Letters do not form such groups.
* **Spaces are not pieces.** An item without ink (the space of `\text{a b}`) is in no piece.

Each piece has these fields (`Label.Piece`):

* `id`: its name, which no other piece of the label has (see below). `name` is its text form.
* `kind`, and `node`: the KaTeX type of its parse node (`genfrac`, `supsub`, `mathord`, …),
  `number` for a number, or `""` for an item without a node of its own.
* `tag` and `data`: the name that `\htmlId` gave, and the pairs of `\htmlData`.
* `path`: its position in the parse tree.
* `source` and `text`: the range of its source in `Label.source`, in characters, and that
  text. The source ranges of two leaves never overlap. A glyph of the text outside formulas
  has no range; its `text` is the character of the glyph, as the font maps it (for a ligature,
  the ligature character). See "Macros" above for a node that a macro expansion made.
* `occurrence`: the number of the piece among the pieces with the same `text`, from 1.
* `box`: the smallest rectangle that contains the control points of its outline, in scaled
  points. The box of a group is the union of the boxes of its leaves.
* `items`: the range of items of the display list from its first to its last. `leafCount` is
  the number of its leaves. The two can differ: a group can have a space in it, and `\pmb`
  draws a copy of its glyphs first.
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

An id (`Label.PieceId`) is of one of three kinds. The kinds cannot collide: an id of one kind
is never equal to an id of another kind, and their text forms are different.

| Kind | Meaning | Text form |
|---|---|---|
| `tag name` | the name that `\htmlId{name}{…}` gives | `#name` |
| `text source k` | the `k`th piece with the source text `source` | `source` for `k = 1`, `source#k` for `k ≥ 2` |
| `position path` | the position in the tree | `@path` |

The text form is unique for each id (`PieceId.toString`, read back by `PieceId.ofString`).
Three rules make it so: an empty source text is written `~#k`, a source text that starts with
`#`, `@` or `~` is written with `~` before it, and a source text that ends with `#` and digits
always has its number (`a#2#1`).

The id of a piece is the first of these that applies:

1. `tag name`, if the piece has a tag and no earlier piece has the same tag.
2. `text source k`, if the piece has a source text. `k` counts all pieces with that text from
   left to right, with or without a tag.
3. `position path`.

The path of a node of a formula starts with the index of its top-level node. Then, for each
step down, it has the type of the node and the role of the child (`0.frac.num`,
`0.supsub.sup`, `0.sqrt.body`), or the index of the child in a list. The children of a group
in braces have only their index (`0.frac.num.1` is the second node of the numerator). An item
that a group draws itself has the path of the group, `/` and its index among such items. A
number has the path of its first digit, `+` and the number of its other digits. The paths of
the second and later formulas of a label start with `f1:`, `f2:`, …. A glyph of the text
outside formulas has the path `t` and its index among such items.

What is stable, and what an edit changes (checked by the tests on labels and on generated
formulas, not proved):

* The ids are a function of the text of the label and its style. The same label gives the same
  ids, in each run and on each machine. They do not depend on the fonts.
* The ids of a label are distinct.
* A `tag` id changes only if a piece before it gets the same tag. No other edit changes it,
  and a tag never changes the id of another piece, but for a later piece with the same tag.
* A `text` id changes only if a piece with the same source text is added or removed before it.
  Text that is added after a piece never changes the `tag` or `text` id of the piece.
* A `position` id changes if a node is added or removed before it in its group, or if the path
  to its group changes.

A formula has no parse tree here in two cases: the text layer laid it out with the rules of TeX
(`Settings.mathTfms`, which a label does not use), or its macros come from the text around it.
Its items are then leaves without groups, with the paths `f<k>/<i>`.

## Main definitions

* `Label.PieceKind`, `Label.PieceId`, `Label.Piece`, `Label.pieces`.
* `Label.Piece.find?`, `Label.Piece.named?`, `Label.Piece.withTag?`, `Label.Piece.withText`,
  `Label.Piece.topLevel`, `Label.Piece.children`, `Label.Piece.leaves`: look a piece up, and
  list pieces.
* `Label.Piece.matching`: the pieces that two labels have in common.
* `Label.Piece.wellFormed`: the invariants of a list of pieces, as a check.
-/

namespace LeAnTeX

open LeAnTeX.Backend

namespace Label

/-- What a piece is: a leaf of the kind of its item, or a group. -/
inductive PieceKind where
  /-- A glyph. -/
  | glyph
  /-- A filled rectangle (a fraction bar, an overline). -/
  | rule
  /-- A path picture of KaTeX (a radical sign, a stretchy arrow or brace). -/
  | path
  /-- An image. -/
  | image
  /-- A group of pieces. -/
  | group
  deriving BEq, DecidableEq, Hashable, Inhabited, Repr

/-- The name of a piece (see "Names" in the module docstring). -/
inductive PieceId where
  /-- The name that `\htmlId` gave. -/
  | tag (name : String)
  /-- The piece number `occurrence` (from 1) with the source text `source`. -/
  | text (source : String) (occurrence : Nat)
  /-- The position in the parse tree. -/
  | position (path : String)
  deriving BEq, DecidableEq, Hashable, Inhabited, Repr

namespace PieceId

/-- `true` if `s` ends with `#` and one or more digits. -/
def endsWithNumber (s : String) : Bool :=
  let cs := s.toList.reverse
  let digits := cs.takeWhile Char.isDigit
  !digits.isEmpty && (cs.drop digits.length).head? == some '#'

/-- The text form of an id (see "Names" in the module docstring). Two different ids have
different text forms, and `ofString` reads the text form back as the id. This is tested on
all ids whose text has at most four characters from `#`, `@`, `~`, `a` and `0`, not proved. -/
protected def toString : PieceId → String
  | tag name => "#" ++ name
  | position path => "@" ++ path
  | text source k =>
    let pre := if source.isEmpty || source.startsWith "#" || source.startsWith "@" ||
      source.startsWith "~" then "~" else ""
    let post := if k != 1 || source.isEmpty || endsWithNumber source then s!"#{k}" else ""
    pre ++ source ++ post

instance : ToString PieceId := ⟨PieceId.toString⟩

/-- The id whose text form is `s`: `#…` is a tag, `@…` a position, and each other text a source
text with its number. `ofString (toString i) = i` for each id `i` (tested, not proved). A text
that is not a text form is also read as an id, so different texts can give the same id:
`a`, `a#1` and `~a` all give `text "a" 1`. -/
def ofString (s : String) : PieceId :=
  if s.startsWith "#" then tag (s.drop 1).toString
  else if s.startsWith "@" then position (s.drop 1).toString
  else
    let body := if s.startsWith "~" then (s.drop 1).toString else s
    if endsWithNumber body then
      let cs := body.toList.reverse
      let digits := cs.takeWhile Char.isDigit
      let k := digits.reverse.foldl (fun n c => n * 10 + (c.toNat - '0'.toNat)) 0
      text (String.ofList (cs.drop (digits.length + 1)).reverse) k
    else text body 1

/-- `true` if the id is a tag or a source text, not a position. -/
def named : PieceId → Bool
  | position _ => false
  | _ => true

end PieceId

/-- A piece of a typeset label (see the module docstring). -/
structure Piece where
  /-- The name of the piece. No other piece of the label has it. -/
  id : PieceId
  /-- Leaf or group. -/
  kind : PieceKind
  /-- The KaTeX type of the parse node of the piece, `number` for a number, or `""` for an
  item without its own node. -/
  node : String := ""
  /-- The name that `\htmlId` gave. -/
  tag : Option String := none
  /-- The pairs that `\htmlData` gave, with the keys as written (without `data-`). -/
  data : Array (String × String) := #[]
  /-- The index of the formula of the piece in the label, or `none` for a glyph of the
  text. -/
  formula : Option Nat := none
  /-- The position in the parse tree. -/
  path : String
  /-- The range of the source of the piece in `Label.source`, in characters, with the end
  exclusive. -/
  source : Option (Nat × Nat) := none
  /-- The source text of the piece. -/
  text : Option String := none
  /-- The number of the piece among the pieces with the same `text`, from 1 (0 without a
  text). -/
  occurrence : Nat := 0
  /-- The box of the control points of the outline, in sp, with `y` down. -/
  box : Bounds Int
  /-- The items of the display list from the first to the last of the piece, as a range with
  the end exclusive. -/
  items : Nat × Nat
  /-- The number of leaves of the piece. -/
  leafCount : Nat := 1
  /-- The outline of a leaf, in sp, with `y` down. A group has no outline of its own. -/
  outline : Path Int := {}
  /-- The rectangle to which the outline is cut when it is drawn. -/
  clip : Option (Bounds Int) := none
  /-- The color of a leaf, as the formula gave it. -/
  color : Option String := none
  /-- The index of the group that the piece is in. -/
  parent : Option Nat := none
  deriving Inhabited

namespace Piece

/-- `true` if the piece is a group. -/
def isGroup (p : Piece) : Bool := p.kind == .group

/-- The text form of the id of the piece (`PieceId.toString`). -/
def name (p : Piece) : String := p.id.toString

/-- The outline of the piece as SVG path data in sp, with absolute commands. -/
def pathData (p : Piece) : String := p.outline.svgData toString

end Piece

/-! ## The parse tree with its positions -/

namespace Pieces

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

/-- The source of the numbers that stand for locations while the pieces are found. -/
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

/-- The parse tree of a formula for its pieces: the nodes, and for each item the node that drew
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
  let dl := DisplayList.ofBox box { charSources := true }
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
    let mut depth := 0
    for _ in [0:toks.size] do
      let some u := toks[j]? | break
      -- the closing delimiter is outside the braces (`Text.Typeset.readFormula`)
      if depth == 0 && close u then break
      if u.isBegin then depth := depth + 1
      else if u.isEnd then depth := depth - 1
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

/-- The ranges of the macro definitions in the source of a formula (UTF-16 code units): from
`\\def`, `\\gdef`, `\\edef`, `\\xdef`, `\\newcommand`, `\\renewcommand` or `\\providecommand` to the
end of the body of the definition. A node whose location is in such a range was made by an
expansion of the macro: its location is a place in the definition, not the place where the node
is in the formula. -/
def definitionRanges (src : String) : Array (Nat × Nat) := Id.run do
  let cs := src.toList.toArray
  -- the UTF-16 offset of each character
  let mut at_ : Array Nat := Array.mkEmpty (cs.size + 1)
  let mut u := 0
  for c in cs do
    at_ := at_.push u; u := u + utf16Len c
  at_ := at_.push u
  -- the index after the group that opens at `i` with `open_`, or `none`
  let group := fun (i : Nat) (open_ close : Char) => Id.run do
    if cs[i]? != some open_ then return none
    let mut depth := 0
    let mut j := i
    for _ in [0:cs.size] do
      let some c := cs[j]? | return none
      if c == '\\' then j := j + 2; continue
      if c == open_ then depth := depth + 1
      if c == close then
        depth := depth - 1
        if depth == 0 then return some (j + 1)
      j := j + 1
    return none
  let spaces := fun (i : Nat) => Id.run do
    let mut j := i
    for _ in [0:cs.size] do
      if cs[j]? == some ' ' then j := j + 1 else break
    return j
  let mut out := #[]
  let mut i := 0
  for _ in [0:cs.size] do
    if i ≥ cs.size then break
    if cs[i]? != some '\\' then i := i + 1; continue
    let name := String.ofList ((cs.extract (i + 1) cs.size).toList.takeWhile Char.isAlpha)
    if name.isEmpty then i := i + 2; continue
    let mut j := i + 1 + name.length
    if ["def", "gdef", "edef", "xdef"].contains name then
      -- the name and the parameters, then the body
      for _ in [0:cs.size] do
        match cs[j]? with
        | some '{' | none => break
        | some '\\' => j := j + 2
        | some _ => j := j + 1
      match group j '{' '}' with
      | some e => out := out.push (at_[i]?.getD 0, at_[e]?.getD u); i := e
      | none => i := j
    else if ["newcommand", "renewcommand", "providecommand"].contains name then
      j := spaces j
      if cs[j]? == some '*' then j := spaces (j + 1)
      -- the name, in braces or not
      match group j '{' '}' with
      | some e => j := e
      | none =>
        if cs[j]? == some '\\' then
          j := j + 1 + max 1 ((cs.extract (j + 1) cs.size).toList.takeWhile Char.isAlpha).length
      for _ in [0:2] do
        j := spaces j
        if let some e := group j '[' ']' then j := e
      j := spaces j
      match group j '{' '}' with
      | some e => out := out.push (at_[i]?.getD 0, at_[e]?.getD u); i := e
      | none => i := j
    else i := j
  return out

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
    PieceKind × Path Int × Option (Bounds Int) × Option String :=
  let sp := spOf em
  match it with
  | .glyph face c x y size _ shadow col _ =>
    let s := sp size
    let (ox, oy) := (lx + sp x, ly + sp y)
    let outlines : Option (Array (Path Int × Int × FontSet.Placement)) :=
      (fs.drawn face c).mapM fun (r, pl) => do
        let f ← fs.fonts[r.font]?
        let p ← (f.outline r.glyph).toOption
        return (p, (f.unitsPerEm : Int), pl)
    match outlines with
    | none | some #[] => (.glyph, notdefOutline ox oy s, none, col)
    | some glyphs =>
      let cmds := glyphs.flatMap fun (p, upem, pl) =>
        let sign : Int := if mirrored then -1 else 1
        let dx := (if shadow then Em.roundDiv (s * 2) 100 else 0) +
          sign * Em.roundDiv (pl.dx * s) (65536 * upem)
        let dy := (if shadow then Em.roundDiv s 100 else 0) -
          Em.roundDiv (pl.dy * s) (65536 * upem)
        let den := 65536 * upem * 1000000
        let pt := fun (q : Point Int) =>
          (⟨ox + dx + Em.roundDiv (sign * q.x * s * pl.xScale + face.slant * q.y * s * 1000) den,
            oy + dy - Em.roundDiv (q.y * s * pl.yScale) den⟩ : Point Int)
        p.cmds.map fun
          | .move q => .move (pt q)
          | .line q => .line (pt q)
          | .quad a q => .quad (pt a) (pt q)
          | .cubic a b q => .cubic (pt a) (pt b) (pt q)
          | .close => .close
      (.glyph, ⟨cmds⟩, none, col)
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

end Pieces

/-! ## The pieces -/

namespace Pieces

/-- `true` if a text is a digit. -/
def isDigit (t : Option String) : Bool :=
  match t.map (·.toList) with
  | some [c] => c.isDigit
  | _ => false

/-- The pieces `ps` of one formula (with parents as indices of `ps`) with a group for each
number: a longest run of adjacent leaves of one group that are digits, with at most one
decimal point between two digits, whose source ranges touch. `text` gives the source text of a
range. -/
def groupNumbers (ps : Array Piece) (text : Nat → Nat → String) : Array Piece := Id.run do
  let digitLeaf := fun (p : Piece) => !p.isGroup && p.node == "textord" && p.source.isSome
  -- the list that a node is in, and its index there: the digits of a number are neighbors in
  -- one list of the parse tree (the `1` and the `2` of `\frac12` are not)
  let place := fun (p : Piece) =>
    let parts := (p.path.splitOn ".").reverse
    (".".intercalate (parts.drop 1).reverse, (parts.headD "").toNat?)
  let next := fun (a b : Piece) => (place a).1 == (place b).1 &&
    ((place a).2.map (· + 1)) == (place b).2 && (place b).2.isSome
  let mut out : Array Piece := Array.mkEmpty ps.size
  let mut map : Array Nat := Array.replicate ps.size 0
  let remap := fun (map : Array Nat) (p : Piece) =>
    { p with parent := p.parent.map fun q => map[q]?.getD 0 }
  let mut i := 0
  for _ in [0:ps.size] do
    let some p := ps[i]? | break
    -- the run of digits (and one point) from `i`
    let mut n := 0
    let mut points := 0
    if digitLeaf p && isDigit p.text then
      n := 1
      for _ in [0:ps.size] do
        let some prev := ps[i + n - 1]? | break
        let some q := ps[i + n]? | break
        let touches := q.parent == p.parent && digitLeaf q && next prev q &&
          (prev.source.map (·.2)) == (q.source.map (·.1))
        if touches && isDigit q.text then n := n + 1
        else if touches && q.text == some "." && points == 0 &&
            ((ps[i + n + 1]?).map fun r => r.parent == p.parent && digitLeaf r && next q r &&
              isDigit r.text && (q.source.map (·.2)) == (r.source.map (·.1))) == some true then
          n := n + 2; points := 1
        else break
    if n < 2 then
      map := map.setIfInBounds i out.size
      out := out.push (remap map p)
      i := i + 1
    else
      let run := ps.extract i (i + n)
      let last := run.back?.getD p
      let source := match p.source, last.source with
        | some (a, _), some (_, b) => some (a, b)
        | _, _ => none
      let box := run.foldl (fun b q => b.union q.box) p.box
      let group := out.size
      out := out.push (remap map
        { p with id := .position s!"{p.path}+{n - 1}", kind := .group, node := "number"
                 tag := none, data := #[], path := s!"{p.path}+{n - 1}", source
                 text := source.map fun (a, b) => text a b, box
                 items := (run.foldl (fun m q => min m q.items.1) p.items.1,
                   run.foldl (fun m q => max m q.items.2) p.items.2)
                 leafCount := n, outline := {}, clip := none, color := none })
      for h : k in [0:run.size] do
        map := map.setIfInBounds (i + k) out.size
        out := out.push { run[k] with parent := some group }
      i := i + n
  return out

end Pieces

open Pieces in
/-- The pieces of a label before they have their ids: the id of each piece is its path. -/
def rawPieces (l : Label) : Array Piece := Id.run do
  let dl := l.list
  let em := Label.em
  let mirroredAt := fun (i : Nat) => dl.mirrored.any fun (a, b) => a ≤ i && i < b
  -- the shape and the box of each item, and whether it has ink
  let mut shapes :
      Array (PieceKind × Path Int × Option (Bounds Int) × Option String × Bounds Int) :=
    Array.replicate dl.items.size default
  let mut ink : Array Bool := Array.replicate dl.items.size false
  for (line, lx, ly) in linePlacement dl em do
    for i in [line.start:line.stop] do
      let some it := dl.items[i]? | continue
      let (kind, outline, clip, color) := itemShape l.fonts it em lx ly (mirroredAt i)
      let some bounds := outline.controlBounds | continue
      let box := match clip with
        | some c => clipBox bounds c
        | none => bounds
      shapes := shapes.setIfInBounds i (kind, outline, clip, color, box)
      ink := ink.setIfInBounds i true
  let leaf := fun (i : Nat) (path : String) (formula : Option Nat) (parent : Option Nat) =>
    let (kind, outline, clip, color, box) := shapes[i]?.getD default
    ({ id := .position path, kind, formula, path, box, items := (i, i + 1), outline, clip, color
       parent } : Piece)
  -- a range of the text that was typeset as a range and a text of the source of the label
  let inSource := fun (r : Nat × Nat) =>
    let b := min (r.2 - l.offset) l.source.length
    if l.offset ≤ r.1 && r.1 - l.offset < b then some (r.1 - l.offset, b) else none
  let sources := spans l.typeset
  let mut out : Array Piece := #[]
  let mut textIndex := 0
  let mut i := 0
  for h : k in [0:dl.formulas.size + 1] do
    let stop := (dl.formulas[k]?.map (·.start)).getD dl.items.size
    -- the items of the text before formula `k`
    for j in [i:stop] do
      if !(ink[j]?.getD false) then continue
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
        if ink[j]?.getD false then out := out.push (leaf j s!"f{k}/{j - f.start}" (some k) none)
    let span := (sources[k]?).bind fun s => if s.source == f.source then some s else none
    let nodes := tree.nodes
    let defs := definitionRanges f.source
    -- the node of `\displaystyle` that `typesetMath` puts around the formula is not a piece
    let wrapped := k == 0 && l.offset > 1 && (nodes[0]?.map (·.type)) == some "styling"
    -- for each node: the items with ink that it draws itself, and those of the nodes in it
    let mut own : Array (Array Nat) := Array.replicate nodes.size #[]
    let mut loose : Array Nat := #[]
    for h : j in [0:tree.itemNode.size] do
      if !(ink[f.start + j]?.getD false) then continue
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
    -- for a node with one leaf: the node that draws it
    let mut single : Array (Option Nat) :=
      (Array.range nodes.size).map fun n => if (own[n]?.getD #[]).size == 1 then some n else none
    -- a node has a greater number than the node that it is in
    for r in [0:nodes.size] do
      let n := nodes.size - 1 - r
      let some parent := (nodes[n]?).bind (·.parent) | continue
      if count[n]?.getD 0 > 0 then single := single.setIfInBounds parent (single[n]?.join)
      count := count.modify parent (· + count[n]?.getD 0)
      first := first.modify parent (min · (first[n]?.getD 0))
      last := last.modify parent (max · (last[n]?.getD 0))
      boxes := boxes.modify parent fun b => match b, boxes[n]?.join with
        | some b, some c => some (b.union c)
        | some b, none => some b
        | none, c => c
    -- the pieces of the formula, a node before the nodes in it, with parents as indices of
    -- `local`
    let mut loc : Array Piece := #[]
    -- the location of each node that is written where the node is, and those of the leaves
    let mut writtenAt : Array (Option SourceRange) := Array.replicate nodes.size none
    let mut claimed : Array SourceRange := #[]
    let mut pieceOf : Array (Option Nat) := Array.replicate nodes.size none
    -- how many nodes of one node have one location: the nodes of an expansion that is more
    -- than one node have the location of the call together, and none of them has its text
    let mut sharing : Std.HashMap (Nat × SourceRange) Nat := {}
    for h : n in [0:nodes.size] do
      if count[n]?.getD 0 == 0 then continue
      if let some r := nodes[n].loc then
        let key := ((nodes[n].parent.map (· + 1)).getD 0, r)
        sharing := sharing.insert key (sharing.getD key 0 + 1)
    for h : n in [0:nodes.size] do
      if count[n]?.getD 0 == 0 || (wrapped && n == 0) then continue
      let info := nodes[n]
      -- a node around one leaf that is written with the same text is not a piece of its own
      -- (the `1` of `\frac12` as an argument and as a digit): the leaf is the piece
      let leafLoc := (single[n]?.join).bind fun m => (nodes[m]?).bind (·.loc)
      if count[n]?.getD 0 == 1 && (own[n]?.getD #[]).isEmpty && info.attrs.isEmpty &&
          info.loc.isSome && info.loc == leafLoc then
        pieceOf := pieceOf.setIfInBounds n (info.parent.bind fun p => pieceOf[p]?.join)
        writtenAt := writtenAt.setIfInBounds n (info.parent.bind fun p => writtenAt[p]?.join)
        continue
      -- a node that a macro expansion made has the location of a place in the definition
      -- (a place in a definition, outside the node that it is in, or the place of an earlier
      -- leaf: `\let` gives one token to two places)
      let isLeaf := count[n]?.getD 0 == 1 && (own[n]?.getD #[]).size == 1
      let written := info.loc.bind fun (a, b) =>
        -- (the arguments of a macro call are after the range of the call, which is its name)
        let around := info.parent.bind fun p => writtenAt[p]?.join
        let inParent := match around with
          | some (x, _) => x ≤ a
          | none => true
        let ofParent := around == some (a, b)
        let shared := sharing.getD ((info.parent.map (· + 1)).getD 0, (a, b)) 0 > 1
        if defs.any (fun (x, y) => x ≤ a && b ≤ y) || !inParent || ofParent || shared ||
            (isLeaf && claimed.any fun (x, y) => a < y && x < b) then none
        else some (a, b)
      -- a node without its own text has the range of the node around it, for the nodes in it
      writtenAt := writtenAt.setIfInBounds n
        (written.orElse fun _ => info.parent.bind fun p => writtenAt[p]?.join)
      if isLeaf then
        if let some r := written then claimed := claimed.push r
      let parent := info.parent.bind fun p => pieceOf[p]?.join
      let tag := (info.attrs.find? (·.1 == "id")).map (·.2)
      let data := info.attrs.filterMap fun (key, v) =>
        if key.startsWith "data-" then some ((key.drop 5).toString, v) else none
      let source := (written.bind fun (a, b) => span.bind (·.range a b)).bind inSource
      let text := match source, written with
        | some (a, b), _ => some (slice l.source a b)
        | none, some (a, b) => if span.isSome then none else some (utf16Slice f.source a b)
        | none, none => none
      let path := pre ++ (if wrapped && info.path.startsWith "0.styling." then
        (info.path.drop 10).toString else info.path)
      let mine := own[n]?.getD #[]
      pieceOf := pieceOf.setIfInBounds n (some loc.size)
      if count[n]?.getD 0 == 1 && mine.size == 1 then
        let p := leaf (mine[0]?.getD 0) path (some k) parent
        loc := loc.push { p with node := info.type, tag, data, source, text }
      else
        let me := loc.size
        loc := loc.push
          { id := .position path, kind := .group, node := info.type, tag, data
            formula := some k, path, source, text
            box := (boxes[n]?.join).getD ⟨0, 0, 0, 0⟩
            items := (first[n]?.getD 0, last[n]?.getD 0)
            leafCount := count[n]?.getD 0, parent }
        -- an operator with limits in display style is drawn by the node of its scripts: the
        -- one item of that node is the leaf of the operator, which draws nothing itself
        let operator := (nodes[n + 1]?).bind fun b =>
          if mine.size == 1 && b.parent == some n && b.type == "op" && count[n + 1]?.getD 0 == 0
            && b.path.endsWith ".supsub.base" then some b else none
        for h : q in [0:mine.size] do
          match operator with
          | some b =>
            let source := (b.loc.bind fun (x, y) => span.bind (·.range x y)).bind inSource
            let p := leaf mine[q] (pre ++ (if wrapped && b.path.startsWith "0.styling." then
              (b.path.drop 10).toString else b.path)) (some k) (some me)
            loc := loc.push
              { p with node := b.type, source, text := source.map fun (x, y) => slice l.source x y }
          | none => loc := loc.push (leaf mine[q] s!"{path}/{q}" (some k) (some me))
    for h : q in [0:loose.size] do
      loc := loc.push (leaf loose[q] s!"{pre}/{q}" (some k) none)
    let base := out.size
    for p in groupNumbers loc (slice l.source) do
      out := out.push { p with parent := p.parent.map (· + base) }
  return out

/-- The pieces with their ids (see "Names" in the module docstring). -/
def namePieces (pieces : Array Piece) : Array Piece := Id.run do
  let mut tags : Std.HashSet String := {}
  let mut seen : Std.HashMap String Nat := {}
  let mut paths : Std.HashSet String := {}
  let mut out := Array.mkEmpty pieces.size
  for p in pieces do
    -- the number of the piece among those with its text, with or without a tag
    let occurrence := match p.text with
      | some t => if t.isEmpty then 0 else seen.getD t 0 + 1
      | none => 0
    if let some t := p.text then
      if occurrence > 0 then seen := seen.insert t occurrence
    let tagId := p.tag.bind fun t => if t.isEmpty || tags.contains t then none else some t
    match tagId, p.text with
    | some t, _ =>
      tags := tags.insert t
      out := out.push { p with id := .tag t, occurrence }
    | none, some t =>
      if occurrence > 0 then out := out.push { p with id := .text t occurrence, occurrence }
      else out := out.push { p with id := .position p.path, occurrence }
    | none, none =>
      -- the paths are distinct; a mark is added if one is not
      let mut path := p.path
      for _ in [0:pieces.size + 1] do
        if paths.contains path then path := path ++ "'" else break
      paths := paths.insert path
      out := out.push { p with id := .position path, occurrence }
  return out

/-- The pieces of a label (see the module docstring). -/
def pieces (l : Label) : Array Piece := namePieces (rawPieces l)

namespace Piece

/-- The piece with the id `id`. -/
def find? (ps : Array Piece) (id : PieceId) : Option Piece := ps.find? (·.id == id)

/-- The piece whose id has the text form `name` (`x`, `x#2`, `#lhs`, `@0.frac.num`). -/
def named? (ps : Array Piece) (name : String) : Option Piece := find? ps (PieceId.ofString name)

/-- The piece with the tag `tag`: the first one, whose id is the tag. -/
def withTag? (ps : Array Piece) (tag : String) : Option Piece := find? ps (.tag tag)

/-- The pieces whose source text is `text`, from left to right, with or without a tag. -/
def withText (ps : Array Piece) (text : String) : Array Piece := ps.filter (·.text == some text)

/-- The pieces that are in no group: the glyphs of the text, and the top-level nodes of the
formulas. -/
def topLevel (ps : Array Piece) : Array Piece := ps.filter (·.parent.isNone)

/-- The pieces that are directly in the piece at index `i`. -/
def children (ps : Array Piece) (i : Nat) : Array Piece := ps.filter (·.parent == some i)

/-- The index of the piece with the id `id`. -/
def index? (ps : Array Piece) (id : PieceId) : Option Nat := ps.findIdx? (·.id == id)

/-- `true` if the piece at index `j` is in the piece at index `i`, at any depth. -/
def within (ps : Array Piece) (i j : Nat) : Bool := Id.run do
  let mut cur := (ps[j]?).bind (·.parent)
  for _ in [0:ps.size] do
    match cur with
    | none => return false
    | some c =>
      if c == i then return true
      cur := (ps[c]?).bind (·.parent)
  return false

/-- The leaves of the piece with the id `id`: the piece itself if it is a leaf, and the leaves
in it at any depth if it is a group, in order. -/
def leaves (ps : Array Piece) (id : PieceId) : Array Piece :=
  match index? ps id with
  | none => #[]
  | some i =>
    if !(ps[i]?.map (·.isGroup)).getD false then (ps[i]?).toArray
    else (ps.zipIdx.filter fun (p, j) => !p.isGroup && within ps i j).map (·.1)

/-- The key of a piece for `matching`: its id, if the id is a tag or a source text. With
`ignoreTags`, a tag is not a key. -/
def key? (p : Piece) (ignoreTags : Bool) : Option PieceId :=
  match p.id with
  | .position _ => none
  | .tag t => if ignoreTags then none else some (.tag t)
  | id => some id

/-- The common pieces of two labels and the leaves that have no partner. A caller can show
the warnings to the author and fade each unmatched leaf in or out. -/
structure MatchPlan where
  /-- Disjoint pairs, in the order of the source label. -/
  pairs : Array (Piece × Piece)
  /-- Leaves of the source to fade out. -/
  fadeOut : Array Piece
  /-- Leaves of the destination to fade in. -/
  fadeIn : Array Piece
  /-- Names or texts with more than one possible assignment. -/
  warnings : Array String

/-- Selected nodes of a piece tree and their proper ancestors. -/
private structure Reserved where
  roots : Std.HashSet Nat := {}
  ancestors : Std.HashSet Nat := {}

/-- Reserve the entire subtree at `i` and exclude every group containing it. -/
private def reserve (ps : Array Piece) (i : Nat) (r : Reserved) : Reserved := Id.run do
  let mut ancestors := r.ancestors
  let mut parent := ps[i]?.bind (·.parent)
  for _ in [0:ps.size] do
    let some j := parent | break
    if ancestors.contains j then break
    ancestors := ancestors.insert j
    parent := ps[j]?.bind (·.parent)
  return ⟨r.roots.insert i, ancestors⟩

/-- Does the subtree contain or lie inside a selected piece? -/
private def overlaps (ps : Array Piece) (r : Reserved) (i : Nat) : Bool := Id.run do
  if r.ancestors.contains i then return true
  let mut cur := some i
  for _ in [0:ps.size] do
    let some j := cur | break
    if r.roots.contains j then return true
    cur := ps[j]?.bind (·.parent)
  return false

/-- Collect candidates by explicit name or source text, independent of occurrence number. -/
private def candidates (ps : Array Piece) (ignoreTags : Bool) :
    Std.HashMap PieceId (Array Nat) := Id.run do
  let mut out : Std.HashMap PieceId (Array Nat) := {}
  for h : i in [0:ps.size] do
    let p := ps[i]
    let some id := p.key? ignoreTags | continue
    let key := match id with
      | .text t _ => if !ignoreTags && p.tag.isSome then .tag (p.tag.getD "") else .text t 1
      | k => k
    out := out.alter key fun old => some ((old.getD #[]).push i)
  return out

/-- The leaves outside all selected subtrees, in label order. -/
private def remaining (ps : Array Piece) (r : Reserved) : Array Piece :=
  ps.zipIdx.filterMap fun (p, i) =>
    if p.isGroup || overlaps ps r i then none else some p

/-- Match explicit names first. Then match a text only if exactly one available piece in
each label has it. Larger subtrees take precedence. With `ignoreTags`, compare only text
keys. A match excludes all its leaves in both labels. -/
def matchPlan (a b : Array Piece) (ignoreTags : Bool := false) : MatchPlan := Id.run do
  let left := candidates a ignoreTags
  let right := candidates b ignoreTags
  let mut keys := #[]
  for (key, is) in left do
    let some js := right[key]? | continue
    let size := fun (ps : Array Piece) (idx : Array Nat) =>
      idx.foldl (fun n i => max n (ps[i]?.map (·.leafCount) |>.getD 0)) 0
    keys := keys.push (key, max (size a is) (size b js), is, js)
  let tagged := fun k => k matches PieceId.tag _
  let ordered := keys.qsort fun (k, n, is, _) (l, m, js, _) =>
    if tagged k != tagged l then tagged k
    else if n != m then n > m else is[0]?.getD 0 < js[0]?.getD 0
  let mut src : Reserved := {}
  let mut dst : Reserved := {}
  let mut pairs := #[]
  let mut warnings := #[]
  for (key, _, is, js) in ordered do
    let xs := is.filter (!overlaps a src ·)
    let ys := js.filter (!overlaps b dst ·)
    if xs.isEmpty || ys.isEmpty then continue
    let (#[i], #[j]) := (xs, ys) | do
      warnings := warnings.push s!"Ambiguous formula part {key}. Give each part a unique tag."
      continue
    let some p := a[i]? | continue
    let some q := b[j]? | continue
    src := reserve a i src
    dst := reserve b j dst
    pairs := pairs.push (i, p, q)
  return {
    pairs := (pairs.qsort (·.1 < ·.1)).map (·.2), warnings,
    fadeOut := remaining a src, fadeIn := remaining b dst }

/-- The pairs of `matchPlan` in source order. Use the plan for the unmatched leaves and
warnings. The occurrence numbers of two matched pieces can differ. -/
def matching (a b : Array Piece) (ignoreTags : Bool := false) : Array (Piece × Piece) :=
  (matchPlan a b ignoreTags).pairs

/-- The invariants of the pieces of a display list with `items` items, as a check:

* the ids are distinct, and so are their text forms, and each text form reads back as its id
* each item is in at most one leaf
* the source ranges of two leaves do not overlap
* the parent of a piece is a group before it, and the range and the box of a group contain
  those of each piece in it. -/
def wellFormed (ps : Array Piece) (items : Nat) : Bool := Id.run do
  let mut ids : Std.HashSet PieceId := {}
  let mut names : Std.HashSet String := {}
  let mut covered : Array Nat := Array.replicate items 0
  let mut ranges : Array (Nat × Nat) := #[]
  for h : i in [0:ps.size] do
    let p := ps[i]
    if ids.contains p.id || names.contains p.name then return false
    if PieceId.ofString p.name != p.id then return false
    ids := ids.insert p.id
    names := names.insert p.name
    if p.items.1 ≥ p.items.2 || p.items.2 > items then return false
    if !p.isGroup then
      if p.items.2 != p.items.1 + 1 || p.leafCount != 1 then return false
      covered := covered.modify p.items.1 (· + 1)
      if let some r := p.source then
        if p.formula.isSome then ranges := ranges.push r
    if let some j := p.parent then
      let some g := ps[j]? | return false
      if j ≥ i || !g.isGroup then return false
      if p.items.1 < g.items.1 || p.items.2 > g.items.2 then return false
      if p.box.xMin < g.box.xMin || p.box.xMax > g.box.xMax || p.box.yMin < g.box.yMin ||
          p.box.yMax > g.box.yMax then return false
  let sorted := ranges.qsort fun a b => a.1 < b.1
  for h : i in [0:sorted.size] do
    if let some next := sorted[i + 1]? then
      if sorted[i].2 > next.1 then return false
  return covered.all (· ≤ 1)

end Piece

end Label

end LeAnTeX
