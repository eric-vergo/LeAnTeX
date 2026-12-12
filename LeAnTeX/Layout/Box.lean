/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Layout.Options

/-!
# The box tree

The layout of a formula: the HTML box tree of KaTeX (`domTree.ts`), node for node, with every
vertical dimension that KaTeX calculates. This tree is what KaTeX's `buildHTML` returns. Thus a
back end that writes the markup of KaTeX prints the tree directly. The display list
(`LeAnTeX.Layout.Display`) is calculated from the tree.

## Main definitions

* `CssValue`, `Css`: the value of a CSS property, and an ordered set of properties (KaTeX's
  `CssStyle`). The order is the order in which KaTeX sets the properties, and the markup of
  KaTeX keeps it.
* `SvgChild`: a `path` or a `line` of an inline SVG image.
* `BoxKind`: span, anchor, symbol, document fragment, SVG image, image.
* `Box`: a node with its classes, height, depth, maxFontSize, style, attributes and children.

## Invariants

The layout keeps KaTeX's conventions:

* `height` and `depth` are in em of the font size of the node. A span that changes the font
  size (`katex-sizing reset-sizeA sizeB`) has its own `height` and `depth` scaled to the size
  of the parent. Thus the extent of a parent is the maximum of the extents of its children.
* `maxFontSize` is the largest size multiplier inside the node. `makeVList` uses it for the
  height of its struts.
* Lengths in `style` are em of the font size of the node. They are rounded to 1e-4 em only
  when they are printed (`Em.css`).

Two fields are additions of LeAnTeX, and the tree of KaTeX has neither of them:

* `loc`: the source range of the parse node for which the box was built
* the `font` of a symbol: the metric font in which KaTeX measured the symbol.

`middle` is the marker of KaTeX on a `\middle` delimiter. The markup does not show this marker.

## References

* KaTeX's `src/domTree.ts` and `src/tree.ts` (MIT license, see `LICENSE-KaTeX`).
-/

namespace LeAnTeX

