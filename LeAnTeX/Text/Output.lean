/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.Text.Typeset
import LeAnTeX.OpenType.Display

/-!
# Set text as a display list

A typeset `Document` as the display list of LeAnTeX (`LeAnTeX.DisplayList`). Thus a back end
draws text and formulas with the same items:

* **Units.** The em of the display list is ten points. Thus the raw value of an `Em` is a
  length in TeX scaled points.
* **Lines.** Each line of the document is a `Line` of the display list. Its items are relative
  to its own left end and baseline, as for the lines of a formula. `Line.x` is its indentation,
  and `Line.y` is its baseline below the baseline of the first line. The `width` of the list is
  the width of the text. Its `height` is the height of the first line. Its `depth` is the
  distance from the first baseline to the bottom of the last line.
* **Glyphs.** A glyph is a glyph item at the size of the font. Its `Face.font` names the font
  with the name that the `FontResolver` of the caller gave. A back end maps the character to
  the glyph through the character map of that font. A glyph that no character maps to is drawn as
  its outline, a path item. An example is a ligature of a font without a code point for it. Thus
  nothing depends on the back end to find it.
* **Glue** is set as TeX sets it when it ships out a line. The stretch or shrink of each glue is
  in proportion to the glue ratio of the line. It is rounded so that the rounding does not
  accumulate along the line (TeX's `hlist_out`).
* **Boxes** are drawn in place, and **rules** as rule items. **Formulas** are the items of the
  math layout, scaled to the font size. A discretionary where no break occurs is drawn as its
  unbroken text.

## Main definitions

* `Document.toDisplayList`.
* `DisplayList.textForm`: a stable text form of a display list, one item per line.
-/

namespace LeAnTeX.Text

/-- An item scaled by `k / 655360` and moved by `(dx, dy)`. The item is an item of a formula,
laid out in em of the formula, and placed at a font size of `k` sp. -/
def scaleItem (k : Int) (dx dy : Int) : Item → Item
  | .glyph f c x y s e sh col src => .glyph f c (sc x + ⟨dx⟩) (sc y + ⟨dy⟩) (sc s) e sh col src
  | .rule x y w h col src => .rule (sc x + ⟨dx⟩) (sc y + ⟨dy⟩) (sc w) (sc h) col src
  | .path d vb par x y w h clip col src =>
    .path d vb par (sc x + ⟨dx⟩) (sc y + ⟨dy⟩) (sc w) (sc h)
      (clip.map fun (cx, cy, cw, ch) => (sc cx + ⟨dx⟩, sc cy + ⟨dy⟩, sc cw, sc ch)) col src
  | .image i h x y w ht => .image i h (sc x + ⟨dx⟩) (sc y + ⟨dy⟩) (sc w) (sc ht)
where
  /-- A length scaled. -/
  sc (e : Em) : Em := ⟨Em.roundDiv (e.raw * k) Em.unit⟩

/-- The items of a list of nodes set with glue `g` from `x0` on the baseline `y` (TeX's
`hlist_out`). The items and the formulas in them are added to the end of `acc`. The item ranges of
the formulas start their count at `base`, the number of items before those of `acc`. Each box and
each discretionary is drawn, at any depth. -/
def placeNodes (fonts : Array (FontInfo × Int)) (nodes : Array HNode)
    (g : GlueSet) (x0 y : Int) (base : Nat := 0)
    (acc : Array Item × Array Formula := (#[], #[])) : Array Item × Array Formula := Id.run do
  let mut (out, forms) := acc
  let mut x := x0
  let mut curG : Int := 0
  let mut curGlue : Float := 0
  for _hmem : n in nodes do
    match _hn : n with
    | .glyph c gid w _ _ f =>
      match fonts[f]? with
      | some (info, size) =>
        if info.glyphOf c == gid then
          let face : Face :=
            { font := some info.name, family := info.name, slant := info.slant,
              smallCaps := info.smallCaps }
          out := out.push (.glyph face c ⟨x⟩ ⟨y⟩ ⟨size⟩ true false info.color none)
        else
          match info.font.glyphItem gid ⟨x⟩ ⟨y⟩ ⟨size⟩ with
          | .ok (some it) => out := out.push (it.colored info.color)
          | _ => pure ()
      | none => pure ()
      x := x + w
    | .glue gl _ =>
      let mut w := gl.width - curG
      if g.sign == 1 && gl.stretchOrder == g.order then
        curGlue := curGlue + Float.ofInt gl.stretch
        curG := roundFloat (g.ratio * curGlue)
      else if g.sign == 2 && gl.shrinkOrder == g.order then
        curGlue := curGlue - Float.ofInt gl.shrink
        curG := roundFloat (g.ratio * curGlue)
      w := w + curG
      x := x + w
    | .rule w h d =>
      out := out.push (.rule ⟨x⟩ ⟨y - h⟩ ⟨w⟩ ⟨h + d⟩ none none); x := x + w
    | .box w _ _ s content =>
      (out, forms) := placeNodes fonts content {} x (y + s) base (out, forms)
      x := x + w
    | .math w h d dl size =>
      let start := base + out.size
      out := out ++ dl.items.map (scaleItem size x y)
      -- An included image uses the same box representation, without a formula.
      if let some f := dl.formulas[0]? then
        forms := forms.push ⟨start, base + out.size, ⟨x⟩, ⟨y⟩, ⟨w⟩, ⟨h⟩, ⟨d⟩, f.source, f.display⟩
      x := x + w
    | .disc _ _ _ r _ =>
      (out, forms) := placeNodes fonts r {} x y base (out, forms)
      x := x + listWidth r
    | .kern .. | .penalty _ => x := x + n.width
  return (out, forms)
termination_by sizeOf nodes
decreasing_by
  all_goals
    have hlt := Array.sizeOf_lt_of_mem _hmem
    simp only [_hn, HNode.box.sizeOf_spec, HNode.disc.sizeOf_spec] at hlt
    omega
where
  /-- A float rounded to the nearest integer, in the range ±2³⁰ (TeX's `vet_glue` bound). -/
  roundFloat (v : Float) : Int :=
    let v := if v > 1073741823 then 1073741823 else if v < -1073741823 then -1073741823 else v
    let r := (v.abs + 0.5).floor
    let n : Int := r.toUInt64.toNat
    if v < 0 then -n else n

/-- The document as a display list (see the module docstring). -/
def Document.toDisplayList (d : Document) : DisplayList := Id.run do
  let mut items : Array Item := #[]
  let mut formulas : Array Formula := #[]
  let mut lines : Array LeAnTeX.Line := #[]
  let y0 := (d.lines[0]?.map (·.2)).getD 0
  for (l, y) in d.lines do
    let start := items.size
    let (its, fs) := placeNodes d.fonts l.nodes l.glue 0 0 start
    items := items ++ its
    formulas := formulas ++ fs
    let line : LeAnTeX.Line :=
      { start, stop := items.size, width := ⟨l.width⟩, height := ⟨l.height⟩,
        depth := ⟨l.depth⟩, x := ⟨l.indent⟩, y := ⟨y - y0⟩ }
    lines := lines.push line
  let height := (d.lines[0]?.map (·.1.height)).getD 0
  let depth := (d.lines.back?.map fun (l, y) => y - y0 + l.depth).getD 0
  return { width := ⟨d.width⟩, height := ⟨height⟩, depth := ⟨depth⟩, items, lines, formulas }

/-- A display list as text. The text has a header line with the extent of the list. Then, for
each line, it has the range, extent and position of the line, and its items, one on each text
line. Each length is in sp (`Em.raw`). The text is the same across runs and machines. -/
def _root_.LeAnTeX.DisplayList.textForm (dl : DisplayList) : String := Id.run do
  let mut out := s!"display width {dl.width.raw} height {dl.height.raw} depth {dl.depth.raw}\n"
  let item := fun (it : Item) => match it with
    | .glyph f c x y s _ _ col _ =>
      s!"  glyph {f.name} {s.raw} {x.raw} {y.raw} U+{hex c.toNat}{colorText col}"
    | .rule x y w h col _ => s!"  rule {x.raw} {y.raw} {w.raw} {h.raw}{colorText col}"
    | .path data vb _ x y w h _ col _ =>
      s!"  path {x.raw} {y.raw} {w.raw} {h.raw} viewBox {vb} d {data}{colorText col}"
    | .image i href x y w h =>
      s!"  image {i} {x.raw} {y.raw} {w.raw} {h.raw} {href.length} bytes"
  let whole : LeAnTeX.Line :=
    { start := 0, stop := dl.items.size, width := dl.width, height := dl.height,
      depth := dl.depth }
  let ranges := if dl.lines.isEmpty then #[whole] else dl.lines
  for l in ranges do
    out := out ++ s!"line x {l.x.raw} y {l.y.raw} width {l.width.raw} height {l.height.raw} \
      depth {l.depth.raw}\n"
    for it in dl.items.extract l.start l.stop do
      out := out ++ item it ++ "\n"
  return out
where
  /-- A number in upper-case hexadecimal, at least four digits. -/
  hex (n : Nat) : String :=
    let s := String.ofList (Nat.toDigits 16 n) |>.toUpper
    String.ofList (List.replicate (4 - s.length) '0') ++ s
  /-- A color, if there is one, as ` color …`. -/
  colorText : Option String → String
    | some c => " color " ++ c
    | none => ""

end LeAnTeX.Text
