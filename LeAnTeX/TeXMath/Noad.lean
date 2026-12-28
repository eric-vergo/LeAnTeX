/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.Node

/-!
# Math lists

The lists that TeX builds in math mode before it lays them out. A list can hold these items:

* atoms (TeX's *noads*) with a nucleus, a superscript and a subscript
* generalized fractions, radicals and accents
* the delimiters of `\left`, `\middle` and `\right`
* style changes and `\mathchoice`
* the glue, kerns, penalties and rules of a formula.

A field of an atom is empty, a math character (a family and a slot), a box, or a math list of
its own.

An atom, a radical, an accent, a fraction and a delimiter can have a color. It is the color of the
nucleus and of the parts that the item adds to it (the rule of a fraction, the radical sign), but
not of the superscript and the subscript. A color has no part in the dimensions.

## Main definitions

* `Style`: TeX's eight styles, with `cramped`, `sub`, `sup`, `num`, `denom` and `size`.
* `AtomKind`, `Limits`, `Delim`, `Field`, `Noad`.

## References

* D. E. Knuth, *The TeXbook*, Chapter 17 and Appendix G.
* D. E. Knuth, *TeX: The Program*, §680–§698 (the noad types and the style codes), §702 (the
  style functions).
-/

namespace LeAnTeX.TeXMath

open LeAnTeX.Text (Glue)

/-- A style: display (0), text (2), script (4) or scriptscript (6), in the numbering of TeX.
The code of the cramped variant of each style is one more. -/
structure Style where
  /-- TeX's style code, 0 to 7. -/
  code : Fin 8
  deriving BEq, DecidableEq, Inhabited, Repr

namespace Style

/-- Display style. -/
def display : Style := ⟨0⟩
/-- Text style. -/
def text : Style := ⟨2⟩
/-- Script style. -/
def script : Style := ⟨4⟩
/-- Scriptscript style. -/
def scriptscript : Style := ⟨6⟩

/-- The style with a given TeX code, taken modulo 8. -/
def ofNat (n : Nat) : Style := ⟨Fin.ofNat 8 n⟩

/-- `true` if the style is cramped (an odd code). -/
def isCramped (s : Style) : Bool := s.code.val % 2 == 1

/-- The cramped variant (TeX's `cramped_style`). -/
def cramped (s : Style) : Style := ofNat (2 * (s.code.val / 2) + 1)

/-- The style of a subscript (TeX's `sub_style`): script or scriptscript, cramped. -/
def sub (s : Style) : Style := ofNat (2 * (s.code.val / 4) + 4 + 1)

/-- The style of a superscript (TeX's `sup_style`): script or scriptscript, cramped if `s` is
cramped. -/
def sup (s : Style) : Style := ofNat (2 * (s.code.val / 4) + 4 + s.code.val % 2)

/-- The style of a numerator (TeX's `num_style`). -/
def num (s : Style) : Style := ofNat (s.code.val + 2 - 2 * (s.code.val / 6))

/-- The style of a denominator (TeX's `denom_style`): cramped. -/
def denom (s : Style) : Style := ofNat (2 * (s.code.val / 2) + 1 + 2 - 2 * (s.code.val / 6))

/-- The math size of a style: text for display and text style, script for script style, and
scriptscript for scriptscript style. -/
def size (s : Style) : Fin 3 :=
  if s.code.val < 4 then 0 else if s.code.val < 6 then 1 else 2

/-- `true` if the style is display or text (TeX's `cur_style < script_style`). In these styles,
the kinds of spacing that TeX removes in scripts apply. -/
def isLarge (s : Style) : Bool := s.code.val < 4

/-- `true` if the style is display (TeX's `cur_style < text_style`). -/
def isDisplay (s : Style) : Bool := s.code.val < 2

end Style

/-- The class of an atom. -/
inductive AtomKind where
  /-- Ordinary. -/
  | ord
  /-- Large operator. -/
  | op
  /-- Binary operation. -/
  | bin
  /-- Relation. -/
  | rel
  /-- Opening. -/
  | «open»
  /-- Closing. -/
  | close
  /-- Punctuation. -/
  | punct
  /-- Inner (a `\left…\right` group, a fraction). -/
  | inner
  /-- `\overline`. -/
  | over
  /-- `\underline`. -/
  | under
  /-- `\vcenter` (its nucleus a vertical box). -/
  | vcenter
  deriving BEq, DecidableEq, Inhabited, Repr

/-- The index of an atom kind in the table of spacing between atoms. The indices are 0 ord,
1 op, 2 bin, 3 rel, 4 open, 5 close, 6 punct, 7 inner. In this table, `over`, `under` and `vcenter`
are ordinary. -/
def AtomKind.spacingIndex : AtomKind → Fin 8
  | .ord | .over | .under | .vcenter => 0
  | .op => 1 | .bin => 2 | .rel => 3 | .open => 4 | .close => 5 | .punct => 6 | .inner => 7

/-- The limits of a large operator: as the style decides (`\displaylimits`), `\limits` or
`\nolimits`. -/
inductive Limits where
  /-- Above and below in display style, and at the side in other styles. -/
  | normal
  /-- Always above and below. -/
  | limits
  /-- Always at the side. -/
  | noLimits
  deriving BEq, Inhabited, Repr

/-- A delimiter code: the small variant (a family and a slot) and the large variant. As in TeX,
slot 0 in family 0 means no variant. -/
structure Delim where
  /-- The family of the small variant. -/
  smallFam : Nat := 0
  /-- The slot of the small variant. -/
  smallChar : Nat := 0
  /-- The family of the large variant. -/
  largeFam : Nat := 0
  /-- The slot of the large variant. -/
  largeChar : Nat := 0
  deriving BEq, Inhabited, Repr

/-- The null delimiter (`.`). -/
def Delim.null : Delim := {}

/-- A delimiter from a 24-bit `\delcode` value `"uvvxyy` of TeX (small family `u`, slot `vv`,
large family `x`, slot `yy`). -/
def Delim.ofCode (v : Nat) : Delim :=
  { smallFam := (v / 1048576) % 16, smallChar := (v / 4096) % 256,
    largeFam := (v / 256) % 16, largeChar := v % 256 }

mutual

/-- A field of an atom. -/
inductive Field where
  /-- Empty. -/
  | empty
  /-- A math character: a family and a slot. -/
  | mathChar (fam code : Nat)
  /-- A math character marked by the ligature rule as part of a word (TeX's
  `math_text_char`). -/
  | textChar (fam code : Nat)
  /-- A box. -/
  | box (b : Node)
  /-- A math list. -/
  | list (l : Array Noad)

/-- An item of a math list. -/
inductive Noad where
  /-- An atom: its kind, nucleus, superscript and subscript, its limits (for an operator) and
  its color. -/
  | atom (kind : AtomKind) (nucleus sup sub : Field) (lim : Limits := .normal)
      (color : Option String := none)
  /-- A radical: its nucleus, scripts and delimiter (the radical sign). -/
  | radical (nucleus sup sub : Field) (delim : Delim) (color : Option String := none)
  /-- A math accent: its nucleus, scripts and accent character. -/
  | accent (nucleus sup sub : Field) (fam code : Nat) (color : Option String := none)
  /-- A generalized fraction: numerator, denominator, rule thickness (`none` for the
  default, TeX's `\over`), and left and right delimiters. -/
  | fraction (num den : Field) (thickness : Option Int) (left right : Delim)
      (color : Option String := none)
  /-- `\left` (`side = 0`), `\middle` (1) or `\right` (2) with its delimiter. -/
  | delim (side : Nat) (d : Delim) (color : Option String := none)
  /-- A style change. -/
  | style (s : Style)
  /-- `\mathchoice`: the lists for display, text, script and scriptscript style. -/
  | choice (d t s ss : Array Noad)
  /-- Glue. It is in mu when `mu` is true. `cond` is true for glue after `\nonscript`. -/
  | glue (g : Glue) (mu : Bool) (cond : Bool := false)
  /-- A kern. It is in mu when `mu` is true. -/
  | kern (width : Int) (mu : Bool)
  /-- A penalty. -/
  | penalty (p : Int)
  /-- Material that the layout passes through without change (a rule, or a box set by
  `\hbox` in a list). -/
  | node (n : Node)

end

instance : Inhabited Field := ⟨.empty⟩
instance : Inhabited Noad := ⟨.penalty 0⟩

/-- `true` if a field is empty. -/
def Field.isEmpty : Field → Bool
  | .empty => true
  | _ => false

end LeAnTeX.TeXMath
