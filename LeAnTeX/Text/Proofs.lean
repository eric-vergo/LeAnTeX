/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Text.Pack
import LeAnTeX.Text.Hyphen

/-!
# Theorems about the text layer

Statements about the functions that the text layer calls:

* `breakParagraph_legal`, `breakParagraph_increasing`, `breakParagraph_ends`: each break that
  the line breaker returns is a legal breakpoint of its input (or the end). The breaks
  increase, and the last break is the end of the paragraph. `breakParagraph_work`: the steps
  that the line breaker counted are at most `Params.maxWork`. `breakParagraph` checks its result
  before it returns it (`checkBreaks`). Thus these statements are true by construction. The
  tests show that the check never refuses a breaking of the corpora.
* `keptTable_getElem?`: the table from which the line breaker takes the start of the line after
  each break holds the first kept node at or after each position (`firstKept`).
* `lineRanges_first`, `lineRanges_stop`, `lineRanges_next`: properties of the ranges of nodes
  that `setLines` makes into lines. The first range starts at node 0, and each range ends at
  its break. The next range starts after that break, and each node between the break and the
  next range is discardable (glue, penalties, explicit kerns).
* `points_minima`: hyphenation never leaves fewer than `\lefthyphenmin` letters before a point
  or fewer than `\righthyphenmin` letters after it.
* `badness_le`: a badness is at most 10000.

Each statement has an example that shows that its hypotheses can be true.
-/

namespace LeAnTeX.Text

