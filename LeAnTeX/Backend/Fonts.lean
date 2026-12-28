/-
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Eric Vergo (Two-Circle Solutions), Claude (Anthropic), GPT-6.3 Astra (OpenAI)
-/
import LeAnTeX.OpenType
import LeAnTeX.Layout.Display
import LeAnTeX.Layout.Metrics
import LeAnTeX.Data.InkBoxes
import LeAnTeX.Text.Font

/-!
# Fonts for drawing a display list

A display list names its glyphs by face and character. A back end that draws the glyphs as
outlines must have a font and a glyph index for each glyph. `FontSet.drawn` gives them, with the
place of each glyph:

* **Text-layer glyphs** (`Face.font` set) come from the font of that name, through its
  character map. If the face asks for small capitals, they come from the `smcp` feature of
  that font. A glyph with a `Face.fit` is fitted to that place.
* **KaTeX's faces** are drawn with an OpenType math font at the positions that the KaTeX
  metrics give. By default this font is New Computer Modern Math, Book weight
  (`NewCMMath-Book.otf`). Each face maps a character to the code point of the same symbol in
  the Unicode mathematical alphanumeric symbols. The maps are these:
  * `Math-Italic` to the italic letters and Greek (`U+1D434`…, with `ℎ` for `h`)
  * `AMS-Regular` capitals to the double-struck capitals
  * `Caligraphic` and `Script` to the script letters (`Script` in their round-hand form)
  * `Fraktur` to the Fraktur letters
  * `SansSerif` and `Typewriter` to the sans-serif and monospace letters.

  These maps include the letters that Unicode puts in its Letterlike Symbols
  block. `Main-Bold` uses the bold math font (`NewCMMath-Bold.otf`), and so do `\thicksim` and
  `\thickapprox` of `AMS-Regular`. `Main-Italic` and
  `Main-BoldItalic` use the text italics (`NewCM10-BookItalic.otf`, `NewCM10-BoldItalic.otf`).
  Unicode has no sans-serif or monospace alphabet for Greek (except bold sans-serif letters), so
  the Greek capitals of `SansSerif` and `Typewriter` come from the text fonts of these families.
* The symbols of KaTeX's faces are fitted to the ink boxes of the KaTeX glyphs
  (`LeAnTeX.Data.InkBoxes`). The math font has the same symbols, but often in other proportions or
  at another height. The glyph is the size variant (`MATH` table) that is nearest to the box.
  It is scaled and moved so that its ink fills the box. Thus the sizes of a delimiter, the
  pieces of a tall one, accents, primes and the slash of `\not` have the place and the extent
  that KaTeX gives them. Letters and digits have their natural size.
* Some characters of KaTeX's fonts are drawn by another character of the math font, by a variant
  form or by a piece of a glyph (`katexForm`). They are KaTeX's private-use characters (the
  slash of `\not`, the negated and variant AMS relations, the dotless letters), the pieces
  of vertical arrows and bars, and the characters whose shape in KaTeX's fonts is not the
  usual one. The private-use characters of the math font are other glyphs. Thus LeAnTeX never
  looks up KaTeX's private-use characters without change.
* The dots `…`, `⋯`, `⋮` and `⋱` of KaTeX's faces are drawn as three periods. The dots are farther
  apart in KaTeX's fonts than in the math font. `∴` and `∵` are three periods too, for the same
  reason (`dotTriangle`).
* A character that the KaTeX fonts do not have takes the advance of the glyph that draws it
  (`fallbackAdvance`, for `DisplayOptions.fallbackAdvance`). A fallback font in a browser gives
  it the same advance.
* If the chosen font does not have a character, LeAnTeX looks for it in the math font, then in
  the main text font. A glyph that no font has is drawn as the missing-glyph box
  (`LeAnTeX.Backend.notdefPath`).

The outlines are not those of KaTeX's own fonts (LeAnTeX does not include those fonts). Some
glyphs of New Computer Modern are different from the KaTeX glyphs (`docs/back-ends.md`), but
their positions are the KaTeX positions.

## Main definitions

* `FontSet`, `GlyphRef`, `FontSet.resolve`, `Placement`, `FontSet.drawn`, `FontSet.fallbackAdvance`.
* `katexForm`, `katexFit`: the form and the place of the ink of a character of a KaTeX face.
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
  /-- The sans-serif text font, for the Greek capitals of `SansSerif-Regular`. -/
  sans : String := "NewCMSans10-Book.otf"
  /-- The bold sans-serif text font, for the Greek capitals of `SansSerif-Bold`. -/
  sansBold : String := "NewCMSans10-Bold.otf"
  /-- The oblique sans-serif text font, for the Greek capitals of `SansSerif-Italic`. -/
  sansItalic : String := "NewCMSans10-BookOblique.otf"
  /-- The monospace text font, for the Greek capitals of `Typewriter-Regular`. -/
  mono : String := "NewCMMono10-Book.otf"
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

