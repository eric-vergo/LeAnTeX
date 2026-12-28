/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX
import LeAnTeXTest.MathBoxChecks

/-!
# What formulas look like

The checks of this file look at the glyphs that a back end draws for a formula, not at its boxes.

* `tableChecks` goes through every character that a command, a character of the source, an accent or
  a stretched delimiter can give in the TeX-rule layout. The math font must have a glyph for it, in
  the piece and the variant form that the table names. The glyph must show the symbol of the
  command, and it must not be drawn much larger or smaller than it is. A character without a glyph
  must be on a list (`undrawable`), and its command must give a warning that names it.
* `fenceFault`, `radicalFault` and `arrowFault` look at characters that are built from pieces: tall
  radicals, delimiters and arrows. The ink of a piece must reach the ink of the next one.
* `accentFault` looks at the ink of accents, which must be over the ink of what they accent.
* `symbolChecks` and `dotsChecks` look at single symbols and at the dots at the end of a formula.

The checks of pieces and accents look at both layouts.
-/

namespace GlyphChecks

open LeAnTeX LeAnTeX.Backend

/-- A rectangle of ink, `y` up. -/
structure Ink where
  /-- The left edge. -/
  l : Int
  /-- The bottom edge. -/
  b : Int
  /-- The right edge. -/
  r : Int
  /-- The top edge. -/
  t : Int
  deriving Inhabited, Repr, BEq

/-- The smallest rectangle around two. -/
def Ink.union (a b : Ink) : Ink := ⟨min a.l b.l, min a.b b.b, max a.r b.r, max a.t b.t⟩

/-- The union of rectangles, if there are any. -/
def unionAll (a : Array Ink) : Option Ink := a[0]?.map fun i => a.foldl Ink.union i

/-- The ink of the glyphs that a face draws for a character at size 1, in 1/65536 of a unit of 1000
to the em, with the scales of each. -/
def glyphInk (fs : FontSet) (face : Face) (c : Char) : Option (Array (Ink × Nat × Nat)) :=
  (fs.drawn face c).mapM fun (r, pl) => do
    let f ← fs.fonts[r.font]?
    let b ← (f.bounds r.glyph).toOption.join
    let x := fun (v : Int) => v * pl.xScale / 1000000 + pl.dx
    let y := fun (v : Int) => v * pl.yScale / 1000000 + pl.dy
    return (⟨x b.xMin, y b.yMin, x b.xMax, y b.yMax⟩, pl.xScale, pl.yScale)

/-- The ink of an item: of the glyphs of a character, or the rectangle of a rule or a path. The unit
is that of the item. -/
def itemInk (fs : FontSet) (it : Item) : Option Ink :=
  match it with
  | .glyph face c x y size .. => do
    let is ← glyphInk fs face c
    let u ← unionAll (is.map (·.1))
    let em := fun (v : Int) => v * size.raw / 65536000
    return ⟨em u.l + x.raw, em u.b - y.raw, em u.r + x.raw, em u.t - y.raw⟩
  | .rule x y w h _ _ | .path _ _ _ x y w h _ _ _ =>
    some ⟨x.raw, -y.raw - h.raw, x.raw + w.raw, -y.raw⟩
  | _ => none

/-! ## The whole table -/

/-- The families of the metric fonts. -/
def familyNames : List (Nat × String) :=
  [(1, "cmmi"), (2, "cmsy"), (3, "cmex"), (4, "msam"), (5, "msbm"), (6, "cmr")]

/-- The characters of metric fonts that the front end can ask for: what gives the character, the
family and the slot. -/
def asked : Array (String × String × Nat) := Id.run do
  let mut out := #[]
  let named := fun (what : String) (f s : Nat) (out : Array (String × String × Nat)) =>
    match familyNames.lookup f with
    | some n => out.push (what, n, s)
    | none => out
  for (n, _, f, s) in TeXMath.Data.mathChars do out := named n f s out
  for (c, _, f, s) in TeXMath.Data.mathCodes do out := named c.toString f s out
  for (n, _, f, s, f', s') in TeXMath.Data.delimiters do out := named n f' s' (named n f s out)
  for (c, f, s, f', s') in TeXMath.Data.delCodes do
    if (f, s, f', s') != (0, 0, 0, 0) then
      out := named c.toString f' s' (named c.toString f s out)
  for (n, f, s) in TeXMath.Data.accents do out := named n f s out
  for (n, (_, f, s)) in TeXMath.extraChars.toList do out := named n f s out
  for (n, (f, s, _)) in TeXMath.bigOps.toList do out := named n f s out
  for (n, f, s) in [("\\sqrt", 2, 0x70), ("\\sqrt", 3, 0x70), ("\\widehat", 3, 0x62),
      ("\\widetilde", 3, 0x65), ("\\widehat", 5, 0x5B), ("\\widetilde", 5, 0x5D)] do
    out := named n f s out
  return out