/-- The condition that `checkBreaks` tests is true of each result of `breakParagraph`. -/
theorem breakParagraph_checked {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    (r.breaks.all (fun b => b.pos == items.size || legalBreak items b.pos) &&
      increasing (r.breaks.toList.map (·.pos)) &&
      (r.breaks.back?.map (·.pos)) == some items.size) = true := by
  unfold breakParagraph at h
  cases hc : breakParagraphCore items p with
  | error e => rw [hc] at h; cases h
  | ok r0 =>
    rw [hc] at h
    simp only [Except.bind] at h
    split at h
    · cases h
    unfold checkBreaks at h
    split at h
    · next hcond => cases h; exact hcond
    · cases h

/-- The line breaker counts at most `p.maxWork` steps for a result. -/
theorem breakParagraph_work {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) : r.work ≤ p.maxWork := by
  unfold breakParagraph at h
  cases hc : breakParagraphCore items p with
  | error e => rw [hc] at h; cases h
  | ok r0 =>
    rw [hc] at h
    simp only [Except.bind] at h
    split at h
    · cases h
    next hw =>
      unfold checkBreaks at h
      split at h
      · cases h; exact Nat.not_lt.mp hw
      · cases h

/-- Before the end, a kept node is its own first kept node, and a discardable node has the first
kept node of the next position. -/
theorem firstKept_step (items : Array HNode) {k : Nat} (hk : k < items.size) :
    firstKept items k =
      if (items[k]?.map HNode.discardable).getD false then firstKept items (k + 1) else k := by
  rw [firstKept]
  simp [hk]

/-- The loop of `keptTable` keeps its invariant: position `i` of the result is the first kept
index `i` places before the end. -/
theorem keptGo_getElem? (items : Array HNode) :
    ∀ k acc, k ≤ items.size → acc.size = items.size + 1 - k →
      (∀ i, i < acc.size → acc[i]? = some (firstKept items (items.size - i))) →
      (keptGo items k (firstKept items k) acc).size = items.size + 1 ∧
        ∀ i, i ≤ items.size →
          (keptGo items k (firstKept items k) acc)[i]? =
            some (firstKept items (items.size - i)) := by
  intro k
  induction k with
  | zero =>
    intro acc _ hs h
    exact ⟨by simpa [keptGo] using hs, fun i hi => h i (by omega)⟩
  | succ k ih =>
    intro acc hk hs h
    rw [keptGo, ← firstKept_step items (by omega)]
    refine ih _ (by omega) (by simp only [Array.size_push]; omega) fun i hi => ?_
    simp only [Array.size_push] at hi
    rw [Array.getElem?_push]
    split
    · next he => rw [show items.size - i = k by omega]
    · exact h i (by omega)

/-- The table of the line breaker holds the first kept index of each position of the list. -/
theorem keptTable_getElem? (items : Array HNode) {j : Nat} (hj : j ≤ items.size) :
    (keptTable items)[j]? = some (firstKept items j) := by
  have hend : firstKept items items.size = items.size := by rw [firstKept]; simp
  have h := keptGo_getElem? items items.size #[items.size] (Nat.le_refl _) (by simp)
    (by intro i hi; have : i = 0 := by simpa using hi
        subst this; simp [hend])
  rw [hend] at h
  unfold keptTable
  rw [Array.getElem?_reverse (by omega), h.1, h.2 _ (by omega)]
  congr 2
  omega

example : keptTable #[.penalty 0, .glue {} 0, .rule 1 1 1, .penalty 0] = #[2, 2, 2, 4, 4] := by
  decide +kernel

/-- Each break that the line breaker returns is a legal breakpoint of its input or its end. -/
theorem breakParagraph_legal {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    ∀ b ∈ r.breaks, b.pos = items.size ∨ legalBreak items b.pos = true := by
  have := breakParagraph_checked h
  simp only [Bool.and_eq_true] at this
  intro b hb
  have := Array.all_eq_true_iff_forall_mem.mp this.1.1 b hb
  simpa using this

/-- The breaks that the line breaker returns increase. -/
theorem breakParagraph_increasing {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    increasing (r.breaks.toList.map (·.pos)) = true := by
  have := breakParagraph_checked h
  simp only [Bool.and_eq_true] at this
  exact this.1.2

/-- The last break that the line breaker returns is the end of the paragraph. -/
theorem breakParagraph_ends {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    r.breaks.back?.map (·.pos) = some items.size := by
  have := breakParagraph_checked h
  simp only [Bool.and_eq_true] at this
  simpa using this.2

/-- Each hyphenation point has at least `left` letters of the word before it and at least
`right` letters after it. -/
theorem points_minima (ps : Patterns) (w : String) (left right k : Nat)
    (h : k ∈ ps.points w left right) : left ≤ k ∧ k + right ≤ w.length := by
  unfold Patterns.points at h
  have := (Array.mem_filter.mp h).2
  simpa [Bool.and_eq_true, decide_eq_true_eq] using this

example : 2 ∈ ({ exceptions := (({} : Std.HashMap String (Array Nat)).insert "aab" #[2]) } :
    Patterns).points "aab" 1 1 := by
  unfold Patterns.points
  have : "aab".toLower = "aab" := by decide +kernel
  simp only [this, Std.HashMap.getElem?_insert_self]
  decide +kernel

example : badness 100 1 = infBad := by decide

/-- A cube is at most `1290³` when its root is at most 1290. -/
theorem cube_le (r : Int) (h : r ≤ 1290) : r * r * r ≤ 1290 * 1290 * 1290 := by
  by_cases h0 : 0 ≤ r
  · have h1 : r * r ≤ 1290 * 1290 := Int.mul_le_mul h h h0 (by decide)
    exact Int.mul_le_mul h1 h h0 (by decide)
  · have hr : r < 0 := Int.lt_of_not_ge h0
    have h2 : 0 ≤ r * r :=
      Int.mul_nonneg_of_nonpos_of_nonpos (Int.le_of_lt hr) (Int.le_of_lt hr)
    have h3 : r * r * r ≤ 0 := Int.mul_nonpos_of_nonneg_of_nonpos h2 (Int.le_of_lt hr)
    exact Int.le_trans h3 (by decide)

/-- A badness is at most `infBad` (10000). -/
theorem badness_le (t s : Int) : badness t s ≤ infBad := by
  unfold badness
  split
  · decide
  split
  · exact Int.le_refl _
  generalize (if t ≤ 7230584 then t * 297 / s else if s ≥ 1663497 then t / (s / 297) else t) = r
  dsimp only
  split
  · exact Int.le_refl _
  · rename_i hr
    have hr : r ≤ 1290 := Int.not_lt.mp hr
    have := Int.ediv_le_ediv (c := 0x40000) (by decide)
      (Int.add_le_add_right (cube_le r hr) 0x20000)
    exact Int.le_trans this (by decide)

example : (match breakParagraph
      #[.penalty 10000, .glue { stretch := 65536, stretchOrder := 1 } 15] with
    | .ok _ => true | .error _ => false) = true := by decide +kernel

/-- Pruning never moves back. -/
theorem pruneGo_ge (items : Array HNode) (stop : Nat) :
    ∀ fuel k, k ≤ pruneGo items stop fuel k := by
  intro fuel
  induction fuel with
  | zero => intro k; simp [pruneGo]
  | succ n ih =>
    intro k
    unfold pruneGo
    split
    · exact Nat.le_refl _
    · split
      · split
        · exact Nat.le_trans (Nat.le_succ k) (ih (k + 1))
        · exact Nat.le_refl _
      · exact Nat.le_refl _

/-- Each node that pruning passes over is discardable. -/
theorem pruneGo_dropped (items : Array HNode) (stop : Nat) :
    ∀ fuel k j, k ≤ j → j < pruneGo items stop fuel k →
      ∃ n, items[j]? = some n ∧ n.discardable = true := by
  intro fuel
  induction fuel with
  | zero => intro k j h1 h2; simp [pruneGo] at h2; omega
  | succ m ih =>
    intro k j h1 h2
    unfold pruneGo at h2
    split at h2
    · omega
    · split at h2
      · rename_i n hn
        split at h2
        · rename_i hd
          by_cases hjk : j = k
          · subst hjk; exact ⟨n, hn, hd⟩
          · exact ih (k + 1) j (by omega) h2
        · omega
      · omega

/-- The line after a break starts after it. -/
theorem nextStart_gt (items : Array HNode) (b next : Nat) : b < nextStart items b next := by
  unfold nextStart pruneFrom
  split
  · split
    · exact Nat.lt_of_lt_of_le (Nat.lt_succ_self b) (pruneGo_ge _ _ _ _)
    · exact Nat.lt_succ_self b
  all_goals first
    | exact Nat.lt_of_lt_of_le (Nat.lt_succ_self b) (pruneGo_ge _ _ _ _)
    | exact Nat.lt_succ_self b

/-- The nodes between a break and the start of the next line are discardable. -/
theorem nextStart_dropped (items : Array HNode) (b next j : Nat) (h1 : b < j)
    (h2 : j < nextStart items b next) : ∃ n, items[j]? = some n ∧ n.discardable = true := by
  unfold nextStart pruneFrom at h2
  split at h2
  · split at h2
    · exact pruneGo_dropped _ _ _ _ _ h1 h2
    · omega
  all_goals first
    | exact pruneGo_dropped _ _ _ _ _ h1 h2
    | omega

/-- The first line starts at the first node. -/
theorem lineRanges_first {items : Array HNode} {bs : Array Nat} {a b : Nat}
    (h : (lineRanges items bs)[0]? = some (a, b)) : a = 0 := by
  unfold lineRanges at h
  rw [Array.getElem?_ofFn] at h
  split at h
  · simp at h; omega
  · cases h

/-- Each line ends at its break. -/
theorem lineRanges_stop {items : Array HNode} {bs : Array Nat} {k a b : Nat}
    (h : (lineRanges items bs)[k]? = some (a, b)) : bs[k]? = some b := by
  unfold lineRanges at h
  rw [Array.getElem?_ofFn] at h
  split at h
  · rename_i hk
    simp only [Option.some.injEq, Prod.mk.injEq, Fin.getElem_fin] at h
    rw [Array.getElem?_eq_getElem hk, h.2]
  · cases h

/-- If ranges `k` and `k + 1` exist, range `k + 1` starts after the end `b` of range `k`, and
each node strictly between `b` and the start of range `k + 1` is discardable. -/
theorem lineRanges_next {items : Array HNode} {bs : Array Nat} {k a b a' b' : Nat}
    (h : (lineRanges items bs)[k]? = some (a, b))
    (h' : (lineRanges items bs)[k + 1]? = some (a', b')) :
    b < a' ∧ ∀ j, b < j → j < a' → ∃ n, items[j]? = some n ∧ n.discardable = true := by
  have hb := lineRanges_stop h
  unfold lineRanges at h'
  rw [Array.getElem?_ofFn] at h'
  split at h'
  · simp only [Option.some.injEq, Prod.mk.injEq, Fin.getElem_fin] at h'
    have ha : a' = nextStart items b bs[k + 1] := by rw [← h'.1, hb]; rfl
    subst ha
    exact ⟨nextStart_gt _ _ _, fun j h1 h2 => nextStart_dropped _ _ _ j h1 h2⟩
  · cases h'

example : (lineRanges #[.penalty 0, .glue {} 0, .penalty 0, .rule 1 1 1, .penalty 0]
    #[0, 4])[1]? = some (3, 4) := by decide

end LeAnTeX.Text