/-- How New Computer Modern Math draws a character of a KaTeX face that it does not draw with its
own glyph of the same code point. -/
structure KatexForm where
  /-- The code point in the math font. -/
  code : Nat
  /-- The `GSUB` feature that is applied to its glyph, or the empty string. -/
  feature : String := ""
  /-- The position of the drawn piece in the glyph assembly of the glyph (from bottom to top).
  `none` for the whole glyph. -/
  part : Option Nat := none
  deriving Repr

/-- The form of the characters `c` of the KaTeX face `face` that the math font draws with another
code point, a feature or a piece (see the module docstring). For the negated AMS relations that
Unicode does not encode, the code point is one of the font's own private-use characters. The
result is `none` for all other characters. -/
def katexForm (face : String) (c : Char) : Option KatexForm :=
  match face, c.toNat with
  | "Main-Regular", n | "Main-Bold", n => match n with
    | 0xE020 => some { code := 0x0338 }
    | 0x5E => some { code := 0x02C6 }
    | 0x7E => some { code := 0x02DC }
    | 0x22 => some { code := 0x201D }
    | 0x27 => some { code := 0x2019 }
    | 0x2202 => some { code := 0x1D715 }
    | 0x2205 => some { code := 0x2205, feature := "cv02" }
    | _ => none
  | "Math-Italic", 0xE131 | "Math-BoldItalic", 0xE131 => some { code := 0x1D6A4 }
  | "Math-Italic", 0xE237 | "Math-BoldItalic", 0xE237 => some { code := 0x1D6A5 }
  | "Size1-Regular", n => match n with
    | 0x2191 | 0x21D1 => some { code := n, part := some 2 }
    | 0x2193 | 0x21D3 => some { code := n, part := some 0 }
    | 0x23D0 => some { code := 0x2191, part := some 1 }
    | 0x2016 => some { code := 0x21D1, part := some 1 }
    | 0x2223 | 0x2225 => some { code := n, part := some 1 }
    | _ => none
  | "Size4-Regular", 0xE000 => some { code := 0x221A, part := some 1 }
  | "Size4-Regular", 0xE001 => some { code := 0x221A, part := some 2 }
  | "AMS-Regular", n => match n with
    | 0x22E0 => some { code := 0xE1FD }
    | 0x22E1 => some { code := 0xE1FE }
    | 0xE006 => some { code := 0x2224 }
    | 0xE007 => some { code := 0x2226 }
    | 0xE00C => some { code := 0x2268, feature := "cv01" }
    | 0xE00D => some { code := 0x2269, feature := "cv01" }
    | 0xE00E => some { code := 0xE0EA }
    | 0xE00F => some { code := 0xE1CC }
    | 0xE010 => some { code := 0xE1CB }
    | 0xE011 => some { code := 0xE0E9 }
    | 0xE016 => some { code := 0xE20D }
    | 0xE017 => some { code := 0x2ACB, feature := "cv01" }
    | 0xE018 => some { code := 0xE20E }
    | 0xE019 => some { code := 0x2ACC, feature := "cv01" }
    | 0xE01A => some { code := 0x228A, feature := "cv01" }
    | 0xE01B => some { code := 0x228B, feature := "cv01" }
    | _ => none
  | _, _ => none

/-- `true` for the characters of `AMS-Regular` that the bold math font draws: `\thicksim` and
`\thickapprox`, which are bolder than `\sim` and `\approx`. -/
def isThick (c : Char) : Bool := c == '∼' || c == '≈'

/-- `true` for a character of the private-use area. -/
def isPrivateUse (c : Char) : Bool := 0xE000 ≤ c.toNat && c.toNat ≤ 0xF8FF

/-- The ink boxes of `LeAnTeX.Data.inkTables`, by face and character. -/
def katexInk : Std.HashMap (String × Char) GlyphFit := Id.run do
  let mut m := {}
  for (name, a) in LeAnTeX.Data.inkTables do
    for i in [0:a.size / 5] do
      let n := fun (k : Nat) => a[5 * i + k]?.getD 0
      m := m.insert (name, Char.ofNat (n 0).toNat)
        { left := n 1, bottom := n 2, right := n 3, top := n 4 }
  return m

