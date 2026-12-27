/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.TeXMath.MList

/-!
# Properties of the TeX-rule layout

Theorems about the functions that the layout runs.

* These properties of the style transitions agree with the rules of *The TeXbook* (Chapter 17):
  * The style of a subscript and of a denominator is cramped.
  * The superscript of a cramped style is cramped.
  * `cramped` is idempotent.
  * A subscript or a numerator is never set at a larger size than its nucleus or fraction.
  * The subscript and superscript of a style are set at the same size.
  * The subscript of a script or scriptscript style is set at scriptscript size.
* In script styles, the spacing between atoms gives no space other than the unconditional thin
  space. This space is exactly where the table of *The TeXbook* (Chapter 18) has it without
  brackets. It is between an operator and an ordinary atom or another operator, and before an
  operator after a closing or an inner atom.
* There is never a space after an opening atom. There is a space before a closing atom only
  after punctuation (a conditional thin space, as in the table of TeX).
* At natural size, the width of `hpack` is the sum of the widths of its children, and its
  height and depth are at least the height and depth of each child.
* The quotient and the remainder of `xOverN` give back the number that was divided, for divisors
  of both signs.
-/

namespace LeAnTeX.TeXMath

namespace Style

/-- The style of a subscript is cramped. -/
theorem sub_isCramped (s : Style) : s.sub.isCramped = true := by
  rcases s with ⟨c⟩; revert c; decide

/-- The style of a denominator is cramped. -/
theorem denom_isCramped (s : Style) : s.denom.isCramped = true := by
  rcases s with ⟨c⟩; revert c; decide

/-- The superscript of a cramped style is cramped. -/
theorem sup_isCramped_of (s : Style) (h : s.isCramped = true) : s.sup.isCramped = true := by
  rcases s with ⟨c⟩; revert c h; decide

/-- `cramped` is idempotent. -/
theorem cramped_cramped (s : Style) : s.cramped.cramped = s.cramped := by
  rcases s with ⟨c⟩; revert c; decide

/-- A subscript is never set at a larger size than its nucleus. -/
theorem size_le_sub (s : Style) : s.size ≤ s.sub.size := by
  rcases s with ⟨c⟩; revert c; decide

/-- The subscript and the superscript of a style are set at the same size. -/
theorem sub_size_eq_sup_size (s : Style) : s.sub.size = s.sup.size := by
  rcases s with ⟨c⟩; revert c; decide

/-- The subscript of a script or scriptscript style is set at scriptscript size (`2`). -/
theorem sub_of_script (s : Style) (h : 4 ≤ s.code.val) : s.sub.size = 2 := by
  rcases s with ⟨c⟩; revert c h; decide

/-- A numerator is never set at a larger size than its fraction. -/
theorem size_le_num (s : Style) : s.size ≤ s.num.size := by
  rcases s with ⟨c⟩; revert c; decide

end Style

/-- The unconditional thin space (code `2`) is between an operator (1) and an ordinary atom (0)
or another operator. It is also before an operator after a closing (5) or an inner (7) atom. It is
nowhere else. -/
theorem spacingTable_eq_two_iff (l r : Fin 8) :
    spacingTable l r = 2 ↔
      (l = 0 ∧ r = 1) ∨ (l = 1 ∧ r = 0) ∨ (l = 1 ∧ r = 1) ∨ (l = 5 ∧ r = 1) ∨
        (l = 7 ∧ r = 1) := by
  revert l r; decide

/-- No space follows an opening atom. -/
theorem spacingTable_after_open (r : Fin 8) : spacingTable 4 r = 0 := by
  revert r; decide

/-- No space comes before a closing atom (5) except after punctuation (6). -/
theorem spacingTable_before_close (l : Fin 8) (h : l ≠ 6) : spacingTable l 5 = 0 := by
  revert l; decide

/-- After punctuation, a closing atom gets the conditional thin space (code `1`), as in the
table of TeX. Thus the hypothesis of `spacingTable_before_close` is necessary. -/
example : spacingTable 6 5 = 1 := by decide

/-- In script and scriptscript style, the only space between atoms is the unconditional thin
space. It is `2` in the table, between an operator and an ordinary atom or another operator, and
before an operator after a closing or an inner atom. -/
theorem interAtomGlue_script (p : Params) (l r : Fin 8) (s : Style) (mu : Int)
    (h : s.isLarge = false) :
    interAtomGlue p l r s mu = none ∨ spacingTable l r = 2 := by
  unfold interAtomGlue
  generalize spacingTable l r = k
  rcases k with ⟨k, hk⟩
  match k, hk with
  | 0, _ => exact .inl rfl
  | 1, _ => exact .inl (by simp [h])
  | 2, _ => exact .inr rfl
  | 3, _ => exact .inl (by simp [h])
  | 4, _ => exact .inl (by simp [h])

