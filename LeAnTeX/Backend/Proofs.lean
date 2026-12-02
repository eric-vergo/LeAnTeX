/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Svg

/-!
# Theorems about the back ends

Theorems about the functions that the back ends call:

* `escape_no_lt`, `escape_no_gt`, `escape_no_quot`, `escape_no_apos`: escaped text contains no
  `<`, `>`, `"` or `'`. Thus escaped text cannot open markup and it cannot close an attribute
  value. That the back ends escape all text and attribute values from TeX source in the SVG and
  HTML output follows from a reading of the code. It is not a theorem.
* `unescape_escape`: if you decode the five entities, you get the input back without the
  characters that XML cannot carry. The theorem does not state that each `&` that the escaping
  writes starts one of its entities. This fact follows from a reading of `escapeChar`, which
  writes `&` only as the first character of one of its five entities.
* `exists_def_of_mem_picture_body`: each glyph that an SVG picture draws (`<use>`) has its
  definition in the picture. Thus the picture is self-contained. It is true by construction:
  `picture` ends with `SvgPicture.ofParts`, which keeps a use only if its definition is there.
  What this filter removes is not hidden from the reader. Before the filter, a
  character that no font has, and a glyph whose outline cannot be read, get the missing-glyph
  box (`notdefPath`) with its definition. Thus the filter drops only uses of glyphs with an
  empty outline (spaces), which draw nothing. This follows from a reading of `pictureParts`.
  It is not a theorem.

Each theorem is stated for every input. The only hypothesis is the membership of the use in
`exists_def_of_mem_picture_body`. Axioms: `propext`, `Classical.choice`,
`Quot.sound` only.
-/

namespace LeAnTeX.Backend

/-- No character of an escaped character is one of the four markup characters. -/
theorem escapeChar_safe (c d : Char) (h : d ∈ escapeChar c) :
    d ≠ '<' ∧ d ≠ '>' ∧ d ≠ '"' ∧ d ≠ '\'' := by
  unfold escapeChar at h
  split at h <;> (refine ⟨?_, ?_, ?_, ?_⟩ <;> rintro rfl <;> (try split at h) <;> simp at h)
  all_goals (subst h; simp_all)

/-- The decoder keeps a character other than `&` and continues with the rest of the list. -/
theorem unescapeList_cons (c : Char) (r : List Char) (h : c ≠ '&') :
    unescapeList (c :: r) = c :: unescapeList r := by
  rw [unescapeList.eq_def]
  split <;> simp_all

/-- No character of an escaped list is one of the four markup characters. -/
theorem escapeList_safe (l : List Char) (d : Char) (h : d ∈ escapeList l) :
    d ≠ '<' ∧ d ≠ '>' ∧ d ≠ '"' ∧ d ≠ '\'' := by
  induction l with
  | nil => simp [escapeList] at h
  | cons c cs ih =>
    simp only [escapeList, List.mem_append] at h
    rcases h with h | h
    · exact escapeChar_safe c d h
    · exact ih h

/-- Escaped text has no `<`. -/
theorem escape_no_lt (s : String) : '<' ∉ (escape s).toList := by
  intro h
  simp only [escape, String.toList_ofList] at h
  exact (escapeList_safe _ _ h).1 rfl

/-- Escaped text has no `>`. -/
theorem escape_no_gt (s : String) : '>' ∉ (escape s).toList := by
  intro h
  simp only [escape, String.toList_ofList] at h
  exact (escapeList_safe _ _ h).2.1 rfl

/-- Escaped text has no `"`. -/
theorem escape_no_quot (s : String) : '"' ∉ (escape s).toList := by
  intro h
  simp only [escape, String.toList_ofList] at h
  exact (escapeList_safe _ _ h).2.2.1 rfl

/-- Escaped text has no `'`. -/
theorem escape_no_apos (s : String) : '\'' ∉ (escape s).toList := by
  intro h
  simp only [escape, String.toList_ofList] at h
  exact (escapeList_safe _ _ h).2.2.2 rfl

/-- If you decode the entities of escaped text, you get the text back without the characters
that XML cannot carry. -/
theorem unescape_escape (l : List Char) : unescapeList (escapeList l) = l.filter xmlChar := by
  induction l with
  | nil => simp [escapeList, unescapeList]
  | cons c cs ih =>
    by_cases hlt : c = '<'
    · subst hlt; simp [escapeList, escapeChar, unescapeList, ih, xmlChar]
    by_cases hgt : c = '>'
    · subst hgt; simp [escapeList, escapeChar, unescapeList, ih, xmlChar]
    by_cases hamp : c = '&'
    · subst hamp; simp [escapeList, escapeChar, unescapeList, ih, xmlChar]
    by_cases hq : c = '"'
    · subst hq; simp [escapeList, escapeChar, unescapeList, ih, xmlChar]
    by_cases ha : c = '\''
    · subst ha; simp [escapeList, escapeChar, unescapeList, ih, xmlChar]
    have hc : escapeChar c = if xmlChar c then [c] else [] := by
      unfold escapeChar; split <;> simp_all
    by_cases hx : xmlChar c
    · simp only [escapeList, hc, hx, ite_true, List.filter_cons_of_pos hx,
        List.singleton_append, unescapeList_cons c _ hamp, ih]
    · simp only [escapeList, hc, hx, List.filter_cons_of_neg hx]
      exact ih

/-- Each glyph that the body of a picture draws has its definition in the `defs` of the
picture. -/
theorem exists_def_of_mem_picture_body (fs : FontSet) (dl : DisplayList) (opts : SvgOptions)
    (u : SvgUse) (h : Sum.inl u ∈ (picture fs dl opts).body) :
    ∃ d ∈ (picture fs dl opts).defs, d.1 = u.ref := by
  unfold picture at h ⊢
  generalize pictureParts fs dl opts = parts at h ⊢
  obtain ⟨box, defs, body⟩ := parts
  simp only [SvgPicture.ofParts, Array.mem_filter, keepElement] at h ⊢
  obtain ⟨-, hk⟩ := h
  obtain ⟨d, hd, hdu⟩ := Array.mem_map.mp (Array.contains_iff_mem.mp hk)
  exact ⟨d, hd, hdu⟩

/-- The hypothesis of `exists_def_of_mem_picture_body` can be true: a picture with a drawn
glyph. The example is stated for `SvgPicture.ofParts`, the last step of `picture`. The kernel
cannot evaluate `picture` itself, because `picture` reads fonts. -/
example : Sum.inl ({ ref := "g0-1", matrix := "", fill := none } : SvgUse) ∈
    (SvgPicture.ofParts (0, 0, 0, 0) #[("g0-1", "M0 0Z")]
      #[.inl { ref := "g0-1", matrix := "", fill := none }]).body := by
  simp [SvgPicture.ofParts, keepElement]

/-- Deprecated alias of `exists_def_of_mem_picture_body`. Use that theorem. -/
@[deprecated exists_def_of_mem_picture_body (since := "2026-11-16")]
theorem refsDefined (fs : FontSet) (dl : DisplayList) (opts : SvgOptions) (u : SvgUse)
    (h : Sum.inl u ∈ (picture fs dl opts).body) :
    ∃ d ∈ (picture fs dl opts).defs, d.1 = u.ref :=
  exists_def_of_mem_picture_body fs dl opts u h