/-- The place of the ink of character `c` of the KaTeX face `face`, with its piece and its feature
(`katexForm`). The result is `none` for a letter, a digit and a character that the face does not
have. -/
def katexFit (face : String) (c : Char) : Option GlyphFit :=
  (katexInk[(face, c)]?).map fun f => match katexForm face c with
    | some k => { f with part := k.part, feature := k.feature }
    | none => f

/-- The places of the three periods that draw the dots `…`, `⋯`, `⋮` or `⋱` of a KaTeX face: the
two ends of the ink box of the character, and the middle. Each has the size of the period of the
face. The result is empty for all other characters. -/
def katexDots (face : String) (c : Char) : Array GlyphFit :=
  if !(['…', '⋯', '⋮', '⋱'].contains c) then #[]
  else match katexInk[(face, c)]?, katexInk[(face, '.')]? with
    | some b, some p =>
      let w := p.right - p.left
      let h := p.top - p.bottom
      let at_ := fun (l t : Int) =>
        ({ left := l, bottom := t - h, right := l + w, top := t } : GlyphFit)
      #[at_ b.left b.top, at_ ((b.left + b.right - w) / 2) ((b.top + b.bottom + h) / 2),
        at_ (b.right - w) (b.bottom + h)]
    | _, _ => #[]

/-- The places of the three periods that draw `∴` or `∵` in the ink box `f`: two corners and the
middle of the other side. The height of a dot is a fifth of that of the box, as in the AMS fonts.
The result is empty for all other characters. -/
def dotTriangle (c : Char) (f : GlyphFit) : Array GlyphFit :=
  let d := (f.top - f.bottom) / 5
  let at_ := fun (l b : Int) =>
    ({ left := l, bottom := b, right := l + d, top := b + d } : GlyphFit)
  let mid := (f.left + f.right - d) / 2
  if c == '∴' then #[at_ f.left f.bottom, at_ mid (f.top - d), at_ (f.right - d) f.bottom]
  else if c == '∵' then
    #[at_ f.left (f.top - d), at_ mid f.bottom, at_ (f.right - d) (f.top - d)]
  else #[]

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

