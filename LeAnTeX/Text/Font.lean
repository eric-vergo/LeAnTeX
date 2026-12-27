/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.OpenType
import LeAnTeX.Text.Node
import LeAnTeX.Text.Hyphen
import LeAnTeX.Layout.Em

/-!
# Text fonts

An OpenType font at a size, and how a run of characters becomes glyphs and kerns in it. The
text is set as the font loader of LuaLaTeX sets it (luaotfload, in its `node` mode with the
default features of LaTeX):

* **Glyphs**: the glyph of each character comes from the character map of the font. Its width
  is the advance of the glyph. Its height and depth are those of its tight box (above and below
  the baseline, none below 0). They are scaled to the size and rounded to the nearest scaled
  point.
* **TeX ligatures** (`tlig`) come before the ligatures of the font. They are ``--`` an en
  dash, ``---`` an em dash, `` ` `` and `'` single quotes, ``` `` ``` and `''` double quotes,
  `"` a right double quote, `!``,
  `?`` inverted marks.
* **Ligatures** of the `liga` feature of the font (`ff`, `fi`, `fl`, `ffi`, `ffl` in Latin
  Modern). **Kerns** between consecutive glyphs come from its `kern` feature (or `kern` table).
* **Hyphenation points** become discretionaries:
  * A point between two glyphs that no ligature joins is a discretionary. It has a hyphen
    before the break and, when no break occurs, the kern that the two glyphs had.
  * A point inside a ligature is a discretionary that holds the characters of the ligature.
    They are set before the break (with a hyphen), after it, and unbroken.
* **Interword space** comes from the space character of the font. The space is its advance.
  As luaotfload derives the TeX font dimensions, the stretch is a half of it and the shrink is
  a third of it. The extra space after a sentence is a third of it. A monospaced font
  has none of these three. The `post` table or the PANOSE proportion of the font marks it as
  monospaced, as luaotfload reads it.

## Main definitions

* `FontInfo`, `FontInfo.ofFont`: the data of a font that the text layer uses.
* `FontInfo.box`, `FontInfo.charOf?`: the box of a glyph, and the character of a glyph.
* `TextFont`: a font at a size, with its index in the table of fonts of a document.
* `TextFont.space`: the interword glue at a space factor.
* `TextFont.shapeRun`: a run of characters as glyphs, kerns and discretionaries.
* `texLigatures`: the `tlig` replacements.

## References

* luaotfload's documentation (the `tlig` feature, and how TeX's font dimensions are derived)
  and the OpenType specification (`GSUB`, `GPOS`): the behavior, written from their
  descriptions.
-/

namespace LeAnTeX.Text

open LeAnTeX.OpenType

/-- The data of a font that the text layer uses. It has the font, its name, the boxes of the
glyphs in font units, and the characters that map to each glyph. The boxes and the characters
are found when they are first read (`Thunk`), so a font costs little until its glyphs are
used. -/
structure FontInfo where
  /-- The font. -/
  font : OpenType.Font
  /-- A name for the font (its file name), written to the output. -/
  name : String
  /-- For each glyph, the height and depth of its tight box in font units (`FontInfo.box`). -/
  boxes : Array (Thunk (Int × Int))
  /-- The character that each glyph comes from, for glyphs that a character maps to (the
  least such character). -/
  chars : Thunk (Std.HashMap Nat Char)
  /-- `true` if the font is monospaced: the `isFixedPitch` of `post`, or a PANOSE proportion
  of 9, as luaotfload decides it. -/
  mono : Bool
  /-- A slant drawn onto the glyphs, in thousandths (the horizontal shift for each unit of
  height, as `FakeSlant` gives it to `fontspec`). `0` means no slant. The metrics do not
  change, as in luaotfload. -/
  slant : Int := 0
  /-- `true` if the text is set in the small capitals of the font (its `smcp` feature, before
  the ligatures). -/
  smallCaps : Bool := false
  /-- The color of the text (`#rrggbb`), if it has one. -/
  color : Option String := none

/-- The height and depth of the tight box of glyph `g` in font units, none below 0. An outline
that cannot be read gives an empty box. -/
def FontInfo.glyphBox (f : OpenType.Font) (g : Nat) : Int × Int :=
  let b := match f.bounds g with
    | .ok (some b) => (Em.roundDiv b.yMax 65536, Em.roundDiv (-b.yMin) 65536)
    | _ => (0, 0)
  (max 0 b.1, max 0 b.2)

