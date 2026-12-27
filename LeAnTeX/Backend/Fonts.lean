/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.OpenType
import LeAnTeX.Layout.Display
import LeAnTeX.Layout.Metrics
import LeAnTeX.Text.Font

/-!
# Fonts for drawing a display list

A display list names its glyphs by face and character. A back end that draws the glyphs as
outlines must have a font and a glyph index for each glyph. `FontSet.resolve` gives them:

* **Text-layer glyphs** (`Face.font` set) come from the font of that name, through its
  character map. If the face asks for small capitals, they come from the `smcp` feature of
  that font.
* **KaTeX's faces** are drawn with an OpenType math font at the positions that the KaTeX
  metrics give. By default this font is New Computer Modern Math, Book weight
  (`NewCMMath-Book.otf`). Each face maps a character to the code point of the same symbol in
  the Unicode mathematical alphanumeric symbols. The maps are these:
  * `Math-Italic` to the italic letters and Greek (`U+1D434`…, with `ℎ` for `h`)
  * `AMS-Regular` capitals to the double-struck capitals
  * `Caligraphic` and `Script` to the script letters
  * `Fraktur` to the Fraktur letters
  * `SansSerif` and `Typewriter` to the sans-serif and monospace letters.

  These maps include the letters that Unicode puts in its Letterlike Symbols
  block. `Main-Bold` uses the bold math font (`NewCMMath-Bold.otf`). `Main-Italic` and
  `Main-BoldItalic` use the text italics (`NewCM10-BookItalic.otf`, `NewCM10-BoldItalic.otf`).
  `Size1`–`Size4` use the size variants of the math font (`MATH` table). The variant is the
  smallest one that is at least as tall as the KaTeX glyph in that face. If there is no such
  variant, it is the largest. For a glyph that grows sideways, "as wide" replaces "as tall".
* KaTeX's private-use characters (`privateUse`) name glyphs of KaTeX's own fonts. The math font
  draws the glyph of the same symbol for each of them:
  * the slash of `\not` as the combining long solidus, moved right onto the relation after it
  * the negated and variant AMS relations as their Unicode characters, or as the math font's
    own glyphs for them. The variants come through the `cv01` feature of the font.
  * the dotless `ı` and `ȷ` of math italic as the mathematical italic dotless letters.

  The private-use characters of the math font are other glyphs. Thus LeAnTeX never looks up
  KaTeX's private-use characters without change.
* Some glyphs are at a different position in New Computer Modern than in the KaTeX fonts.
  `placement` puts them where the KaTeX glyphs are. These are the radical of `\surd`, which
  hangs below the baseline, and the short bars of `\shortmid` and its relatives. The math font
  has these bars only at full height.
* A character that the KaTeX fonts do not have takes the advance of the glyph that draws it
  (`fallbackAdvance`, for `DisplayOptions.fallbackAdvance`). A fallback font in a browser gives
  it the same advance.
* If the chosen font does not have a character, LeAnTeX looks for it in the math font, then in
  the main text font. A glyph that no font has is not drawn.

The outlines are not those of KaTeX's own fonts (LeAnTeX does not include those fonts). Some
glyphs of New Computer Modern are different from the KaTeX glyphs (`docs/back-ends.md`), but
their positions are the KaTeX positions.

## Main definitions

* `FontSet`, `GlyphRef`, `FontSet.resolve`, `FontSet.placement`, `FontSet.fallbackAdvance`.
* `mathAlphanumeric`: from a KaTeX face and a character to the Unicode mathematical character.
* `FontSet.ofBytes`: fonts read from bytes. `FontSet.load`: fonts read from files.
-/

namespace LeAnTeX.Backend

open LeAnTeX.OpenType