/-- `asked`, with the larger characters that follow each one in its font and the pieces of its
extensible recipe. -/
def reachable (m : TeXMath.MathFontSet) : Array (String × String × Nat) := Id.run do
  let mut seen : Std.HashSet (String × Nat) := {}
  let mut out := #[]
  for (what, fam, slot) in asked do
    let mut todo := #[slot]
    for _ in [0:300] do
      let some s := todo.back? | break
      todo := todo.pop
      if seen.contains (fam, s) then continue
      seen := seen.insert (fam, s)
      out := out.push (what, fam, s)
      if let some f := m.tfms[fam ++ "10"]? then
        if let some e := f.entry? s then
          match e.tag with
          | .list nx => todo := todo.push nx
          | .ext i =>
            if let some r := f.recipes[i]? then
              todo := todo ++ #[r.top, r.mid, r.bot, r.rep].filter (· != 0)
          | _ => pure ()
  return out

/-- The characters that a command can ask for and that the math font does not have. Each is a tip of
a horizontal brace, which `\lmoustache` and `\rmoustache` give in their smallest size. -/
def undrawable : List (String × Nat) := [("cmex", 0x7A), ("cmex", 0x7B)]

/-- The characters whose glyph is drawn at less than half or more than twice its size in one
direction, because New Computer Modern has no form of the size of the AMS fonts: the short bars and
their negations, the dots of `\because` and `\therefore`, and the wide `\digamma`. The bar piece of
the braces has any height, because it is repeated. -/
def rescaled : List (String × Nat) :=
  [("msbm", 0x2E), ("msbm", 0x2F), ("msbm", 0x70), ("msbm", 0x71), ("msbm", 0x7A), ("msam", 0x29),
   ("msam", 0x2A), ("cmex", 0x3E)]

/-- The commands whose glyph has another code point than the character in KaTeX's symbol table, with
the code point of the glyph. The symbol is the same in each case: Unicode has it in two sizes or two
places, or (`\npreceq`, `\nsucceq`) only the font has it. Not on the list are the letters that KaTeX
draws with its italic font. -/
def sameSymbol : List (String × Nat) :=
  [("\\backepsilon", 0x3F6), ("\\bigcirc", 0x25CB), ("\\blacktriangle", 0x25B4),
   ("\\blacktriangledown", 0x25BE), ("\\centerdot", 0x2B1D), ("\\diagdown", 0x27CD),
   ("\\diagup", 0x27CB), ("\\mid", 0x7C), ("\\ncong", 0x2247), ("\\npreceq", 0xE1FD),
   ("\\nsucceq", 0xE1FE), ("\\parallel", 0x2016), ("\\partial", 0x1D715),
   ("\\triangledown", 0x25BF), ("\\vartriangle", 0x25B5)]

/-- `true` for a letter or a digit, which is drawn at its natural size and has no ink box. -/
def isLetter (c : Char) : Bool :=
  let n := c.toNat
  c.isAlphanum || 0x1D400 ≤ n && n ≤ 0x1D7FF || 0x391 ≤ n && n ≤ 0x3F5 || 0x2102 ≤ n && n ≤ 0x2138

/-- Checks one slot in every metric file of its family. The result is what is wrong. -/
def slotFault (fs : FontSet) (fam : String) (slot : Nat) : Option String := Id.run do
  let files := (TeXMath.Data.inkTables.map (·.1)).filter (TeXMath.Data.fontFamily · == fam)
  for file in files do
    let some c := TeXMath.Data.unicodeOf file slot | return some "no glyph in the table"
    let fit := TeXMath.Data.fitOf file slot
    let face : Face := { font := some TeXMath.mathDrawFont, family := TeXMath.mathDrawFont, fit }
    let some r := fs.resolve face c | return some s!"the math font has no {c}"
    if r.glyph == 0 then return some s!"the math font has no {c}"
    if fit.isNone && !isLetter c then return some s!"no ink box in {file}"
    if fit.any fun f => f.part.isSome || !f.feature.isEmpty then
      if (fs.resolve { face with fit := none } c).any (·.glyph == r.glyph) then
        return some s!"no piece or form of {c}"
    let some inks := glyphInk fs face c | return some s!"{c} has no outline"
    if inks.isEmpty then return some s!"{c} is not drawn"
    for (_, sx, sy) in inks do
      if rescaled.contains (fam, slot) then continue
      if sx < 500000 || sx > 2000000 || sy < 500000 || sy > 2000000 then
        return some s!"{c} in {file} is drawn at {sx / 10000}% by {sy / 10000}% of its size"
  return none

