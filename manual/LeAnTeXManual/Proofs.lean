/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import VersoManual
import LeAnTeXManual.Meta

open Verso.Genre Manual
open Verso.Genre.Manual.InlineLean
open LeAnTeXManual

#doc (Manual) "What Is Proved" =>
%%%
tag := "proofs"
htmlSplit := .never
%%%

Some properties of LeAnTeX are theorems in the library. The theorems are stated about the
functions that the library calls, not about copies of these functions. The Lean kernel checks
each theorem when the library is built (`lake build`).

All other properties are tested or only reported. Most of them are compared with recorded
answers of TeX and KaTeX ({ref "agreement"}[Agreement with TeX and KaTeX]). A theorem below
says only what its statement says.

This page shows each main theorem as a restatement, and the build of the manual checks the
restatement against the theorem. The `example` must be provable by the theorem alone. If the
theorem does not imply the restatement any more, the manual does not build until this page
changes too. This occurs if the theorem is weakened or renamed, or if its hypotheses change.
The build does not find a theorem that was made stronger.

Below each restatement, one paragraph tells what the statement establishes and what it does
not establish.

The table at the end lists each theorem of the four theorem modules of the library, with the
axioms that it uses. The list includes helper lemmas and does not include deprecated aliases.
The manual build reads the axioms from the compiled library. The build fails if a theorem uses
an axiom other than the three standard axioms of Lean (`propext`, `Classical.choice`,
`Quot.sound`). The library does its own check with `lake build LeAnTeXTest.TextAxioms
LeAnTeXTest.DocAxioms LeAnTeXTest.BackendAxioms LeAnTeXTest.TeXMathAxioms`.

# Escaping in the Back Ends
%%%
tag := "proofs-escape"
%%%

The SVG and HTML back ends use the function {name}`LeAnTeX.Backend.escape` for text and
attribute values from the source.

```lean
open LeAnTeX.Backend in
example (s : String) : '<' ∉ (escape s).toList := escape_no_lt s

open LeAnTeX.Backend in
example (s : String) : '>' ∉ (escape s).toList := escape_no_gt s

open LeAnTeX.Backend in
example (s : String) : '"' ∉ (escape s).toList := escape_no_quot s

open LeAnTeX.Backend in
example (s : String) : '\'' ∉ (escape s).toList := escape_no_apos s
```

*Establishes:* for each string, the result of `escape` contains none of the four characters
`<`, `>`, `"` and `'`. Thus, escaped text in element text or in a quoted attribute value cannot
open markup and cannot end the value. The statement is not about unquoted attributes,
addresses or style contexts.
*Does not establish:* that each writer sends each part of the text from the source through
`escape`. This is tested, not proved. The checks of the back ends run hostile sources and look
for scripts, event handlers and foreign objects in the output. The statement says nothing about
`&`. The next theorem is about `&`.

```lean
open LeAnTeX.Backend in
example (s : String) (pre post : List Char) (h : (escape s).toList = pre ++ '&' :: post) :
    ∃ e ∈ entities, e <+: '&' :: post :=
  escape_amp s pre post h
```

*Establishes:* each `&` in the result of `escape` is the first character of one of the five
references in {name}`LeAnTeX.Backend.entities`: `&lt;`, `&gt;`, `&amp;`, `&quot;` and `&#39;`.
*Does not establish:* anything about an `&` that a writer puts into the output without `escape`.

```lean
open LeAnTeX.Backend in
example (l : List Char) : unescapeList (escapeList l) = l.filter xmlChar :=
  unescape_escape l
```

*Establishes:* `escape` writes five references: four named entities and `&#39;`. When
`unescapeList` decodes these five references, the result is the input again. The only difference is
the characters that XML cannot contain, which `escape` removes. The statement is about `escapeList`
on lists of characters. The definition of `escape` is `escapeList` on the characters of the string.
*Does not establish:* how a browser or an XML parser decodes other entities, or anything about text
that did not go through `escape`.

```lean
open LeAnTeX.Backend in
example (fs : FontSet) (dl : LeAnTeX.DisplayList) (opts : SvgOptions) (u : SvgUse)
    (h : Sum.inl u ∈ (picture fs dl opts).body) :
    ∃ d ∈ (picture fs dl opts).defs, d.1 = u.ref :=
  exists_def_of_mem_picture_body fs dl opts u h
```

*Establishes:* each glyph that an SVG picture draws refers to a definition in the same picture.
*Does not establish:* that the correct glyph is drawn, or anything about images, rules and
paths. The statement is about glyph uses only. The theorem is true because the last step of
the picture keeps a glyph use only if its definition is in the picture. The documentation of
`LeAnTeX.Backend.Proofs` tells which uses this filter can remove: glyphs with an empty outline,
which draw nothing.

