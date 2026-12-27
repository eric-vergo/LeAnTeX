/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic)
-/
import LeAnTeX.Backend.Setup
import LeAnTeX.Text.Output
import LeAnTeX.Doc.Front

/-!
# Labels with measured boxes

A label is a short text with formulas in `$…$`: a title, the name of an axis, the text of a
node of a diagram. `typesetLabel` sets a label at its natural width, or in a paragraph of a
given width. The result has the box of the label as whole numbers of scaled points, and its
display list. A program that lays out a figure uses the box (`measureLabel`), and a back end
draws the display list. `typesetMath` sets one formula that is given without `$…$`.

`typesetLabel` is a function without effects: it reads no file and no clock. Its result
depends on the text, the style and the fonts only. With the fonts of `LeAnTeX.Fonts.builtin`
(the library `LeAnTeXFonts`), a program measures and draws labels without a font file.

* **Size.** The label is set in the font of the given size (10 pt by default), and formulas at
  that size. The distance between the baselines of two lines is 1.2 times the size. A size
  that is not positive is an error.
* **Family.** Roman, sans serif or typewriter, and upright or bold. The fonts must have the
  files of the family (`LeAnTeX.Fonts.builtinFigure` has roman and sans serif at each size).
* **Width.** Without `LabelStyle.width`, the label is set at its natural width: the natural
  width of its widest line, where each glue has its natural size. Its lines end only where the
  text ends them: at a forced break (`\\`, `\newline`, `\break`, a penalty of -10000 or
  less), at the end of a paragraph (a blank line, `\par`) and around a displayed formula. No
  other break is taken, also where a line is longer than `\hsize`, `\parshape` or the hanging
  indentation gives. The label is set two times: once to find the natural width, and once with
  the same lines in that width, so that material that TeX centers or pushes apart with glue
  that can stretch without limit (`\centering`, `\raggedleft`, `\hfill`, a displayed formula)
  is placed in the natural width. With a width, the text is a paragraph of that width, and
  TeX's line breaker breaks its lines.
* **Natural width of 0 or less.** The natural width can be 0 (`\rlap{x}`, `\phantom{}`, an
  empty label), or less than 0 when a negative space pulls material back (`a\hspace{-2em}b` is
  -618660 sp wide). The box has that width, and the ink is outside it. The lines are then set
  in the length 0: a line without glue that stretches starts at `x = 0`, and centered material
  is centered on `x = 0`.