/-- The characters of KaTeX's fonts whose glyph is drawn at less than half or more than twice its
size in one direction, as the face and the code point: the short bars and their negations, the long
diagonals, the bold macron, the small moustaches, and the bar piece of the braces, which is
repeated. -/
def katexRescaled : List (String × Nat) :=
  [("AMS-Regular", 0x2223), ("AMS-Regular", 0x2225), ("AMS-Regular", 0xE006),
   ("AMS-Regular", 0xE007), ("AMS-Regular", 0x2571), ("AMS-Regular", 0x2572),
   ("Main-Bold", 0x2C9), ("Main-Regular", 0x23B0), ("Main-Regular", 0x23B1),
   ("Size4-Regular", 0x23AA)]

/-- The characters of KaTeX's fonts that KaTeX's layout never asks for: its wide accents are paths,
its brace pieces are paths, and its symbol table has other code points for the two arrows,
`\digamma` and `\varkappa` (the Greek letters, which have the same ink boxes). -/
def katexUnused : List (String × Nat) :=
  [("AMS-Regular", 0x2190), ("AMS-Regular", 0x2192), ("AMS-Regular", 0xE008),
   ("AMS-Regular", 0xE009)] ++
  ["AMS-Regular", "Size2-Regular", "Size3-Regular", "Size4-Regular"].flatMap (fun f =>
    [(f, 0x2C6), (f, 0x2DC)]) ++
  [0xE150, 0xE151, 0xE152, 0xE153, 0xE154].map (("Size4-Regular", ·))

/-- The characters of KaTeX's fonts that no glyph shows, or that a glyph shows only when it is drawn
much larger or smaller than it is. A letter has no ink box and is not examined. -/
def katexFaults (fs : FontSet) : Array String := Id.run do
  let mut out := #[]
  for ((name, c), _) in katexInk.toArray.qsort fun a b =>
      a.1.1 < b.1.1 || a.1.1 == b.1.1 && a.1.2 < b.1.2 do
    let family := (name.splitOn "-").headD ""
    let style := ((name.splitOn "-")[1]?).getD ""
    let face : Face :=
      { family, bold := style.startsWith "Bold", italic := style.endsWith "Italic" }
    if katexUnused.contains (name, c.toNat) then
      -- the symbol table must not have it
      if name == "AMS-Regular" && Data.mathSymbolList.any fun (_, i) =>
          i.font == .ams && i.replace == some c.toString then
        out := out.push s!"{c} of {name} is in the symbol table and on the list of unused \
          characters"
      continue
    if face.katexName != name || c.toNat ≤ 0x20 || c.toNat == 0xA0 then continue
    match glyphInk fs face c with
    | none | some #[] => out := out.push s!"U+{String.ofList (Nat.toDigits 16 c.toNat)} {c} of \
        {name} is not drawn"
    | some inks =>
      if katexRescaled.contains (name, c.toNat) then continue
      for (_, sx, sy) in inks do
        if sx < 500000 || sx > 2000000 || sy < 500000 || sy > 2000000 then
          out := out.push s!"U+{String.ofList (Nat.toDigits 16 c.toNat)} {c} of {name} is drawn at \
            {sx / 10000}% by {sy / 10000}% of its size"
  return out

/-- The characters of metric fonts in a list, as the metric file and the slot. -/
partial def charsIn (fams : TeXMath.Families) (l : Array TeXMath.Node) : Array (String × Nat) :=
  l.flatMap fun
    | .char f c .. => #[((fams.fonts[f]?.map (·.name)).getD "", c)]
    | .box _ _ _ _ _ _ l => charsIn fams l
    | _ => #[]

