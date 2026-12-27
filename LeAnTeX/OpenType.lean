/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.OpenType.Tables
import LeAnTeX.OpenType.Cff
import LeAnTeX.OpenType.Glyf
import LeAnTeX.OpenType.Layout
import LeAnTeX.OpenType.Math

/-!
# OpenType fonts

An OpenType font, read from its bytes, in pure Lean. This module reads the metrics, the
character map and the glyph outlines (CFF or TrueType). It also reads the ligatures, the pair
kerning and the constants of the `MATH` table.

A font file is untrusted input. `Font.read` checks each offset and length that it follows, and each
query on the result is total. A malformed font gives a `FontError`. `LeAnTeX.OpenType.Binary`
checks each read, and `Cff`, `Glyf` and `Layout` limit their steps and allocations. This is tested
on changed copies of fonts, not proved.

## Main definitions

* `Font`, `Font.read`: the font. `Font.read` fails if a table that it reads is malformed. This
  includes the optional tables (`OS/2`, `post`, `name`, `cmap`, `kern`, `GSUB`, `GPOS`,
  `MATH`).
* `Font.glyph`, `Font.advance`, `Font.outline`, `Font.bounds`: the glyph of a character. For a
  glyph, the advance width (font units), the outline and the tight box (1/65536 font units).
* `Font.ligate`, `Font.kerning`: the `liga` ligatures of a run of glyphs, and the kerning of a
  pair.
* `Font.layoutText`: the glyphs of a string, with their advances after ligatures and kerning.
* `Font.mathConstant?`: a `MATH` constant by name.
-/

namespace LeAnTeX.OpenType

/-- The table that holds the outlines of a font. -/
inductive Outlines where
  /-- The `CFF ` table. -/
  | cff (c : Cff)
  /-- The `glyf` and `loca` tables. -/
  | glyf (g : Glyf)

/-- A font, as `Font.read` reads it. -/
structure Font where
  /-- The header. -/
  head : Head
  /-- The horizontal header. -/
  hhea : Hhea
  /-- The number of glyphs. -/
  numGlyphs : Nat
  /-- Horizontal metrics. -/
  hmtx : Hmtx
  /-- `OS/2`, if present. -/
  os2 : Option Os2
  /-- `post`, if present. -/
  post : Option Post
  /-- The names. -/
  names : Names
  /-- The character map. -/
  cmap : Cmap
  /-- The outlines. -/
  outlines : Outlines
  /-- Substitutions, if present. -/
  gsub : Option Gsub
  /-- Positioning, if present. -/
  gpos : Option Gpos
  /-- The old kerning table, if present. -/
  kern : Option KernTable
  /-- The `MATH` constants, if present, in the order of `mathConstantNames`. -/
  math : Option (Array Int)
  /-- The size variants of the `MATH` table (empty if there is no `MATH` table). -/
  mathVariants : MathVariants := {}

/-- The optional table with the tag, read by `f` if present. -/
private def optional {α : Type} (d : Directory) (tag : String) (f : Slice → Result α) :
    Result (Option α) :=
  match d.find? tag with
  | some s => some <$> f s
  | none => .ok none

namespace Font

/-- Reads a font from the bytes of an OpenType file (one font, not a collection). -/
def read (data : ByteArray) : Result Font := do
  let d ← Directory.read data
  let head ← Head.read (← d.get "head")
  let hhea ← Hhea.read (← d.get "hhea")
  let n ← readNumGlyphs (← d.get "maxp")
  let hmtx ← Hmtx.read (← d.get "hmtx") n hhea.numberOfHMetrics
  let outlines ← match d.find? "CFF ", d.find? "glyf", d.find? "loca" with
    | some c, _, _ =>
      let c ← Cff.read c
      if c.charStrings.count < n then fail "CFF " "fewer charstrings than glyphs"
      pure (Outlines.cff c)
    | none, some g, some l => Outlines.glyf <$> Glyf.read l g n (head.indexToLocFormat == 1)
    | _, _, _ => fail "font" "no outlines (neither CFF nor glyf)"
  return {
    head, hhea, numGlyphs := n, hmtx, outlines
    os2 := ← optional d "OS/2" Os2.read
    post := ← optional d "post" Post.read
    names := (← optional d "name" Names.read).getD ⟨#[]⟩
    cmap := (← optional d "cmap" Cmap.read).getD .empty
    gsub := ← optional d "GSUB" Gsub.read
    gpos := ← optional d "GPOS" Gpos.read
    kern := ← optional d "kern" KernTable.read
    math := ← optional d "MATH" readMathConstants
    mathVariants := ((← optional d "MATH" readMathVariants).getD {}) }

variable (f : Font)

/-- Font units per em. -/
def unitsPerEm : Nat := f.head.unitsPerEm

/-- The glyph of a character. It is 0 (`.notdef`) if the font has no glyph for the character,
or if the map names a glyph after the last glyph. -/
def glyph (c : Char) : Nat :=
  let g := f.cmap.glyph c.toNat
  if g < f.numGlyphs then g else 0

/-- The advance width of a glyph, in font units (0 after the last glyph). -/
def advance (g : Nat) : Nat := f.hmtx.advances[g]?.getD 0

/-- The outline of a glyph, in 1/65536 font units. -/
def outline (g : Nat) : Result (Path Int) :=
  if g ≥ f.numGlyphs then fail "font" s!"no glyph {g}"
  else match f.outlines with
    | .cff c => (·.path) <$> c.charstring g
    | .glyf gl => gl.outline g

/-- The tight box of a glyph, in 1/65536 font units. It is `none` for a glyph without
points. -/
def bounds (g : Nat) : Result (Option (Bounds Int)) := (·.bounds) <$> f.outline g

/-- The kerning of a pair of glyphs, in font units. It comes from the `kern` feature of `GPOS`
if the font has `GPOS`, and from the `kern` table if not. -/
def kerning (l r : Nat) : Int :=
  match f.gpos, f.kern with
  | some p, _ => p.kerning l r
  | none, some k => k.get l r
  | none, none => 0

/-- The glyphs after the standard ligatures (`GSUB` feature `liga`). -/
def ligate (gs : Array Nat) : Array Nat :=
  match f.gsub with
  | some g => g.apply ["liga"] gs
  | none => gs

/-- The glyphs of a string, after the standard ligatures. Each glyph has its advance plus the
kerning between it and the next glyph, in font units. -/
def layoutText (s : String) : Array (Nat × Int) :=
  let gs := f.ligate (s.toList.toArray.map f.glyph)
  (List.range gs.size).toArray.map fun i =>
    let g := gs[i]?.getD 0
    (g, (f.advance g : Int) + (match gs[i + 1]? with | some r => f.kerning g r | none => 0))

/-- A `MATH` constant by its name in `mathConstantNames`, in font units (a percentage for the
three `…Percent…` constants). -/
def mathConstant? (name : String) : Option Int := do
  let vs ← f.math
  let i ← mathConstantNames.findIdx? (· == name)
  vs[i]?

end Font

end LeAnTeX.OpenType