/-- The fonts that a back end draws with. Each font has the name that display lists use (the
file name of a text font, `NewCM10-Book.otf`). The set also names the fonts that draw KaTeX's
faces. -/
structure FontSet where
  /-- The fonts, by name. -/
  fonts : Std.HashMap String OpenType.Font := {}
  /-- The math font. -/
  math : String := "NewCMMath-Book.otf"
  /-- The bold math font (`Main-Bold`). If it is not there, `math` is used. -/
  mathBold : String := "NewCMMath-Bold.otf"
  /-- The text italic (`Main-Italic`). -/
  italic : String := "NewCM10-BookItalic.otf"
  /-- The text bold italic (`Main-BoldItalic`). -/
  boldItalic : String := "NewCM10-BoldItalic.otf"
  /-- The main text font, the last fallback. -/
  text : String := "NewCM10-Book.otf"
  deriving Inhabited

/-- A glyph to draw: the name of the font and the glyph index in it. -/
structure GlyphRef where
  /-- The name of the font in the `FontSet`. -/
  font : String
  /-- The glyph index. -/
  glyph : Nat
  deriving BEq, Hashable, Inhabited, Repr

/-- `c` moved from the block starting at `base` (of `n` characters) to the block starting at
`target`, if it is in it. -/
private def shift (c : Char) (base n target : Nat) : Option Char :=
  if base ≤ c.toNat && c.toNat < base + n then some (Char.ofNat (target + c.toNat - base))
  else none

/-- Letters Unicode places outside a mathematical alphabet, by capital, for an alphabet. -/
private def holes (alphabet : String) (c : Char) : Option Char :=
  let table : List (Char × Nat) := match alphabet with
    | "double" => [('C', 0x2102), ('H', 0x210D), ('N', 0x2115), ('P', 0x2119), ('Q', 0x211A),
        ('R', 0x211D), ('Z', 0x2124)]
    | "script" => [('B', 0x212C), ('E', 0x2130), ('F', 0x2131), ('H', 0x210B), ('I', 0x2110),
        ('L', 0x2112), ('M', 0x2133), ('R', 0x211B)]
    | "fraktur" => [('C', 0x212D), ('H', 0x210C), ('I', 0x2111), ('R', 0x211C), ('Z', 0x2128)]
    | "italic" => [('h', 0x210E)]
    | _ => []
  (table.find? (·.1 == c)).map fun (_, n) => Char.ofNat n

/-- A Latin letter (and digit, when the alphabet has digits) in a mathematical alphabet:
capitals from `cap`, small letters from `small`, digits from `digit`. -/
private def latin (alphabet : String) (cap small : Nat) (digit : Option Nat) (c : Char) :
    Option Char :=
  (holes alphabet c).orElse fun _ => (shift c 0x41 26 cap).orElse fun _ =>
    (shift c 0x61 26 small).orElse fun _ => digit.bind (shift c 0x30 10 ·)

/-- Greek in a mathematical alphabet: capitals from `cap`, small letters from `small`, and the
six variant forms (`ϵ ϑ ϰ ϕ ϱ ϖ`) from `vars`. -/
private def greek (cap small vars : Nat) (c : Char) : Option Char :=
  let variants : List Nat := [0x3F5, 0x3D1, 0x3F0, 0x3D5, 0x3F1, 0x3D6]
  (shift c 0x391 25 cap).orElse fun _ => (shift c 0x3B1 25 small).orElse fun _ =>
    (variants.idxOf? c.toNat).map fun i => Char.ofNat (vars + i)