/-- The commands of LaTeX's math codes that the TeX-rule layout does not set as their character. A
command that is refused is not one of them if the message names it. -/
def commandFaults (m : TeXMath.MathFontSet) (fams : TeXMath.Families) : Array String :=
  TeXMath.Data.mathChars.filterMap fun (n, _, f, s) => do
    let fam ← familyNames.lookup f
    match MathBoxChecks.texLayout m fams 10 n false with
    | .error e => if (e.splitOn n).length > 1 then none else some s!"{n} is refused: {e}"
    | .ok l =>
      if charsIn fams l == #[(fam ++ "10", s)] then none
      else some s!"{n} gives {charsIn fams l}, not character {s} of {fam}"

/-- The checks of the whole table. `formulas` is the text of the recorded corpus. -/
def tableChecks (fs : FontSet) (m : TeXMath.MathFontSet) (formulas : String) :
    Array String := Id.run do
  let mut out := #[]
  for (what, fam, slot) in reachable m do
    match slotFault fs fam slot with
    | some why =>
      if !undrawable.contains (fam, slot) then
        out := out.push s!"{what} (character {slot} of {fam}): {why}"
    | none =>
      if undrawable.contains (fam, slot) then
        out := out.push s!"{what} (character {slot} of {fam}) has a glyph and is on the list of \
          characters without one"
  -- the same symbol as KaTeX's table gives
  for (n, _, f, s) in TeXMath.Data.mathChars do
    let some fam := familyNames.lookup f | continue
    let some info := Tables.mathSymbols[n]? | continue
    let some k := info.replace | continue
    let some u := TeXMath.Data.unicodeOf (fam ++ "10") s | continue
    let some k := k.toList.head? | continue
    if u != k && mathAlphanumeric "Math-Italic" k != some u &&
        sameSymbol.lookup n != some u.toNat then
      out := out.push s!"{n} is drawn as {u}, KaTeX's symbol is {k}"
  -- an operator with a recorded math code has it, and each one is in a formula that TeX set
  for (n, (f, s, _)) in TeXMath.bigOps.toList do
    match TeXMath.mathCharMap[n]? with
    | some (_, f', s') => if (f, s) != (f', s') then
        out := out.push s!"{n} is character {s} of family {f}, LaTeX's is {s'} of {f'}"
    | none => if (formulas.splitOn n).length == 1 then
        out := out.push s!"{n} is in no recorded formula"
  return out

/-! ## Pieces and accents -/

/-- A formula as it is drawn: the ink of its characters and rules, in 1/65536 em of its size (`y`
up), with the character of each (`none` for a rule). The rest is the height and depth of its box. -/
structure Drawing where
  /-- The ink, in the order of the drawing. -/
  inks : Array (Option Char × Ink)
  /-- The height of the box. -/
  height : Int
  /-- The depth of the box. -/
  depth : Int
  deriving Inhabited

/-- A layout of formulas, for the checks. -/
abbrev Draw := String → Except String Drawing

/-- The drawing of a display list. An item without ink is an error. -/
def drawingOf (fs : FontSet) (items : Array Item) (h d : Em) : Except String Drawing := do
  let em := fun (v : Int) => v * 65536 / (Em.unit : Int)
  let mut inks := #[]
  for it in items do
    let c := match it with | .glyph _ c .. => some c | _ => none
    if c == some ' ' || c == some (Char.ofNat 0xA0) then continue
    match itemInk fs it with
    | some i => inks := inks.push (c, ⟨em i.l, em i.b, em i.r, em i.t⟩)
    | none => throw s!"{(c.map Char.toString).getD "an item"} has no ink"
  return { inks, height := em h.raw, depth := em d.raw }

/-- The TeX-rule layout in displayed style at ten points. -/
def texDraw (fs : FontSet) (m : TeXMath.MathFontSet) (fams : TeXMath.Families) : Draw :=
    fun src => do
  let l ← MathBoxChecks.texLayout m fams 10 src true
  let b := TeXMath.hpack l
  drawingOf fs (TeXMath.displayListOf fams l 655360).items (TeXMath.emOf 655360 b.height)
    (TeXMath.emOf 655360 b.depth)

/-- The KaTeX-compatible layout. -/
def katexDraw (fs : FontSet) : Draw := fun src => do
  let .ok b := (LeAnTeX.layout src { displayMode := true }).result | throw "not laid out"
  drawingOf fs (DisplayList.ofBox b { fallbackAdvance := fs.fallbackAdvance }).items b.height
    b.depth

/-- The largest gap between the intervals `a`, or 0 if they overlap or touch. -/
def largestGap (a : Array (Int × Int)) : Int := Id.run do
  let s := a.qsort fun x y => x.1 < y.1
  let some first := s[0]? | return 0
  let mut top := first.2
  let mut gap := 0
  for (lo, hi) in s do
    gap := max gap (lo - top)
    top := max top hi
  return gap