```lean
open LeAnTeX.Backend in
example (s : String) (c : Char) (h : c ∈ (terminalText s).toList) :
    terminalUnsafe c = false :=
  terminalText_safe s c h
```

*Establishes:* text that went through {name}`LeAnTeX.Backend.terminalText` has no control
character and no other character that `terminalUnsafe` names. The programs use this function to
print parts of a source or of a path.
*Does not establish:* that each message goes through this function. This is tested, not proved.

# Line Breaking and Hyphenation
%%%
tag := "proofs-text"
%%%

```lean
open LeAnTeX.Text in
example {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    ∀ b ∈ r.breaks, b.pos = items.size ∨ legalBreak items b.pos = true :=
  breakParagraph_legal h

open LeAnTeX.Text in
example {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    increasing (r.breaks.toList.map (·.pos)) = true :=
  breakParagraph_increasing h

open LeAnTeX.Text in
example {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) :
    r.breaks.back?.map (·.pos) = some items.size :=
  breakParagraph_ends h
```

*Establishes:* when the line breaker returns breaks, these three conditions are true:

* Each break is a legal breakpoint of its input by the library function `legalBreak`, or it is
  the end.
* The breaks increase.
* The last break is the end of the paragraph.

*Does not establish:* that the breaks are the breaks of TeX, or that they are optimal in the
sense of TeX. It also does not tell how frequently the line breaker returns an error. At run
time, the line breaker checks the three conditions on its own result. If a condition is false,
the line breaker returns an error. This is why the theorems are true. The breaks are compared with
the breaks of LuaLaTeX on 174 paragraphs. This is a test, not a proof.

```lean
open LeAnTeX.Text in
example {items : Array HNode} {p : Params} {r : Breaks}
    (h : breakParagraph items p = .ok r) : r.work ≤ p.maxWork :=
  breakParagraph_work h

open LeAnTeX.Text in
example (items : Array HNode) {j : Nat} (hj : j ≤ items.size) :
    (keptTable items)[j]? = some (firstKept items j) :=
  keptTable_getElem? items hj
```

*Establishes:* the number of steps that the line breaker counts for a result is at most
`Params.maxWork`. Also, the table from which the line breaker takes the start of the line after
each break agrees with the definition `firstKept`.
*Does not establish:* a limit on time. A step is one active breakpoint at one possible break. The
line breaker does this comparison also on its own result.

```lean
open LeAnTeX.Text in
example {items : Array HNode} {bs : Array Nat} {a b : Nat}
    (h : (lineRanges items bs)[0]? = some (a, b)) : a = 0 :=
  lineRanges_first h

open LeAnTeX.Text in
example {items : Array HNode} {bs : Array Nat} {k a b : Nat}
    (h : (lineRanges items bs)[k]? = some (a, b)) : bs[k]? = some b :=
  lineRanges_stop h

open LeAnTeX.Text in
example {items : Array HNode} {bs : Array Nat} {k a b a' b' : Nat}
    (h : (lineRanges items bs)[k]? = some (a, b))
    (h' : (lineRanges items bs)[k + 1]? = some (a', b')) :
    b < a' ∧ ∀ j, b < j → j < a' →
      ∃ n, items[j]? = some n ∧ n.discardable = true :=
  lineRanges_next h h'
```

*Establishes:* the properties of the ranges of nodes that make the lines:

* The first range starts at the first node.
* Each range ends at its own break.
* The next range starts after that break. Between the two ranges, only discardable nodes are
  skipped: glue, penalties, and explicit or italic kerns.

*Does not establish:* what occurs to the break node, or to the nodes after the last break.
(`setLines` handles the break node outside the ranges.) It also does not establish how each
line is set (its glue setting). The glue setting is tested against TeX.

```lean
open LeAnTeX.Text in
example (ps : Patterns) (w : String) (left right k : Nat)
    (h : k ∈ ps.points w left right) : left ≤ k ∧ k + right ≤ w.length :=
  points_minima ps w left right k h

open LeAnTeX.Text in
example (t s : Int) : badness t s ≤ infBad := badness_le t s
```

*Establishes:* no hyphenation point is nearer to the start of a word than the left minimum.
No hyphenation point is nearer to the end of the word than the right minimum. A badness is at
most `infBad` (10000).
*Does not establish:* that the points are the points of the patterns (the points of TeX). This
is tested on 1,691 words against LuaLaTeX.

# Pages, Counters, References and Images
%%%
tag := "proofs-doc"
%%%