/-- A CSS property value: a length (printed as KaTeX's `makeEm` prints it) or a string. -/
inductive CssValue where
  /-- A length in em. -/
  | em (x : Em)
  /-- Any other value (`relative`, a color, `0.04em solid`, …). -/
  | str (s : String)
  deriving BEq, Inhabited, Repr

/-- The text of a value as it appears in KaTeX's markup. -/
def CssValue.text : CssValue → String
  | .em x => x.css
  | .str s => s

/-- A decimal number (`-0.5`, `.25`, `3`) as a length in em, rounded to the nearest unit. -/
def parseDecimal (s : String) : Option Em := Id.run do
  let (neg, body) := if s.startsWith "-" then (true, (s.drop 1).toString) else (false, s)
  let parts := body.splitOn "."
  let (ip, fp) := match parts with
    | [a] => (a, "")
    | [a, b] => (a, b)
    | _ => ("x", "")
  if (ip.isEmpty && fp.isEmpty) || !(ip ++ fp).all Char.isDigit then return none
  let digits := (ip ++ fp).foldl (fun n c => n * 10 + (c.toNat - '0'.toNat)) 0
  let x := Em.ofRatio digits (10 ^ fp.length)
  return some (if neg then -x else x)

/-- A CSS value from its text. The value is a length when the text is a number followed by
`em`. -/
def CssValue.ofText (s : String) : CssValue :=
  if s.endsWith "em" then
    let num := (s.dropEnd 2).toString
    match parseDecimal num with
    | some x => .em x
    | none => .str s
  else .str s

/-- The style of a node: CSS properties under the camel-case names of KaTeX, in the order in
which they were set. -/
structure Css where
  /-- The properties. -/
  props : Array (String × CssValue) := #[]
  deriving BEq, Inhabited, Repr

namespace Css

/-- The value of a property. -/
def get? (c : Css) (key : String) : Option CssValue :=
  (c.props.find? (·.1 == key)).map (·.2)

/-- Sets a property. A property that is already set keeps its place, as in the key order of
a JavaScript object. -/
def set (c : Css) (key : String) (v : CssValue) : Css :=
  match c.props.findIdx? (·.1 == key) with
  | some i => ⟨c.props.setIfInBounds i (key, v)⟩
  | none => ⟨c.props.push (key, v)⟩

/-- Sets a length. -/
def setEm (c : Css) (key : String) (x : Em) : Css := c.set key (.em x)

/-- `true` if two styles set the same properties to the same values, in any order. -/
def sameAs (a b : Css) : Bool :=
  a.props.all (fun (k, v) => b.get? k == some v) && b.props.all (fun (k, v) => a.get? k == some v)

/-- `true` if no property is set. -/
def isEmpty (c : Css) : Bool := c.props.isEmpty

end Css

/-- A child of an inline SVG image. -/
inductive SvgChild where
  /-- A path of KaTeX's path table by name, or with explicit data (`alternate`). -/
  | path (name : String) (alternate : Option String)
  /-- A line, with its attributes. -/
  | line (attrs : Array (String × String))
  deriving BEq, Inhabited, Repr

/-- The kind of a box node. -/
inductive BoxKind where
  /-- A `span`. -/
  | span
  /-- A link (`a`). -/
  | anchor
  /-- A run of text in one font: KaTeX's `SymbolNode`. `font` is the metric font. -/
  | symbol (text : String) (font : String)
  /-- A document fragment: its children stand in its place. -/
  | fragment
  /-- An inline SVG image. Its attributes are the `attrs` of the node. -/
  | svg (children : Array SvgChild)
  /-- An image. -/
  | img (src : String) (alt : String)
  deriving BEq, Inhabited, Repr

/-- A node of the box tree. -/
structure Box where
  /-- What the node is. -/
  kind : BoxKind := .span
  /-- Its classes, in the order of KaTeX. As in KaTeX, empty strings can occur. The markup and
  the comparisons ignore them. -/
  classes : Array String := #[]
  /-- Height above the baseline, in em of the font size of the node. -/
  height : Em := 0
  /-- Depth below the baseline. -/
  depth : Em := 0
  /-- The largest size multiplier inside. -/
  maxFontSize : Em := 0
  /-- The CSS style. -/
  style : Css := {}
  /-- HTML attributes. -/
  attrs : Array (String × String) := #[]
  /-- Children. -/
  children : Array Box := #[]
  /-- The italic correction. It is always set on symbols, and on some spans. -/
  italic : Option Em := none
  /-- The skew of a symbol (for accents). -/
  skew : Em := 0
  /-- The advance width. It is always set on symbols, and on some spans. -/
  width : Option Em := none
  /-- The source range of the parse node for which the box was built. -/
  loc : OLoc := .absent
  /-- For a symbol that holds a run of merged symbols (`tryCombineChars`): the source range of
  each character of the run. It is empty for a symbol that is not merged. This field is an
  addition of LeAnTeX, as `loc` is. -/
  charLocs : Array OLoc := #[]
  /-- For a symbol, the math style in which it was laid out. The MathML writer gives each
  token the same style (`LeAnTeX.Backend.mathML`), and the tests compare the two. -/
  mathStyle : Option MathStyle := none
  /-- For a `\middle` delimiter, the delimiter and the options in which it was built. The
  enclosing `\left … \right` builds the delimiter again at the height of its contents (KaTeX's
  `isMiddle`). -/
  middle : Option (String × Options) := none
  deriving Inhabited

namespace Box

/-- `true` if the node has a class. -/
def hasClass (b : Box) (c : String) : Bool := b.classes.contains c

/-- Adds a class at the end. -/
def addClass (b : Box) (c : String) : Box := { b with classes := b.classes.push c }

/-- Sets a style property to a length. -/
def setStyle (b : Box) (key : String) (x : Em) : Box := { b with style := b.style.setEm key x }

/-- Sets a style property to a string. -/
def setStyleStr (b : Box) (key s : String) : Box := { b with style := b.style.set key (.str s) }

/-- `true` if the node is a symbol. -/
def isSymbol (b : Box) : Bool := match b.kind with
  | .symbol .. => true
  | _ => false

/-- `true` if the node is a document fragment. -/
def isFragment (b : Box) : Bool := b.kind == .fragment

/-- The italic correction (zero if it is not set). -/
def italicOr0 (b : Box) : Em := b.italic.getD 0

/-- The text of the symbol (empty for other nodes). -/
def text (b : Box) : String := match b.kind with
  | .symbol t _ => t
  | _ => ""

end Box

end LeAnTeX