/-- One thousandth of an em. -/
def milli (n : Int) : Int := n * 65536 / 1000

/-- A matrix of one column with `n` rows. -/
def column (n : Nat) : String :=
  "\\begin{matrix}" ++ "\\\\".intercalate (List.replicate n "1") ++ "\\end{matrix}"

/-- Every delimiter that `\left` takes, with the number of its glyphs that are side by side (1). -/
def fences : List String :=
  ["(", ")", "[", "]", "\\{", "\\}", "\\lfloor", "\\rfloor", "\\lceil", "\\rceil", "|", "\\|",
   "\\lvert", "\\rVert", "\\lgroup", "\\rgroup", "\\lmoustache", "\\rmoustache", "\\uparrow",
   "\\downarrow", "\\updownarrow", "\\Uparrow", "\\Downarrow", "\\Updownarrow", "\\langle",
   "\\rangle", "/", "\\backslash"]

/-- What is wrong with a delimiter on both sides of a column of `n` rows. The ink of each side must
be without gaps, as high as the ink of the column (the largest angle and slash are shorter), and
inside the box of the formula. -/
def fenceFault (draw : Draw) (d : String) (n : Nat) : Option String := do
  let src := s!"\\left{d}{column n}\\right{d}"
  let g ← match draw src with
    | .ok g => some g
    | .error e => return s!"{src}: {e}"
  let some first := g.inks.findIdx? (·.1 == some '1') | return s!"{src}: no digit"
  let some letters := unionAll ((g.inks.filter (·.1 == some '1')).map (·.2)) | none
  let last := (g.inks.size - 1) - (g.inks.reverse.findIdx? (·.1 == some '1')).getD 0
  for (side, a) in [("left", g.inks.extract 0 first),
      ("right", g.inks.extract (last + 1) g.inks.size)] do
    let inks := a.map (·.2)
    let some u := unionAll inks | return s!"{src}: nothing on the {side}"
    let gap := largestGap (inks.map fun i => (i.b, i.t))
    if gap > milli 2 then return s!"{src}: a gap of {gap * 1000 / 65536}/1000 em on the {side}"
    if !["\\langle", "\\rangle", "/", "\\backslash"].contains d &&
        (u.t < letters.t - milli 60 || u.b > letters.b + milli 60) then
      return s!"{src}: the {side} is shorter than the column"
    if u.t > g.height + milli 60 || u.b < -g.depth - milli 60 then
      return s!"{src}: the {side} is outside the box"
    if !["/", "\\backslash"].contains d && u.r - u.l > milli 1000 then
      return s!"{src}: the {side} is wider than an em"
  none

/-- What is wrong with a radical over a column of `n` rows in the TeX-rule layout. The ink of the
sign must be without gaps, and its top must meet the rule. The sign has the shape of a thin stem: a
piece of it that is higher than wide is at most a sixth of an em wide in the part above the hook. -/
def radicalFault (draw : Draw) (n : Nat) : Option String := do
  let src := s!"\\sqrt\{{column n}}"
  let g ← match draw src with
    | .ok g => some g
    | .error e => return s!"{src}: {e}"
  let some (_, rule) := g.inks.find? (·.1.isNone) | return s!"{src}: no rule"
  let sign := (g.inks.filter fun (c, _) => c.any (· != '1')).map (·.2)
  let some u := unionAll sign | return s!"{src}: no sign"
  let gap := largestGap (sign.map fun i => (i.b, i.t))
  if gap > milli 2 then return s!"{src}: a gap of {gap * 1000 / 65536}/1000 em in the sign"
  if (u.t - rule.t).natAbs > milli 5 then return s!"{src}: the sign ends beside the top of the rule"
  if u.r < rule.l - milli 2 then return s!"{src}: the rule starts after the sign"
  if u.b < -g.depth - milli 30 || u.t > g.height + milli 5 then return s!"{src}: outside the box"
  let some letters := unionAll ((g.inks.filter (·.1 == some '1')).map (·.2)) | none
  if u.r > letters.l then return s!"{src}: the sign is over the column"
  -- the pieces above the lowest one are the stem
  if sign.size > 1 then
    let lowest := (sign.map (·.b)).foldl min u.t
    for i in sign do
      if i.b != lowest && i.r - i.l > milli 420 then return s!"{src}: a block in the sign"
  none

