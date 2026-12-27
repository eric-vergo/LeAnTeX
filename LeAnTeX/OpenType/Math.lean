/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.OpenType.Binary
import LeAnTeX.OpenType.Layout

/-!
# The constants and size variants of the `MATH` table

The 56 constants of the `MathConstants` table of an OpenType math font. These constants are the
spacing and positioning parameters that TeX takes from the σ and ξ of its math fonts. They are
two percentages, two heights, 51 values (device corrections are ignored) and a final
percentage, in font units.

This module also reads the size variants of the `MathVariants` table. For a glyph, these are
the larger glyphs of the same symbol (a bigger parenthesis, the display-style sum). Each has
its size along the axis that it grows in. The parts of the glyph assemblies (the pieces that an
extensible delimiter or arrow is built from) are read as glyph indices. Their connector lengths
are not read.

## Main definitions

* `mathConstantNames`: the names of the constants, in table order, as the specification writes
  them.
* `readMathConstants`: the values of a `MATH` table, in the same order.
* `MathVariants`, `readMathVariants`: the size variants and the parts of the assemblies.

## References

* The OpenType specification 1.9.1, "MATH — The Mathematical Typesetting Table".
-/

namespace LeAnTeX.OpenType

/-- The names of the `MathConstants` fields, in table order. -/
def mathConstantNames : Array String := #[
  "scriptPercentScaleDown", "scriptScriptPercentScaleDown", "delimitedSubFormulaMinHeight",
  "displayOperatorMinHeight", "mathLeading", "axisHeight", "accentBaseHeight",
  "flattenedAccentBaseHeight", "subscriptShiftDown", "subscriptTopMax",
  "subscriptBaselineDropMin", "superscriptShiftUp", "superscriptShiftUpCramped",
  "superscriptBottomMin", "superscriptBaselineDropMax", "subSuperscriptGapMin",
  "superscriptBottomMaxWithSubscript", "spaceAfterScript", "upperLimitGapMin",
  "upperLimitBaselineRiseMin", "lowerLimitGapMin", "lowerLimitBaselineDropMin",
  "stackTopShiftUp", "stackTopDisplayStyleShiftUp", "stackBottomShiftDown",
  "stackBottomDisplayStyleShiftDown", "stackGapMin", "stackDisplayStyleGapMin",
  "stretchStackTopShiftUp", "stretchStackBottomShiftDown", "stretchStackGapAboveMin",
  "stretchStackGapBelowMin", "fractionNumeratorShiftUp", "fractionNumeratorDisplayStyleShiftUp",
  "fractionDenominatorShiftDown", "fractionDenominatorDisplayStyleShiftDown",
  "fractionNumeratorGapMin", "fractionNumDisplayStyleGapMin", "fractionRuleThickness",
  "fractionDenominatorGapMin", "fractionDenomDisplayStyleGapMin", "skewedFractionHorizontalGap",
  "skewedFractionVerticalGap", "overbarVerticalGap", "overbarRuleThickness",
  "overbarExtraAscender", "underbarVerticalGap", "underbarRuleThickness",
  "underbarExtraDescender", "radicalVerticalGap", "radicalDisplayStyleVerticalGap",
  "radicalRuleThickness", "radicalExtraAscender", "radicalKernBeforeDegree",
  "radicalKernAfterDegree", "radicalDegreeBottomRaisePercent"]

/-- The values of the `MathConstants` table of a `MATH` table, in the order of
`mathConstantNames`. -/
def readMathConstants (s : Slice) : Result (Array Int) := do
  let major ← s.u16 0
  unless major == 1 do s.fail s!"MATH major version {major}"
  let c ← s.drop (← s.u16 4)
  c.need 0 214
  let mut out := #[← c.i16 0, ← c.i16 2, (← c.u16 4 : Int), (← c.u16 6 : Int)]
  for k in [0:51] do out := out.push (← c.i16 (8 + 4 * k))
  return out.push (← c.i16 212)

/-- The glyphs that a coverage table covers, in the order of the coverage index. The result has
at most `limit` glyphs. -/
def Coverage.glyphs (c : Coverage) (limit : Nat) : Array Nat :=
  match c with
  | .list gs => gs.extract 0 limit
  | .ranges rs => Id.run do
    let mut out := #[]
    for (st, e, _) in rs do
      for g in [st:e + 1] do
        if out.size ≥ limit then return out
        out := out.push g
    return out

/-- The size variants of a math font. For a glyph, the variants are `(glyph, size)` pairs in
font units, smallest first, as the table lists them. The size is the height plus the depth for
vertical variants, and the width for horizontal variants. The first variant is usually the
glyph itself. -/
structure MathVariants where
  /-- The vertical variants, by glyph. -/
  vertical : Std.HashMap Nat (Array (Nat × Nat)) := {}
  /-- The horizontal variants, by glyph. -/
  horizontal : Std.HashMap Nat (Array (Nat × Nat)) := {}
  /-- The parts of the vertical assembly of a glyph, from bottom to top. -/
  verticalParts : Std.HashMap Nat (Array Nat) := {}
  /-- The parts of the horizontal assembly of a glyph, from left to right. -/
  horizontalParts : Std.HashMap Nat (Array Nat) := {}
  deriving Inhabited

/-- The variants of one `MathGlyphConstruction` table: its `MathGlyphVariantRecord`s. -/
private def readConstruction (s : Slice) : Result (Array (Nat × Nat)) := do
  let n ← s.u16 2
  s.need 4 (4 * n)
  let mut out := Array.mkEmpty n
  for i in [0:n] do out := out.push (← s.u16 (4 + 4 * i), ← s.u16 (6 + 4 * i))
  return out

/-- The parts of the assembly of one `MathGlyphConstruction` table: the glyphs of its
`GlyphPartRecord`s. The result is empty if the table has no assembly. -/
private def readParts (s : Slice) : Result (Array Nat) := do
  let off ← s.u16 0
  if off == 0 then return #[]
  let a ← s.drop off
  let n ← a.u16 4
  a.need 6 (10 * n)
  let mut out := Array.mkEmpty n
  for i in [0:n] do out := out.push (← a.u16 (6 + 10 * i))
  return out

/-- The size variants of a `MATH` table (none if the table has no `MathVariants`). The coverage
tables limit the glyph counts, and the size of the table limits the variant counts. -/
def readMathVariants (s : Slice) : Result MathVariants := do
  let off ← s.u16 8
  if off == 0 then return {}
  let v ← s.drop off
  let vertCount ← v.u16 6
  let horizCount ← v.u16 8
  v.need 10 (2 * (vertCount + horizCount))
  let side := fun (covOff count first : Nat) => do
    let mut m : Std.HashMap Nat (Array (Nat × Nat)) := {}
    let mut parts : Std.HashMap Nat (Array Nat) := {}
    if covOff == 0 || count == 0 then return (m, parts)
    let cov ← Coverage.read (← v.drop covOff)
    let glyphs := cov.glyphs count
    for h : i in [0:glyphs.size] do
      let co ← v.u16 (first + 2 * i)
      if co == 0 then continue
      let construction ← v.drop co
      m := m.insert glyphs[i] (← readConstruction construction)
      let ps ← readParts construction
      if !ps.isEmpty then parts := parts.insert glyphs[i] ps
    return (m, parts)
  let (vertical, verticalParts) ← side (← v.u16 2) vertCount 10
  let (horizontal, horizontalParts) ← side (← v.u16 4) horizCount (10 + 2 * vertCount)
  return { vertical, horizontal, verticalParts, horizontalParts }

end LeAnTeX.OpenType
