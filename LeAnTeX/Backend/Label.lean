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
node of a diagram. `typesetLabel` sets a label on one line at its natural width (a label breaks
lines only where it says so, with `\\`). The result has the box of the label as whole numbers
of scaled points, and its display list. A program that lays out a figure uses the box
(`measureLabel`), and a back end draws the display list.

`typesetLabel` is a function without effects: it reads no file and no clock. Its result
depends on the text, the style and the fonts only. With the fonts of `LeAnTeX.Fonts.builtin`
(the library `LeAnTeXFonts`), a program measures and draws labels without a font file.

* **Size.** The label is set in the font of the given size (10 pt by default), and formulas at
  that size. The distance between the baselines of two lines is 1.2 times the size.
* **Family.** Roman, sans serif or typewriter, and upright or bold. The fonts must have the
  files of the family (`LeAnTeX.Fonts.builtinSans` for sans serif).
* **The box.** The width is that of the widest line (its indentation and its natural width).
  The height is the height of the first line above its baseline. The depth is the distance
  from the first baseline to the bottom of the last line. These are the box of TeX, not the
  box of the ink: an italic letter can reach outside it.
* **The display list** has the baseline origin of the first line at `(0, 0)`. Its em is ten
  points (`Label.em`), so the raw value of each length is in scaled points.
* **Bounded.** The label is set under the limits of `LabelStyle.settings`
  (`Label.settings` by default: source length, tokens, macro expansions, nesting). Thus a
  hostile label costs bounded work.
* **Names of parts.** `\htmlId{name}{…}` and `\htmlData{key=value}{…}` are accepted in the
  formulas of a label (`Settings.htmlIds`). They draw nothing. They name the material for
  `Label.parts` (`LeAnTeX.Backend.Parts`).

## Main definitions

* `BoxSp`: width, height and depth in scaled points.
* `LabelStyle`, `Label.settings`: the size, the family, and the limits.
* `Label`, `typesetLabel`, `measureLabel`.
-/

namespace LeAnTeX

open LeAnTeX.Text LeAnTeX.Backend

/-- A box in scaled points (1/65536 pt): its width, its height above the baseline and its depth
below the baseline. -/
structure BoxSp where
  /-- The width. -/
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
`\htmlId` and `\htmlData` are accepted in formulas. -/
def Label.settings : Text.Settings :=
  { maxSource := 4000, maxTokens := 20000, maxExpansions := 2000, maxDepth := 40,
    maxBreakWork := 200000, hyphenate := false,
    math := { maxExpand := 500, maxTokens := some 20000, maxSize := some 100, htmlIds := true } }

/-- How a label is set: the size and the family of its font, and the limits on the work. -/
structure LabelStyle where
  /-- The size of the font (the length of one em), in sp. -/
  size : Int := 10 * 65536
  /-- The family. -/
  family : Text.Family := .roman
  /-- Bold. -/
  bold : Bool := false
  /-- The limits (`Label.settings`). -/
  settings : Text.Settings := Label.settings

/-- A typeset label. -/
structure Label where
  /-- The text that was set. -/
  source : String
  /-- The style. -/
  style : LabelStyle
  /-- The box (see the module docstring). -/
  box : BoxSp
  /-- The display list, with the baseline origin of the first line at `(0, 0)`. -/
  list : DisplayList

/-- The em of the display list of a label, in sp: ten points. A length of the list has its
value in sp as its raw value. -/
def Label.em : Int := 10 * 65536

/-- The starting parameters of a label: its font, no indentation, lines as long as TeX permits
(so that a label is one line at its natural width unless it breaks lines itself), and baselines
1.2 times the size apart. -/
def LabelStyle.vars (s : LabelStyle) : Text.Vars :=
  { key := { family := s.family, bold := s.bold, size := s.size }
    parIndent := 0
    p := { hsize := Label.maxdimen }
    baselineSkip := { width := Em.roundDiv (s.size * 12) 10 } }

/-- A label typeset with the fonts `fonts` (see the module docstring), or the reason that the
text cannot be set. -/
def typesetLabel (fonts : Fonts) (text : String) (style : LabelStyle := {}) :
    Except Text.TypesetError Label := do
  let d ← Text.typeset text fonts.resolver style.settings style.vars
  let list := d.toDisplayList
  let width := d.lines.foldl (init := 0) fun m (l, _) => max m (l.indent + l.natural)
  return { source := text, style, list
           box := { width, height := list.height.raw, depth := list.depth.raw } }

/-- The box of a label typeset with the fonts `fonts`, or the reason that the text cannot be
set. -/
def measureLabel (fonts : Fonts) (text : String) (style : LabelStyle := {}) :
    Except Text.TypesetError BoxSp :=
  (typesetLabel fonts text style).map (·.box)

end LeAnTeX