/-- The horizontal arrows that are built from pieces, or drawn as one. -/
def arrows : List String :=
  ["\\longrightarrow", "\\longleftarrow", "\\Longrightarrow", "\\Longleftarrow",
   "\\longleftrightarrow", "\\Longleftrightarrow", "\\mapsto", "\\longmapsto", "\\hookrightarrow",
   "\\hookleftarrow", "\\iff", "\\implies", "\\impliedby", "\\rightarrow", "\\leftrightarrow"]

/-- What is wrong with an arrow. Its ink must be without gaps, at least 0.8 em wide and not far
outside its box (the head of TeX's `\rightarrow` is 0.15 em higher than the box). -/
def arrowFault (draw : Draw) (a : String) : Option String := do
  let g ← match draw a with
    | .ok g => some g
    | .error e => return s!"{a}: {e}"
  let inks := g.inks.map (·.2)
  let some u := unionAll inks | return s!"{a}: nothing is drawn"
  let gap := largestGap (inks.map fun i => (i.l, i.r))
  if gap > milli 2 then return s!"{a}: a gap of {gap * 1000 / 65536}/1000 em"
  if u.r - u.l < milli 800 then return s!"{a}: only {(u.r - u.l) * 1000 / 65536}/1000 em wide"
  if u.t > g.height + milli 160 || u.b < -g.depth - milli 160 then return s!"{a}: outside the box"
  none

/-- What is wrong with an accent over a letter. The ink of the accent must be above the ink of the
letter, at most a fifth of an em away from it, and its centre must be over the letter. The top of
the ink must not be above the box. -/
def accentFault (draw : Draw) (accent nucleus : String) : Option String := do
  let src := s!"{accent}\{{nucleus}}"
  let g ← match draw src with
    | .ok g => some g
    | .error e => return s!"{src}: {e}"
  let some alone := (draw nucleus).toOption | return s!"{nucleus}: not drawn"
  if g.inks.size != alone.inks.size + 1 then
    return s!"{src}: {g.inks.size} marks, and {nucleus} has {alone.inks.size}"
  let chars := alone.inks.map (·.1)
  let some k := (List.range g.inks.size).find? fun k => g.inks.map (·.1) ==
      chars.extract 0 k ++ #[(g.inks[k]?.getD default).1] ++ chars.extract k chars.size
    | return s!"{src}: other letters"
  let a := (g.inks[k]?.getD default).2
  let others := g.inks.extract 0 k ++ g.inks.extract (k + 1) g.inks.size
  let some n := unionAll (others.map (·.2)) | none
  -- KaTeX draws the wide accents and `\vec` as a path, which has space around its ink
  if (g.inks[k]?.getD default).1.isNone then none
  if a.b < n.t - milli 45 then return s!"{src}: the accent is in the letter"
  if a.b > n.t + milli 260 then return s!"{src}: the accent is far above the letter"
  let c := (a.l + a.r) / 2
  if c < n.l || c > n.r + milli 130 then return s!"{src}: the accent is beside the letter"
  if a.t > g.height + milli 40 then return s!"{src}: the accent is outside the box"
  none

/-- The accents. -/
def accentNames : List String :=
  (TeXMath.Data.accents.map (·.1)).toList ++ ["\\widehat", "\\widetilde"]

/-- The checks of pieces and accents that hold in both layouts. -/
def shapeChecks (draw : Draw) : Array String :=
  let fence := fences.flatMap fun d => (List.range 9).filterMap fun n => fenceFault draw d (n + 1)
  let accent := accentNames.flatMap fun a => ["x", "A", "f", "xy"].filterMap (accentFault draw a)
  (fence ++ arrows.filterMap (arrowFault draw) ++ accent).toArray

/-! ## Single symbols and documents -/

/-- The glyphs of a formula in the TeX-rule layout, as the character, the font and the glyph of
each, or the error. -/
def texGlyphs (fs : FontSet) (m : TeXMath.MathFontSet) (fams : TeXMath.Families) (src : String) :
    Except String (Array (Char × String × Nat)) := do
  let l ← MathBoxChecks.texLayout m fams 10 src true
  return (TeXMath.displayListOf fams l 655360).items.flatMap fun
    | .glyph face c .. => (fs.drawn face c).map fun (r, _) => (c, r.font, r.glyph)
    | _ => #[]

/-- The glyphs of a formula in the KaTeX-compatible layout, as `texGlyphs` gives them. A formula
with an error has none. -/
def katexGlyphs (fs : FontSet) (src : String) : Array (Char × String × Nat) :=
  match (LeAnTeX.layout src {}).result with
  | .ok b => (DisplayList.ofBox b).items.flatMap fun
      | .glyph face c .. => (fs.drawn face c).map fun (r, _) => (c, r.font, r.glyph)
      | _ => #[]
  | .error _ => #[]

/-- The named checks of single symbols. -/
def symbolChecks (fs : FontSet) (m : TeXMath.MathFontSet) (fams : TeXMath.Families) :
    Array (String × Bool) :=
  let tex := texDraw fs m fams
  let katex := katexDraw fs
  let glyphs := fun s => (texGlyphs fs m fams s).toOption.getD #[]
  let width := fun (draw : Draw) (s : String) (skip : String) => ((draw s).toOption.bind fun g =>
    unionAll ((g.inks.filter fun (c, _) => !c.any (skip.toList.contains ·)).map (·.2))).map
      fun u => u.r - u.l
  let refused := fun (s part : String) => match MathBoxChecks.texLayout m fams 10 s true with
    | .error e => (e.splitOn part).length > 1
    | .ok _ => false
  let capitals := ["\\Gamma", "\\Delta", "\\Theta", "\\Lambda", "\\Xi", "\\Pi", "\\Sigma",
    "\\Upsilon", "\\Phi", "\\Psi", "\\Omega"]
  #[("a symbol that the math font does not have gives a warning that names its command",
      refused "\\lmoustache" "\\lmoustache" && refused "a\\rmoustache" "\\rmoustache"),
    ("the empty set is not the round one",
      glyphs "\\emptyset" != glyphs "\\varnothing" && !(glyphs "\\emptyset").isEmpty),
    ("Greek capitals are drawn in every alphabet",
      ["", "\\mathrm", "\\mathbf", "\\mathit", "\\mathsf", "\\mathtt", "\\mathnormal"].all fun a =>
        capitals.all fun c => (glyphs s!"{a}\{{c}}").any (·.2.2 != 0)),
    ("the slanted Greek capitals are not the upright ones", capitals.all fun c =>
      glyphs c != glyphs ("\\var" ++ (c.drop 1).toString) && !(glyphs c).isEmpty),
    ("a hat is narrower than a wide hat over two letters", [tex, katex].all fun d =>
      match width d "\\hat{x}" "x𝑥", width d "\\widehat{xy}" "xy𝑥𝑦" with
      | some a, some b => a < b
      | _, _ => false),
    ("three dots are as wide as their character", ["\\ldots", "\\cdots"].all fun s =>
      [tex, katex].all fun d => (width d s "").any fun w => milli 900 ≤ w && w ≤ milli 1200),
    ("the KaTeX-compatible layout draws Greek capitals in the letters of \\mathsf and \\mathtt",
      ["\\mathsf", "\\mathtt"].all fun a => capitals.all fun c =>
        match (katexGlyphs fs s!"{a}\{{c}}")[0]?, (katexGlyphs fs c)[0]? with
        | some (_, f, _), some (_, g, _) =>
          f != g && f == (if a == "\\mathsf" then fs.sans else fs.mono)
        | _, _ => false),
    ("\\digamma stands on the baseline with the height of its box",
      match (katex "\\digamma").toOption.bind fun g => unionAll (g.inks.map (·.2)) with
      | some u => u.b ≥ -(milli 85) && u.t ≥ milli 600
      | none => false),
    ("\\origof and \\imageof end before the next letter, also without the fonts",
      ["\\origof", "\\imageof"].all fun s =>
        match (LeAnTeX.layout s!"a{s} b" {}).result with
        | .ok b => match (DisplayList.ofBox b).items.filterMap (itemInk fs) with
          | #[_, r, b] => r.r < b.l
          | _ => false
        | .error _ => false),
    ("\\thicksim and \\thickapprox are other glyphs than \\sim and \\approx",
      [("\\thicksim", "\\sim"), ("\\thickapprox", "\\approx")].all fun (a, b) =>
        glyphs a != glyphs b && !(glyphs a).isEmpty && katexGlyphs fs a != katexGlyphs fs b),
    ("\\npreceq and \\nsucceq have the same glyph in both layouts",
      ["\\npreceq", "\\nsucceq"].all fun s =>
        !(glyphs s).isEmpty && (glyphs s).map (·.2) == (katexGlyphs fs s).map (·.2)),
    ("the letters of \\mathscr are not those of \\mathcal",
      ("ABCDEFGHIJKLMNOPQRSTUVWXYZ".toList.map toString).all fun c =>
        (katexGlyphs fs s!"\\mathscr\{{c}}").map (·.2) !=
          (katexGlyphs fs s!"\\mathcal\{{c}}").map (·.2)),
    ("the bars of a norm are two lines", [tex, katex].all fun d =>
      match width d "\\|" "", width d "|" "" with
      | some a, some b => a > 3 * b
      | _, _ => false)]