```lean
open LeAnTeX.Doc in
example (items : Array LeAnTeX.Doc.VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : pagesPartition items pages = true :=
  buildPages_boxes items p pages h

open LeAnTeX.Doc in
example (items : Array LeAnTeX.Doc.VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : insertsComplete items pages = true :=
  buildPages_inserts items p pages h

open LeAnTeX.Doc in
example (items : Array LeAnTeX.Doc.VNode) (p : PageParams) (pages : Array PageOut)
    (h : buildPages items p = .ok pages) : placedFloats pages = givenFloats items :=
  buildPages_floats items p pages h
```

*Establishes:* when the page builder returns pages, the pages pass `pagesPartition`. The sizes
(width, height, depth) of the boxes and rules on the pages, in their order, are the sizes in
the vertical list. Thus, the sequence of sizes is not made shorter, and no size is repeated or
put in a different order. The check does not make a distinction between boxes of equal size.
The second statement says the same of the boxes of the insertions (the footnotes), and the third
says that each float of the list is on the pages one time. Thus, no box, footnote or float
of the list is lost when a document ends.
*Does not establish:* where the pages are cut. The builder does the three comparisons at run time
before it returns. If a comparison fails, the builder gives an error that names what is not
there. This is why the theorems are true. The page breaks are compared with the page
breaks of LuaLaTeX.

```lean
open LeAnTeX.Doc in
example (cs : Counters) (n : String) (v : Int) (c : Counter)
    (h : cs.table.get? n = some c) : (cs.add n v).value n = c.value + v :=
  Counters.add_value cs n v c h

open LeAnTeX.Doc in
example (cs : Counters) (n : String) (v : Int) (c : Counter)
    (h : cs.table.get? n = some c) : (cs.set n v).value n = v :=
  Counters.set_value cs n v c h

open LeAnTeX.Doc in
example (cs : Counters) (n : String) : (cs.newCounter n none).value n = 0 :=
  Counters.newCounter_value cs n
```

*Establishes:* if you add `v` to a defined counter, the result is its old value plus `v`. If you
set the counter to `v`, the result is `v`. A new counter that is not in another counter is
zero.
*Does not establish:* that the resets of dependent counters occur as in LaTeX. This is tested
with the recorded counter steps.

```lean
open LeAnTeX.Doc in
example (refs : Std.HashMap String (String × String)) (key : String) (page : Bool)
    (s : String) (h : lookupRef refs key page = some s) :
    ∃ t p, refs[key]? = some (t, p) ∧ s = if page then p else t :=
  lookupRef_some refs key page s h

open LeAnTeX.Doc in
example (refs : Std.HashMap String (String × String)) (key : String) (page : Bool)
    (h : lookupRef refs key page = none) : refs[key]? = none :=
  lookupRef_none refs key page h
```

*Establishes:* a reference that resolves gives the text (or the page) that the table of labels
holds for its key. A reference that does not resolve has no entry in the table.
*Does not establish:* that the table holds the correct values. The labels come from the
previous pass. Their agreement with the labels of LaTeX is tested.

```lean
open LeAnTeX.Doc LeAnTeX.Text in
example (p : String) (h : Typeset.safeImagePath p = true) :
    p.startsWith "/" = false :=
  safeImagePath_relative p h

open LeAnTeX.Doc LeAnTeX.Text in
example (p : String) (h : Typeset.safeImagePath p = true) :
    ∀ seg ∈ p.splitOn "/", seg ≠ ".." :=
  safeImagePath_noParent p h

open LeAnTeX.Doc in
example (n : Int) (h : n ≤ 0) : romanLower n = "" := romanLower_nonpos n h

open LeAnTeX.Doc in
example (n : Int) (h : n < 0 ∨ 9 < n) : NumberStyle.fnsymbol.format? n = none :=
  fnsymbol_format?_eq_none n h
```

*Establishes:* before the document layer asks the caller for an image, it checks the path. A
path that passes this check does not start with `/` and has no `..` segment. Also, `\roman` of
zero or less prints nothing, and `\fnsymbol` has no symbol for a number below 0 or above 9.
*Does not establish:* what the function of the caller does with the path. The document layer
only asks. The caller decides which files the document layer can get.

# The TeX-Rule Layout
%%%
tag := "proofs-texmath"
%%%

