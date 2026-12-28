/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX
import LeAnTeXTest.FrontChecks
import LeAnTeXTest.JsonParse
import LeAnTeXTest.MathBoxChecks
import LeAnTeXTest.DocRules

/-!
# Documents against LuaLaTeX

Every document of the document corpus (`corpus/doc/*.tex`) typeset with `typesetDocument` in
New Computer Modern and compared with LuaLaTeX's answers (`fixtures/doc/*.json`, recorded by
`tools/doc-reference.sh`):

* **pages**: the same number of pages;
* **lines**: on every page the same lines in the same order, each at the same position (its
  left edge and baseline, to the sp) with the same text (spaces normalised; a line with a
  formula is compared by position only);
* **page breaks** (reported, not part of the agreement): matched by line text in input order,
  each confirmed by text, matched by count or undetermined (`pageBreaks`); the fixtures record
  no source positions. Separate source probes are required on the two held-out sets.
* **numbers**: the labels' texts and pages (`\newlabel` of LaTeX's auxiliary file), the table
  of contents (level, number, page) and the counter steps (counter and printed value, for the
  counters both record).

A document agrees when all of these agree. `parity/doc-baseline.tsv` lists the documents that
agreed when it was written; `lake test` fails when one of them no longer agrees (or a fixture
is missing) and reports the others. `lake exe leantex-test --update-doc` rewrites the baseline
and `parity/DOC.md`; `--show-doc NAME` prints a document's differences, and `--show-vlist NAME`
the first node of each page's body (glue, box, penalty, kern, rule; empty glue left out) where
it differs from LuaLaTeX's recorded list.

The class parameters (`LeAnTeX.Doc.Class`) are also checked against the recorded values
(`fixtures/doc/class/params-*.txt`).
-/

namespace DocChecks

open LeAnTeX LeAnTeX.Text LeAnTeX.Doc

/-- A JSON value as an integer: `none` when it is not a number or not a whole one. -/
def int? (j : Json) : Option Int := do
  let x ← j.getNum?
  let n := x.abs.toUInt64.toNat
  if n.toFloat != x.abs || x.abs ≥ 9.0e15 then none
  else some (if x < 0 then -(n : Int) else n)

/-- A JSON value as an integer, for the node lists printed by `--show-vlist` (0 when it is not
one). -/
def int (j : Json) : Int := (int? j).getD 0

/-- A text with runs of spaces made one and the ends trimmed. -/
def norm (s : String) : String :=
  let words := (s.splitOn " ").filter (· ≠ "")
  " ".intercalate words

/-- Whether a character is in the Basic Multilingual Plane's private use area (U+E000–U+F8FF). -/
def isPua (c : Char) : Bool := c.toNat ≥ 0xE000 && c.toNat ≤ 0xF8FF

/-- What the private-use characters of the fonts stand for: each such character a glyph of the
fonts maps from, with the texts it can stand for. A ligature glyph (the `liga` feature) stands
for its components (`ft` for the `ft` ligature); a small capital (the `smcp` feature) for the
letter it replaces. -/
abbrev PuaTable := Std.HashMap Char (Array String)