/-- The distance from the letter `a` of a document to its letter `b`, or to the left edge of the
page, in sp. -/
def offsetIn (fonts : Fonts) (tfms : Std.HashMap String TeXMath.Tfm) (body : String) :
    Option Int := do
  let src := "\\documentclass{article}\\usepackage{amsmath}\\begin{document}" ++ body ++
    "\\end{document}"
  let run ← (Doc.typesetDocumentWithSources src fonts.resolver { mathTfms := tfms }).toOption
  let p ← run.result.pages[0]?
  let items := (pageDisplayList run.result.fonts p).items
  let at_ := fun (cs : List Char) => items.findSome? fun
    | .glyph _ c x .. => if cs.contains c then some x.raw else none
    | _ => none
  return (at_ ['b']).getD 0 - (← at_ ['a', '𝑎'])

/-- amsmath sets a thin space between dots and the `$` that ends a formula, and no space before
`\)`, `\]` or the end of an environment. -/
def dotsChecks (fonts : Fonts) (tfms : Std.HashMap String TeXMath.Tfm) : Array (String × Bool) :=
  let off := offsetIn fonts tfms
  let thin := 109227
  let near := fun (a b : Option Int) (d : Int) => match a, b with
    | some a, some b => (a - b - d).natAbs ≤ 40
    | _, _ => false
  let label := fun (body : String) => do
    let src := "\\documentclass{article}\\newcommand{\\R}{\\mathbb R}\\begin{document}" ++ body ++
      "\\end{document}"
    let run ← (Doc.typesetDocumentWithSources src fonts.resolver { mathTfms := tfms }).toOption
    return (htmlPagesWithSources fonts.set run src).1
  #[("the alternative text has the names of the commands, not those of the parser",
      (label "$\\R\\nleqq\\Bbbk\\cdots\\varsubsetneq$").any fun s =>
        (s.splitOn "\\@").length == 1 && ["\\nleqq", "\\Bbbk", "\\cdots", "\\varsubsetneq"].all
          fun c => (s.splitOn c).length > 1),
    ("dots before a dollar sign have a thin space after them, dots before \\) do not",
      near (off "$a\\cdots$b") (off "\\(a\\cdots\\)b") thin),
    ("dots at the end of a display have no space after them",
      ["\\[a\\cdots\\]", "\\begin{equation*}a\\cdots\\end{equation*}",
        "\\begin{gather*}a\\cdots\\end{gather*}", "\\begin{align*}a\\cdots\\end{align*}"].all
        fun s => near (off s) (off "\\[a\\cdots\\]") 0),
    ("dots before two dollar signs have a thin space after them",
      near (off "$$a\\cdots$$") (off "\\[a\\cdots\\]") (thin / 2))]

