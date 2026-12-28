/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.Pack

/-!
# TeX's boxes

The horizontal and vertical lists that the math layout of TeX builds. Their nodes are
characters of fonts, boxes with their glue setting, rules, glue, kerns and penalties. There are
also the math nodes that open and close an inline formula. Lengths are in sp.

`hpack` packs a list into a box at its natural size or to a given size, as TeX does. `vpack`
packs a list at its natural size. Boxes keep their content, so it is possible to draw a box and
to check its dimensions against its children.

## Main definitions

* `Node`: a node of a list.
* `Node.paint`: a node in a color.
* `hpack`: TeX's `hpack` (natural, or exactly to a size).
* `vpack`: TeX's `vpackage` (natural).
* `Node.width`, `height`, `depth`: the extent of a node in a horizontal list.

## References

* D. E. Knuth, *TeX: The Program*, §133–§159 (the node types), §649–§679 (`hpack`,
  `vpackage`).
-/

namespace LeAnTeX.TeXMath

open LeAnTeX.Text (Glue KernKind GlueSet hpackGlue)

/-- A node of a horizontal or vertical list. The nodes that make ink (characters, glyphs and rules)
have a color, or `none` for the color of the text around the formula. The color has no part in
the dimensions. -/
inductive Node where
  /-- A character of a font, with its width, height and depth. The font is an index into the
  font table of the layout. -/
  | char (font : Nat) (code : Nat) (width height depth : Int) (color : Option String := none)
  /-- A glyph of an OpenType font, set by the shaping of the text layer (for text in a
  formula). It has the index of the font, the character that the glyph shows, the glyph, and
  its width, height and depth. -/
  | glyph (font : Nat) (char : Char) (glyph : Nat) (width height depth : Int)
      (color : Option String := none)
  /-- A box. It has a direction (vertical or horizontal), its width, height and depth, its
  shift, its glue setting and its content. The shift moves a box in a horizontal list down, and
  a box in a vertical list to the right. -/
  | box (vertical : Bool) (width height depth shift : Int) (set : GlueSet) (list : Array Node)
  /-- A rule. A dimension is `none` if it is running, that is, if it comes from the enclosing
  box. -/
  | rule (width height depth : Option Int) (color : Option String := none)
  /-- Glue, with LuaTeX's subtype (0 user glue, 17–19 `\thinmuskip`, `\medmuskip`,
  `\thickmuskip`, 99 math glue). -/
  | glue (g : Glue) (subtype : Nat)
  /-- A kern. -/
  | kern (width : Int) (kind : KernKind)
  /-- A penalty. -/
  | penalty (p : Int)
  /-- The start (`after = false`) or end of an inline formula, with `\mathsurround`. -/
  | math (after : Bool) (surround : Int)
  deriving Inhabited

namespace Node

/-- The width of a node in a horizontal list (glue at its natural width). -/
def width : Node → Int
  | char _ _ w _ _ _ | glyph _ _ _ w _ _ _ | box _ w _ _ _ _ _ | kern w _ | math _ w => w
  | rule w _ _ _ => w.getD 0
  | glue g _ => g.width
  | penalty _ => 0

/-- The height of a node in a horizontal list. For a box, this is its height minus its
shift. -/
def height : Node → Int
  | char _ _ _ h _ _ | glyph _ _ _ _ h _ _ => h
  | box _ _ h _ s _ _ => h - s
  | rule _ h _ _ => h.getD 0
  | _ => 0

/-- The depth of a node in a horizontal list. For a box, this is its depth plus its shift. -/
def depth : Node → Int
  | char _ _ _ _ d _ | glyph _ _ _ _ _ d _ => d
  | box _ _ _ d s _ _ => d + s
  | rule _ _ d _ => d.getD 0
  | _ => 0

/-- The extent of a node in a vertical list. For a box or a rule, this is its height plus its
depth. For a kern or glue, it is the width. -/
def vSize : Node → Int
  | box _ _ h d _ _ _ => h + d
  | rule _ h d _ => h.getD 0 + d.getD 0
  | kern w _ => w
  | glue g _ => g.width
  | char _ _ _ h d _ => h + d
  | _ => 0