/-- The private-use characters of some fonts with what they stand for, read from the fonts'
own `liga` and `smcp` substitutions (`PuaTable`). An expansion that itself holds a private-use
character is left out. -/
def puaTableOf (infos : List FontInfo) : PuaTable := Id.run do
  let mut out : PuaTable := {}
  for i in infos do
    let some g := i.font.gsub | continue
    let charOf := fun (x : Nat) => i.charOf? x
    let add := fun (t : PuaTable) (glyph : Nat) (text : String) =>
      match charOf glyph with
      | some c =>
        if isPua c && !text.isEmpty && !text.any isPua then
          let old := t.getD c #[]
          if old.contains text then t else t.insert c (old.push text)
        else t
      | none => t
    for feat in ["liga", "smcp"] do
      for li in g.table.lookupsFor feat "latn" do
        for st in g.substs[li]?.getD #[] do
          for g0 in [0:i.font.numGlyphs] do
            match st with
            | .ligature cov sets =>
              if let some k := cov.index? g0 then
                for (lig, rest) in sets[k]?.getD #[] do
                  let comps := (#[g0] ++ rest).filterMap charOf
                  if comps.size == rest.size + 1 then
                    out := add out lig (String.ofList comps.toList)
            | .single cov gl =>
              if let some k := cov.index? g0 then
                if let some c := charOf g0 then
                  out := add out (gl[k]?.getD 0) (String.singleton c)
            | .delta cov d =>
              if (cov.index? g0).isSome then
                if let some c := charOf g0 then
                  out := add out ((g0 + d) % 65536) (String.singleton c)
  return out

/-- The private-use table of the committed New Computer Modern fonts, read once per run. -/
initialize puaCache : IO.Ref (Option PuaTable) ← IO.mkRef none

/-- The private-use table of the committed New Computer Modern fonts (`puaTableOf`), read once
per run; empty without the fonts. -/
def puaTable : IO PuaTable := do
  if let some t := ← puaCache.get then return t
  let (infos, _) ← loadNewComputerModern "fonts/newcomputermodern"
  let t := puaTableOf (infos.toList.map (·.2))
  puaCache.set (some t)
  return t

/-- Matches our text against LuaLaTeX's, character by character. A private-use character on
either side that `table` knows is replaced by one of the texts it stands for (each tried in
turn); one it does not know matches exactly one character of the other side, and is counted.
Every other character must be equal. Returns `none` when the texts differ, else the number of
private-use characters matched without the table. -/
def textMatch (table : PuaTable) (ours theirs : String) : Option Nat :=
  if ours == theirs then some 0 else
  go (4 * (ours.length + theirs.length) + 16) ours.toList theirs.toList
where
  /-- The match of the rest of both texts, with a bound on the steps. -/
  go : Nat → List Char → List Char → Option Nat
    | 0, _, _ => none
    | _ + 1, [], [] => some 0
    | fuel + 1, a :: as, bs =>
      if isPua a then
        match table[a]? with
        | some es => es.toList.findSome? fun e => go fuel (e.toList ++ as) bs
        | none => match bs with
          | _ :: bs' => (go fuel as bs').map (· + 1)
          | [] => none
      else match bs with
        | b :: bs' =>
          if isPua b then
            match table[b]? with
            | some es => es.toList.findSome? fun e => go fuel (a :: as) (e.toList ++ bs')
            | none => (go fuel as bs').map (· + 1)
          else if a == b then go fuel as bs' else none
        | [] => none
    | fuel + 1, [], b :: bs' =>
      if isPua b then
        match table[b]? with
        | some es => es.toList.findSome? fun e => go fuel [] (e.toList ++ bs')
        | none => none
      else none

/-- Whether our text is LuaLaTeX's (`textMatch`): equal, but for private-use characters, each
replaced by what the fonts' tables say it stands for or matching one character. -/
def sameText (ours theirs : String) (table : PuaTable := {}) : Bool :=
  (textMatch table ours theirs).isSome

/-- The checks of the text comparison (`sameText`): the failures. Each case states what it
catches: a private-use character must stand for the characters at its own place only, and
through the fonts' tables where they know it. -/
def textChecks : IO (Array String) := do
  let table ← puaTable
  let ft := (table.toList.find? fun (_, es) => es.contains "ft").map (·.1)
  let sc := String.ofList ['S', .ofNat 0xF76D, .ofNat 0xF761, .ofNat 0xF76C, .ofNat 0xF76C]
  let cases : List (String × Bool) := [
    -- one unknown private-use character of LuaLaTeX's does not excuse the rest of the line
    ("an unknown private-use character takes one place",
      !sameText "completely different" "A\uE000"),
    ("one for one, without a table", sameText "AB" "A\uE000"),
    ("one for one: not two", !sameText "ABC" "A\uE000"),
    ("different text without private-use characters", !sameText "after" "afier" table),
    -- the small capitals of LuaLaTeX's text through the font's `smcp` table
    ("small capitals through the font's table", sameText "Small" sc table),
    ("small capitals: the letters are compared", !sameText "Smell" sc table),
    -- our `ft` ligature through the font's `liga` table
    ("the ft ligature is known to the fonts' table", ft.isSome),
    ("a ligature through the font's table",
      ft.all fun c => sameText (String.ofList ['a', c, 'e', 'r']) "after" table),
    ("a ligature: its components are compared",
      ft.all fun c => !sameText (String.ofList ['a', c, 'e', 'r']) "afier" table),
    ("a ligature: not one for one", ft.all fun c => !sameText (String.ofList ['a', c]) "af" table)]
  return (cases.filter (!·.2)).toArray.map fun (n, _) => s!"text comparison: {n}"

/-- A line of a page, for the comparison of page breaks: its text, whether it holds a formula
(known for our lines only: LuaLaTeX's text of a formula is the glyphs of the math fonts), and its
position. -/
structure BreakLine where
  /-- The text, spaces normalised. -/
  text : String
  /-- `true` if the line holds a formula. -/
  math : Bool := false
  /-- The left edge, if known. -/
  x : Option Int := none
  /-- The baseline, if known. -/
  y : Option Int := none
  deriving Inhabited

/-- How a line of LuaLaTeX's was matched with one of ours (`matchLines`). -/
inductive LineMatch where
  /-- By its text. -/
  | text
  /-- By its number among the unmatched lines between two lines matched by text: the indices
  (ours, LuaLaTeX's) of those two lines, `none` at the start or end of the document. -/
  | count (before after : Option (Nat × Nat))
  deriving BEq, Inhabited, Repr

/-- The lines of LuaLaTeX's output matched with ours in the order of the input: for each of
LuaLaTeX's lines (pages joined), the index of our line that it is matched with, and how. Lines
with the same text are matched first (the longest common subsequence of the two sequences; our
lines with a formula take no part, as LuaLaTeX's text of a formula is the glyphs of the math
fonts). Between two lines matched by text, our lines with a formula are matched in order with
LuaLaTeX's unmatched lines when there are as many of each and all of ours hold a formula: the
fixture cannot tell which of LuaLaTeX's lines hold a formula, so such a match rests on the
count only. No other line is matched. -/
def matchLines (ours theirs : Array BreakLine) (same : String → String → Bool) :
    Array (Option (Nat × LineMatch)) := Id.run do
  let n := ours.size
  let m := theirs.size
  -- longest common subsequence of the text lines: `len[i][j]` for the suffixes from `i`, `j`
  let w := m + 1
  let mut len : Array Nat := Array.replicate ((n + 1) * w) 0
  for ii in [0:n] do
    let i := n - 1 - ii
    for jj in [0:m] do
      let j := m - 1 - jj
      let v := if !ours[i]!.math && same ours[i]!.text theirs[j]!.text then
          len[(i + 1) * w + j + 1]! + 1
        else max len[(i + 1) * w + j]! len[i * w + j + 1]!
      len := len.set! (i * w + j) v
  let mut out : Array (Option (Nat × LineMatch)) := Array.replicate m none
  let mut anchors : Array (Nat × Nat) := #[]
  let mut i := 0
  let mut j := 0
  while i < n && j < m do
    if !ours[i]!.math && same ours[i]!.text theirs[j]!.text &&
        len[i * w + j]! == len[(i + 1) * w + j + 1]! + 1 then
      anchors := anchors.push (i, j)
      i := i + 1
      j := j + 1
    else if len[(i + 1) * w + j]! ≥ len[i * w + j + 1]! then i := i + 1
    else j := j + 1
  for (oi, tj) in anchors do out := out.set! tj (some (oi, .text))
  -- the gaps between matched lines (and before the first and after the last)
  let bounds : Array (Int × Int) :=
    #[(-1, -1)] ++ anchors.map (fun (a, b) => ((a : Int), (b : Int))) ++ #[((n : Int), (m : Int))]
  for k in [0:bounds.size - 1] do
    let (i0, j0) := bounds[k]!
    let (i1, j1) := bounds[k + 1]!
    let os := (List.range (i1 - i0 - 1).toNat).map fun d => (i0 + 1).toNat + d
    let ts := (List.range (j1 - j0 - 1).toNat).map fun d => (j0 + 1).toNat + d
    if os.length == ts.length && os.all (ours[·]!.math) then
      let anchor := fun (a b : Int) =>
        if a < 0 || a ≥ n then none else some (a.toNat, b.toNat)
      for (oi, tj) in os.zip ts do
        out := out.set! tj (some (oi, .count (anchor i0 j0) (anchor i1 j1)))
  return out

/-- How a page break of ours compares with LuaLaTeX's (`pageBreaks`). -/
inductive BreakMatch where
  /-- The first lines of the next pages are one line of the input, matched by a text that
  occurs only once in the window (`pageBreaks`). -/
  | confirmed
  /-- The first lines are matched by their number between two lines matched by text, not by
  their own text (`LineMatch.count`). -/
  | byCount
  /-- The match rests on a text that occurs more than once in the window: it is not known. -/
  | undetermined
  /-- The first lines are different lines of the input, or one is missing. -/
  | differs
  deriving BEq, Inhabited, Repr

/-- For each of LuaLaTeX's page breaks (after its page `i`, for `i` from 1), how ours compares.
The measure is the matching of lines by their text in the order of the input (`matchLines`):
LuaLaTeX's fixtures record no source positions, so the part of the input that a line typesets
is known only through its text. The place of the line on the page is not compared. The window
of a break is the two pages beside it, in each output: a text that occurs more than once in a
window (a repeated line) cannot tell which of its lines is which, so a match that rests on one
is undetermined. -/
def pageBreaks (ours theirs : Array (Array BreakLine)) (same : String → String → Bool) :
    Array BreakMatch := Id.run do
  let starts := fun (ps : Array (Array BreakLine)) =>
    (ps.foldl (fun (acc, k) p => (acc.push k, k + p.size)) ((#[] : Array Nat), 0)).1
  let os := starts ours
  let ts := starts theirs
  let ol := ours.flatten
  let tl := theirs.flatten
  let matched := matchLines ol tl same
  let mut out := #[]
  for i in [1:theirs.size] do
    if (ours[i]?.bind (·[0]?)).isNone || theirs[i]!.isEmpty then
      out := out.push .differs
      continue
    let o := os[i]!
    let t := ts[i]!
    -- the window: pages `i - 1` and `i` (from 0) of each output
    let ow := ours[i - 1]! ++ ours[i]!
    let tw := theirs[i - 1]! ++ theirs[i]!
    -- `true` if a text line's text occurs once in each window
    let unique := fun (text : String) =>
      (ow.filter fun l => !l.math && same l.text text).size ≤ 1 &&
        (tw.filter fun l => same l.text text).size ≤ 1
    let repeated := !ol[o]!.math && !(unique ol[o]!.text && unique tl[t]!.text)
    out := out.push <| match matched[t]! with
      | some (j, .text) =>
        if j != o then (if repeated then .undetermined else .differs)
        else if repeated then .undetermined else .confirmed
      | some (j, .count before after) =>
        let sure := [before, after].all fun
          | some (a, _) => unique ol[a]!.text
          | none => true
        if j != o then .differs else if sure then .byCount else .undetermined
      | none => if repeated then .undetermined else .differs
  return out

/-- The checks of the page-break comparison (`pageBreaks`): the failures. -/
def breakChecks : Array String :=
  let t := fun (s : String) => ({ text := s } : BreakLine)
  let f := fun (s : String) (y : Int) => ({ text := s, math := true, x := some 0, y := some y } :
    BreakLine)
  let g := fun (s : String) (y : Int) => ({ text := s, x := some 0, y := some y } : BreakLine)
  let eq := fun (a b : String) => a == b
  let cat := fun (o th : Array (Array BreakLine)) => pageBreaks o th eq
  let cases : List (String × Bool) := [
    ("a page that begins with the same text line", cat #[#[t "a", t "b"], #[t "c", t "d"]]
      #[#[t "a", t "b"], #[t "c", t "d"]] == #[.confirmed]),
    ("a page that begins with another text line", cat #[#[t "a", t "b", t "c"], #[t "d"]]
      #[#[t "a", t "b"], #[t "c", t "d"]] == #[.differs]),
    -- our next page begins with the second formula, LuaLaTeX's with the first, at one place
    ("another formula at the same place is another break",
      cat #[#[t "a", t "b", f "$x$" 90], #[f "$y$" 10, t "c"]]
        #[#[t "a", t "b"], #[g "x" 10, g "y" 30, t "c"]] == #[.differs]),
    -- both next pages begin with the first formula of the input, at different places
    ("the same formula at another place is matched by count",
      cat #[#[t "a", t "b"], #[f "$x$" 12, t "c"]]
        #[#[t "a", t "b"], #[g "x" 10, t "c"]] == #[.byCount]),
    ("a formula where LuaLaTeX has a text line is another break",
      cat #[#[t "a"], #[f "$x$" 10, t "b", t "c"]]
        #[#[t "a", f "$x$" 10], #[t "b", t "c"]] == #[.differs]),
    ("a missing page is another break", cat #[#[t "a", t "b"]] #[#[t "a"], #[t "b"]] ==
      #[.differs]),
    -- the input is a, X, X, b: LuaLaTeX breaks before the first X, ours before the second
    ("a repeated line does not confirm a break",
      cat #[#[t "a", t "X'"], #[t "X", t "b"]] #[#[t "a"], #[t "X", t "X", t "b"]] ==
        #[.undetermined]),
    -- our formula is broken into two lines; LuaLaTeX's next page begins with another text line
    ("lines paired by their number do not confirm a break",
      cat #[#[t "a", f "F1" 10], #[f "F1b" 10, t "b"]] #[#[t "a", g "f1" 10], #[g "T" 10, t "b"]]
        == #[.byCount]),
    ("a count between repeated lines is not known",
      cat #[#[t "a", t "a", f "$x$" 1], #[f "$y$" 1, t "b"]]
        #[#[t "a", t "a", g "x" 1], #[g "y" 1, t "b"]] == #[.undetermined])]
  (cases.filter (!·.2)).toArray.map fun (n, _) => s!"page-break comparison: {n}"

/-- The pages of a typeset document as lines for `pageBreaks`: ours with the formula flag, or
as a fixture has them (`asFixture`: no flag). -/
def breakLinesOf (r : DocResult) (asFixture : Bool := false) : Array (Array BreakLine) :=
  r.pages.map fun p => p.lines.map fun (a : PlacedLine) =>
    { text := norm a.text, math := a.math && !asFixture, x := some a.x, y := some a.y }

/-- The text font applies TeX quotation marks. Typewriter and verbatim runs stay literal. -/
def quotationChecks : IO (Array String) := do
  let some resolve ← FrontChecks.newComputerModern | return #["quotation: fonts missing"]
  let src := "\\documentclass{article}\n\\begin{document}\na\"b \\texttt{c\"d} \\verb|e\"f|\n\
    \\begin{verbatim}\ng\"h\n\\end{verbatim}\n\\end{document}\n"
  let fallback : FontResolver := fun k => resolve { k with family := .roman }
  for fonts in [resolve, fallback] do
    let .ok doc := typesetDocument src fonts {} | return #["quotation: document failed"]
    let lines := doc.pages.flatMap fun p => p.lines.map (·.text.trimAscii.toString)
    unless lines.contains "a”b c\"d e\"f" && lines.contains "g\"h" do
      return #[s!"quotation: unexpected lines {repr lines}"]
  return #[]

/-- The page-break comparison on real typeset documents whose breaks are known: a document of
numbered sentences (no line repeats) against itself, where every break is confirmed, and
against the same text after three short paragraphs, where the breaks fall at other lines of the
input. -/
def realBreakChecks : IO (Array String) := do
  let some resolve ← FrontChecks.newComputerModern
    | return #["page-break comparison: fonts missing"]
  let body := String.join ((List.range 120).map fun k =>
    s!"Sentence {k + 1} of the test is here, with a few more words after it. ")
  let doc := fun (pre : String) =>
    s!"\\documentclass\{article}\n\\begin\{document}\n{pre}{body}\n\\end\{document}\n"
  let eq := fun (a b : String) => a == b
  match typesetDocument (doc "") resolve {},
      typesetDocument (doc "Opening one.\n\nOpening two.\n\nOpening three.\n\n") resolve {} with
  | .ok a, .ok b =>
    let same := pageBreaks (breakLinesOf a) (breakLinesOf a true) eq
    let moved := pageBreaks (breakLinesOf a) (breakLinesOf b true) eq
    let mut fails := #[]
    if a.pages.size < 2 || same.isEmpty || !same.all (· == .confirmed) then
      fails := fails.push s!"page-break comparison: a real document against itself: {repr same}"
    if moved.isEmpty || !moved.all (· == .differs) then
      fails := fails.push s!"page-break comparison: a real document against the same text after \
        three short paragraphs: {repr moved}"
    return fails
  | _, _ => return #["page-break comparison: the real documents do not typeset"]

/-- The outcome for one document: the differences (empty when it agrees), the numbers of pages
and lines compared, and how many lines agree. -/
structure Outcome where
  /-- The document. -/
  name : String
  /-- The differences. -/
  diffs : Array String := #[]
  /-- Lines in LuaLaTeX's pages. -/
  lines : Nat := 0
  /-- Lines at the same place with the same text (a line with a formula: at the same place). -/
  sameLines : Nat := 0
  /-- Of `sameLines`, the lines with a formula, whose text is not compared. -/
  positionOnly : Nat := 0
  /-- Private-use characters of LuaLaTeX's or our text that the fonts' tables do not know,
  matched one for one in lines counted in `sameLines`. -/
  unmapped : Nat := 0
  /-- Lines at the same place to within 1 pt. -/
  nearLines : Nat := 0
  /-- LuaLaTeX's page breaks (its pages less one). -/
  breaks : Nat := 0
  /-- Page breaks confirmed by line text: the first lines of the next pages are matched by a
  text that occurs once in each output (`BreakMatch.confirmed`). -/
  sameBreaks : Nat := 0
  /-- Page breaks whose first lines are matched by their number only (`BreakMatch.byCount`). -/
  breaksByCount : Nat := 0
  /-- Page breaks whose match rests on a repeated text (`BreakMatch.undetermined`). -/
  breaksUndetermined : Nat := 0
  /-- The formulas the TeX-rule layout refused (set by the KaTeX-compatible layout although the
  metric files were there): the offset in the source and the reason. -/
  fallbacks : Array (Nat × String) := #[]
  deriving Inhabited

/-- The outcome with one more difference. -/
def Outcome.add (o : Outcome) (d : String) : Outcome := { o with diffs := o.diffs.push d }

/-- The label lines of the fixture as key, text, page: LaTeX's `\newlabel{k}{{t}{p}}`. -/
def fixtureLabels (j : Json) : Array (String × String × String) := Id.run do
  let mut out := #[]
  for l in ((j.get? "labels").bind Json.getArr?).getD #[] do
    let some s := l.getStr? | continue
    -- \newlabel{key}{{text}{page}...}
    let parts := groups s
    if let some key := parts[0]? then
      let inner := groups (parts[1]?.getD "")
      out := out.push (key, inner[0]?.getD "", inner[1]?.getD "")
  return out
where
  /-- The top-level brace groups of a text. -/
  groups (s : String) : Array String := Id.run do
    let mut out := #[]
    let mut depth := 0
    let mut cur := ""
    for c in s.toList do
      if c == '{' then
        if depth > 0 then cur := cur.push c
        depth := depth + 1
      else if c == '}' then
        depth := depth - 1
        if depth == 0 then out := out.push cur; cur := "" else cur := cur.push c
      else if depth > 0 then cur := cur.push c
    return out

/-- The contents lines of the fixture as level, number, title, page (from the auxiliary file's
`\@writefile{toc}{\contentsline {section}{\numberline {1}Title}{page}{}}`; the title as LaTeX
wrote it, after the number). -/
def fixtureToc (j : Json) : Array (Nat × String × String × String) := Id.run do
  let mut out := #[]
  for l in ((j.get? "labels").bind Json.getArr?).getD #[] ++
      ((j.get? "toc").bind Json.getArr?).getD #[] do
    let some s := l.getStr? | continue
    let s := if s.startsWith "{" then (s.drop 1).toString else s
    if !(s.startsWith "\\contentsline") then continue
    let g := fixtureLabels.groups s
    let level := match (g[0]?.getD "").trimAscii.toString with
      | "part" => 0 | "section" => 1 | "subsection" => 2 | "subsubsection" => 3 | "paragraph" => 4
      | _ => 5
    let title := g[1]?.getD ""
    let (num, text) := if title.startsWith "\\numberline " then
        let rest := (title.drop "\\numberline ".length).toString
        let n := (fixtureLabels.groups rest)[0]?.getD ""
        (n, (rest.drop (n.length + 2)).toString)
      else match level, title.splitOn "\\hspace  {1em}" with
        | 0, [n, text] => (n, text)
        | _, _ => ("", title)
    out := out.push (level, num, text, (g[2]?.getD "").trimAscii.toString)
  return out

/-- A contents title as text to compare: TeX's space after a control word dropped and runs of
spaces made one. -/
def tocTitle (s : String) : String :=
  norm ((s.replace "\\protect " "").replace " {" "{")

/-- A counter's printed value as LuaLaTeX's recorder writes it, with the footnote symbols
(`\TextOrMath {\textasteriskcentered }{*}`, …) as the characters they print. -/
def printedValue (v : String) : String := Id.run do
  let syms := [("textasteriskcentered", "∗"), ("textdaggerdbl", "‡"), ("textdagger", "†"),
    ("textsection", "§"), ("textparagraph", "¶"), ("textbardbl", "‖")]
  let mut out := ""
  for piece in (v.splitOn "\\TextOrMath").drop 1 do
    match syms.find? (fun (n, _) => (piece.splitOn ("\\" ++ n ++ " ")).length > 1) with
    | some (_, c) => out := out ++ c
    | none => return v
  return if out.isEmpty then v else out

/-- The directory of a document's source and fixture: `doc`, or `doc-heldout` for the held-out
documents (`held-…`). -/
def setOf (name : String) : String :=
  if name.startsWith "held-" then "doc-heldout"
  else if name.startsWith "blind-" then "doc-heldout-2" else "doc"

/-- Whether a document's source has a formula (`$`, `\(`, `\[` or a math environment):
such a document is set with TeX's boxes only when the metric files are there. -/
def hasFormulas (src : String) : Bool :=
  src.contains '$' || (src.splitOn "\\(").length > 1 || (src.splitOn "\\[").length > 1 ||
    ["equation", "align", "gather", "multline", "eqnarray", "displaymath", "math"].any
      fun e => (src.splitOn ("\\begin{" ++ e)).length > 1

/-- Transform leaf nodes in packed boxes without repacking the paragraph. -/
private def mapLeaves (f : HNode → HNode) : Nat → HNode → HNode
  | 0, n => n
  | k + 1, .box w h d s c => .box w h d s (c.map (mapLeaves f k))
  | _ + 1, n => f n

/-- Transform leaf nodes in a shipped body, including boxes inside tables and floats. -/
private def mapBody (f : HNode → HNode) : Nat → VNode → VNode
  | 0, n => n
  | _ + 1, .hbox w h d s c g => .hbox w h d s (c.map (mapLeaves f 64)) g
  | k + 1, .vbox w h d s c g => .vbox w h d s (c.map (mapBody f k)) g
  | _ + 1, n => n

/-- A measured box in the coordinate system of the formula, in sp. -/
private abbrev BoxPosition := Int × Int × Int × Int × Int

/-- Read the TeX display probes. Reject ambiguous heights or positions for the same key. -/
private def readBoxes (rows : Array String) :
    Option (Std.HashMap String (Array BoxPosition)) := do
  let mut boxes : Std.HashMap String (Array BoxPosition) := {}
  for row in rows do
    unless row.startsWith "MATH " do continue
    let field := (row.drop 5).takeWhile (· != '|') |>.toString
    let key := (row.drop (6 + field.length)).toString
    if key.isEmpty then none
    let mut rects := #[]
    unless field.isEmpty do
      for r in field.splitOn ";" do
        let [x, y, w, h, d] ← (r.splitOn " ").mapM String.toInt? | none
        rects := rects.push (x, y, w, h, d)
    if let some prev := boxes[key]? then
      unless prev == rects do none
    boxes := boxes.insert key rects
  return boxes

/-- Expose the measured glyph boxes for line enumeration only. The layout itself draws
each formula as one display list, including its nested accents, scripts and fractions. -/
private def expandBoxes (boxes : Std.HashMap String (Array BoxPosition)) (n : HNode) :
    HNode := Id.run do
  let .math w h d dl size := n | return n
  let some f := dl.formulas[0]? | return n
  unless f.display do return n
  let some rects := boxes[s!"{size} {w} {h} {d} {f.source}"]? | return n
  if rects == #[(0, 0, w, h, d)] then return n
  let mut out := #[]
  for (x, y, bw, bh, bd) in rects do
    out := out.push (HNode.kern x .explicit)
    out := out.push (.box bw bh bd y #[.math bw bh bd dl size])
    out := out.push (.kern (-x - bw) .explicit)
  return .box w h d 0 out

/-- Compares one document with its fixture. -/
def compare (name : String) (resolve : FontResolver) : IO Outcome := do
  let src ← IO.FS.readFile s!"corpus/{setOf name}/{name}.tex"
  let fx ← match Json.parse (← IO.FS.readFile s!"fixtures/{setOf name}/{name}.json") with
    | .ok j => pure j
    | .error e => return { name, diffs := #[s!"fixture: {e}"] }
  let theirs := ((fx.get? "pages").bind Json.getArr?).getD #[]
  let total := theirs.foldl (init := 0) fun n p =>
    n + (((p.get? "lines").bind Json.getArr?).getD #[]).size
  -- the images the corpus documents include
  let png ← IO.FS.readBinFile "corpus/doc/images/square.png"
  let cfg : Text.Settings :=
    { images := fun p => if p == "images/square.png" then some png else none,
      mathTfms := ← MathBoxChecks.mathTfms, probes := true }
  let table ← puaTable
  match typesetDocument src resolve cfg with
  | .error e => return { name, diffs := #[s!"error: {e.message} at {e.pos}"], lines := total }
  | .ok r =>
    let some boxes := readBoxes r.probes
      | return { name, diffs := #["ambiguous math box probes"], lines := total }
    let r : DocResult := { r with pages := r.pages.map fun (p : Page) =>
      let content := p.body.content.map (mapBody (expandBoxes boxes) 64)
      { p with body := { p.body with content } } }
    let mut o : Outcome :=
      { name, lines := total, breaks := theirs.size - 1, fallbacks := r.mathFallbacks }
    let oursB := r.pages.map fun p => p.lines.map fun (a : PlacedLine) =>
      ({ text := norm a.text, math := a.math, x := some a.x, y := some a.y } : BreakLine)
    let theirsB := theirs.map fun p => (((p.get? "lines").bind Json.getArr?).getD #[]).map fun b =>
      ({ text := norm (((b.get? "text").bind Json.getStr?).getD ""),
         x := int? ((b.get? "x").getD .null), y := int? ((b.get? "y").getD .null) } : BreakLine)
    for b in pageBreaks oursB theirsB (sameText · · table) do
      match b with
      | .confirmed => o := { o with sameBreaks := o.sameBreaks + 1 }
      | .byCount => o := { o with breaksByCount := o.breaksByCount + 1 }
      | .undetermined => o := { o with breaksUndetermined := o.breaksUndetermined + 1 }
      | .differs => pure ()
    if r.pages.size != theirs.size then
      o := o.add s!"pages: {r.pages.size}, LuaLaTeX {theirs.size}"
    for i in [0:min r.pages.size theirs.size] do
      let ours := r.pages[i]!.lines
      let tl := ((theirs[i]!.get? "lines").bind Json.getArr?).getD #[]
      if ours.size != tl.size then
        o := o.add s!"page {i + 1}: {ours.size} lines, LuaLaTeX {tl.size}"
      for k in [0:min ours.size tl.size] do
        let a := ours[k]!
        let b := tl[k]!
        -- a recorded position that is not an integer is a difference, never a zero
        let (some bx, some byy) := (int? ((b.get? "x").getD .null), int? ((b.get? "y").getD .null))
          | o := o.add s!"page {i + 1} line {k + 1}: the fixture's position is not an integer"
            continue
        let bt := norm (((b.get? "text").bind Json.getStr?).getD "")
        -- a line with a formula: our text is its source, LuaLaTeX's the glyphs of the math
        -- fonts, so the text is not compared
        let text := if a.math then some 0 else textMatch table (norm a.text) bt
        let textOk := text.isSome
        let posOk := a.x == bx && a.y == byy
        if posOk && textOk then
          o := { o with sameLines := o.sameLines + 1, unmapped := o.unmapped + text.getD 0,
                        positionOnly := o.positionOnly + (if a.math then 1 else 0) }
        if textOk && (a.x - bx).natAbs ≤ 65536 && (a.y - byy).natAbs ≤ 65536 then
          o := { o with nearLines := o.nearLines + 1 }
        if !(posOk && textOk) then
          o := o.add s!"page {i + 1} line {k + 1}: ({a.x}, {a.y}) '{(norm a.text).take 40}', \
              LuaLaTeX ({bx}, {byy}) '{bt.take 40}' (dy {a.y - byy})"
    -- labels: the same keys (the recorder reads `\newlabel` only, so our bibliography keys,
    -- `bib@…`, have no counterpart), each with LuaLaTeX's text and page
    for (k, t, p) in fixtureLabels fx do
      match r.labels.find? (·.1 == k) with
      | some (_, t', p') =>
        if t' != t || p' != p then
          o := o.add s!"label {k}: '{t'}' p. {p'}, LuaLaTeX '{t}' p. {p}"
      | none => o := o.add s!"label {k}: missing"
    let fkeys := (fixtureLabels fx).map (·.1)
    for (k, _, _) in r.labels do
      if !k.startsWith "bib@" && !fkeys.contains k then
        o := o.add s!"label {k}: not in LuaLaTeX's labels"
    -- contents
    let ft := fixtureToc fx
    let ot := r.toc.filter (·.1 ≤ 3)
    let ft := ft.filter (·.1 ≤ 3)
    -- the contents are compared when the document prints them: without `\tableofcontents`
    -- they are not part of the output (and the recorded entries depend on whether LaTeX's
    -- auxiliary file was written with them in the run the recorder read)
    let printsToc := (src.splitOn "\\tableofcontents").length > 1
    let ot := if printsToc then ot else #[]
    let ft := if printsToc then ft else #[]
    if ft.size != ot.size then
      o := o.add s!"contents: {ot.size} entries, LuaLaTeX {ft.size}"
    for ((l, n, t, p), (l', n', t', p')) in ft.zip ot do
      if l != l' || n != n' || p != p' || tocTitle t != tocTitle t' then
        o := o.add s!"contents: {l'} {n'} '{tocTitle t'}' p. {p'}, LuaLaTeX {l} {n} \
          '{tocTitle t}' p. {p}"
    -- counter steps of the counters both know
    let known := ["part", "section", "subsection", "subsubsection", "equation", "figure", "table",
      "footnote", "enumi", "enumii", "enumiii", "enumiv"]
    let fs := (((fx.get? "counters").bind Json.getArr?).getD #[]).filterMap fun c =>
      match c.getArr? with
      | some #[_, n, v] => match n.getStr?, v.getStr? with
        | some n, some v => if known.contains n then some (n, printedValue v) else none
        | _, _ => none
      | _ => none
    let os := r.steps.filter fun (n, _) => known.contains n
    if fs.toList != os.toList then
      o := o.add s!"counter steps: {os.size}, LuaLaTeX {fs.size}"
    return o

/-- The documents of a set (`doc` or `doc-heldout`) that have a fixture. -/
def documents (set : String := "doc") : IO (Array String) := do
  let mut out := #[]
  if !(← System.FilePath.pathExists s!"corpus/{set}") then return out
  for e in ← System.FilePath.readDir s!"corpus/{set}" do
    if e.fileName.endsWith ".tex" then
      let n := e.fileName.dropEnd 4 |>.toString
      if ← System.FilePath.pathExists s!"fixtures/{set}/{n}.json" then out := out.push n
  return out.qsort (· < ·)

/-- Show a marker after packing. -/
private def showProbe : HNode → HNode
  | .rule 0 1 0 => .glyph '◬' 0 0 1 0 0
  | n => n

/-- The line measurements and text, including the marker if the caller exposes it. -/
private def fingerprint (doc : DocResult) (expose : Bool) :=
  doc.pages.map fun p =>
    let p := if !expose then p else
      { p with body := { p.body with content := p.body.content.map (mapBody showProbe 64) } }
    p.lines.map fun l => (l.x, l.y, l.w, l.h, l.d, l.math, l.text)

/-- A source offset agrees only if its probe reaches the first line of the specified page,
after the recorded prefix, with all measured lines unchanged. Pages start at one. -/
private def atBreak (src : String) (resolve : FontResolver) (cfg : Text.Settings)
    (doc : DocResult) (page offset : Nat) (before : String)
    (copies : List String := []) : Bool := Id.run do
  if page < 2 || offset ≥ src.length || src.contains '◬' then return false
  let marked := (src.take offset).toString ++ "\\rule{0pt}{1sp}" ++ (src.drop offset).toString
  let .ok other := typesetDocument marked resolve cfg | return false
  let clean := fingerprint doc false
  if clean != fingerprint doc true || clean != fingerprint other false then return false
  let shown := fingerprint other true
  let mut locations := #[]
  for sheet in shown, p in [1:shown.size + 1] do
    for (_, _, _, _, _, _, text) in sheet, i in [1:sheet.size + 1] do
      for _ in [1:(text.splitOn "◬").length] do
        locations := locations.push s!"{p}:{i}"
  if locations.toList != copies ++ [s!"{page}:1"] then return false
  let some (_, _, _, _, _, _, text) := (shown[page - 1]?).bind (·[0]?) | return false
  let [pre, _] := text.splitOn "◬" | return false
  return norm pre == before

/-- Check every reference break of the held-out sets and reject ambiguous records. -/
def sourceChecks (resolve : FontResolver) : IO (Array String) := do
  let rows := ((← IO.FS.readFile "parity/doc-breaks.txt").splitOn "\n").filter (· != "")
  let png ← IO.FS.readBinFile "corpus/doc/images/square.png"
  let cfg : Text.Settings :=
    { images := fun p => if p == "images/square.png" then some png else none,
      mathTfms := ← MathBoxChecks.mathTfms }
  let mut seen := 0
  let mut fails := #[]
  for set in ["doc-heldout", "doc-heldout-2"] do
    for n in ← documents set do
      let .ok j := Json.parse (← IO.FS.readFile s!"fixtures/{set}/{n}.json")
        | return #[s!"{n}: fixture unreadable"]
      let some pages := (j.get? "pages").bind Json.getArr?
        | return #[s!"{n}: no pages"]
      if pages.size ≤ 1 then continue
      let src ← IO.FS.readFile s!"corpus/{set}/{n}.tex"
      let .ok doc := typesetDocument src resolve cfg | return #[s!"{n}: no document"]
      for i in [1:pages.size] do
        let key := s!"{n} {i + 1} "
        let [row] := rows.filter (·.startsWith key) | return #[s!"expected one probe for {key}"]
        let k :: pre :: copies := (row.drop key.length).toString.splitOn "|"
          | return #[s!"invalid probe: {row}"]
        let some offset := k.toNat? | return #[s!"invalid offset: {row}"]
        seen := seen + 1
        unless atBreak src resolve cfg doc (i + 1) offset pre copies do
          fails := fails.push s!"source break unconfirmed: {row}"
  if seen != rows.length || seen == 0 then fails := fails.push "unexpected source probe count"
  let start := "\\documentclass{article}\\begin{document}"
  let second := start ++ "Repeated.\\newpage "
  let src := second ++ "Repeated.\\end{document}"
  let .ok doc := typesetDocument src resolve cfg | return #["probe document failed"]
  unless atBreak src resolve cfg doc 2 second.length "" &&
      !atBreak src resolve cfg doc 2 start.length "" &&
      !atBreak src resolve cfg doc 2 second.length "" ["1:1"] &&
      !atBreak src resolve cfg doc 2 (second.length + 1) "" do
    fails := fails.push "source offsets for repeated text"
  IO.println s!"  source probes on held-out page breaks: {seen}, failures: {fails.size}"
  return fails

/-- Mutated documents: from every corpus document, `n` sources with characters deleted,
duplicated or replaced by TeX's special characters, or cut short (a fixed linear congruential
generator, so every run is the same). Each must end in pages or a clean error; returns how
many gave pages and how many errors. -/
def fuzz (resolve : FontResolver) (n : Nat) : IO (Nat × Nat) := do
  let specials := "{}\\$&#^_%~[]*@ \nabcx01".toList.toArray
  let mut seed : Nat := 20251115
  let mut ok := 0
  let mut err := 0
  let cfg : Text.Settings := { maxTokens := 200000, maxExpansions := 20000 }
  for name in ← documents do
    let src := (← IO.FS.readFile s!"corpus/doc/{name}.tex").toList.toArray
    for _ in [0:n] do
      let mut cs := src
      for _ in [0:3] do
        seed := (seed * 1103515245 + 12345) % 2147483648
        let pos := seed % (cs.size + 1)
        seed := (seed * 1103515245 + 12345) % 2147483648
        let c := specials[seed % specials.size]!
        match seed % 4 with
        | 0 => cs := cs.eraseIdxIfInBounds pos
        | 1 => cs := cs.insertIdxIfInBounds pos c
        | 2 => cs := cs.setIfInBounds pos c
        | _ => cs := cs.extract 0 (pos + cs.size / 2)
      match typesetDocument (String.ofList cs.toList) resolve cfg (maxPasses := 2) with
      | .ok _ => ok := ok + 1
      | .error _ => err := err + 1
  return (ok, err)

/-- A text as a cell of the report's Markdown tables: control characters (a fixture's text
may hold the bytes of a font's own encoding) written as `\u{…}` escapes, and `|` escaped. -/
def reportCell (s : String) : String :=
  s.foldl (init := "") fun out c =>
    if c == '|' then out ++ "\\|"
    else if c.toNat < 0x20 || c.toNat == 0x7F then
      out ++ "\\u{" ++ String.ofList (Nat.toDigits 16 c.toNat) ++ "}"
    else out.push c

/-- Whether a text has a control character other than a line feed (`parity/DOC.md` must not). -/
def hasControl (s : String) : Bool :=
  s.any fun c => c != '\n' && (c.toNat < 0x20 || c.toNat == 0x7F)

/-- The formulas the TeX-rule layout refused in some outcomes: their number and the first
few, as document and offset. -/
def fallbackSummary (outs : Array Outcome) : String :=
  let all := outs.toList.flatMap fun o => o.fallbacks.toList.map fun (p, _) => s!"{o.name}@{p}"
  let first := ", ".intercalate (all.take 5)
  if all.isEmpty then "none" else s!"{all.length} ({first}{if all.length > 5 then ", …" else ""})"

/-- The feature a document exercises, from its name. -/
def feature (name : String) : String :=
  let pre := (name.splitOn "-").headD name
  match pre with
  | "sections" | "title" | "toc" | "counters" | "refs" | "lengths" | "options" | "abstract"
  | "numberwithin" | "part" | "appendix" | "heading" =>
    "structure"
  | "itemize" | "enumerate" | "description" | "item" => "lists"
  | "quote" | "center" | "verbatim" | "newenvironment" | "theorem" | "emph" | "accents"
  | "display" | "intertext"
  | "rules" | "equation" | "align" | "eqnarray" | "proof" | "comment" => "environments"
  | "color" | "image" | "url" | "operators" => "colors, images, links and operators"
  | "footnote" | "footnotes" => "footnotes"
  | "float" => "floats"
  | "tabular" => "tables"
  | "pages" | "newpage" | "pagebreak" | "vspace" | "skips" | "widows"
  | "nopagebreak" | "pagestyle" | "thispagestyle" =>
    "page breaking"
  | "bib" => "bibliographies"
  | "fresh" => "fresh (written without reading LeAnTeX)"
  | _ => "combined"

/-- One node of a body's vertical list as the fixture writes it: `glue w stretch order shrink
order subtype`, `h w h d shift`, `p n`, `k w`, `r h d` (the text of a box left out). -/
def nodeText : VNode → Option String
  | .glue g st => some s!"glue {g.width} {g.stretch} {g.stretchOrder} {g.shrink} \
      {g.shrinkOrder} {st}"
  | .hbox w h d sh _ _ => some s!"h {w} {h} {d} {sh}"
  | .vbox w h d sh _ _ => some s!"h {w} {h} {d} {sh}"
  | .penalty n => some s!"p {n}"
  | .kern w => some s!"k {w}"
  | .rule _ h d => some s!"r {h} {d}"
  | _ => none

/-- The same for a fixture's item (`["glue", …]`, `["h", …]`, `["p", n]`, `["rule", w, h, d]`,
…); whatsits and other items are left out. LuaTeX's glue orders (0 finite, 1 `fi`, 2 `fil`,
3 `fill`, 4 `filll`) are written as `Glue` has them (0, 1 `fil`, 2 `fill`, 3 `filll`; `fi` as
`fi`). -/
def itemText (j : Json) : Option String :=
  match j.getArr? with
  | some a =>
    let n := fun (k : Nat) => int (a[k]?.getD .null)
    let order := fun (k : Nat) => match n k with
      | 0 => "0" | 1 => "fi" | o => toString (o - 1)
    match (a[0]?.bind Json.getStr?) with
    | some "glue" => some s!"glue {n 1} {n 2} {order 3} {n 4} {order 5} {n 6}"
    | some "h" | some "v" => some s!"h {n 1} {n 2} {n 3} {n 4}"
    | some "p" => some s!"p {n 1}"
    | some "k" => some s!"k {n 1}"
    | some "rule" => some s!"r {n 2} {n 3}"
    | _ => none
  | none => none

/-- The first node at which the body of each page differs from LuaLaTeX's, with six nodes before
it and three after for context (`--show-vlist NAME`); with `full` every node of every page,
side by side (`--dump-vlist NAME`). -/
def showVList (name : String) (full : Bool := false) : IO Unit := do
  let some resolve ← FrontChecks.newComputerModern | IO.println "fonts missing"; return
  let src ← IO.FS.readFile s!"corpus/{setOf name}/{name}.tex"
  let .ok fx := Json.parse (← IO.FS.readFile s!"fixtures/{setOf name}/{name}.json")
    | IO.println "fixture unreadable"; return
  let theirs := ((fx.get? "pages").bind Json.getArr?).getD #[]
  let png ← IO.FS.readBinFile "corpus/doc/images/square.png"
  let cfg : Text.Settings :=
    { images := fun p => if p == "images/square.png" then some png else none,
      mathTfms := ← MathBoxChecks.mathTfms }
  match typesetDocument src resolve cfg with
  | .error e => IO.println s!"error: {e.message}"
  | .ok r =>
    for i in [0:min r.pages.size theirs.size] do
      -- glue of nothing at all (LuaTeX keeps some that change no position) is left out
      let empty := fun (t : String) => t.startsWith "glue 0 0 0 0 0 "
      let ours := (r.pages[i]!.body.content.filterMap nodeText).filter (!empty ·)
      let items := (((((theirs[i]!.get? "body").bind (·.get? "items")).bind Json.getArr?).getD
        #[]).filterMap itemText).filter (!empty ·)
      if full then
        IO.println s!"page {i + 1}"
        for k in [0:max ours.size items.size] do
          IO.println s!"  {if ours[k]? == items[k]? then " " else "*"} ours {ours[k]?.getD ""}  \
            |  LuaLaTeX {items[k]?.getD ""}"
        continue
      match (List.range (min ours.size items.size)).find? (fun k => ours[k]! != items[k]!) with
      | some k =>
        IO.println s!"page {i + 1}: node {k} of {ours.size} (LuaLaTeX {items.size})"
        for j in [k - min k 6:min (k + 4) (min ours.size items.size)] do
          IO.println s!"  ours {ours[j]!}  |  LuaLaTeX {items[j]!}"
        break
      | none =>
        if ours.size != items.size then
          IO.println s!"page {i + 1}: same first {min ours.size items.size} nodes, then \
            {ours.size} against {items.size}"
          break

/-- The totals of some outcomes. -/
structure Totals where
  /-- Documents agreeing. -/
  agree : Nat
  /-- Documents. -/
  docs : Nat
  /-- Lines at the same place (with the same text, but for lines with a formula). -/
  same : Nat
  /-- Of `same`, lines with a formula, compared by position only. -/
  positionOnly : Nat
  /-- Private-use characters matched one for one, without the fonts' tables. -/
  unmapped : Nat
  /-- Lines. -/
  lines : Nat
  /-- Lines within 1 pt. -/
  near : Nat
  /-- Page breaks confirmed by line text. -/
  sameBreaks : Nat
  /-- Page breaks matched by the number of lines only. -/
  breaksByCount : Nat
  /-- Page breaks whose match is not known (a repeated text). -/
  breaksUndetermined : Nat
  /-- Page breaks. -/
  breaks : Nat

/-- The totals of some outcomes. -/
def totals (outs : Array Outcome) : Totals :=
  let sum := fun (f : Outcome → Nat) => outs.foldl (init := 0) (· + f ·)
  { agree := (outs.filter (·.diffs.isEmpty)).size, docs := outs.size, same := sum (·.sameLines),
    positionOnly := sum (·.positionOnly), unmapped := sum (·.unmapped), lines := sum (·.lines),
    near := sum (·.nearLines), sameBreaks := sum (·.sameBreaks),
    breaksByCount := sum (·.breaksByCount), breaksUndetermined := sum (·.breaksUndetermined),
    breaks := sum (·.breaks) }

/-- A table row of totals: documents, lines to the sp (and how many of them are lines with a
formula, compared by position only), lines within 1 pt, page breaks matched by line text in
input order: confirmed by text, matched by count, undetermined. -/
def totalsRow (label : String) (outs : Array Outcome) : String :=
  let t := totals outs
  s!"| {label} | {t.agree} / {t.docs} | {t.same} / {t.lines} | {t.positionOnly} | {t.near} | \
    {t.sameBreaks} / {t.breaks} | {t.breaksByCount} | {t.breaksUndetermined} |\n"

/-- The header of a table of `totalsRow` rows, its first column named `first`. -/
def totalsHeader (first : String) : String :=
  s!"| {first} | Documents agreeing | Lines at the same place | Of them with a formula \
    (position only) | Within 1 pt | Page breaks confirmed by line text | Matched by count | \
    Undetermined |\n\
    |---|---|---|---|---|---|---|---|\n"

/-- The driver's sentence for some outcomes' lines and page breaks, as `lake test` prints it. -/
def linesSentence (t : Totals) : String :=
  s!"lines at the same place {t.same} of {t.lines} ({t.positionOnly} of them with a formula, \
    by position only), within 1 pt {t.near}; page breaks matched by line text in input \
    order {t.breaks}: confirmed by text {t.sameBreaks}, matched by count {t.breaksByCount}, \
    undetermined {t.breaksUndetermined}; private-use characters matched without the fonts' \
    tables {t.unmapped}"

/-- The machine-readable lines of some outcomes' totals for the manual's figure table:
`figure KEY VALUE`, one per number, the key `set.field`. -/
def figureLines (set : String) (t : Totals) : String :=
  String.join ([("agree", t.agree), ("docs", t.docs), ("same", t.same),
    ("positionOnly", t.positionOnly), ("lines", t.lines), ("near", t.near),
    ("sameBreaks", t.sameBreaks), ("breaksByCount", t.breaksByCount),
    ("breaksUndetermined", t.breaksUndetermined),
    ("breaks", t.breaks), ("unmapped", t.unmapped)].map fun (k, v) =>
      s!"figure {set}.{k} {v}\n")

/-- Compare one of the two document sets written blind and used for regression tests. -/
def heldOut (resolve : FontResolver) (set : String := "doc-heldout") : IO (Array Outcome) := do
  let mut outs := #[]
  for n in ← documents set do outs := outs.push (← compare n resolve)
  return outs

/-- One line per document of a set: whether it agrees, its lines and its first difference
(`--doc-table [heldout]`). -/
def table (set : String) : IO Unit := do
  let some resolve ← FrontChecks.newComputerModern | IO.println "fonts missing"; return
  let mut outs := #[]
  for n in ← documents set do
    let o ← compare n resolve
    outs := outs.push o
    IO.println s!"{n}\t{if o.diffs.isEmpty then "yes" else "no"}\t{o.sameLines}/{o.lines}\t\
      {o.nearLines}\t{o.sameBreaks}/{o.breaks}\t{(o.diffs[0]?.getD "").take 110}"
  IO.print (totalsRow "all" outs)
  IO.println (linesSentence (totals outs))

/-- The list parameters at every probe of `corpus/doc-probe/lists.tex` against LuaLaTeX's
(`fixtures/doc/probe/lists-<size>.txt`, `tools/list-params.sh`) for the three class sizes:
the differences, each as the probe's label, the parameter, ours and LuaLaTeX's. -/
def probeDiffs (resolve : FontResolver) : IO (Array String) := do
  let src ← IO.FS.readFile "corpus/doc-probe/lists.tex"
  let mut out := #[]
  for size in ["10pt", "11pt", "12pt"] do
    let path := s!"fixtures/doc/probe/lists-{size}.txt"
    if !(← System.FilePath.pathExists path) then
      out := out.push s!"{size}: no fixture"
      continue
    let theirs := (((← IO.FS.readFile path).splitOn "\n").filter (·.startsWith "PROBE ")).toArray
    let src' := src.replace "\\documentclass{article}" s!"\\documentclass[{size}]\{article}"
    match typesetDocument src' resolve { probes := true } (maxPasses := 1) with
    | .error e => out := out.push s!"{size}: error {e.message}"
    | .ok r =>
      if r.probes.size != theirs.size then
        out := out.push s!"{size}: {r.probes.size} probes, LuaLaTeX {theirs.size}"
      for (a, b) in r.probes.zip theirs do
        let fa := (a.splitOn " ").toArray
        let fb := (b.splitOn " ").toArray
        for (x, y) in fa.zip fb do
          if x != y then
            out := out.push s!"{size} {fa[1]?.getD ""}: {x}, LuaLaTeX {y}"
  return out

/-- A horizontal list in short form, for `--show-paragraphs`: characters as themselves, the
other nodes in brackets with their sizes. -/
partial def hShort (n : HNode) : String := match n with
  | .glyph c .. => c.toString
  | .kern w _ => s!"[k{w}]"
  | .glue g st => s!"[g{g.width}+{g.stretch}/{g.stretchOrder}-{g.shrink} s{st}]"
  | .penalty p => s!"[p{p}]"
  | .disc .. => "[-]"
  | .box w h d _ c => s!"[box {w} {h} {d} " ++ String.join (c.toList.map hShort) ++ "]"
  | .rule w h d => s!"[rule {w} {h} {d}]"
  | .math w h d _ _ => s!"[math {w} {h} {d}]"

/-- Every paragraph's horizontal list of a document as the line breaker received it
(`--show-paragraphs NAME`). -/
def showParagraphs (name : String) : IO Unit := do
  let some resolve ← FrontChecks.newComputerModern | IO.println "fonts missing"; return
  let src ← IO.FS.readFile s!"corpus/{setOf name}/{name}.tex"
  match typeset src resolve with
  | .error e => IO.println s!"error: {e.message}"
  | .ok d =>
    for h : k in [0:d.paragraphs.size] do
      IO.println s!"{k}: {String.join (d.paragraphs[k].toList.map hShort)}"

/-- Check the first display, the resumed paragraph and verse baselines against LuaTeX
shipout coordinates in scaled points. Include the two meanings of a bracket display. -/
private def paragraphChecks (resolve : FontResolver) (cfg : Text.Settings) :
    Array String := Id.run do
  let prose := " ".intercalate (List.replicate 12 "Some") ++ " a."
  let cases : Array (String × Bool × String × Array Int) := #[
    ("11pt", false, "\\[x=1\\] " ++ prose, #[10870456, 12482642, 45984660]),
    ("12pt", false, "\\begin{equation}x=1\\end{equation} Next.",
      #[10011934, 10011934, 11388190, 46187806]),
    ("11pt", true, "\\begin{gather*}x=1\\\\y=2\\end{gather*} Next.",
      #[10870456, 11958354, 13570540, 45984660]),
    ("10pt", false, "First.\\par \\[x=1\\] Next.", #[8865054, 10314055, 11755847, 46220574]),
    ("10pt", true, "First.\\par \\[x=1\\] Next.", #[8865054, 10437918, 11617566, 46220574]),
    ("10pt", false, "$$x=1$$ Next.", #[9651486, 10831134, 46220574]),
    ("10pt", false, "Text.\\par\\begin{verse}First\\\\Second\\end{verse}",
      #[8865054, 10306846, 11093278, 46220574])]
  let mut fails := #[]
  for (size, ams, body, expected) in cases do
    let pre := if ams then "\\usepackage{amsmath}" else ""
    let src := "\\documentclass[" ++ size ++ ",letterpaper]{article}" ++ pre ++
      "\\begin{document}" ++ body ++ "\\end{document}"
    match typesetDocument src resolve cfg with
    | .error e => fails := fails.push s!"{body}: {e.message}"
    | .ok r =>
      let ys := r.pages.flatMap fun p => p.lines.map (·.y)
      if ys != expected then fails := fails.push s!"{body}: {ys}, LuaTeX {expected}"
  return fails

/-- Runs every document; with `update` rewrites the baseline and the report. Returns the
failures (a baselined document that no longer agrees). -/
def run (update : Bool := false) (show? : Option String := none) : IO (Array String) := do
  let some resolve ← FrontChecks.newComputerModern
    | return #["documents: the New Computer Modern fonts are missing"]
  let names ← documents
  let hasBase ← System.FilePath.pathExists "parity/doc-baseline.tsv"
  if !hasBase && !update && show?.isNone then
    return #["documents: parity/doc-baseline.tsv is missing"]
  let baseText ← if hasBase then IO.FS.readFile "parity/doc-baseline.tsv" else pure ""
  let baseline := (baseText.splitOn "\n").filter (· ≠ "")
  let mut outs := #[]
  for n in names do
    if let some w := show? then if w != n then continue
    let o ← compare n resolve
    outs := outs.push o
    if show?.isSome then
      for d in o.diffs do IO.println s!"  {d}"
  let agree := outs.filter (·.diffs.isEmpty)
  let all := totals outs
  IO.println s!"  documents: {all.agree} of {all.docs} agree with LuaLaTeX; {linesSentence all}"
  let fresh := outs.filter (·.name.startsWith "fresh-")
  let reference := outs.filter (!·.name.startsWith "fresh-")
  if show?.isNone then
    IO.print (figureLines "reference" (totals reference))
    IO.print (figureLines "fresh" (totals fresh))
  IO.println s!"  formulas the TeX-rule layout refused (set by the KaTeX-compatible layout): \
    {fallbackSummary outs}"
  if show?.isNone then IO.println s!"  {← MathBoxChecks.run update}"
  -- the held-out set is skipped with LEANTEX_SKIP_HELDOUT (while the layer is being worked on)
  let skipHeld := (← IO.getEnv "LEANTEX_SKIP_HELDOUT").isSome
  let held ← if show?.isNone && !skipHeld then heldOut resolve else pure #[]
  if !held.isEmpty then
    let t := totals held
    IO.println s!"  held-out documents: {t.agree} of {t.docs} agree; \
      {linesSentence t}; formulas the TeX-rule layout refused: {fallbackSummary held}"
    IO.print (figureLines "heldout" t)
  let held2 ← if show?.isNone && !skipHeld then heldOut resolve "doc-heldout-2" else pure #[]
  if !held2.isEmpty then
    let t := totals held2
    IO.println s!"  second held-out set: {t.agree} of {t.docs} agree; \
      {linesSentence t}; formulas the TeX-rule layout refused: {fallbackSummary held2}"
    IO.print (figureLines "heldout2" t)
  if show?.isNone then
    let (fok, ferr) ← fuzz resolve 6
    IO.println s!"  mutated documents: {fok + ferr} ended ({fok} with pages, {ferr} with an error)"
  let mut fails := #[]
  -- a formula past the TeX-rule layout's work budget (16000 atoms) is set by the
  -- KaTeX-compatible layout as one box, which no line break enters, with a warning naming it
  let tfms ← MathBoxChecks.mathTfms
  if show?.isNone && tfms.contains "cmmi10" then
    let src := "\\documentclass{article}\\begin{document}$" ++
      "+".intercalate (List.replicate 16000 "a") ++ "$\\end{document}"
    match typesetDocument src resolve { mathTfms := tfms } with
    | .ok r =>
      let says := fun (w t : String) => (w.splitOn t).length > 1
      let warned := r.warnings.any fun w =>
        says w "1 formula set by the KaTeX-compatible layout" && says w "at character 39" &&
          says w "work budget"
      if r.mathFallbacks.size == 1 && warned && r.pages.size == 1 then
        IO.println "  a formula of 16000 atoms: one box by the KaTeX-compatible layout, warned"
      else
        fails := fails.push s!"a formula of 16000 atoms: {r.mathFallbacks.size} fallbacks, \
          {r.pages.size} pages, warnings {r.warnings}"
    | .error e => fails := fails.push s!"a formula of 16000 atoms: {e.message}"
    -- the offset of a refused formula is in the source, also after verbatim text
    let src := DocRules.article "A \\verb|a b_c| and\n\\begin{verbatim}\nx y {z}\n\\end{verbatim}\n\
      then $a\\cong b$."
    match typesetDocument src resolve { mathTfms := tfms } with
    | .ok r =>
      if r.mathFallbacks.map (·.1) != #[DocRules.offsetOf src "$a"] then
        fails := fails.push s!"the offset of a refused formula after verbatim text: \
          {r.mathFallbacks.map (·.1)}"
    | .error e => fails := fails.push s!"a refused formula after verbatim text: {e.message}"
  -- the example article's pages, byte for byte (`examples/article/`)
  if show?.isNone then
    let (fonts, missing) ← LeAnTeX.Backend.Fonts.load "fonts/newcomputermodern"
    if missing.isEmpty then
      fails := fails ++ (← DocRules.run fonts)
      let src ← IO.FS.readFile "examples/article/article.tex"
      let png ← IO.FS.readBinFile "examples/article/images/square.png"
      let cfg : Text.Settings :=
        { images := fun p => if p == "images/square.png" then some png else none }
      match typesetDocument src fonts.resolver cfg with
      | .ok r =>
        let pages := LeAnTeX.Backend.svgPages fonts.set r "article"
        for h : k in [0:pages.size] do
          let f := s!"examples/article/page-{k + 1}.svg"
          if update then IO.FS.writeFile f pages[k]
          else if (← IO.FS.readFile f) != pages[k] then
            fails := fails.push s!"example {f} differs from what the back end writes"
      | .error e => fails := fails.push s!"example article: {e.message}"
  -- without the metric files formulas are set by the KaTeX-compatible layout, so a baselined
  -- document with formulas is reported as skipped instead of failing
  let haveTfms := (← MathBoxChecks.mathTfms).contains "cmmi10"
  let mut skipped := 0
  for b in baseline do
    match outs.find? (·.name == b) with
    | some o => if !o.diffs.isEmpty then
        if !haveTfms && hasFormulas (← IO.FS.readFile s!"corpus/{setOf b}/{b}.tex") then
          skipped := skipped + 1
        else
          fails := fails.push s!"document {b} no longer agrees: {o.diffs[0]?.getD ""}"
    | none => if show?.isNone then fails := fails.push s!"document {b}: no fixture"
  if skipped > 0 then
    IO.println s!"  documents with formulas: {skipped} not compared with the baseline (no \
      Computer Modern metric files; set LEANTEX_TFM_DIRS)"
  if show?.isNone && !skipHeld && haveTfms then
    if (readBoxes #["MATH 1 2 3 4 5"]).isSome ||
        (readBoxes #["MATH 0 0 1 1 0|x", "MATH 1 0 1 1 0|x"]).isSome ||
        (readBoxes #["MATH 0 0 1 1 0|x", "MATH 0 0 1 1 0|x"]).isNone then
      fails := fails.push "display glyph metadata must be well formed and unambiguous"
    fails := fails ++ paragraphChecks resolve { mathTfms := tfms }
    fails := fails ++ (← sourceChecks resolve)
    let (cs, breaks) := ligatureRun "X--Y–Z---W—".toList.toArray
    unless String.ofList cs.toList == "X–Y–Z—W—" && breaks.size == 2 &&
        breaks.contains 1 && breaks.contains 5 do
      fails := fails.push "distinguish explicit hyphen breaks from literal dashes"
    let colons := "\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++
      "$f\\colon X \\colon Y\\mkern6mu Z$\\end{document}"
    match typeset colons resolve { mathTfms := ← MathBoxChecks.mathTfms } with
    | .error e => fails := fails.push e.message
    | .ok d =>
      let yields := d.paragraphs.flatten.filterMap fun n => match n with
        | .glue g .. => if g.width == 218448 then some g.stretch else none
        | _ => none
      unless yields == #[36408, 36408] do
        fails := fails.push "amsmath colon skips stretch by one mu, explicit kern stays rigid"
    -- Require every agreeing article and pin the three remaining line discrepancies.
    if held.size != 20 || held2.size != 10 then
      fails := fails.push "expected twenty and ten held-out articles"
    for n in ["held-01", "held-02", "held-03", "held-04", "held-05", "held-06", "held-07",
        "held-08", "held-09", "held-10", "held-11", "held-12", "held-13", "held-14",
        "held-15", "held-16", "held-17", "held-18", "held-19", "held-20", "blind-01",
        "blind-02", "blind-03", "blind-04", "blind-05", "blind-06", "blind-07", "blind-08",
        "blind-09", "blind-10"] do
      match (held ++ held2).find? (·.name == n) with
      | none => fails := fails.push s!"missing regression document {n}"
      | some o =>
        let fallbackOffsets := match n with
          | "held-13" => #[983]
          | "held-20" => #[624]
          | "blind-06" => #[1780]
          | _ => #[]
        if o.fallbacks.map (·.1) != fallbackOffsets then
          fails := fails.push s!"{n}: unexpected formula fallbacks {o.fallbacks}"
        let known := match n with
          | "held-13" =>
            #["page 1 line 3: (7750942, 15541533) 'January 1, 2000'",
              "page 1 line 15: (18261530, 33678341) '$ \\sqrt [3]{2}\\notin "]
          | "held-14" => #["page 1 line 5: (6767902, 13838948) 'Biânchi, Hurwitz, and ˘S"]
          | _ => #[]
        for d in o.diffs do
          unless known.any (d.startsWith ·) do fails := fails.push s!"{n}: {d}"
  if update then
    IO.FS.writeFile "parity/doc-baseline.tsv"
      (String.join (agree.toList.map (·.name ++ "\n")))
    let mut md := "# Documents against LuaLaTeX\n\nWritten by `lake exe leantex-test \
      --update-doc` (`LeAnTeXTest/DocChecks.lean`). A document agrees when its pages, every \
      line's position (to the sp) and text, its labels, its table of contents and its \
      counter steps are LuaLaTeX's, with these exemptions, counted in the table: a line with a \
      formula is compared by position only (our text of it is its source, LuaLaTeX's the \
      glyphs of the math fonts); a private-use character of either text is replaced by what \
      the fonts' own ligature and small-capital tables say it stands for, and one they do not \
      know matches one character (counted in the driver's line); the bibliography's keys are \
      not compared (the recorder reads `\\newlabel` only); the counter steps are compared for \
      the sectioning, equation, float, footnote and list counters; the contents (levels 1 to \
      3: number, title, page) only in documents that print them. Each held-out page break \
      is checked separately by a source probe in `parity/doc-breaks.txt`. The table also \
      reports a weaker measure of page breaks, \
      matched by line text in input order (lines with the same text by the longest common \
      subsequence; between two such lines, our lines with a formula with LuaLaTeX's other \
      lines, in order, when there are as many of each). A break is confirmed by text when the \
      first lines of the next pages are matched by a text that occurs once on the two pages \
      beside the break in each output; matched by count when they are paired by number only; \
      undetermined when the match rests on a repeated text. The place of the line on the page \
      is not compared in this measure. All four sets are used in regression tests. The \
      fresh and both held-out sets were written without reading this library. See \
      `docs/documents.md` for the measurement limits and the outstanding differences.\n\n" ++
      totalsHeader "Set"
    md := md ++ totalsRow "reference documents (tuned on)" reference ++
      totalsRow "fresh documents (written blind)" fresh ++
      totalsRow "first held-out set (written blind)" held ++
      (if held2.isEmpty then "" else
        totalsRow "second held-out set (written blind)" held2)
    let refusedAll := fallbackSummary (outs ++ held ++ held2)
    md := md ++ s!"\nFormulas the TeX-rule layout refused although the metric files were \
      there, set by the KaTeX-compatible layout instead: {refusedAll}.\n"
    md := md ++ "\n" ++ totalsHeader "Feature"
    let feats := (outs.map (feature ·.name)).toList.eraseDups
    for f in feats do
      md := md ++ totalsRow f (outs.filter (feature ·.name == f))
    md := md ++ "\n## Per document\n\n| Document | Agrees | Lines same | First difference |\n\
      |---|---|---|---|\n"
    for o in outs ++ held ++ held2 do
      let first := reportCell (o.diffs[0]?.getD "")
      md := md ++ s!"| {o.name} | {if o.diffs.isEmpty then "yes" else "no"} | \
        {o.sameLines} / {o.lines} | {first} |\n"
    IO.FS.writeFile "parity/DOC.md" md
  fails := fails ++ (← textChecks) ++ breakChecks ++ (← quotationChecks)
  fails := fails ++ (← realBreakChecks)
  -- the report holds no control characters (they are escaped where it is written)
  if reportCell "a\u0000b\u0015|c" != "a\\u{0}b\\u{15}\\|c" then
    fails := fails.push "report: a control character is not escaped in a table cell"
  if ← System.FilePath.pathExists "parity/DOC.md" then
    if hasControl (← IO.FS.readFile "parity/DOC.md") then
      fails := fails.push "parity/DOC.md has a control character"
  return fails

end DocChecks
