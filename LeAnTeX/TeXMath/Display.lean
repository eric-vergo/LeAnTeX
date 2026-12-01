/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Font
import LeAnTeX.TeXMath.Data.Glyphs
import LeAnTeX.Layout.Display
import LeAnTeX.Layout.Metrics

/-!
# Drawings of the boxes of the TeX-rule layout

This module changes a list of boxes into positioned drawing operations: the glyphs and rules of
the display list (`LeAnTeX.DisplayList`). It places them as TeX's `hlist_out` and `vlist_out`
place them. Glue is at its set size. The stretch or shrink of the set order accumulates, and the
running total is rounded.

The Computer Modern metric files have no outlines here. Thus each character is drawn as
follows:

* A character of a metric font is drawn with the glyph of New Computer Modern Math
  (`NewCMMath-Book.otf`) that shows the same symbol (`LeAnTeX.TeXMath.Data.Glyphs`). It is at
  the position and size that the metrics of TeX give it.
* A `cmex` size variant is drawn through the `Size1`–`Size4` faces of the back ends (the `MATH`
  variants of the math font).
* A character of an OpenType text font is drawn with that font.

The drawing is a choice of shapes, not of positions: each box keeps the dimensions of TeX.

## Main definitions

* `drawFont`: the face and character that draw a character of a font.
* `itemsOf`: the items of a list at a position.
* `displayListOf`: the list of a formula as a display list in em of its size.
-/

namespace LeAnTeX.TeXMath

open LeAnTeX.Text (GlueSet)

/-- The file of the font that draws the characters of metric fonts. -/
def mathDrawFont : String := "NewCMMath-Book.otf"

/-- The face and character that draw a character of a font. For a metric font, they come from
`Data.Glyphs.unicodeOf`. A character of an OpenType font is drawn as itself in that font. -/
def drawFont (f : MathFont) (code : Nat) : Option (Face × Char) :=
  match f with
  | .tfm t =>
    match Data.largeOf t.name code with
    | some (face, u) =>
      -- a size variant: the back end's KaTeX `Size` faces pick the math font's variant
      if face.isEmpty then some ({ font := some mathDrawFont, family := mathDrawFont }, u)
      else some ({ family := face }, u)
    | none =>
      (Data.unicodeOf t.name code).map fun u =>
        ({ font := some mathDrawFont, family := mathDrawFont }, u)
  | .otf t =>
    some ({ font := some t.info.name, family := t.info.name, slant := t.info.slant,
            smallCaps := t.info.smallCaps }, Char.ofNat code)

/-- How far to the right of its place a character of a metric font goes, when it is drawn as
`u` in the math font. The slash of `\not` is character 54 of `cmsy`, drawn as the combining
long solidus U+0338. In the font of TeX, this slash has no width, and its ink is over the
relation to its right, centered 0.389 em to the right of the origin. But the combining solidus
of the math font is centered 0.2635 em to the left of its origin. Thus the slash moves 0.653 em
of the size. For each other character, the result is 0. -/
def combiningShift (u : Char) (size : Int) : Int :=
  if u.toNat == 0x0338 then Em.roundDiv (653 * size) 1000 else 0

/-- The baseline of a `cmex` character drawn through a `Size` face. The glyph of that face is
centered on the box that the metrics of TeX give the character (baseline `base`, height `h`,
depth `d`). The metrics of KaTeX give the height and depth of the glyph. This centering is
necessary because the size variants of the math font stand on the axis, but the variants of
`cmex` hang from the baseline. -/
def sizeVariantBaseline (face : Face) (u : Char) (size base h d : Int) : Int :=
  match LeAnTeX.charMetrics u.toString face.katexName .math with
  | some m =>
    let hk := Em.roundDiv (m.height.raw * size) Em.unit
    let dk := Em.roundDiv (m.depth.raw * size) Em.unit
    let centre := base + (d - h) / 2
    centre + (hk - dk) / 2
  | none => base

/-- A float rounded to the nearest integer, in the range ±2³⁰ (the glue bound of TeX). -/
def roundGlueFloat (v : Float) : Int :=
  let v := if v > 1073741823 then 1073741823 else if v < -1073741823 then -1073741823 else v
  let r := (v.abs + 0.5).floor
  let n : Int := r.toUInt64.toNat
  if v < 0 then -n else n

