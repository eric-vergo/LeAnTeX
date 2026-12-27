/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Layout.Display

/-!
# Horizontal lists

The material of a paragraph as the TeX line breaker receives it: glyphs, kerns, glue,
penalties, discretionaries, boxes and rules. Each length is an integer number of TeX scaled
points (sp, 2⁻¹⁶ pt). Thus the line breaker calculates exactly what TeX calculates.

## Main definitions

* `Glue`: a natural width with a stretch and a shrink, each of an order (finite, `fil`, `fill`,
  `filll`).
* `KernKind`, `DiscKind`: the subtypes of kerns and discretionaries that the line breaker tells
  apart (they are LuaTeX's subtypes).
* `HNode`: a node of a horizontal list.
* `HNode.width`, `listWidth`: widths, with a discretionary counted by its unbroken text.
* `HNode.discardable`: the nodes TeX drops at the start of a line.

## Implementation notes

The three texts of a discretionary can hold only glyphs, kerns, boxes and rules, as in TeX.
The line breaker refuses any other node there. Thus `listWidth` counts a discretionary nested
in another discretionary as empty. The content of a box is kept for drawing, and its
dimensions are stored with it.
-/

namespace LeAnTeX.Text

/-- Glue: a natural width, a stretch and a shrink (sp), each of an order: 0 finite, 1 `fil`,
2 `fill`, 3 `filll`. -/
structure Glue where
  /-- The natural width. -/
  width : Int := 0
  /-- The stretch. -/
  stretch : Int := 0
  /-- The order of the stretch. -/
  stretchOrder : Nat := 0
  /-- The shrink. -/
  shrink : Int := 0
  /-- The order of the shrink. -/
  shrinkOrder : Nat := 0
  deriving BEq, DecidableEq, Inhabited, Repr

/-- The kind of a kern, as the LuaTeX subtypes: a font kern between two glyphs, an explicit
`\kern`, an accent kern, or an italic correction. A line can break at an explicit kern or at
an italic correction that glue follows. A font kern is never discarded at a break. -/
inductive KernKind where
  /-- A font kern (subtype 0). -/
  | font
  /-- An explicit `\kern` (subtype 1). -/
  | explicit
  /-- An accent kern (subtype 2). -/
  | accent
  /-- An italic correction (subtype 3). -/
  | italic
  deriving BEq, DecidableEq, Inhabited, Repr

/-- The kind of a discretionary, as the LuaTeX subtypes. The kinds are `\discretionary`, `\-`,
the automatic discretionary after an explicit hyphen, and a hyphenation point that the patterns
found (`syllable`). The first pass of the line breaker does not break at a `syllable`
discretionary, because the first pass of TeX does not hyphenate. -/
inductive DiscKind where
  /-- `\discretionary` (subtype 0). -/
  | discretionary
  /-- `\-` (subtype 1). -/
  | explicit
  /-- After an explicit hyphen (subtype 2). -/
  | automatic
  /-- From the hyphenation patterns (subtype 3). -/
  | syllable
  deriving BEq, DecidableEq, Inhabited, Repr

/-- A node of a horizontal list. Lengths are in sp. -/
inductive HNode where
  /-- A glyph. It has its character (after ligatures), its glyph index in its font, its width,
  height and depth, and its font. The font is an index into the table of fonts of the caller. -/
  | glyph (char : Char) (glyph : Nat) (width height depth : Int) (font : Nat)
  /-- A kern. -/
  | kern (width : Int) (kind : KernKind)
  /-- Glue, with its LuaTeX subtype (13 an interword space, 15 `\parfillskip`, 0 user
  glue). -/
  | glue (g : Glue) (subtype : Nat)
  /-- A penalty. A value of 10000 or more forbids a break. A value of -10000 or less forces a
  break. -/
  | penalty (p : Int)
  /-- A discretionary. It has the penalty for a break at it and three texts:

  * the text that ends the line (`pre`)
  * the text that starts the next line (`post`)
  * the text when no break occurs at it (`replace`). -/
  | disc (penalty : Int) (pre post replace : Array HNode) (kind : DiscKind)
  /-- A box of material set at its natural width: its dimensions, its shift down from the
  baseline, and its content. -/
  | box (width height depth shift : Int) (content : Array HNode)
  /-- A rule. -/
  | rule (width height depth : Int)
  /-- A formula laid out by the math layout, as an unbreakable box: its dimensions and its
  display list, whose em is `size` sp. -/
  | math (width height depth : Int) (display : DisplayList) (size : Int)
  deriving Inhabited

namespace HNode

/-- The width of a node outside the text of a discretionary. For glue, it is the natural
width. For a discretionary, it is the width of its `replace` text (a discretionary inside that
text counts as empty). For a penalty, it is 0. -/
def width : HNode → Int
  | glyph _ _ w _ _ _ | kern w _ | box w _ _ _ _ | rule w _ _ | math w _ _ _ _ => w
  | glue g _ => g.width
  | penalty _ => 0
  | disc _ _ _ r _ => r.foldl (init := 0) fun acc n => acc + match n with
    | glyph _ _ w _ _ _ | kern w _ | box w _ _ _ _ | rule w _ _ | math w _ _ _ _ => w
    | glue g _ => g.width
    | _ => 0

/-- The nodes that TeX drops at the start of a line after a break: glue, penalties, and kerns
other than font kerns and accent kerns. -/
def discardable : HNode → Bool
  | glue .. | penalty _ => true
  | kern _ k => k == .explicit || k == .italic
  | _ => false

/-- `true` if a node can be in the text of a discretionary. -/
def allowedInDisc : HNode → Bool
  | glyph .. | kern .. | box .. | rule .. => true
  | _ => false

/-- The height of a node above the baseline, as `\hbox` measures it (for a box, its height
minus its shift). -/
def height : HNode → Int
  | glyph _ _ _ h _ _ | rule _ h _ | math _ h _ _ _ => h
  | box _ h _ s _ => h - s
  | _ => 0

/-- The depth of a node below the baseline, as `\hbox` measures it. -/
def depth : HNode → Int
  | glyph _ _ _ _ d _ | rule _ _ d | math _ _ d _ _ => d
  | box _ _ d s _ => d + s
  | _ => 0

end HNode

/-- How deep lists are nested in a node: 0 for a node that holds no list, and one more than its
deepest list for a box or a discretionary. -/
def HNode.nesting : HNode → Nat
  | .box _ _ _ _ c => 1 + c.attach.foldl (fun m ⟨n, _⟩ => max m n.nesting) 0
  | .disc _ a b r _ =>
    1 + max (a.attach.foldl (fun m ⟨n, _⟩ => max m n.nesting) 0)
      (max (b.attach.foldl (fun m ⟨n, _⟩ => max m n.nesting) 0)
        (r.attach.foldl (fun m ⟨n, _⟩ => max m n.nesting) 0))
  | _ => 0

/-- The levels of a list and of the lists nested in it. A function that goes down one level at a
time reads the whole list with this many levels. -/
def listLevels (l : Array HNode) : Nat := l.foldl (fun m n => max m n.nesting) 0 + 1

/-- The width of a list of nodes, each by `HNode.width`. -/
def listWidth (l : Array HNode) : Int := l.foldl (init := 0) fun acc n => acc + n.width

end LeAnTeX.Text