/-- The Unicode mathematical character that the KaTeX face draws for `c` (see the module
docstring). `Math-Bold` is the Unicode alphabet for upright bold glyphs in MathML.
The result is `none` when the face draws `c` as itself. -/
def mathAlphanumeric (face : String) (c : Char) : Option Char :=
  match face with
  | "Math-Bold" => (latin "" 0x1D400 0x1D41A (some 0x1D7CE) c).orElse fun _ =>
      greek 0x1D6A8 0x1D6C2 0x1D6DC c
  | "Math-Italic" => (latin "italic" 0x1D434 0x1D44E none c).orElse fun _ =>
      greek 0x1D6E2 0x1D6FC 0x1D716 c
  | "Math-BoldItalic" => (latin "" 0x1D468 0x1D482 none c).orElse fun _ =>
      greek 0x1D71C 0x1D736 0x1D750 c
  | "AMS-Regular" => if c == 'k' then some (Char.ofNat 0x1D55C)
      else if 'A' ≤ c && c ≤ 'Z' then latin "double" 0x1D538 0x1D552 none c else none
  | "Caligraphic-Regular" | "Script-Regular" =>
      if 'A' ≤ c && c ≤ 'Z' then latin "script" 0x1D49C 0x1D4B6 none c else none
  | "Caligraphic-Bold" => if 'A' ≤ c && c ≤ 'Z' then latin "" 0x1D4D0 0x1D4EA none c else none
  | "Fraktur-Regular" => latin "fraktur" 0x1D504 0x1D51E none c
  | "Fraktur-Bold" => latin "" 0x1D56C 0x1D586 none c
  | "SansSerif-Regular" => latin "" 0x1D5A0 0x1D5BA (some 0x1D7E2) c
  | "SansSerif-Bold" => latin "" 0x1D5D4 0x1D5EE (some 0x1D7EC) c
  | "SansSerif-Italic" => latin "" 0x1D608 0x1D622 none c
  | "Typewriter-Regular" => latin "" 0x1D670 0x1D68A (some 0x1D7F6) c
  | _ => none

/-- KaTeX's private-use character `c` of face `face` as New Computer Modern Math draws it. The
result has three parts (see the module docstring):