* **Too wide.** A line whose natural width is `\maxdimen` or more, or `-\maxdimen` or less, is
  an error (TeX's "Dimension too large").
* **The box.** The width is the natural width, or the given width. The height is the height of
  the first line above its baseline. The depth is the distance from the first baseline to the
  bottom of the last line. These are the box of TeX, not the box of the ink: an italic letter
  can reach outside it. The width of the display list is the width of the box.
* **Displayed formulas** (`$$…$$`, `\[…\]`) are permitted. Such a formula is a line of its
  own, with the space that TeX puts above and below it.
* **Reflected material** (`\\reflectbox` in a formula) is marked in `DisplayList.mirrored`, as
  in the display list of a formula alone, so the back ends and the pieces draw it reflected.
* **A formula that breaks lines itself** with `\\` outside an environment is an error. Use an
  environment (`aligned`, `gathered`), or break the line in the text.
* **The display list** has the baseline origin of the first line at `(0, 0)`. Its em is ten
  points (`Label.em`), so the raw value of each length is in scaled points.
* **Warnings.** `Label.warnings` has the warnings of the text layer, a warning for a paragraph
  with a line that is wider than its width (a word that cannot be broken), and one
  warning for each character that no font of the set has. Such a character is drawn as the
  missing-glyph box.
* **Bounded.** The label is set under the limits of `LabelStyle.settings`
  (`Label.settings` by default: source length, tokens, macro expansions, nesting). Thus a
  hostile label costs bounded work.
* **Names of pieces.** `\htmlId{name}{…}` and `\htmlData{key=value}{…}` are accepted in the
  formulas of a label (`Settings.htmlIds`). They draw nothing. They name the material for
  `Label.pieces` (`LeAnTeX.Backend.Pieces`).

## Main definitions

* `BoxSp`: width, height and depth in scaled points.
* `LabelStyle`, `Label.settings`: the size, the family, the width, and the limits.
* `Label`, `typesetLabel`, `measureLabel`, `typesetMath`.
-/

namespace LeAnTeX

open LeAnTeX.Text LeAnTeX.Backend

/-- A box in scaled points (1/65536 pt): its width, its height above the baseline and its depth
below the baseline. -/
structure BoxSp where
  /-- The width. The width of a label at its natural width can be 0 or less than 0 (see the
  module docstring); the ink is then outside the box. -/
  width : Int
  /-- The height above the baseline. -/
  height : Int
  /-- The depth below the baseline. -/
  depth : Int
  deriving BEq, DecidableEq, Hashable, Inhabited, Repr

/-- The longest line of a label, in sp: TeX's `\maxdimen`. -/
def Label.maxdimen : Int := 1073741823

/-- The limits on the work of typesetting one label. They are far above what a label needs, and
low enough that a hostile label ends quickly. The text layer does not hyphenate a label.
`\htmlId` and `\htmlData` are accepted in formulas. A command that writes a link, a class, a
style or an image into the output (`\href`, `\url`, `\includegraphics`, `\htmlClass`,
`\htmlStyle`) is an error, also through a macro or a group (`Settings.refuseUntrusted`). -/
def Label.settings : Text.Settings :=
  { maxSource := 4000, maxTokens := 20000, maxExpansions := 2000, maxDepth := 40,
    maxBreakWork := 200000, hyphenate := false,
    math := { maxExpand := 500, maxTokens := some 20000, maxSize := some 100, htmlIds := true,
              refuseUntrusted := true } }

/-- How a label is set: the size and the family of its font, its width, and the limits on the
work. -/
structure LabelStyle where
  /-- The size of the font (the length of one em), in sp. It must be positive. -/
  size : Int := 10 * 65536
  /-- The family. -/
  family : Text.Family := .roman
  /-- Bold. -/
  bold : Bool := false
  /-- The width of the paragraph in sp, or `none` for the natural width of the label. -/
  width : Option Int := none
  /-- The limits (`Label.settings`). -/
  settings : Text.Settings := Label.settings

/-- A typeset label. -/
structure Label where
  /-- The text that the caller gave: the label, or the formula of `typesetMath`. -/
  source : String
  /-- The text that the text layer set. It is `source`, but for `typesetMath` it is the
  formula between `$`. -/
  typeset : String
  /-- The number of characters of `typeset` before `source`. -/
  offset : Nat := 0
  /-- The style. -/
  style : LabelStyle
  /-- The box (see the module docstring). -/
  box : BoxSp
  /-- The display list, with the baseline origin of the first line at `(0, 0)`. -/
  list : DisplayList
  /-- The fonts that draw the label. `Label.pieces` takes the outlines from them. -/
  fonts : FontSet
  /-- The warnings (see the module docstring). -/
  warnings : Array String := #[]

/-- The em of the display list of a label, in sp: ten points. A length of the list has its
value in sp as its raw value. -/
def Label.em : Int := 10 * 65536

/-- The starting parameters of a label for lines of the width `hsize`: its font, no
indentation, and baselines 1.2 times the size apart. With `forcedOnly`, the lines break only
at the forced breaks (`LeAnTeX.Text.Params.forcedOnly`). -/
def LabelStyle.vars (s : LabelStyle) (hsize : Int) (forcedOnly : Bool := false) : Text.Vars :=
  { key := { family := s.family, bold := s.bold, size := s.size }
    parIndent := 0
    p := { hsize, forcedOnly }
    baselineSkip := { width := Em.roundDiv (s.size * 12) 10 } }

/-- One warning for each character of the display list that no font of `fs` has. -/
def Label.missingGlyphs (fs : FontSet) (list : DisplayList) : Array String := Id.run do
  let mut seen : Array Char := #[]
  for it in list.items do
    if let .glyph face c .. := it then
      if (fs.resolve face c).isNone && !seen.contains c then seen := seen.push c
  return seen.map fun c =>
    s!"no font has the character U+{String.ofList (Nat.toDigits 16 c.toNat)}: it is drawn as \
      the missing-glyph box"

/-- `true` if the formula `src` has more than one line under the settings `math` (a `\\` that
is not in an environment). -/
def Label.breaksLines (math : LeAnTeX.Settings) (src : String) (display : Bool) : Bool :=
  ((src.splitOn "\\\\").length > 1 || (src.splitOn "\\newline").length > 1 ||
      (src.splitOn "\\cr").length > 1) &&
    match (LeAnTeX.layout src { math with displayMode := display }).result with
    | .ok b => (DisplayList.ofBox b).lines.size > 1
    | .error _ => false

/-- The natural width of the widest line of a set text (0 for no line). -/
def Label.naturalWidth (d : Text.Document) : Int :=
  match d.lines.toList.map (·.1.natural) with
  | [] => 0
  | w :: ws => ws.foldl max w

/-- The error for a line whose natural width is beyond `\maxdimen` (`Label.beyondMaxdimen`). -/
def Label.dimensionTooLarge : Text.TypesetError :=
  { message := "label: a line has a natural width of \\maxdimen (16383.99998 pt) or more, or \
      of -\\maxdimen or less" }

/-- `true` if a line of a set text has a natural width of `\maxdimen` or more, or of
`-\maxdimen` or less: TeX's "Dimension too large". -/
def Label.beyondMaxdimen (d : Text.Document) : Bool :=
  d.lines.any fun (l, _) => l.natural ≥ Label.maxdimen || l.natural ≤ -Label.maxdimen

/-- A label typeset with the fonts `fonts` (see the module docstring), or the reason that the
text cannot be set. -/
def typesetLabel (fonts : Fonts) (text : String) (style : LabelStyle := {}) :
    Except Text.TypesetError Label := do
  if style.size ≤ 0 then throw { message := "label: the size of the font is not positive" }
  let set := fun (hsize : Int) (forcedOnly : Bool) =>
    Text.typeset text fonts.resolver style.settings (style.vars hsize forcedOnly)
  let d ← match style.width with
    | some w =>
      if w ≤ 0 then throw { message := "label: the width is not positive" }
      set w false
    | none => do
      -- the lines end at the forced breaks only (`\\`, `\break`) and at the ends of the
      -- paragraphs: first in the greatest width, to find the natural width; then the label is
      -- set again with the same lines in that width (0 if it is less), so that centered and
      -- flush-right material is placed in the natural width
      let d ← set Label.maxdimen true
      if Label.beyondMaxdimen d then throw (Label.dimensionTooLarge)
      set (max 0 (Label.naturalWidth d)) true
  if Label.beyondMaxdimen d then throw (Label.dimensionTooLarge)
  -- the width of the label: the given width, or the natural width of the widest line, which
  -- can be 0 or less (material that overlaps its neighbors, or a space of negative width)
  let width := match style.width with
    | some w => w
    | none => Label.naturalWidth d
  let mut list := { d.toDisplayList with width := ⟨width⟩ }
  for f in list.formulas do
    -- the text layer does not keep which items of a formula are drawn reflected
    if (f.source.splitOn "\\reflectbox").length > 1 then
      if let .ok b := (LeAnTeX.layout f.source
          { style.settings.math with displayMode := f.display }).result then
        let dl := DisplayList.ofBox b
        if dl.items.size == f.stop - f.start then
          let more := dl.mirrored.map fun (a, b) => (f.start + a, f.start + b)
          list := { list with mirrored := list.mirrored ++ more }
    if Label.breaksLines style.settings.math f.source f.display then
      throw { message := "label: a formula that breaks lines with \\\\ outside an environment \
        is not supported; use an environment (aligned, gathered) or break the line in the text" }
  -- a line of a paragraph that is wider than the paragraph (a word that cannot be broken)
  let tooWide := match style.width with
    | some w =>
      -- a line whose glue shrinks to its width fits
      let wide := fun (l : Text.Line) => l.natural > w && !(l.glue.sign == 2 && l.excess == 0)
      if d.lines.any (fun (l, _) => wide l) && !d.warnings.any (·.startsWith "overfull")
      then #[s!"overfull line: a line is wider than the width of {w} sp"] else #[]
    | none => #[]
  return { source := text, typeset := text, style, list, fonts := fonts.set
           box := { width := list.width.raw, height := list.height.raw, depth := list.depth.raw }
           warnings := d.warnings ++ tooWide ++ Label.missingGlyphs fonts.set list }

/-- The box of a label typeset with the fonts `fonts`, or the reason that the text cannot be
set. -/
def measureLabel (fonts : Fonts) (text : String) (style : LabelStyle := {}) :
    Except Text.TypesetError BoxSp :=
  (typesetLabel fonts text style).map (·.box)

/-- The formula `tex` (given without `$…$`) typeset as a label: in text style, or in display
style with `display`. In both cases the formula is on the line of the label, and its box is
the box of the formula. The source ranges of `Label.pieces` are ranges of `tex`. A `$` in the
formula that has no backslash before it is an error. An empty formula gives an empty label. -/
def typesetMath (fonts : Fonts) (tex : String) (display : Bool := false)
    (style : LabelStyle := {}) : Except Text.TypesetError Label := do
  let cs := tex.toList.toArray
  for h : i in [0:cs.size] do
    if cs[i] == '$' && (i == 0 || cs[i - 1]? != some '\\') then
      throw { message := "formula: a $ is not permitted in the formula", pos := i }
  -- an empty formula is an empty label
  if tex.trimAscii.isEmpty then return { ← typesetLabel fonts "" style with source := tex }
  let pre := if display then "$\\displaystyle " else "$"
  let l ← typesetLabel fonts (pre ++ tex ++ "$") style
  return { l with source := tex, offset := pre.length }

end LeAnTeX