```lean
open LeAnTeX.TeXMath in
example (s : Style) : s.sub.isCramped = true := Style.sub_isCramped s

open LeAnTeX.TeXMath in
example (s : Style) : s.denom.isCramped = true := Style.denom_isCramped s

open LeAnTeX.TeXMath in
example (s : Style) (h : s.isCramped = true) : s.sup.isCramped = true :=
  Style.sup_isCramped_of s h

open LeAnTeX.TeXMath in
example (s : Style) : s.cramped.cramped = s.cramped := Style.cramped_cramped s

open LeAnTeX.TeXMath in
example (s : Style) : s.size ≤ s.sub.size := Style.size_le_sub s

open LeAnTeX.TeXMath in
example (s : Style) : s.size ≤ s.num.size := Style.size_le_num s

open LeAnTeX.TeXMath in
example (s : Style) : s.sub.size = s.sup.size := Style.sub_size_eq_sup_size s

open LeAnTeX.TeXMath in
example (s : Style) (h : 4 ≤ s.code.val) : s.sub.size = 2 := Style.sub_of_script s h
```

*Establishes:* these properties of the style functions that the layout calls:

* The style of a subscript and of a denominator is cramped.
* The superscript of a cramped style is cramped.
* `cramped` is idempotent.
* A script or a numerator is never set at a larger size than the item that it is part of. A
  larger `size` code is a smaller size.
* A subscript and a superscript have the same size.
* The subscript of a script style is scriptscript. With the previous property, the
  superscript is also scriptscript.

*Does not establish:* that these are all the style rules of *The TeXbook*, or that the layout
uses them where TeX uses them. The boxes are compared with the boxes of LuaLaTeX.

```lean
open LeAnTeX.TeXMath in
example (l r : Fin 8) :
    spacingTable l r = 2 ↔
      (l = 0 ∧ r = 1) ∨ (l = 1 ∧ r = 0) ∨ (l = 1 ∧ r = 1) ∨ (l = 5 ∧ r = 1) ∨
        (l = 7 ∧ r = 1) :=
  spacingTable_eq_two_iff l r

open LeAnTeX.TeXMath in
example (r : Fin 8) : spacingTable 4 r = 0 := spacingTable_after_open r

open LeAnTeX.TeXMath in
example (l : Fin 8) (h : l ≠ 6) : spacingTable l 5 = 0 := spacingTable_before_close l h

open LeAnTeX.TeXMath in
example (p : Params) (l r : Fin 8) (s : Style) (mu : Int) (h : s.isLarge = false) :
    interAtomGlue p l r s mu = none ∨ spacingTable l r = 2 :=
  interAtomGlue_script p l r s mu h
```

*Establishes:* these properties of the inter-atom spacing table, as the library writes it:

* the positions of the unconditional thin space (code 2)
* there is no space after an opening atom
* there is no space before a closing atom, except after punctuation
* in script styles, the only glue between atoms is that thin space.

*Does not establish:* that the entries of the table are the entries of *The TeXbook*. That fact
comes from a comparison of the two tables side by side. The boxes also test it.

```lean
open LeAnTeX.TeXMath in
example (l : Array Node) :
    (hpack l).width = l.foldl (init := 0) fun a n => a + n.width :=
  hpack_width l

open LeAnTeX.TeXMath in
example (l : Array Node) (n : Node) (h : n ∈ l) : n.height ≤ (hpack l).boxHeight :=
  le_hpack_height l n h

open LeAnTeX.TeXMath in
example (l : Array Node) (n : Node) (h : n ∈ l) : n.depth ≤ (hpack l).boxDepth :=
  le_hpack_depth l n h
```

*Establishes:* a box packed at its natural width is as wide as all its children together. The
box is at least as high and as deep as each child.
*Does not establish:* anything about boxes packed to a given width (glue set). It also does not
establish that the layout follows the rules of Appendix G. The boxes are compared with the boxes of
LuaLaTeX. This is a test, not a proof.

```lean
open LeAnTeX.TeXMath in
example (x n : Int) : n * (xOverN x n).1 + (xOverN x n).2 = x := xOverN_spec x n

open LeAnTeX.TeXMath in
example (x n : Int) (h : n ≠ 0) : (xOverN x n).2.natAbs < n.natAbs :=
  xOverN_remainder_lt x n h
```

*Establishes:* the division of a length by a number gives a quotient and a remainder of the
length. The remainder is nearer to zero than the divisor.
*Does not establish:* that the layout divides where TeX divides.

# Axioms
%%%
tag := "proofs-axioms"
%%%

The table lists each theorem of `LeAnTeX.Backend.Proofs`, `LeAnTeX.Text.Proofs`,
`LeAnTeX.Doc.Proofs` and `LeAnTeX.TeXMath.Proofs`, with helper lemmas. For each theorem, it
gives the axioms that `#print axioms` reports in Lean:

{axiomTable}
