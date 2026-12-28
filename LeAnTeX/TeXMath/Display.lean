/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Font
import LeAnTeX.TeXMath.Data.Glyphs
import LeAnTeX.TeXMath.Data.MathCodes
import LeAnTeX.Layout.Display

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
  the position and size that the metrics of TeX give it. If it is not a letter or a digit, it is
  fitted to the ink box of TeX's character (`LeAnTeX.GlyphFit`).
* A character of an OpenType text font is drawn with that font.

The drawing is a choice of shapes, not of positions: each box keeps the dimensions of TeX.
A list can have a character that no glyph shows, and a formula can ask for a character that its
font does not have. `drawFault` finds both. A caller must not draw such a list, because the reader
of the drawing cannot see that something is missing.

## Main definitions

* `drawFont`: the face and character that draw a character of a font.
* `drawFault`: why a list must not be drawn, if there is a reason.
* `itemsOf`: the items of a list at a position.
* `displayListOf`: the list of a formula as a display list in em of its size.
-/

namespace LeAnTeX.TeXMath

open LeAnTeX.Text (GlueSet)

/-- The file of the font that draws the characters of metric fonts. -/
def mathDrawFont : String := "NewCMMath-Book.otf"

/-- The file of the font that draws `\thicksim` and `\thickapprox`, which are bolder than `\sim` and
`\approx`. -/
def mathDrawFontBold : String := "NewCMMath-Bold.otf"

/-- The face and character that draw a character of a font. For a metric font, they come from
`Data.Glyphs`, with the place of the ink. A character of an OpenType font is drawn as itself in
that font. -/
def drawFont (f : MathFont) (code : Nat) : Option (Face × Char) :=
  match f with
  | .tfm t =>
    (Data.unicodeOf t.name code).map fun u =>
      let thick := t.name.startsWith "msbm" && (code == 0x73 || code == 0x74)
      let file := if thick then mathDrawFontBold else mathDrawFont
      ({ font := some file, family := file, fit := Data.fitOf t.name code }, u)
  | .otf t =>
    some ({ font := some t.info.name, family := t.info.name, slant := t.info.slant,
            smallCaps := t.info.smallCaps }, Char.ofNat code)

/-- The characters of a list that `drawFont` has no glyph for, as the name of the font and the
code. Boxes nested deeper than `fuel` are left out. -/
def undrawn (fs : Families) : Nat → Array Node → Array (String × Nat)
  | 0, _ => #[]
  | fuel + 1, l => l.foldl (init := #[]) fun out n =>
    match n with
    | .char f c .. =>
      match fs.fonts[f]? with
      | some font => if (drawFont font c).isSome then out else out.push (font.name, c)
      | none => out.push ("font " ++ toString f, c)
    | .box _ _ _ _ _ _ l => out ++ undrawn fs fuel l
    | _ => out

/-- The command that gives character `slot` of the metric file `font`, if there is one. -/
def commandOf (font : String) (slot : Nat) : Option String :=
  let fam := match Data.tableFamily font with
    | "cmmi" => 1 | "cmsy" => 2 | "cmex" => 3 | "msam" => 4 | "msbm" => 5 | "cmr" => 6 | _ => 16
  ((Data.mathChars.find? fun (_, _, f, s) => f == fam && s == slot).map (·.1)).orElse fun _ =>
    (Data.delimiters.find? fun (_, _, f, s, f', s') =>
      f == fam && s == slot || f' == fam && s' == slot).map (·.1)

/-- Why the list `l` of a formula must not be drawn: a character that no glyph shows, or a
character that its font does not have (`warnings`, `LeAnTeX.TeXMath.St.warnings`). The message
names the command if there is one. The result is `none` for a list that can be drawn. -/
def drawFault (fs : Families) (l : Array Node) (warnings : Array String) : Option String :=
  match (undrawn fs 400 l)[0]? with
  | some (font, c) =>
    some s!"not supported by the TeX-rule layout: {(commandOf font c).getD "a symbol"}, which the \
      math font does not have (character {c} of {font})"
  | none => warnings[0]?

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
      | .char f c w h d col =>
        if let some font := fs.fonts[f]? then
          if let some (face, u) := drawFont font c then
            let base := if vertical then cy + h else cy
            out := out.push (.glyph face u ⟨cx⟩ ⟨base⟩ ⟨font.size⟩ true false col none)
        if vertical then cy := cy + h + d else cx := cx + w
      | .glyph f c _ w h d col =>
        if let some font := fs.fonts[f]? then
          if let some (face, _) := drawFont font c.toNat then
            let base := if vertical then cy + h else cy
            out := out.push (.glyph face c ⟨cx⟩ ⟨base⟩ ⟨font.size⟩ true false col none)
        if vertical then cy := cy + h + d else cx := cx + w
      | .box v w h d s bg bl =>
        if vertical then
          out := out ++ itemsOf fs fuel v bl bg (cx + s) (if v then cy else cy + h) w h d
          cy := cy + h + d
        else
          out := out ++ itemsOf fs fuel v bl bg cx (if v then cy + s - h else cy + s) w h d
          cx := cx + w
      | .rule rw rh rd col =>
        if vertical then
          let w := rw.getD boxW
          let h := rh.getD 0
          let d := rd.getD 0
          if w > 0 && h + d > 0 then out := out.push (.rule ⟨cx⟩ ⟨cy⟩ ⟨w⟩ ⟨h + d⟩ col none)
          cy := cy + h + d
        else
          let w := rw.getD 0
          let h := rh.getD boxH
          let d := rd.getD boxD
          if w > 0 && h + d > 0 then
            out := out.push (.rule ⟨cx⟩ ⟨cy - h⟩ ⟨w⟩ ⟨h + d⟩ col none)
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

/-- A horizontal list as a display list in em of `size`. The list has its natural width, or the
width `to` with its glue set. The display list has the items, width, height and depth of the
list. -/
def displayListOf (fs : Families) (l : Array Node) (size : Int) (to : Option Int := none) :
    DisplayList :=
  let b := hpack l to
  let set := match b with
    | .box _ _ _ _ _ g _ => g
    | _ => {}
  let items := itemsOf fs 400 false l set 0 0 b.width b.height b.depth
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