/-- The characters of the Basic Multilingual Plane and the ligature block that map to each
glyph of `f`: for each glyph, the least such character. -/
def FontInfo.glyphChars (f : OpenType.Font) : Std.HashMap Nat Char := Id.run do
  let mut chars : Std.HashMap Nat Char := {}
  for c in [0x20:0x10000] do
    if c < 0xD800 || c ≥ 0xE000 then
      let g := f.glyph (Char.ofNat c)
      if g != 0 && !chars.contains g then chars := chars.insert g (Char.ofNat c)
  return chars

/-- The information of a font, read from its bytes. The box of a glyph is read from its outline
when it is first asked for. The character map is inverted when a ligature first needs it. -/
def FontInfo.ofFont (f : OpenType.Font) (name : String) : FontInfo :=
  let mono := (f.post.map (·.isFixedPitch)).getD false ||
    (f.os2.map (·.panoseProportion == 9)).getD false
  { font := f, name, mono
    boxes := Array.ofFn (n := f.numGlyphs) fun g => Thunk.mk fun _ => glyphBox f g
    chars := Thunk.mk fun _ => glyphChars f }

/-- The height and depth of the tight box of glyph `g` in font units (`(0, 0)` for a glyph that
the font does not have). -/
def FontInfo.box (i : FontInfo) (g : Nat) : Int × Int :=
  match i.boxes[g]? with
  | some b => b.get
  | none => (0, 0)

/-- The character that the font maps to glyph `g`, if there is one (the least one). -/
def FontInfo.charOf? (i : FontInfo) (g : Nat) : Option Char := i.chars.get[g]?

/-- The `GSUB` features that the text layer applies to a run in this font: `smcp` for small
capitals, then `liga`. -/
def FontInfo.features (i : FontInfo) : List String :=
  if i.smallCaps then ["smcp", "liga"] else ["liga"]

/-- The glyphs of characters after the substitutions of the font (`FontInfo.features`). -/
def FontInfo.substitute (i : FontInfo) (gs : Array Nat) : Array Nat :=
  match i.font.gsub with
  | some g => g.apply i.features gs
  | none => gs