* the code point (for the negated AMS relations that Unicode does not encode, one of the
  font's own private-use characters)
* the `GSUB` features applied to its glyph
* the shift right, in thousandths of an em, that centers the glyph where the KaTeX glyph is.

The result is `none` for all other characters. -/
def privateUse (face : String) (c : Char) : Option (Nat × List String × Int) :=
  match face, c.toNat with
  -- `\not`: KaTeX's slash is centred 0.389 em right of the origin (0.4465 em in bold), New
  -- Computer Modern's combining solidus 0.2635 em left of it (0.2885 em in bold)
  | "Main-Regular", 0xE020 => some (0x0338, [], 653)
  | "Main-Bold", 0xE020 => some (0x0338, [], 735)
  | "Math-Italic", 0xE131 | "Math-BoldItalic", 0xE131 => some (0x1D6A4, [], 0)
  | "Math-Italic", 0xE237 | "Math-BoldItalic", 0xE237 => some (0x1D6A5, [], 0)
  | "AMS-Regular", n => match n with
    | 0xE006 => some (0x2224, [], 0)
    | 0xE007 => some (0x2226, [], 0)
    | 0xE00C => some (0x2268, ["cv01"], 0)
    | 0xE00D => some (0x2269, ["cv01"], 0)
    | 0xE00E => some (0xE0EA, [], 0)
    | 0xE00F => some (0xE1CC, [], 0)
    | 0xE010 => some (0xE1CB, [], 0)
    | 0xE011 => some (0xE0E9, [], 0)
    | 0xE016 => some (0xE20D, [], 0)
    | 0xE017 => some (0x2ACB, ["cv01"], 0)
    | 0xE018 => some (0xE20E, [], 0)
    | 0xE019 => some (0x2ACC, ["cv01"], 0)
    | 0xE01A => some (0x228A, ["cv01"], 0)
    | 0xE01B => some (0x228B, ["cv01"], 0)
    | _ => none
  | _, _ => none

namespace FontSet

variable (fs : FontSet)

/-- The glyph of `c` in the font named `name`, if the font is there and has it. -/
def glyphIn (name : String) (c : Char) : Option GlyphRef := do
  let f ← fs.fonts[name]?
  let g := f.glyph c
  if g == 0 then none else some ⟨name, g⟩

/-- The glyph of `c` in `name`, else in the math font, else in the text font. -/
def glyphWithFallback (name : String) (c : Char) : Option GlyphRef :=
  (fs.glyphIn name c).orElse fun _ => (fs.glyphIn fs.math c).orElse fun _ => fs.glyphIn fs.text c

/-- For a glyph, its smallest vertical size variant of at least `tall` font units, or its
largest if there is no such variant. For a glyph with only horizontal variants, the same with
`wide`. For a glyph without variants, the glyph itself. -/
def sizeVariant (r : GlyphRef) (tall wide : Nat) : GlyphRef := Id.run do
  let some f := fs.fonts[r.font]? | return r
  let (vs, target) := match f.mathVariants.vertical[r.glyph]? with
    | some vs => (vs, tall)
    | none => ((f.mathVariants.horizontal[r.glyph]?).getD #[], wide)
  match vs.find? (·.2 ≥ target) with
  | some (g, _) => return ⟨r.font, g⟩
  | none => return match vs.back? with | some (g, _) => ⟨r.font, g⟩ | none => r

/-- The glyph to draw for a glyph item of a display list with `face` and `c` (see the module
docstring). The result is `none` if no font has the glyph. -/
def resolve (face : Face) (c : Char) : Option GlyphRef :=
  match face.font with
  | some name => do
    let r ← fs.glyphWithFallback name c
    if !face.smallCaps then return r
    let f ← fs.fonts[r.font]?
    let g := match f.gsub with
      | some t => (t.apply ["smcp"] #[r.glyph])[0]?.getD r.glyph
      | none => r.glyph
    return ⟨r.font, g⟩
  | none =>
    let name := face.katexName
    if name.startsWith "Size" then do
      let r ← fs.glyphWithFallback fs.math c
      let m := charMetrics (String.singleton c) name .math
      let upem := ((fs.fonts[r.font]?).map (·.unitsPerEm)).getD 1000
      -- KaTeX's glyph's extent in font units, less 5 % so that a variant a little smaller
      -- than KaTeX's glyph is still taken
      let units := fun (e : Em) => (Em.roundDiv (e.raw * upem) Em.unit).toNat * 95 / 100
      match m with
      | some m => return fs.sizeVariant r (units (m.height + m.depth)) (units m.width)
      | none => return r
    else
      let font := match name with
        | "Main-Bold" => if fs.fonts.contains fs.mathBold then fs.mathBold else fs.math
        | "Main-Italic" => fs.italic
        | "Main-BoldItalic" => fs.boldItalic
        | _ => fs.math
      match privateUse name c with
      | some (m, feats, _) =>
        let bold := (name == "Main-Bold" || name == "Math-BoldItalic") &&
          fs.fonts.contains fs.mathBold
        let pu := if bold then fs.mathBold else fs.math
        (fs.glyphIn pu (Char.ofNat m)).map fun r =>
          match (fs.fonts[pu]?).bind (·.gsub), feats with
          | some t, _ :: _ => { r with glyph := (t.apply feats #[r.glyph])[0]?.getD r.glyph }
          | _, _ => r
      | none =>
        match mathAlphanumeric name c with
        | some m => (fs.glyphIn font m).orElse fun _ => fs.glyphWithFallback font c
        | none => fs.glyphWithFallback font c

/-- How the glyph that `resolve` gives for `face` and `c` is placed against the glyph item of
the display list (`FontSet.placement`). The glyph is scaled vertically by `yScale` thousandths
about the baseline. Then it moves right by `dx` and up by `dy`, in the units of its font. -/
structure Placement where
  /-- The shift right, in font units. -/
  dx : Int := 0
  /-- The shift up, in font units. -/
  dy : Int := 0
  /-- The vertical scale, in thousandths. -/
  yScale : Nat := 1000
  deriving BEq, Inhabited, Repr

/-- The placement of the glyph that `resolve` gives for `face` and `c`. It is the identity,
but not for the glyphs that New Computer Modern draws at a different position from the KaTeX
fonts. These glyphs are (in thousandths of an em):

* the slash of `\not` (`privateUse`)
* `\surd`, whose radical hangs below the baseline in the math font (raised 0.76 em to the
  KaTeX position)
* the short bars of `\shortmid`, `\shortparallel` and their negations, which the math font has
  only at full height. They are scaled to the KaTeX height (0.452 of it) and raised 0.092
  em. -/
def placement (face : Face) (c : Char) : Placement :=
  let units := fun (v : Int) =>
    v * ((((fs.resolve face c).bind (fs.fonts[·.font]?)).map (·.unitsPerEm)).getD 1000 : Nat) /
      1000
  if face.font.isSome then {}
  else
    let name := face.katexName
    match name, c.toNat with
    | "Main-Regular", 0xE020 | "Main-Bold", 0xE020 =>
      match privateUse name c with
      | some (_, _, dx) => { dx := units dx }
      | none => {}
    | "Main-Regular", 0x221A => { dy := units 760 }
    | "AMS-Regular", 0x2223 | "AMS-Regular", 0x2225 | "AMS-Regular", 0xE006
    | "AMS-Regular", 0xE007 => { dy := units 92, yScale := 452 }
    | _, _ => {}

/-- The advance of a character that the KaTeX face `name` does not have, in em of the size of
the glyph. The font that `resolve` draws the character with gives this advance
(`LeAnTeX.DisplayOptions.fallbackAdvance`). A browser lays out such a character with its
fallback font, and this back end draws it with that glyph. Thus the layout leaves the room of
that glyph for it. -/
def fallbackAdvance (name : String) (c : Char) : Option Em := do
  let family := (name.splitOn "-").headD name
  let style := ((name.splitOn "-").drop 1).headD "Regular"
  let face : Face := { family, bold := (style.splitOn "Bold").length > 1,
                       italic := (style.splitOn "Italic").length > 1 }
  let r ← fs.resolve face c
  let f ← fs.fonts[r.font]?
  return Em.ofRatio (f.advance r.glyph) f.unitsPerEm

/-- The font set of the fonts `names`, read from their bytes, each under its file name. `bytes`
gives the bytes of a file by its name, or `none` if the file is not there. A file that is
missing or that LeAnTeX cannot read is left out. The second component gives the reason. -/
def ofBytes (bytes : String → Option ByteArray) (names : List String) (base : FontSet := {}) :
    FontSet × Array String := Id.run do
  let mut fonts := base.fonts
  let mut missing := #[]
  for n in names do
    match bytes n with
    | none => missing := missing.push s!"{n}: not found"
    | some b =>
      match OpenType.Font.read b with
      | .ok f => fonts := fonts.insert n f
      | .error e => missing := missing.push s!"{n}: {e.table}: {e.message}"
  return ({ base with fonts }, missing)

/-- The font set of the fonts read from the files `names` in `dir`, each under its file name
(`ofBytes`). A file that is missing or that LeAnTeX cannot read is left out. The second
component gives the reason. -/
def load (dir : System.FilePath) (names : List String) (base : FontSet := {}) :
    IO (FontSet × Array String) := do
  let mut files : Std.HashMap String ByteArray := {}
  for n in names do
    let p := dir / n
    if ← p.pathExists then files := files.insert n (← IO.FS.readBinFile p)
  return ofBytes (files[·]?) names base

end FontSet

/-- One warning for each character of the display lists that no font of `fs` has. -/
def missingGlyphs (fs : FontSet) (lists : Array DisplayList) : Array String := Id.run do
  let mut seen : Std.HashSet Char := {}
  let mut out : Array String := #[]
  for list in lists do
    for it in list.items do
      if let .glyph face c .. := it then
        if !seen.contains c && (fs.resolve face c).isNone then
          seen := seen.insert c
          out := out.push s!"no font has the character {Text.codePoint c}: SVG draws the \
            missing-glyph box, and HTML leaves the character to a font of the browser"
  return out

end LeAnTeX.Backend