/-- The glyph that the feature `tag` of the font gives for a glyph, or the glyph itself. -/
def withFeature (r : GlyphRef) (tag : String) : GlyphRef :=
  match (fs.fonts[r.font]?).bind (·.gsub) with
  | some t => { r with glyph := (t.apply [tag] #[r.glyph])[0]?.getD r.glyph }
  | none => r

/-- The glyph that fills the place `fit` for the symbol of `r`: the piece `fit.part` of its glyph
assembly, or its size variant that is nearest in height (for a glyph with only horizontal
variants, in width). A glyph without variants stands for itself. The result is `none` if the font
does not have the piece. -/
def fitted (r : GlyphRef) (fit : GlyphFit) : Option GlyphRef := do
  let f ← fs.fonts[r.font]?
  let r := if fit.feature.isEmpty then r else fs.withFeature r fit.feature
  let v := f.mathVariants
  if let some k := fit.part then
    let parts ← (v.verticalParts[r.glyph]?).orElse fun _ => v.horizontalParts[r.glyph]?
    return { r with glyph := ← parts[k]? }
  let units := fun (x : Int) => x * f.unitsPerEm / 1000
  let (vs, target) := match v.vertical[r.glyph]? with
    | some vs => (vs, units (fit.top - fit.bottom))
    | none => ((v.horizontal[r.glyph]?).getD #[], units (fit.right - fit.left))
  let far := fun (size : Nat) => ((size : Int) - target).natAbs
  let best := vs.foldl (init := none) fun (best : Option (Nat × Nat)) (g, size) =>
    match best with
    | some (_, d) => if far size < d then some (g, far size) else best
    | none => some (g, far size)
  return match best with
    | some (g, _) => { r with glyph := g }
    | none => r

/-- The place of the ink of the glyph that draws `c` of `face`, if there is one: `Face.fit`, or the
ink box of the KaTeX glyph. For the dots of `katexDots`, it is the place of the first dot. -/
def fitOf (face : Face) (c : Char) : Option GlyphFit :=
  if face.font.isSome then face.fit
  else (katexDots face.katexName c)[0]?.orElse fun _ => katexFit face.katexName c

/-- The glyph of a Greek capital of the KaTeX faces `SansSerif-*` and `Typewriter-Regular`, from the
text font of that family. The result is `none` for all other characters and faces, and if the set
does not have the font. -/
def greekCapital (name : String) (c : Char) : Option GlyphRef := do
  guard ('Α' ≤ c && c ≤ 'Ω')
  let font ← match name with
    | "SansSerif-Regular" => some fs.sans
    | "SansSerif-Bold" => some fs.sansBold
    | "SansSerif-Italic" => some fs.sansItalic
    | "Typewriter-Regular" => some fs.mono
    | _ => none
  fs.glyphIn font c

/-- The glyph to draw for a glyph item of a display list with `face` and `c` (see the module
docstring). For the dots of a KaTeX face, it is the period. The result is `none` if no font has
the glyph. -/
def resolve (face : Face) (c : Char) : Option GlyphRef := do
  let r ← match face.font with
    | some name =>
      let r ← fs.glyphWithFallback name c
      pure (if face.smallCaps then fs.withFeature r "smcp" else r)
    | none =>
      let name := face.katexName
      let font := match name with
        | "Main-Bold" | "Math-BoldItalic" =>
          if fs.fonts.contains fs.mathBold then fs.mathBold else fs.math
        | "AMS-Regular" =>
          if isThick c && fs.fonts.contains fs.mathBold then fs.mathBold else fs.math
        | "Main-Italic" => fs.italic
        | "Main-BoldItalic" => fs.boldItalic
        | _ => fs.math
      if !(katexDots name c).isEmpty then fs.glyphWithFallback font '.'
      else match katexForm name c with
        | some k => (fs.glyphIn font (Char.ofNat k.code)).orElse fun _ =>
            fs.glyphIn fs.math (Char.ofNat k.code)
        | none =>
          if isPrivateUse c then none
          else if let some r := fs.greekCapital name c then some r
          else match mathAlphanumeric name c with
            | some m =>
              -- the round hand of the script letters is a stylistic set of the math font
              let form := if name == "Script-Regular" then (fs.withFeature · "ss01") else id
              ((fs.glyphIn font m).map form).orElse fun _ => fs.glyphWithFallback font c
            | none => fs.glyphWithFallback font c
  match fitOf face c with
  | some fit => fs.fitted r fit
  | none => return r

/-- How a glyph is placed against the glyph item of the display list. Its outline is scaled about
the origin by `xScale` and `yScale` millionths. Then it moves right by `dx` and up by `dy`, in
1/65536 of the units of its font. -/
structure Placement where
  /-- The shift right, in 1/65536 of a font unit. -/
  dx : Int := 0
  /-- The shift up, in 1/65536 of a font unit. -/
  dy : Int := 0
  /-- The horizontal scale, in millionths. -/
  xScale : Nat := 1000000
  /-- The vertical scale, in millionths. -/
  yScale : Nat := 1000000
  deriving BEq, Inhabited, Repr

/-- The placement that makes the ink of glyph `r` fill the place `fit`. It is the identity for a
glyph without ink. -/
def placeIn (r : GlyphRef) (fit : GlyphFit) : Placement := Id.run do
  let some f := fs.fonts[r.font]? | return {}
  let .ok (some b) := f.bounds r.glyph | return {}
  let units := fun (x : Int) => x * f.unitsPerEm * 65536 / 1000
  let axis := fun (lo hi glo ghi : Int) =>
    if ghi ≤ glo || hi ≤ lo then ((1000000 : Nat), units lo - glo)
    else
      let k := Em.roundDiv (units (hi - lo) * 1000000) (ghi - glo)
      (k.toNat, units lo - Em.roundDiv (glo * k) 1000000)
  let (kx, dx) := axis fit.left fit.right b.xMin b.xMax
  let (ky, dy) := axis fit.bottom fit.top b.yMin b.yMax
  return { dx, dy, xScale := kx, yScale := ky }

/-- The glyphs that draw a glyph item of a display list with `face` and `c`, each with its
placement. It is one glyph, or three for dots (see the module docstring). The
result is empty if no font has the glyph. -/
def drawn (face : Face) (c : Char) : Array (GlyphRef × Placement) := Id.run do
  match fs.resolve face c with
  | none => #[]
  | some r =>
    let cornerDots := ((fitOf face c).map (dotTriangle c)).getD #[]
    if !cornerDots.isEmpty then
      if let some p := fs.glyphIn r.font '.' then return cornerDots.map fun f => (p, fs.placeIn p f)
    let dots := if face.font.isSome then #[] else katexDots face.katexName c
    if dots.isEmpty then
      match fitOf face c with
      | some fit => #[(r, fs.placeIn r fit)]
      | none => #[(r, {})]
    else dots.map fun fit => (r, fs.placeIn r fit)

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
