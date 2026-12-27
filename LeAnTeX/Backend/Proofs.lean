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
  characters that XML cannot carry.
* `escape_amp`: each `&` in escaped text is the first character of one of the five entities
  (`entities`).
* `terminalText_safe`: the text that the programs print on a terminal has no character of
  `terminalUnsafe`.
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

/-- An `&` in an escaped character is the first character of an entity, and that entity is the whole
escaped character. -/
theorem escapeChar_amp (c : Char) (h : '&' ∈ escapeChar c) :
    escapeChar c ∈ entities ∧ '&' ∉ (escapeChar c).tail := by
  unfold escapeChar at h ⊢
  split at h <;> (try split at h) <;> simp_all [entities]
  subst h
  simp_all

/-- Each `&` in an escaped list starts one of the five entities. -/
theorem escapeList_amp (l pre post : List Char) (h : escapeList l = pre ++ '&' :: post) :
    ∃ e ∈ entities, e <+: '&' :: post := by
  induction l generalizing pre with
  | nil => simp [escapeList] at h
  | cons c cs ih =>
    rw [escapeList, List.append_eq_append_iff] at h
    rcases h with ⟨r, hpre, hr⟩ | ⟨r, hc, hr⟩
    · exact ih r hr
    · cases r with
      | nil => exact ih [] (by simpa using hr.symm)
      | cons a r =>
        obtain ⟨rfl, hr⟩ := List.cons.inj hr
        obtain ⟨he, ht⟩ := escapeChar_amp c (by rw [hc]; simp)
        cases pre with
        | nil => exact ⟨_, he, by rw [hc, hr]; exact ⟨escapeList cs, by simp⟩⟩
        | cons b pre => exact absurd (by rw [hc]; simp) ht

/-- Each `&` in escaped text starts one of the five entities. -/
theorem escape_amp (s : String) (pre post : List Char)
    (h : (escape s).toList = pre ++ '&' :: post) : ∃ e ∈ entities, e <+: '&' :: post :=
  escapeList_amp s.toList pre post (by simpa [escape] using h)

/-- The hypothesis of `escape_amp` can be true. -/
example : (escape "a&b").toList = ['a'] ++ '&' :: ['a', 'm', 'p', ';', 'b'] := by
  simp [escape, escapeList, escapeChar, xmlChar]

/-- Each digit character, written with a capital letter, is safe on a terminal. -/
theorem terminalUnsafe_digitChar (n : Nat) :
    terminalUnsafe (Nat.digitChar n).toUpper = false := by
  by_cases h : n < 16
  · exact (by decide : ∀ k : Fin 16, terminalUnsafe (Nat.digitChar k).toUpper = false) ⟨n, h⟩
  · unfold Nat.digitChar
    repeat rw [ite_eq_right (by omega)]
    decide

/-- The digits of a number are digit characters. -/
theorem mem_toDigits {n : Nat} {c : Char} (h : c ∈ Nat.toDigits 16 n) :
    ∃ k, c = Nat.digitChar k := by
  induction n using Nat.strongRecOn with
  | ind n ih =>
    rw [Nat.toDigits_eq_ite (by decide)] at h
    split at h
    · exact ⟨n, by simpa using h⟩
    · rcases List.mem_append.mp h with h | h
      · exact ih _ (Nat.div_lt_self (by omega) (by decide)) h
      · exact ⟨_, by simpa using h⟩

/-- The text that the programs print on a terminal has no character of `terminalUnsafe`. -/
theorem terminalText_safe (s : String) (c : Char) (h : c ∈ (terminalText s).toList) :
    terminalUnsafe c = false := by
  simp only [terminalText, String.toList_ofList, List.mem_flatMap, terminalChar] at h
  obtain ⟨d, -, h⟩ := h
  split at h
  · simp only [List.mem_cons, List.mem_append, List.mem_replicate, List.not_mem_nil, or_false,
      List.mem_map] at h
    rcases h with rfl | rfl | rfl | (⟨-, rfl⟩ | ⟨e, h, rfl⟩) | rfl
    · decide
    · decide
    · decide
    · decide
    · obtain ⟨n, rfl⟩ := mem_toDigits h
      exact terminalUnsafe_digitChar n
    · decide
  · simp_all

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