/-- The glyph that a single character is set with, after the substitutions. -/
def FontInfo.glyphOf (i : FontInfo) (c : Char) : Nat :=
  (i.substitute #[i.font.glyph c])[0]?.getD (i.font.glyph c)

/-- A font at a size (in sp), with its index in the table of fonts of the document. -/
structure TextFont where
  /-- The font. -/
  info : FontInfo
  /-- The size: the length of one em, in sp. -/
  size : Int
  /-- The index in the table of fonts of the document, written into glyph nodes. -/
  index : Nat

namespace TextFont

variable (t : TextFont)

/-- Font units scaled to the size, rounded to the nearest sp. -/
def scale (v : Int) : Int := Em.roundDiv (v * t.size) t.info.font.unitsPerEm

/-- The glyph node of glyph `g`, whose character is `c`. -/
def glyphNode (g : Nat) (c : Char) : HNode :=
  let (h, d) := t.info.box g
  .glyph c g (t.scale (t.info.font.advance g)) (t.scale h) (t.scale d) t.index

/-- The advance of the space, in font units. -/
def spaceUnits : Int := t.info.font.advance (t.info.font.glyph ' ')

/-- The interword glue (TeX's font dimensions 2, 3, 4 and 7, as luaotfload derives them) at
space factor `sf` (1000 is normal). The rules are those of TeX. From 2000, the extra space is
added. The stretch is scaled by `sf / 1000` and the shrink by `1000 / sf`. -/
def space (sf : Nat := 1000) : Glue :=
  let u := t.spaceUnits
  let w := t.scale u
  let (st, sh, ex) := if t.info.font.unitsPerEm == 0 || t.info.mono then (0, 0, 0)
    else (Em.roundDiv (u * t.size) (2 * t.info.font.unitsPerEm),
      Em.roundDiv (u * t.size) (3 * t.info.font.unitsPerEm),
      Em.roundDiv (u * t.size) (3 * t.info.font.unitsPerEm))
  if sf == 1000 || sf == 0 then { width := w, stretch := st, shrink := sh }
  else
    { width := if sf ≥ 2000 then w + ex else w, stretch := st * sf / 1000,
      shrink := sh * 1000 / sf }

/-- The glyphs of a run of characters after ligatures, each with the characters that it
stands for (its cluster). -/
def clusters (cs : Array Char) : Array (Nat × Array Char) := Id.run do
  let f := t.info.font
  let gs := t.info.substitute (cs.map f.glyph)
  let mut out := #[]
  let mut i := 0
  for g in gs do
    let c := cs[i]?.getD ' '
    if t.info.glyphOf c == g || i + 1 ≥ cs.size then
      out := out.push (g, #[c]); i := i + 1
    else
      -- a ligature: the fewest characters from `i` that ligate to it (at most 8)
      let mut k := 2
      for _ in [0:7] do
        if i + k ≥ cs.size || t.info.substitute ((cs.extract i (i + k)).map f.glyph) == #[g]
          then break
        k := k + 1
      out := out.push (g, cs.extract i (i + k)); i := i + k
  return out

/-- The character that a glyph node shows. For a cluster of one character, it is that
character. If not, it is the character that the font maps to the glyph. -/
def clusterChar (g : Nat) (cl : Array Char) : Char :=
  if cl.size == 1 then cl[0]?.getD ' ' else (t.info.charOf? g).getD (cl[0]?.getD ' ')

/-- Glyphs and kerns of a run without hyphenation. -/
def shape (cs : Array Char) : Array HNode := Id.run do
  let cl := t.clusters cs
  let mut out := #[]
  for h : j in [0:cl.size] do
    let (g, chs) := cl[j]
    out := out.push (t.glyphNode g (t.clusterChar g chs))
    if let some (r, _) := cl[j + 1]? then
      let k := t.info.font.kerning g r
      if k != 0 then out := out.push (.kern (t.scale k) .font)
  return out

/-- The kern between the last glyph of `a` and the first glyph of `b`, in sp, if there is
one. -/
def kernBetween (a b : Array Char) : Int :=
  match (t.clusters a).back?, (t.clusters b)[0]? with
  | some (l, _), some (r, _) => t.scale (t.info.font.kerning l r)
  | _, _ => 0

/-- A run of characters as glyphs, kerns and discretionaries. There is a discretionary with
penalty `penalty` at each of the given hyphenation points (`k` for a point after the `k`th
character). A point inside a ligature takes the characters of the ligature into its
discretionary. A point whose ligature overlaps the ligature of an earlier point is left out.
`points` must increase. The work is linear in the length of the run. Each kern is found from
at most 8 characters on each side of its point, past the current syllable. -/
def shapeRun (cs : Array Char) (points : Array Nat) (penalty : Int) : Array HNode := Id.run do
  if points.isEmpty then return t.shape cs
  let cl := t.clusters cs
  -- the character offsets where clusters start, and the run's end
  let mut bounds : Array Nat := #[]
  let mut off := 0
  for (_, chs) in cl do
    bounds := bounds.push off; off := off + chs.size
  bounds := bounds.push cs.size
  let hyphen := #['-']
  -- a ligature spans at most 8 characters, so the first glyph after an offset is decided by the
  -- 8 characters from there: kerns are found in such a window, not in the rest of the run
  let window := fun (i : Nat) => cs.extract i (min cs.size (i + 8))
  let mut out := #[]
  let mut from_ := 0
  -- `bounds[bi]` is the last cluster start at or before the current point (points increase)
  let mut bi := 0
  for p in points do
    if p ≤ from_ || p ≥ cs.size then continue
    -- the cluster boundaries around the point
    for _ in [bi:bounds.size] do
      if (bounds[bi + 1]?.getD (cs.size + 1)) ≤ p then bi := bi + 1 else break
    let a := bounds[bi]?.getD 0
    let b := if a == p then p else bounds[bi + 1]?.getD cs.size
    if a < from_ then continue
    let left := cs.extract from_ a
    if a == p then
      out := out ++ t.shape left
      let k := t.kernBetween (cs.extract from_ p) (window p)
      let rep := if k != 0 then #[HNode.kern k .font] else #[]
      out := out.push (.disc penalty (t.shape hyphen) #[] rep .syllable)
      from_ := p
    else
      out := out ++ t.shape left
      let k := t.kernBetween left (cs.extract a b)
      if !left.isEmpty && k != 0 then out := out.push (.kern k .font)
      out := out.push (.disc penalty (t.shape (cs.extract a p ++ hyphen))
        (t.shape (cs.extract p b)) (t.shape (cs.extract a b)) .syllable)
      let k2 := t.kernBetween (cs.extract a b) (window b)
      if b < cs.size && k2 != 0 then out := out.push (.kern k2 .font)
      from_ := b
  return out ++ t.shape (cs.extract from_ cs.size)

end TextFont

/-- Text ligatures and the indices of dashes formed from explicit hyphens. LuaTeX
inserts a discretionary at those hyphens before font substitution takes place. -/
def ligatureRun (cs : Array Char) : Array Char × Std.HashSet Nat := Id.run do
  let mut dashes : Std.HashSet Nat := {}
  let mut out : Array Char := #[]
  let mut i := 0
  for _ in [0:cs.size] do
    if i ≥ cs.size then break
    let c := cs[i]?.getD ' '
    let n := cs[i + 1]?.getD ' '
    let n2 := cs[i + 2]?.getD ' '
    if c == '-' && n == '-' then dashes := dashes.insert out.size
    if c == '-' && n == '-' && n2 == '-' then out := out.push '—'; i := i + 3
    else if c == '-' && n == '-' then out := out.push '–'; i := i + 2
    else if c == '`' && n == '`' then out := out.push '“'; i := i + 2
    else if c == '\'' && n == '\'' then out := out.push '”'; i := i + 2
    else if c == '!' && n == '`' then out := out.push '¡'; i := i + 2
    else if c == '?' && n == '`' then out := out.push '¿'; i := i + 2
    else if c == '`' then out := out.push '‘'; i := i + 1
    else if c == '\'' then out := out.push '’'; i := i + 1
    else if c == '"' then out := out.push '”'; i := i + 1
    else out := out.push c; i := i + 1
  return (out, dashes)

/-- TeX's ligatures for text (`tlig`): dashes from hyphens, curly quotes from straight quotes
and grave accents, and inverted marks. -/
def texLigatures (cs : Array Char) : Array Char :=
  (ligatureRun cs).1

/-- The characters for a run with the specified typewriter request. A typewriter request
keeps literal characters even if its font is a proportional fallback. A fixed-pitch font
also keeps literal characters. -/
def FontInfo.runChars (info : FontInfo) (typewriter : Bool) (cs : Array Char) : Array Char :=
  if typewriter || info.mono then cs else texLigatures cs

/-- The characters for a run with no typewriter request. Fixed-pitch fonts keep literal
characters. Other fonts get TeX's ligatures and quotation marks. -/
def FontInfo.textChars (info : FontInfo) (cs : Array Char) : Array Char :=
  info.runChars false cs

/-- A font family. -/
inductive Family where
  /-- Roman. -/
  | roman
  /-- Sans serif. -/
  | sans
  /-- Typewriter. -/
  | mono
  deriving BEq, Hashable, Inhabited, Repr

/-- A font shape. -/
inductive Shape where
  /-- Upright. -/
  | upright
  /-- Italic. -/
  | italic
  /-- Slanted. -/
  | slanted
  /-- Small capitals. -/
  | caps
  deriving BEq, Hashable, Inhabited, Repr

/-- The font that is asked for: family, series, shape and size (sp). -/
structure FontKey where
  /-- The family. -/
  family : Family := .roman
  /-- Bold. -/
  bold : Bool := false
  /-- The shape. -/
  shape : Shape := .upright
  /-- The size, in sp. -/
  size : Int := 10 * 65536
  /-- The color of the text (`#rrggbb`), if it has one. The font is the same for each color, and
  the resolver is asked for a key without a color. -/
  color : Option String := none
  deriving BEq, Hashable, Inhabited, Repr

/-- How the caller names fonts: the font to use for a key, or `none` if there is no such font.
`none` is an error when text uses that key. -/
abbrev FontResolver := FontKey → Option FontInfo

/-- A character as `U+` and its number in hexadecimal, with at least four digits. -/
def codePoint (c : Char) : String :=
  let s := (String.ofList (Nat.toDigits 16 c.toNat)).toUpper
  "U+" ++ String.ofList (List.replicate (4 - s.length) '0') ++ s

/-- The warning for a character that a font of the text does not have (TeX's "Missing
character"). -/
def missingWarning (font : String) (c : Char) : String :=
  s!"the font {font} has no character {codePoint c}"

/-- `true` for a warning of the form `missingWarning`. A back end with its fonts says more about
such a character (`LeAnTeX.Backend.missingGlyphs`). -/
def isMissingWarning (w : String) : Bool :=
  w.startsWith "the font " && (w.splitOn " has no character U+").length > 1

end LeAnTeX.Text