/-- Runs the checks of this file. The result is what failed, and `none` without the metric files. -/
def run (fonts : Fonts) : IO (Option (Array String)) := do
  let .ok m ← MathBoxChecks.fontSet | return none
  let .ok fams := m.families 655360 | return some #["the metric files do not make a set of fonts"]
  let fs := fonts.set
  let tex := texDraw fs m fams
  let table := tableChecks fs m (← IO.FS.readFile "corpus/math-box/formulas.tsv") ++
    commandFaults m fams
  let radicals := ((List.range 9).filterMap fun n => radicalFault tex (n + 1)).toArray
  let named := symbolChecks fs m fams ++ dotsChecks fonts (← MathBoxChecks.mathTfms)
  let out := table ++ katexFaults fs ++ radicals ++
    (shapeChecks tex).map ("TeX-rule layout: " ++ ·) ++
    (shapeChecks (katexDraw fs)).map ("KaTeX-compatible layout: " ++ ·) ++
    (named.filter (!·.2)).map (·.1)
  IO.println s!"  glyphs of formulas: {(reachable m).size} characters of the TeX fonts, \
    {fences.length} delimiters at nine heights, {arrows.length} arrows, {accentNames.length} \
    accents, {named.size} other checks; {out.size} faults"
  return some out

end GlyphChecks