/-- The size of each glue of a box set with `g`, in order. -/
def glueSizesOf (g : GlueSet) (l : Array Node) : Array Int := Id.run do
  let mut out := #[]
  let mut total : Float := 0
  let mut done : Int := 0
  for n in l do
    if let .glue gl _ := n then
      let mut w := gl.width
      if g.sign == 1 && gl.stretchOrder == g.order then
        total := total + Float.ofInt gl.stretch
        let now := roundGlueFloat (g.ratio * total)
        w := w + now - done
        done := now
      else if g.sign == 2 && gl.shrinkOrder == g.order then
        total := total - Float.ofInt gl.shrink
        let now := roundGlueFloat (g.ratio * total)
        w := w + now - done
        done := now
      out := out.push w
  return out

/-- The items of a list, with lengths in sp. A horizontal list starts from `x` on the baseline
`y`. A vertical list starts from the top `y` at the left edge `x`. The list is in a box `boxW`
wide, `boxH` high and `boxD` deep (for running rules). Boxes nested deeper than `fuel` are left
out. -/
def itemsOf (fs : Families) : Nat → Bool → Array Node → GlueSet → Int → Int → Int → Int →
    Int → Array Item
  | 0, _, _, _, _, _, _, _, _ => #[]
  | fuel + 1, vertical, l, g, x, y, boxW, boxH, boxD => Id.run do
    let sizes := glueSizesOf g l
    let mut out : Array Item := #[]
    let mut k := 0
    let mut cx := x
    let mut cy := y
    for n in l do
      match n with
      | .char f c w h d =>
        if let some font := fs.fonts[f]? then
          if let some (face, u) := drawFont font c then
            let base := if vertical then cy + h else cy
            let base := if face.font.isSome then base
              else sizeVariantBaseline face u font.size base h d
            let gx := cx + (if face.font.isSome then combiningShift u font.size else 0)
            out := out.push (.glyph face u ⟨gx⟩ ⟨base⟩ ⟨font.size⟩ true false none none)
        if vertical then cy := cy + h + d else cx := cx + w
      | .glyph f c _ w h d =>
        if let some font := fs.fonts[f]? then
          if let some (face, _) := drawFont font c.toNat then
            let base := if vertical then cy + h else cy
            out := out.push (.glyph face c ⟨cx⟩ ⟨base⟩ ⟨font.size⟩ true false none none)
        if vertical then cy := cy + h + d else cx := cx + w
      | .box v w h d s bg bl =>
        if vertical then
          out := out ++ itemsOf fs fuel v bl bg (cx + s) (if v then cy else cy + h) w h d
          cy := cy + h + d
        else
          out := out ++ itemsOf fs fuel v bl bg cx (if v then cy + s - h else cy + s) w h d
          cx := cx + w
      | .rule rw rh rd =>
        if vertical then
          let w := rw.getD boxW
          let h := rh.getD 0
          let d := rd.getD 0
          if w > 0 && h + d > 0 then out := out.push (.rule ⟨cx⟩ ⟨cy⟩ ⟨w⟩ ⟨h + d⟩ none none)
          cy := cy + h + d
        else
          let w := rw.getD 0
          let h := rh.getD boxH
          let d := rd.getD boxD
          if w > 0 && h + d > 0 then
            out := out.push (.rule ⟨cx⟩ ⟨cy - h⟩ ⟨w⟩ ⟨h + d⟩ none none)
          cx := cx + w
      | .glue .. =>
        let w := sizes.getD k 0
        k := k + 1
        if vertical then cy := cy + w else cx := cx + w
      | .kern w _ => if vertical then cy := cy + w else cx := cx + w
      | .math _ w => if !vertical then cx := cx + w
      | .penalty _ => pure ()
    return out

/-- A length in sp as em of a formula of size `size` (sp), rounded. -/
def emOf (size v : Int) : Em := ⟨Em.roundDiv (v * Em.unit) size⟩

/-- A list (horizontal, at its natural width) as a display list in em of `size`. The display
list has the items, width, height and depth of the list. -/
def displayListOf (fs : Families) (l : Array Node) (size : Int) : DisplayList :=
  let b := hpack l
  let items := itemsOf fs 400 false l {} 0 0 b.width b.height b.depth
  let conv := fun (e : Em) => emOf size e.raw
  let items := items.map fun it => match it with
    | .glyph f c x y s e sh col src => .glyph f c (conv x) (conv y) (conv s) e sh col src
    | .rule x y w h col src => .rule (conv x) (conv y) (conv w) (conv h) col src
    | it => it
  let line : Line :=
    { start := 0, stop := items.size, width := emOf size b.width,
      height := emOf size b.height, depth := emOf size b.depth }
  { width := emOf size b.width, height := emOf size b.height, depth := emOf size b.depth,
    items, lines := #[line] }

end LeAnTeX.TeXMath