/-- The width of a node in a vertical list. For a box, this is its width plus its shift. -/
def vWidth : Node → Int
  | box _ w _ _ s _ _ => w + s
  | rule w _ _ _ => w.getD 0
  | char _ _ w _ _ _ => w
  | _ => 0

/-- A box with its shift set to `s` (other nodes do not change). -/
def withShift (s : Int) : Node → Node
  | box v w h d _ g l => box v w h d s g l
  | n => n

/-- A box with its width set to `w` (other nodes do not change), as TeX assigns `width(b)`. -/
def withWidth (w : Int) : Node → Node
  | box v _ h d s g l => box v w h d s g l
  | n => n

/-- A box with its height and depth set (other nodes do not change). -/
def withHD (h d : Int) : Node → Node
  | box v w _ _ s g l => box v w h d s g l
  | n => n

/-- The height of a box without its shift. For other nodes, this is `height`. -/
def boxHeight : Node → Int
  | box _ _ h _ _ _ _ => h
  | n => n.height

/-- The depth of a box without its shift. For other nodes, this is `depth`. -/
def boxDepth : Node → Int
  | box _ _ _ d _ _ _ => d
  | n => n.depth

/-- The shift of a box (0 for other nodes). -/
def shift : Node → Int
  | box _ _ _ _ s _ _ => s
  | _ => 0

/-- `true` if the node is a box. -/
def isBox : Node → Bool
  | box .. => true
  | _ => false

/-- The content of a box (empty for other nodes). -/
def list : Node → Array Node
  | box _ _ _ _ _ _ l => l
  | _ => #[]

/-- The node with the color `c`, and the nodes in it also. A character or a rule that has a color of
its own keeps it. The dimensions do not change. -/
def paint (c : String) : Node → Node
  | char f k w h d col => char f k w h d (col <|> some c)
  | glyph f k g w h d col => glyph f k g w h d (col <|> some c)
  | rule w h d col => rule w h d (col <|> some c)
  | box v w h d s g l => box v w h d s g (l.map (paint c))
  | n => n

/-- The number of nodes in a node, with itself. -/
def count : Node → Nat
  | box _ _ _ _ _ _ l => l.foldl (init := 1) fun k n => k + n.count
  | _ => 1

end Node

/-- The totals of stretch and shrink for each order of the glue in a list. -/
def glueTotals (l : Array Node) : Array Int × Array Int :=
  l.foldl (init := (#[0, 0, 0, 0], #[0, 0, 0, 0])) fun (st, sh) n => match n with
    | .glue g _ =>
      (st.modify g.stretchOrder (· + g.stretch), sh.modify g.shrinkOrder (· + g.shrink))
    | _ => (st, sh)

/-- TeX's `hpack`: a horizontal box of the list. Its width is the natural width (`to = none`),
or exactly `to` with its glue set. The height and depth are the largest of the children
(with their shifts), and never less than 0. -/
def hpack (l : Array Node) (to : Option Int := none) : Node :=
  let w := l.foldl (init := 0) fun a n => a + n.width
  let h := l.foldl (init := 0) fun a n => max a n.height
  let d := l.foldl (init := 0) fun a n => max a n.depth
  match to with
  | none => .box false w h d 0 {} l
  | some t =>
    let (st, sh) := glueTotals l
    .box false t h d 0 (hpackGlue w t st sh) l

/-- TeX's `vpackage` at natural height with no depth limit: a vertical box of the list. Its
height is the sum of the sizes of the children, without the depth of the last box. That depth
is the depth of the vertical box (0 when the list ends with glue or a kern). Its width is the
largest width of the children (with shifts). -/
def vpack (l : Array Node) : Node := Id.run do
  let mut w := 0
  let mut x := 0
  let mut d := 0
  for n in l do
    match n with
    | .box _ bw bh bd s _ _ =>
      x := x + d + bh
      d := bd
      w := max w (bw + s)
    | .rule rw rh rd _ =>
      x := x + d + rh.getD 0
      d := rd.getD 0
      w := max w (rw.getD 0)
    | .glue g _ => x := x + d + g.width; d := 0
    | .kern k _ => x := x + d + k; d := 0
    | .char _ _ cw ch cd _ => x := x + d + ch; d := cd; w := max w cw
    | _ => pure ()
  return .box true w x d 0 {} l

end LeAnTeX.TeXMath