/-- The hypothesis of `interAtomGlue_script` can be true: script style is not large. In script
style, the layout leaves out the medium space between an ordinary atom and a binary
operation. -/
example (p : Params) (mu : Int) :
    Style.script.isLarge = false ∧ interAtomGlue p 0 2 Style.script mu = none := by
  constructor <;> rfl

/-- The quotient `q` and the remainder `r` of `xOverN x n` satisfy `x = n * q + r`. -/
theorem xOverN_spec (x n : Int) : n * (xOverN x n).1 + (xOverN x n).2 = x := by
  unfold xOverN
  by_cases h0 : n = 0
  · simp [h0]
  have h₁ := Int.mul_tdiv_add_tmod x n
  have h₂ := Int.mul_tdiv_add_tmod (-x) n
  by_cases hn : n < 0
  · by_cases hx : 0 ≤ -x
    · simp [h0, hn]; omega
    · simp [h0, hn]; omega
  · by_cases hx : 0 ≤ x
    · simp [h0, hn, hx]; omega
    · simp [h0, hn, hx]; omega

/-- The remainder of `xOverN` is nearer to zero than the divisor. -/
theorem xOverN_remainder_lt (x n : Int) (h : n ≠ 0) : (xOverN x n).2.natAbs < n.natAbs := by
  have key : ∀ a b : Int, b ≠ 0 → (a.tmod b).natAbs < b.natAbs := fun a b hb => by
    rw [Int.natAbs_tmod]
    exact Nat.mod_lt _ (Int.natAbs_pos.mpr hb)
  unfold xOverN
  have h₁ := key x n h
  have h₂ := key (-x) n h
  by_cases hn : n < 0
  · by_cases hx : -x ≥ 0 <;> simp_all
  · by_cases hx : x ≥ 0 <;> simp_all

/-- The width of `hpack` at natural size is the sum of the widths of its children. -/
theorem hpack_width (l : Array Node) :
    (hpack l).width = l.foldl (init := 0) fun a n => a + n.width := by
  simp [hpack, Node.width]

/-- A natural `hpack` is at least as high as each child. -/
theorem le_hpack_height (l : Array Node) (n : Node) (h : n ∈ l) :
    n.height ≤ (hpack l).boxHeight := by
  simp only [hpack, Node.boxHeight]
  have key : ∀ (xs : List Node) (a : Int), n ∈ xs →
      n.height ≤ xs.foldl (fun a m => max a m.height) a := by
    intro xs
    induction xs with
    | nil => intro _ h; simp at h
    | cons x xs ih =>
      intro a hm
      simp only [List.foldl_cons]
      rcases List.mem_cons.mp hm with rfl | hm
      · have : ∀ (ys : List Node) (b : Int), b ≤ ys.foldl (fun a m => max a m.height) b := by
          intro ys
          induction ys with
          | nil => intro b; simp
          | cons y ys ih2 =>
            intro b; simp only [List.foldl_cons]; exact Int.le_trans (by omega) (ih2 _)
        exact Int.le_trans (by omega) (this xs _)
      · exact ih _ hm
  rw [← Array.foldl_toList]
  exact key l.toList 0 (Array.mem_toList_iff.mpr h)

/-- A natural `hpack` is at least as deep as each child. -/
theorem le_hpack_depth (l : Array Node) (n : Node) (h : n ∈ l) :
    n.depth ≤ (hpack l).boxDepth := by
  simp only [hpack, Node.boxDepth]
  have key : ∀ (xs : List Node) (a : Int), n ∈ xs →
      n.depth ≤ xs.foldl (fun a m => max a m.depth) a := by
    intro xs
    induction xs with
    | nil => intro _ h; simp at h
    | cons x xs ih =>
      intro a hm
      simp only [List.foldl_cons]
      rcases List.mem_cons.mp hm with rfl | hm
      · have : ∀ (ys : List Node) (b : Int), b ≤ ys.foldl (fun a m => max a m.depth) b := by
          intro ys
          induction ys with
          | nil => intro b; simp
          | cons y ys ih2 =>
            intro b; simp only [List.foldl_cons]; exact Int.le_trans (by omega) (ih2 _)
        exact Int.le_trans (by omega) (this xs _)
      · exact ih _ hm
  rw [← Array.foldl_toList]
  exact key l.toList 0 (Array.mem_toList_iff.mpr h)

/-- The hypotheses of `le_hpack_height` can be true, for example for a character in a
list. -/
example : (Node.char 0 0 1 2 3) ∈ #[Node.char 0 0 1 2 3] := by simp

end LeAnTeX.TeXMath
