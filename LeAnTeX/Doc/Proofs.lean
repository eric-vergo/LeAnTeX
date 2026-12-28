/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Doc.Front
import LeAnTeX.Doc.Graphics

/-!
# Theorems about the document layer

These theorems are about the functions that the document layer calls:

* `buildPages_boxes`: the page builder gets a vertical list and returns pages. The boxes on
  these pages have, in order, the sizes (width, height, depth) of the boxes of the list.
  Thus the number of boxes and their sizes in order are kept. These details apply:
  * Boxes of equal size are not told apart, so the theorem does not say which box is which.
  * Glue, kerns and penalties can be discarded at breaks, and `\topskip` glue can be added.
  * The boxes of floats set here and the material of insertions are not in this count. They have
    theorems of their own.
* `buildPages_inserts`: the pages have, in order, the sizes of the boxes of every insertion of the
  list, also when an insertion is split over pages. So no line of a footnote is dropped.
* `buildPages_floats`: each float of the list is on the pages, one time.

  The builder makes these comparisons before it returns (`missing`), and it returns an error that
  names what is not on the pages. So the three theorems hold by construction. The positions
  where the pages are cut (TeX's algorithm) are tested against LuaLaTeX, not proved. That the
  builder never gives this error is also tested, not proved.
* `Counters.add_value`, `Counters.set_value`, `Counters.newCounter_value`: the set and add
  operations change the value of a defined counter as specified. A new counter that is not
  within another counter starts at zero.
* `lookupRef_some`, `lookupRef_none`: a reference that resolves gives the text (or the page)
  that the table of labels holds for its key. A reference that does not resolve has no entry
  in the table. The front end passes the labels of the previous pass. For a reference that
  does not resolve, the front end then reports the key and prints `??`.
* `safeImagePath_relative`, `safeImagePath_noParent`: a path that passes `safeImagePath` does
  not start with `/` and has no `..` segment. `safeImagePath` is the check that the document
  layer does before it asks for an image.
* `romanLower_nonpos`: `\roman` prints nothing for zero or less, as TeX's `\romannumeral`
  does.
-/

namespace LeAnTeX.Doc

open LeAnTeX.Text

/-- When `buildPages` returns pages, nothing is `missing` from them. -/
theorem buildPages_missing (items : Array VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : missing items p pages = [] := by
  unfold buildPages at h
  dsimp only at h
  split at h
  · cases h
  · cases h
  · split at h
    · rename_i hm
      cases h
      exact hm
    · cases h

/-- `missing` is empty only for pages that pass its three checks. -/
theorem missing_eq_nil (items : Array VNode) (p : PageParams) (pages : Array PageOut)
    (h : missing items p pages = []) :
    pagesPartition items pages = true ∧ insertsComplete items pages = true ∧
      floatsComplete items pages = true := by
  unfold missing at h
  simp only [List.append_eq_nil_iff, ite_eq_left_iff, List.cons_ne_nil, imp_false,
    Decidable.not_not] at h
  exact ⟨h.1.1, h.1.2, h.2⟩

/-- When `buildPages` returns pages, the pages pass `pagesPartition`. That is, the sizes of
their boxes, in order, are the sizes of the boxes of the list (see the module docstring). -/
theorem buildPages_boxes (items : Array VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : pagesPartition items pages = true :=
  (missing_eq_nil items p pages (buildPages_missing items p pages h)).1

/-- When `buildPages` returns pages, the pages have every box of every insertion of the list: for
each class, the sizes of the boxes agree in order. -/
theorem buildPages_inserts (items : Array VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : insertsComplete items pages = true :=
  (missing_eq_nil items p pages (buildPages_missing items p pages h)).2.1

/-- When `buildPages` returns pages, each float of the list is on the pages, one time: in the text,
at the top or bottom of a page, or on a page of floats. -/
theorem buildPages_floats (items : Array VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : placedFloats pages = givenFloats items :=
  eq_of_beq (missing_eq_nil items p pages (buildPages_missing items p pages h)).2.2

/-- There is an input for which the hypothesis of `buildPages_boxes` is true. Two boxes with a
penalty between them, on pages with room for one box, come back as two pages. -/
example : (match buildPages #[.hbox 10 20 5 0 #[] {}, .penalty 0, .hbox 10 20 5 0 #[] {}]
      { vsize := 30, maxDepth := 5, topSkip := {}, maxSteps := 100 } with
    | .ok pages => pages.size == 2 | .error _ => false) = true := by
  decide +kernel

/-- For a defined counter, `Counters.add` adds `v` to its value. -/
theorem Counters.add_value (cs : Counters) (n : String) (v : Int) (c : Counter)
    (h : cs.table.get? n = some c) : (cs.add n v).value n = c.value + v := by
  simp [Counters.add, Counters.value, Std.HashMap.get?_eq_getElem?] at h ⊢
  simp [h]

/-- For a defined counter, `Counters.set` sets its value to `v`. -/
theorem Counters.set_value (cs : Counters) (n : String) (v : Int) (c : Counter)
    (h : cs.table.get? n = some c) : (cs.set n v).value n = v := by
  simp [Counters.set, Counters.value, Std.HashMap.get?_eq_getElem?] at h ⊢
  simp [h]

/-- A new counter (not within another) starts at zero. -/
theorem Counters.newCounter_value (cs : Counters) (n : String) :
    (cs.newCounter n none).value n = 0 := by
  simp [Counters.newCounter, Counters.value, Std.HashMap.get?_eq_getElem?]

/-- A reference that resolves gives the label's text (or page). -/
theorem lookupRef_some (refs : Std.HashMap String (String × String)) (key : String)
    (page : Bool) (s : String) (h : lookupRef refs key page = some s) :
    ∃ t p, refs[key]? = some (t, p) ∧ s = if page then p else t := by
  unfold lookupRef at h
  cases hk : refs[key]? with
  | none => simp [hk] at h
  | some v =>
    obtain ⟨t, p⟩ := v
    simp [hk] at h
    exact ⟨t, p, rfl, h.symm⟩

/-- A reference that does not resolve has no label of its key. -/
theorem lookupRef_none (refs : Std.HashMap String (String × String)) (key : String)
    (page : Bool) (h : lookupRef refs key page = none) : refs[key]? = none := by
  unfold lookupRef at h
  cases hk : refs[key]? with
  | none => rfl
  | some v => simp [hk] at h

/-- A path that passes `safeImagePath` does not start with `/`. -/
theorem safeImagePath_relative (p : String) (h : Typeset.safeImagePath p = true) :
    p.startsWith "/" = false := by
  unfold Typeset.safeImagePath at h
  simp only [Bool.and_eq_true, Bool.not_eq_true'] at h
  exact h.1.1.2

/-- A path that passes `safeImagePath` has no `..` segment. -/
theorem safeImagePath_noParent (p : String) (h : Typeset.safeImagePath p = true) :
    ∀ seg ∈ p.splitOn "/", seg ≠ ".." := by
  unfold Typeset.safeImagePath at h
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false] at h
  intro seg hs heq
  have := h.2 seg hs
  simp [heq] at this

/-- `\fnsymbol` has no symbol for a negative value, and none for a value of 10 or more. -/
theorem fnsymbol_format?_eq_none (n : Int) (h : n < 0 ∨ 9 < n) :
    NumberStyle.fnsymbol.format? n = none := by
  have hs : fnSymbols.size = 9 := rfl
  unfold NumberStyle.format?
  rcases h with h | h
  · have : n ≠ 0 := by omega
    simp [this, h]
  · have h0 : n ≠ 0 := by omega
    have h1 : ¬ n < 0 := by omega
    simp only [beq_iff_eq, h0, h1, ite_false]
    exact Array.getElem?_eq_none (by omega)

/-- `\roman` of zero or less prints nothing. -/
theorem romanLower_nonpos (n : Int) (h : n ≤ 0) : romanLower n = "" := by
  unfold romanLower
  simp [h]

/-- There is an input for which the hypotheses of `Counters.add_value` and
`Counters.set_value` are true: a new counter is defined. -/
example : ∃ c, (Counters.newCounter {} "section" none).table.get? "section" = some c :=
  ⟨{}, by simp [Counters.newCounter, Std.HashMap.get?_eq_getElem?]⟩

end LeAnTeX.Doc
